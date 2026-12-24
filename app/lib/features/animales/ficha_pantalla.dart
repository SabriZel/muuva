import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/marca/muuva_colores.dart';
import '../../core/marca/muuva_medidas.dart';
import '../../core/marca/muuva_texto.dart';
import '../../core/rutas/rutas.dart';
import '../../core/widgets/widgets.dart';
import '../../data/proveedores.dart';
import '../../domain/domain.dart';
import 'comun.dart';
import 'editar_datos.dart';

abstract final class TextosFicha {
  static const volver = 'Mis animales';
  static const noEsta = 'No encontramos este animal.';
  static const anotarAlgo = '+ Anotar algo';
  static const cambiarDeLote = 'Cambiar de lote';
  static const editarDatos = 'Editar datos';
  static const loQueCosto = 'Lo que costó';
  static const partos = 'Partos';
  static const peso = 'Peso';
  static const ultimoPeso = 'Último peso';
  static const marcaMadre = 'Identificación madre';
  static const madre = 'Madre';
  static const padre = 'Padre';
  static const lote = 'Lote';
  static const crias = 'Sus crías';
  static const sinPeso = 'Sin pesar';
  static const conSena = 'Con seña';
  static const sinSena = 'Sin seña';
  static const conSenaLarga = 'Con seña en la oreja';
  static const macho = 'Macho';
  static const hembra = 'Hembra';
  static const sinMarca = 'Sin identificación';
  static const enLaFinca = 'En la finca';
  static const aparecio = 'Apareció';
  static const volvio = 'Volvió a la finca.';
  static const deshacer = 'Deshacer';

  static String verToda(int n) => 'Ver toda la historia ($n)';
  static String dueno(String nombre) => 'Dueño: $nombre';
  static String nPartos(int n) => n == 1 ? '1 parto' : '$n partos';
}

/// Datos que la ficha arma de los providers.
class _Datos {
  _Datos({
    required this.calculado,
    required this.fila,
    required this.filas,
    required this.lotes,
    required this.historia,
    required this.esDueno,
  });

  final AnimalCalculado calculado;
  final FilaAnimalLista? fila;
  final List<FilaAnimalLista> filas;
  final List<Lote> lotes;
  final List<LineaHistoria> historia;
  final bool esDueno;

  Animal get animal => calculado.animal;
  Animal? get madre => fila?.madre;
  Marca? get marca => fila?.marca;
  Lote? get lote => fila?.lote;
  TonoMarca get tono => tonoMarcaDe(calculado.categoria);
  bool get esHembraAdulta =>
      calculado.categoria == Categoria.vaca ||
      calculado.categoria == Categoria.vaquilla;
  int get partos => contarPartos(calculado.vigentes);

  late final List<FilaAnimalLista> crias = [
    for (final f in filas)
      if (f.animal.madreId == animal.id) f,
  ]..sort((a, b) => b.calculado.edad.dias.compareTo(a.calculado.edad.dias));

  /// "Bravo (marca 004)" o lo que se anotó ("pajuela Angus").
  String? get padre {
    final id = animal.padreId;
    if (id != null) {
      final f = filas.where((f) => f.id == id).firstOrNull;
      if (f != null) return nombreCorto(f.animal);
    }
    return animal.padreTexto;
  }

  /// "Nelore · 6 años · Con seña".
  String get rasgos => [
    if (animal.raza case final r? when r.isNotEmpty) r,
    calculado.edad.texto(animal.sexo),
    switch (animal.tieneSena) {
      true => TextosFicha.conSena,
      false => TextosFicha.sinSena,
      null => null,
    },
  ].whereType<String>().join(' · ');

  /// "Marca 157 · Arete 0457".
  String get identificacion => [
    if (animal.numero case final n?) 'Identificación $n',
    if (animal.arete case final a? when a.isNotEmpty) 'Arete $a',
  ].join(' · ');
}

