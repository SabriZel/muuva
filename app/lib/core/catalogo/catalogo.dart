import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../marca/letra_grande.dart';
import '../marca/muuva_colores.dart';
import '../marca/muuva_medidas.dart';
import '../marca/muuva_texto.dart';
import '../widgets/widgets.dart';

/// El catálogo existe en modo debug, o al compilar con
/// `--dart-define=CATALOGO=true` (para sacar capturas de la web).
const bool mostrarCatalogo = kDebugMode || bool.fromEnvironment('CATALOGO');

/// Muestra cada componente base en sus estados, con datos del boceto.
/// `/catalogo?letra=grande` abre con "Letra grande".
class Catalogo extends ConsumerStatefulWidget {
  const Catalogo({this.letraGrande = false, this.desde = 0, super.key});

  final bool letraGrande;

  /// Desplazamiento inicial en px (`?desde=800`), para sacar capturas.
  final double desde;

  @override
  ConsumerState<Catalogo> createState() => _CatalogoState();
}

class _CatalogoState extends ConsumerState<Catalogo> {
  Destino _destino = Destino.inicio;
  String _rango = '100 a 200';
  String _carga = 'excel';
  String _filtro = 'Todas';
  TipoEventoVisual _tipo = TipoEventoVisual.parto;
  bool _cargando = false;
  final _arete = TextEditingController(text: '0457');
  late final _desplazar = ScrollController(initialScrollOffset: widget.desde);

  @override
  void dispose() {
    _arete.dispose();
    _desplazar.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    if (widget.letraGrande) {
      Future.microtask(
        () => ref.read(letraGrandeProvider.notifier).cambiar(activa: true),
      );
    }
  }