/// La ficha de un animal: encabezado, estado, tarjetas, "Su historia" y los
/// botones para anotar, cambiar de lote y editar.
class FichaPantalla extends ConsumerWidget {
  const FichaPantalla({required this.id, super.key});

  final String id;

  void _volver(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(Rutas.animales);
    }
  }

  /// Anota que [a] apareció: vuelve al stock. Se puede deshacer.
  Future<void> _aparecio(
    BuildContext context,
    WidgetRef ref,
    AnimalCalculado a,
  ) async {
    final repositorio = ref.read(eventosRepositorioProvider);
    final avisos = ScaffoldMessenger.of(context);
    final guardados = await repositorio.anotarEventos(
      fincaId: a.animal.fincaId,
      fecha: ref.read(hoyProvider),
      eventos: [EventoAnotado(a.id, const DatosAparecio())],
    );
    avisos.showSnackBar(
      SnackBar(
        content: const Text(TextosFicha.volvio),
        duration: const Duration(seconds: 5),
        persist: false,
        action: SnackBarAction(
          label: TextosFicha.deshacer,
          onPressed: () => repositorio.anularTodos(guardados),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final finca = ref.watch(fincaActivaProvider).value;
    final calculado = ref.watch(animalProvider(id));
    final historia = ref.watch(historiaProvider(id)).value;
    final filas = ref.watch(filasAnimalesProvider).value ?? const [];
    final lotes = ref.watch(lotesProvider).value ?? const <Lote>[];
    final esDueno = ref.watch(miRolProvider).value == 'dueno';
    final computadora = MuuvaMedidas.esComputadora(
      MediaQuery.sizeOf(context).width,
    );

    Widget cuerpo;
    switch (calculado) {
      case AsyncData(value: final a?):
        final fila = filas.where((f) => f.id == id).firstOrNull;
        final datos = _Datos(
          calculado: a,
          fila: fila,
          filas: filas,
          lotes: lotes,
          esDueno: esDueno,
          historia: historia == null
              ? const []
              : historiaDe(
                  a.animal,
                  [for (final h in historia) h.evento],
                  anulados: {
                    for (final h in historia)
                      if (h.anulado) h.evento.id,
                  },
                  nombres: nombresDe(filas, lotes),
                  crias: criasDe(filas, id),
                  madre: fila?.madre,
                ),
        );
        final acciones = _Acciones(
          alAnotar: () => context.push(Rutas.anotarA(id)),
          alCambiarLote: () => moverALote(
            context,
            ref,
            filas: filas,
            ids: {id},
            actual: a.loteId,
          ),
          alEditar: () => editarDatos(context, a.animal),
          alAbrir: (otro) => context.push(Rutas.fichaDe(otro)),
          alAparecio:
              a.enFinca.estado == EstadoEnFinca.noAparece ||
                  a.enFinca.estado == EstadoEnFinca.perdido
              ? () => _aparecio(context, ref, a)
              : null,
        );
        cuerpo = computadora
            ? _Computadora(datos: datos, acciones: acciones)
            : _Celular(datos: datos, acciones: acciones);
      case AsyncData():
        cuerpo = Center(
          child: Vacio(
            frase: TextosFicha.noEsta,
            boton: TextosFicha.volver,
            onBoton: () => context.go(Rutas.animales),
          ),
        );
      case AsyncError(:final error):
        cuerpo = Center(child: Text('$error', style: MuuvaTexto.cuerpo));
      default:
        cuerpo = const Center(child: CircularProgressIndicator());
    }

    return ArmazonMuuva(
      actual: Destino.animales,
      nombreFinca: finca?.nombre ?? 'Mi finca',
      child: SafeArea(
        bottom: false,
        child: _ConVolver(
          computadora: computadora,
          alVolver: () => _volver(context),
          child: cuerpo,
        ),
      ),
    );
  }
}

class _Acciones {
  const _Acciones({
    required this.alAnotar,
    required this.alCambiarLote,
    required this.alEditar,
    required this.alAbrir,
    this.alAparecio,
  });

  /// Solo si no aparece: lo devuelve al stock (en lugar de Anotar algo).
  final VoidCallback? alAparecio;
  final VoidCallback alAnotar;
  final VoidCallback alCambiarLote;
  final VoidCallback alEditar;
  final ValueChanged<String> alAbrir;
}

/// Mientras carga o si no está, igual se ve el botón de volver.
class _ConVolver extends StatelessWidget {
  const _ConVolver({
    required this.computadora,
    required this.alVolver,
    required this.child,
  });

  final bool computadora;
  final VoidCallback alVolver;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final margen = computadora
        ? MuuvaMedidas.margenComputadora
        : MuuvaMedidas.margenCelular;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(margen - 8, computadora ? 20 : 12, 0, 0),
          child: BotonVolver(anterior: TextosFicha.volver, onPressed: alVolver),
        ),
        Expanded(child: child),
      ],
    );
  }
}

// ---------------------------------------------------------------- celular

class _Celular extends StatelessWidget {
  const _Celular({required this.datos, required this.acciones});

  final _Datos datos;
  final _Acciones acciones;

  @override
  Widget build(BuildContext context) {
    final abajo = MediaQuery.paddingOf(context).bottom;
    final tarjetas = _tarjetas(datos, acciones).take(3).toList();
    return ListView(
      padding: EdgeInsets.fromLTRB(20, 8, 20, abajo + 110),
      children: [
        _Encabezado(datos: datos),
        const SizedBox(height: 14),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, t) in tarjetas.indexed) ...[
                if (i > 0) const SizedBox(width: 10),
                Expanded(child: t),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),
        const Text(TextosAnimales.suHistoria, style: MuuvaTexto.subtitulo),
        const SizedBox(height: 10),
        _Historia(datos: datos, limite: 5),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: BotonSecundario(
                texto: TextosFicha.cambiarDeLote,
                onPressed: acciones.alCambiarLote,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: BotonSecundario(
                texto: TextosFicha.editarDatos,
                onPressed: acciones.alEditar,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            if (datos.esDueno) ...[
              const Expanded(child: _LoQueCosto()),
              const SizedBox(width: 10),
            ],
            Expanded(
              child: BotonPrincipal(
                texto: acciones.alAparecio == null
                    ? TextosFicha.anotarAlgo
                    : TextosFicha.aparecio,
                onPressed: acciones.alAparecio ?? acciones.alAnotar,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _Encabezado extends StatelessWidget {
  const _Encabezado({required this.datos});

  final _Datos datos;

  @override
  Widget build(BuildContext context) {
    final estado = estadoGrande(datos.calculado, madre: datos.madre);
    final marca = datos.marca;
    final secundario = MuuvaTexto.etiqueta.copyWith(
      color: MuuvaColores.textoSecundario,
    );
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: MuuvaColores.superficie,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          _CuadroGrande(datos: datos, lado: 86),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tituloFicha(datos.animal, madre: datos.madre),
                  style: MuuvaTexto.titulo.copyWith(fontSize: 26, height: 1.1),
                ),
                const SizedBox(height: 4),
                if (datos.identificacion.isNotEmpty)
                  Text(
                    datos.identificacion,
                    style: secundario.copyWith(fontSize: 16),
                  ),
                Text(
                  datos.rasgos,
                  style: secundario.copyWith(fontWeight: FontWeight.w600),
                ),
                if (marca != null) ...[
                  const SizedBox(height: 2),
                  _Dueno(marca: marca, tono: datos.tono),
                ],
                if (estado != null) ...[
                  const SizedBox(height: 6),
                  Pildora(
                    texto: estado.texto,
                    estado: estadoDeTono(estado.tono),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Dueno extends StatelessWidget {
  const _Dueno({required this.marca, required this.tono});

  final Marca marca;
  final TonoMarca tono;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 6,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          TextosFicha.dueno(marca.duenoNombre),
          style: MuuvaTexto.etiqueta.copyWith(color: MuuvaColores.etiqueta),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
          decoration: BoxDecoration(
            color: tono.fondo,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            marca.sigla,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: tono.tinta,
            ),
          ),
        ),
      ],
    );
  }
}

/// El cuadro grande con el número y la sigla.
class _CuadroGrande extends StatelessWidget {
  const _CuadroGrande({required this.datos, required this.lado});

  final _Datos datos;
  final double lado;

  @override
  Widget build(BuildContext context) {
    final tono = datos.tono;
    return Container(
      width: lado,
      height: lado,
      decoration: BoxDecoration(
        color: tono.fondo,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          FittedBox(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Text(
                datos.animal.numero ?? '—',
                style: TextStyle(
                  fontSize: lado * 0.34,
                  fontWeight: FontWeight.w800,
                  color: tono.tinta,
                  height: 1.1,
                ),
              ),
            ),
          ),
          if (datos.marca case final m?)
            Text(
              m.sigla,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.5,
                color: tono.tinta.withValues(alpha: 0.8),
              ),
            ),
        ],
      ),
    );
  }
}

/// Una tarjeta de dato: valor grande arriba y qué es abajo.
class _Tarjeta extends StatelessWidget {
  const _Tarjeta({
    required this.valor,
    required this.etiqueta,
    required this.color,
    this.sub,
    this.onTap,
  });