  void _avisar(String que) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(que)));
  }

  @override
  Widget build(BuildContext context) {
    final letraGrande = ref.watch(letraGrandeProvider);
    final ancho = MediaQuery.sizeOf(context).width;
    final computadora = MuuvaMedidas.esComputadora(ancho);
    final margen = computadora
        ? MuuvaMedidas.margenComputadora
        : MuuvaMedidas.margenCelular;

    final secciones = <Widget>[
      _Seccion('Colores', marco: computadora, child: _colores()),
      _Seccion('Letra', marco: computadora, child: _letra()),
      _Seccion('Botones', marco: computadora, child: _botones()),
      _Seccion('Opción grande', marco: computadora, child: _opciones()),
      _Seccion(
        'Chips y píldoras',
        marco: computadora,
        child: _chipsYPildoras(),
      ),
      _Seccion('Cuadro de marca', marco: computadora, child: _marcas()),
      _Seccion('Campos', marco: computadora, child: _campos()),
      _Seccion('Mosaicos de Anotar', marco: computadora, child: _mosaicos()),
      _Seccion('Avisos de Inicio', marco: computadora, child: _avisos()),
      _Seccion('Estado de guardado', marco: computadora, child: _guardado()),
      _Seccion('Vacío', marco: computadora, child: _vacio()),
    ];

    return ArmazonMuuva(
      actual: _destino,
      nombreFinca: 'Estancia de ejemplo',
      guardado: const PorSubir(3),
      alElegir: (d) => setState(() => _destino = d),
      child: SafeArea(
        bottom: false,
        child: LayoutBuilder(
          builder: (context, limites) {
            final columnas = limites.maxWidth >= 1100
                ? 3
                : limites.maxWidth >= 700
                ? 2
                : 1;
            const hueco = 18.0;
            final util = limites.maxWidth - margen * 2;
            final anchoSeccion = (util - hueco * (columnas - 1)) / columnas;
            return ListView(
              controller: _desplazar,
              padding: EdgeInsets.fromLTRB(margen, 28, margen, 120),
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text('Catálogo', style: MuuvaTexto.titulo),
                    ),
                    ChipMuuva(
                      texto: 'Letra grande',
                      activo: letraGrande,
                      onTap: () => ref
                          .read(letraGrandeProvider.notifier)
                          .cambiar(activa: !letraGrande),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Componentes base de Muuva · ${ancho.round()} px',
                  style: MuuvaTexto.detalle,
                ),
                const SizedBox(height: MuuvaMedidas.e20),
                Wrap(
                  spacing: hueco,
                  runSpacing: hueco,
                  children: [
                    for (final s in secciones)
                      SizedBox(width: anchoSeccion, child: s),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _colores() {
    const marca = [
      ('primario', MuuvaColores.primario),
      ('acento', MuuvaColores.acento),
      ('fondo', MuuvaColores.fondo),
      ('texto', MuuvaColores.texto),
      ('secundario', MuuvaColores.textoSecundario),
      ('borde', MuuvaColores.borde),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (nombre, color) in marca)
              _Muestra(nombre: nombre, fondo: color),
          ],
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final e in Estado.values)
              _Muestra(nombre: e.name, fondo: e.fondo, tinta: e.tinta),
          ],
        ),
      ],
    );
  }

  Widget _letra() {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Buenos días', style: MuuvaTexto.titulo),
        Text('142', style: MuuvaTexto.numeroGrande),
        Text('Hoy tienes que hacer', style: MuuvaTexto.subtitulo),
        Text('Pinta', style: MuuvaTexto.tarjetaTitulo),
        Text(
          'Tres preguntas y empiezas. Funciona aunque no tengas señal.',
          style: MuuvaTexto.cuerpo,
        ),
        Text('¿Cómo se llama tu finca?', style: MuuvaTexto.etiqueta),
        Text('Vaca · Arete 0457', style: MuuvaTexto.detalle),
        Text('19 dic', style: MuuvaTexto.minimo),
      ],
    );
  }

  Widget _botones() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BotonPrincipal(texto: 'Empezar', onPressed: () => _avisar('Empezar')),
        const SizedBox(height: 10),
        BotonPrincipal(
          texto: 'Anotar algo',
          icono: LucideIcons.plus,
          tamano: TamanoBoton.grande,
          onPressed: () => _avisar('Anotar algo'),
        ),
        const SizedBox(height: 10),
        BotonPrincipal(
          texto: 'Guardar',
          cargando: _cargando,
          onPressed: () {
            setState(() => _cargando = true);
            Future<void>.delayed(
              const Duration(seconds: 2),
              () => mounted ? setState(() => _cargando = false) : null,
            );
          },
        ),
        const SizedBox(height: 10),
        const BotonPrincipal(texto: 'Sin animales elegidos', onPressed: null),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: BotonSecundario(
                texto: 'Lo que costó',
                onPressed: () => _avisar('Lo que costó'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: BotonPrincipal(
                texto: '+ Anotar algo',
                onPressed: () => _avisar('Anotar algo'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            BotonSecundario(
              texto: 'Descargar Excel',
              tamano: TamanoBoton.compacto,
              expandido: false,
              onPressed: () => _avisar('Descargar Excel'),
            ),
            BotonPrincipal(
              texto: 'Anotar algo',
              icono: LucideIcons.plus,
              tamano: TamanoBoton.compacto,
              expandido: false,
              onPressed: () => _avisar('Anotar algo'),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 16,
          children: [
            BotonVolver(
              anterior: 'Mis animales',
              onPressed: () => _avisar('Volver'),
            ),
            BotonTexto(
              texto: 'Ver todos los animales',
              iconoDespues: LucideIcons.arrowRight,
              onPressed: () => _avisar('Ver todos'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _opciones() {
    final modos = [
      (
        'manga',
        'Pasando por la manga',
        'Escaneas los aretes uno tras otro',
        LucideIcons.scanLine,
        Estado.bien,
        true,
      ),
      (
        'excel',
        'Desde un Excel',
        'Si ya tienes una planilla',
        LucideIcons.fileSpreadsheet,
        Estado.informacion,
        false,
      ),
      (
        'mano',
        'Uno por uno',
        'De a poco, cuando tengas tiempo',
        LucideIcons.pencilLine,
        Estado.atencion,
        false,
      ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          '¿Cuántos animales tienes más o menos?',
          style: MuuvaTexto.etiqueta,
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            for (final r in ['Hasta 100', '100 a 200', 'Más de 200']) ...[
              Expanded(
                child: _Rango(
                  texto: r,
                  elegido: _rango == r,
                  onTap: () => setState(() => _rango = r),
                ),
              ),
              if (r != 'Más de 200') const SizedBox(width: 8),
            ],
          ],
        ),
        const SizedBox(height: 14),
        const Text(
          '¿Cómo quieres cargar tus animales?',
          style: MuuvaTexto.etiqueta,
        ),
        const SizedBox(height: 8),
        for (final (id, titulo, sub, icono, estado, pronto) in modos) ...[
          OpcionGrande(
            titulo: titulo,
            subtitulo: sub,
            icono: icono,
            colorFondoIcono: estado.fondo,
            colorIcono: estado.tinta,
            elegida: _carga == id,
            pronto: pronto,
            onTap: () => setState(() => _carga = id),
          ),
          const SizedBox(height: 8),
        ],
      ],
    );
  }

  Widget _chipsYPildoras() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final f in ['Todas', 'Vacas', 'Terneros', 'Toros', 'Preñadas'])
              ChipMuuva(
                texto: f,
                activo: _filtro == f,
                onTap: () => setState(() => _filtro = f),
              ),
          ],
        ),
        const SizedBox(height: 16),
        const Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            Pildora(texto: 'Preñada', estado: Estado.bien),
            Pildora(texto: 'Por parir', estado: Estado.atencion),
            Pildora(texto: 'Vacía', estado: Estado.problema),
            Pildora(texto: 'Excel', estado: Estado.informacion),
            Pildora(texto: 'Al pie', estado: Estado.neutro),
            PildoraPronto(),
          ],
        ),
      ],
    );
  }

  Widget _marcas() {
    const filas = [
      (
        'EZ',
        '157',
        TonoMarca.azul,
        'Pinta',
        'Vaca · Arete 0457',
        'Preñada',
        Estado.bien,
      ),
      (
        'CZ',
        '212',
        TonoMarca.azul,
        'Mora',
        'Vaca · Arete 0312',
        'Por parir',
        Estado.atencion,
      ),
      (
        'LZ',
        '088',
        TonoMarca.azul,
        'Canela',
        'Vaca · Arete 0288',
        'Vacía',
        Estado.problema,
      ),
      (
        'EZ',
        null,
        TonoMarca.ambar,
        'Ternero de la 157',
        'Ternero · Arete 0612',
        'Al pie',
        Estado.neutro,
      ),
      (
        'EZ',
        '004',
        TonoMarca.lila,
        'Bravo',
        'Toro · Arete 0021',
        'Activo',
        Estado.neutro,
      ),
    ];
    return Column(
      children: [
        for (final (sigla, numero, tono, nombre, detalle, estado, color)
            in filas) ...[
          FilaAnimal(
            sigla: sigla,
            numero: numero,
            tono: tono,
            nombre: nombre,
            detalle: detalle,
            estado: estado,
            colorEstado: color,
            onTap: () => _avisar(nombre),
          ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }

  Widget _campos() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Campo(
          etiqueta: '¿Cómo se llama tu finca?',
          obligatorio: true,
          pista: 'Ej. Estancia San José',
        ),
        const SizedBox(height: 14),
        Campo(
          etiqueta: 'Arete (si tiene)',
          pista: '0457',
          ayuda: 'Solo lo que tiene * es obligatorio.',
          controller: _arete,
        ),
        const SizedBox(height: 14),
        const Campo(
          etiqueta: 'Identificación de fierro',
          obligatorio: true,
          pista: '157',
          error: 'Ya hay un animal con la identificación EZ 157. ¿Es el mismo?',
        ),
        const SizedBox(height: 14),
        Campo.buscador(
          pista: 'Buscar por identificación o arete',
          alFinal: IconButton(
            tooltip: 'Leer arete con la cámara',
            onPressed: () => _avisar('Cámara'),
            icon: const Icon(LucideIcons.scan, color: MuuvaColores.texto),
          ),
        ),
      ],
    );
  }

  Widget _mosaicos() {
    return LayoutBuilder(
      builder: (context, limites) {
        final ancho = (limites.maxWidth - 20) / 3;
        return Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final t in TipoEventoVisual.values)
              SizedBox(
                width: ancho,
                child: Mosaico(
                  tipo: t,
                  elegido: _tipo == t,
                  onTap: () => setState(() => _tipo = t),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _avisos() {
    return Column(
      children: [
        TarjetaAviso(
          estado: Estado.atencion,
          icono: LucideIcons.loader,
          titulo: '3 vacas por parir',
          detalle: 'Esta semana · la primera el 22 dic',
          onTap: () => _avisar('Por parir'),
        ),
        const SizedBox(height: 10),
        TarjetaAviso(
          estado: Estado.bien,
          icono: LucideIcons.syringe,
          titulo: 'Vacuna de aftosa',
          detalle: 'Lote 2 · en 5 días',
          accion: 'Anotar',
          onTap: () => _avisar('Anotar vacuna'),
        ),
        const SizedBox(height: 10),
        TarjetaAviso(
          estado: Estado.problema,
          icono: LucideIcons.triangleAlert,
          titulo: '6 vacas vacías',
          detalle: 'Más de 4 meses sin preñarse',
          accion: 'Ver',
          onTap: () => _avisar('Vacías'),
        ),
      ],
    );
  }

  Widget _guardado() {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        EstadoGuardado(estado: TodoGuardado()),
        SizedBox(height: 10),
        EstadoGuardado(estado: PorSubir(3)),
        SizedBox(height: 10),
        EstadoGuardado(estado: SinSenal(3)),
        SizedBox(height: 10),
        EstadoGuardado(estado: Reintentando(3)),
        SizedBox(height: 10),
        EstadoGuardado(estado: NoSeSubio(1)),
        SizedBox(height: 10),
        EstadoGuardado(estado: SoloEnElCelular()),
        SizedBox(height: 14),
        EstadoGuardado(estado: TodoGuardado(), caja: true),
        SizedBox(height: 14),
        EstadoGuardado(estado: SinSenal(3), franja: true),
      ],
    );
  }

  Widget _vacio() {
    return Column(
      children: [
        Vacio(
          frase: 'Todavía no hay animales. Agrega el primero.',
          boton: 'Agregar animal',
          onBoton: () => _avisar('Agregar animal'),
        ),
        const Vacio(frase: 'Todo al día. Buen trabajo.'),
      ],
    );
  }
}

class _Seccion extends StatelessWidget {
  const _Seccion(this.titulo, {required this.marco, required this.child});

  final String titulo;

  /// En computadora cada sección va en un recuadro; en celular, suelta,
  /// para que los componentes tengan el ancho real de una pantalla.
  final bool marco;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!marco) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(titulo, style: MuuvaTexto.subtitulo),
          const SizedBox(height: 14),
          child,
          const SizedBox(height: 14),
        ],
      );
    }
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 18),
      decoration: BoxDecoration(
        color: MuuvaColores.fondo,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: MuuvaColores.borde),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(titulo, style: MuuvaTexto.subtitulo),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