  final String valor;
  final String etiqueta;
  final Color color;

  /// Línea chica (solo en computadora): "20 jun", "Padre: Bravo".
  final String? sub;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Presionable(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
        decoration: BoxDecoration(
          color: MuuvaColores.superficie,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            FittedBox(
              child: Text(
                valor,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: color,
                ),
              ),
            ),
            Text(
              onTap == null ? etiqueta : '$etiqueta ›',
              textAlign: TextAlign.center,
              style: MuuvaTexto.detalle.copyWith(
                fontWeight: FontWeight.w700,
                color: MuuvaColores.textoSecundario,
              ),
            ),
            if (sub case final s?)
              Text(
                s,
                textAlign: TextAlign.center,
                style: MuuvaTexto.minimo.copyWith(
                  color: MuuvaColores.textoTerciario,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Las tarjetas en orden de importancia: partos (vacas), peso, madre, lote,
/// padre.
List<_Tarjeta> _tarjetas(_Datos d, _Acciones acciones, {bool conSub = false}) {
  final peso = d.calculado.ultimoPeso;
  final madre = d.madre;
  final padre = d.padre;
  return [
    if (d.esHembraAdulta)
      _Tarjeta(
        valor: '${d.partos}',
        etiqueta: TextosFicha.partos,
        color: TipoEventoVisual.parto.tinta,
      ),
    _Tarjeta(
      valor: peso == null ? '—' : textoKilos(peso.kg),
      etiqueta: conSub ? TextosFicha.ultimoPeso : TextosFicha.peso,
      color: MuuvaColores.numeroTerneros,
      sub: conSub && peso != null
          ? fechaCorta(peso.fecha, hoy: d.calculado.hoy)
          : null,
    ),
    if (madre != null)
      _Tarjeta(
        valor: madre.numero ?? nombreCorto(madre),
        etiqueta: TextosFicha.marcaMadre,
        color: MuuvaColores.numeroToros,
        sub: conSub && padre != null ? '${TextosFicha.padre}: $padre' : null,
        onTap: () => acciones.alAbrir(madre.id),
      ),
    _Tarjeta(
      valor: d.lote?.nombre ?? '—',
      etiqueta: TextosFicha.lote,
      color: MuuvaColores.numeroVacas,
    ),
    if (padre != null && (madre == null || !conSub))
      _Tarjeta(
        valor: padre,
        etiqueta: TextosFicha.padre,
        color: MuuvaColores.etiqueta,
      ),
  ];
}

class _Historia extends StatefulWidget {
  const _Historia({required this.datos, this.limite});

  final _Datos datos;

  /// Cuántas líneas se ven antes de "Ver toda la historia" (`null`: todas).
  final int? limite;

  @override
  State<_Historia> createState() => _HistoriaState();
}

class _HistoriaState extends State<_Historia> {
  var _toda = false;

  @override
  Widget build(BuildContext context) {
    final historia = widget.datos.historia;
    final limite = widget.limite;
    final cortar = !_toda && limite != null && historia.length > limite;
    final lineas = cortar ? historia.take(limite) : historia;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: MuuvaColores.superficie,
        borderRadius: BorderRadius.circular(20),
      ),
      child: historia.isEmpty
          ? Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(
                TextosAnimales.sinHistoria,
                style: MuuvaTexto.cuerpo.copyWith(
                  color: MuuvaColores.textoSecundario,
                ),
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, l) in lineas.indexed)
                  LineaDeHistoria(
                    linea: l,
                    hoy: widget.datos.calculado.hoy,
                    conBorde: limite == null && i > 0,
                  ),
                if (cortar)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: BotonTexto(
                      texto: TextosFicha.verToda(historia.length),
                      onPressed: () => setState(() => _toda = true),
                    ),
                  ),
              ],
            ),
    );
  }
}

/// "Lo que costó": solo el Dueño lo ve; en la fase 1 dice "Pronto".
class _LoQueCosto extends StatelessWidget {
  const _LoQueCosto();

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(
        minHeight: MuuvaMedidas.altoBotonPrincipal,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: MuuvaColores.superficie,
        borderRadius: BorderRadius.circular(MuuvaMedidas.radioBoton),
        border: Border.all(
          color: MuuvaColores.borde,
          width: MuuvaMedidas.borde,
        ),
      ),
      child: Center(
        child: Wrap(
          spacing: 6,
          runSpacing: 4,
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              TextosFicha.loQueCosto,
              style: MuuvaTexto.boton.copyWith(
                fontWeight: FontWeight.w800,
                color: MuuvaColores.textoSecundario,
              ),
            ),
            const PildoraPronto(),
          ],
        ),
      ),
    );
  }
}

// ------------------------------------------------------------ computadora

class _Computadora extends ConsumerWidget {
  const _Computadora({required this.datos, required this.acciones});

  final _Datos datos;
  final _Acciones acciones;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final a = datos.calculado;
    final estado = estadoGrande(a, madre: datos.madre);
    final marca = datos.marca;
    final linea = [
      if (datos.identificacion.isNotEmpty) datos.identificacion,
      [
        ref.watch(nombresCategoriasProvider).nombre(a.categoria),
        if (datos.animal.raza case final r? when r.isNotEmpty) r,
      ].join(' '),
      a.edad.texto(datos.animal.sexo),
      if (datos.lote case final l?) l.nombre,
    ].join(' · ');
    final tarjetas = _tarjetas(datos, acciones, conSub: true).take(4).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(32, 12, 32, 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: MuuvaColores.superficie,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Wrap(
              spacing: 20,
              runSpacing: 16,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _CuadroGrande(datos: datos, lado: 96),
                    const SizedBox(width: 18),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 560),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            tituloFicha(datos.animal, madre: datos.madre),
                            style: MuuvaTexto.titulo.copyWith(fontSize: 34),
                          ),
                          Text(
                            linea,
                            style: MuuvaTexto.etiqueta.copyWith(
                              fontSize: 17,
                              color: MuuvaColores.textoSecundario,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            children: [
                              if (estado != null)
                                Pildora(
                                  texto: estado.texto,
                                  estado: estadoDeTono(estado.tono),
                                ),
                              if (datos.esHembraAdulta)
                                Pildora(
                                  texto: TextosFicha.nPartos(datos.partos),
                                  estado: Estado.neutro,
                                ),
                              if (datos.animal.tieneSena case final s?)
                                Pildora(
                                  texto: s
                                      ? TextosFicha.conSenaLarga
                                      : TextosFicha.sinSena,
                                  estado: Estado.neutro,
                                ),
                            ],
                          ),
                          if (marca != null) ...[
                            const SizedBox(height: 6),
                            _Dueno(marca: marca, tono: datos.tono),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    BotonSecundario(
                      texto: TextosFicha.editarDatos,
                      tamano: TamanoBoton.compacto,
                      expandido: false,
                      onPressed: acciones.alEditar,
                    ),
                    BotonSecundario(
                      texto: TextosFicha.cambiarDeLote,
                      tamano: TamanoBoton.compacto,
                      expandido: false,
                      onPressed: acciones.alCambiarLote,
                    ),
                    BotonPrincipal(
                      texto: acciones.alAparecio == null
                          ? TextosFicha.anotarAlgo
                          : TextosFicha.aparecio,
                      tamano: TamanoBoton.compacto,
                      expandido: false,
                      onPressed: acciones.alAparecio ?? acciones.alAnotar,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, t) in tarjetas.indexed) ...[
                  if (i > 0) const SizedBox(width: 14),
                  Expanded(child: t),
                ],
              ],
            ),
          ),
          const SizedBox(height: 18),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      TextosAnimales.suHistoria,
                      style: MuuvaTexto.subtitulo,
                    ),
                    const SizedBox(height: 10),
                    _Historia(datos: datos),
                  ],
                ),
              ),
              const SizedBox(width: 18),
              Expanded(
                flex: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (datos.crias.isNotEmpty) ...[
                      const Text(
                        TextosFicha.crias,
                        style: MuuvaTexto.subtitulo,
                      ),
                      const SizedBox(height: 10),
                      _Crias(datos: datos, alAbrir: acciones.alAbrir),
                      const SizedBox(height: 18),
                    ],
                    if (datos.esDueno) const _LoQueCosto(),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Crias extends StatelessWidget {
  const _Crias({required this.datos, required this.alAbrir});

  final _Datos datos;
  final ValueChanged<String> alAbrir;

  @override
  Widget build(BuildContext context) {
    const encabezado = TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w800,
      color: MuuvaColores.textoSecundario,
    );
    const normal = TextStyle(fontSize: 16, color: MuuvaColores.texto);
    Widget fila(
      List<Widget> celdas, {
      VoidCallback? onTap,
      bool borde = true,
    }) => InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 11),
        decoration: borde
            ? const BoxDecoration(
                border: Border(top: BorderSide(color: MuuvaColores.separador)),
              )
            : null,
        child: Row(
          children: [
            for (final c in celdas)
              Expanded(
                child: Align(alignment: Alignment.centerLeft, child: c),
              ),
          ],
        ),
      ),
    );

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: MuuvaColores.superficie,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          fila(const [
            Text('Identificación', style: encabezado),
            Text('Sexo', style: encabezado),
            Text('Nació', style: encabezado),
            Text('Estado', style: encabezado),
          ], borde: false),
          for (final c in datos.crias)
            fila([
              Text(
                c.animal.numero ?? TextosFicha.sinMarca,
                style: normal.copyWith(fontWeight: FontWeight.w800),
              ),
              Text(
                c.animal.sexo == Sexo.hembra
                    ? TextosFicha.hembra
                    : TextosFicha.macho,
                style: normal,
              ),
              Text(switch (c.calculado.edad.nacimiento) {
                final n? => '${fechaCorta(n).substring(3)} ${n.year}',
                null => '—',
              }, style: normal),
              switch (c.pildora) {
                final p? => Pildora(
                  texto: p.texto,
                  estado: estadoDeTono(p.tono),
                ),
                null => const Pildora(
                  texto: TextosFicha.enLaFinca,
                  estado: Estado.neutro,
                ),
              },
            ], onTap: () => alAbrir(c.id)),
        ],
      ),
    );
  }
}