class _Muestra extends StatelessWidget {
  const _Muestra({required this.nombre, required this.fondo, this.tinta});

  final String nombre;
  final Color fondo;
  final Color? tinta;

  @override
  Widget build(BuildContext context) {
    final claro = fondo.computeLuminance() > 0.5;
    return Container(
      width: 96,
      height: 56,
      padding: const EdgeInsets.all(8),
      alignment: Alignment.bottomLeft,
      decoration: BoxDecoration(
        color: fondo,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: MuuvaColores.borde),
      ),
      child: Text(
        nombre,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: MuuvaTexto.minimo.copyWith(
          color:
              tinta ?? (claro ? MuuvaColores.texto : MuuvaColores.superficie),
        ),
      ),
    );
  }
}

/// Botón de rango de la Bienvenida (46 px, radio 14).
class _Rango extends StatelessWidget {
  const _Rango({
    required this.texto,
    required this.elegido,
    required this.onTap,
  });

  final String texto;
  final bool elegido;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Presionable(
      onTap: onTap,
      seleccionado: elegido,
      child: Container(
        constraints: const BoxConstraints(minHeight: MuuvaMedidas.altoMinimo),
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: elegido
              ? MuuvaColores.seleccionFondo
              : MuuvaColores.superficie,
          borderRadius: BorderRadius.circular(MuuvaMedidas.radioCampo),
          border: Border.all(
            color: elegido ? MuuvaColores.primario : MuuvaColores.borde,
            width: MuuvaMedidas.borde,
          ),
        ),
        child: Text(
          texto,
          textAlign: TextAlign.center,
          style: MuuvaTexto.etiqueta.copyWith(
            color: elegido ? MuuvaColores.primario : MuuvaColores.texto,
          ),
        ),
      ),
    );
  }
}
