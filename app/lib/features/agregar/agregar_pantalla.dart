import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import '../../core/marca/muuva_colores.dart';
import '../../core/marca/muuva_medidas.dart';
import '../../core/marca/muuva_texto.dart';
import '../../core/rutas/rutas.dart';
import '../../core/widgets/widgets.dart';
import '../../data/fotos/comprimir_foto.dart';
import '../../data/proveedores.dart';
import '../../data/repositorios/eventos_repositorio.dart';
import '../../data/repositorios/repositorio.dart';
import '../../domain/domain.dart';
import '../animales/comun.dart';

abstract final class TextosAgregar {
  static const volver = 'Mis animales';
  static const tituloCelular = 'Nuevo animal';
  static const tituloComputadora = 'Agregar animales';
  static const unoPorUno = 'Uno por uno';
  static const variosExcel = 'Varios desde Excel';
  static const sacarFoto = 'Sacar foto';
  static const subirFoto = 'Subir foto';
  static const cambiarFoto = 'Cambiar foto';
  static const deLaCamara = 'Sacar con la cámara';
  static const deLaGaleria = 'Elegir de la galería';
  static const fotoRara = 'No pudimos leer esa foto. Prueba con otra.';
  static const marca = 'Identificación de fierro';
  static const pistaMarca = 'Ej. 245';
  static const ayudaSinNumero = 'Si todavía no tiene número, déjalo vacío.';
  static const queEs = '¿Qué es?';
  static const machoOHembra = '¿Macho o hembra?';
  static const macho = 'Macho';
  static const hembra = 'Hembra';
  static const nombre = 'Nombre';
  static const siQuieres = '(si quieres)';
  static const pistaNombre = 'Ej. Pinta';
  static const arete = 'Arete';
  static const siTiene = '(si tiene)';
  static const pistaArete = 'Ej. 0645';
  static const madre = 'Su madre';
  static const madreComputadora = 'Madre';
  static const enMarca = '(identificación)';
  static const pistaMadre = 'Ej. 157';
  static const padre = 'Padre (toro)';
  static const pistaPadre = 'Ej. Bravo o 004';
  static const deQuien = '¿De quién es?';
  static String igualQueSuMadre(String dueno) => 'Igual que su madre · $dueno';
  static const sena = '¿Tiene seña?';
  static const cortes = 'Cortes en la oreja';
  static const si = 'Sí';
  static const no = 'No';
  static const masDatos = '+ Raza, edad, peso y lote';
  static const menosDatos = '− Raza, edad, peso y lote';
  static const opcional = 'Opcional';
  static const raza = 'Raza';
  static const pistaRaza = 'Ej. Nelore';
  static const nacimiento = 'Fecha de nacimiento';
  static const pistaFecha = 'dd/mm/aaaa';
  static const edad = 'O su edad, más o menos';
  static const edadCorta = 'Edad aproximada';
  static const pistaEdad = 'Ej. 3';
  static const peso = 'Peso (kg)';
  static const pistaPeso = 'Ej. 180';
  static const lote = 'Lote';
  static const sinLote = 'Sin lote';
  static const elegirLote = 'Elegir lote';
  static const guardar = 'Guardar';
  static const guardarAnimal = 'Guardar animal';
  static const guardarYOtro = 'Guardar y agregar otro';
  static const ayuda =
      'Solo lo que tiene * es obligatorio. Lo demás lo puedes completar '
      'después.';
  static const verSuFicha = 'Ver su ficha';
  static const revisa = 'Revisa lo que está en rojo.';
  static String guardado(String nombre) => 'Se guardó $nombre.';
  static const muchos = '¿Tienes muchos animales?';
  static const muchosTexto =
      'Sube tu planilla de Excel y los cargamos todos de una vez. Te '
      'mostramos cómo quedarían antes de guardar.';
  static const arrastra = 'Elige tu archivo de Excel';
  static const haceClic = 'Haz clic para buscarlo';
  static const planillaEjemplo = 'Descargar planilla de ejemplo';
  static const tituloCompra = 'Animales comprados';
  static String compraA(String? vendedor, String fecha) => vendedor == null
      ? 'Compra del $fecha. Carga uno por uno los que llegaron.'
      : 'Compra a $vendedor, el $fecha. Carga uno por uno los que llegaron.';
  static const precioAnimal = 'Precio de este animal (Bs, opcional)';
  static const pistaPrecio = 'Ej. 4.500';
  static const precioRaro = 'Escribe el precio con números, como 4.500.';
}

/// La compra anotada en Anotar: los animales que se agregan entran
/// comprados ese día, con su vendedor.
class DatosCompraAgregar {
  const DatosCompraAgregar({required this.fecha, this.vendedor});
  final DateTime fecha;
  final String? vendedor;
}

/// Color del punto de cada tipo (boceto `AgregarAnimal`).
Color colorDeTipoNuevo(TipoNuevo t) => switch (t) {
  TipoNuevo.vaca => const Color(0xFF1F6FB2),
  TipoNuevo.vaquilla => const Color(0xFF16788F),
  TipoNuevo.ternero => const Color(0xFFC26A00),
  TipoNuevo.toro => const Color(0xFF7048C2),
  TipoNuevo.torete => const Color(0xFF8A5CC9),
};

/// Agregar animal (sección 5 de `02-pantallas.md`).
class AgregarPantalla extends ConsumerStatefulWidget {
  const AgregarPantalla({this.compra, super.key});

  /// Con compra, cada animal entra comprado (Anotar → Compra).
  final DatosCompraAgregar? compra;

  @override
  ConsumerState<AgregarPantalla> createState() => _AgregarPantallaState();
}

class _AgregarPantallaState extends ConsumerState<AgregarPantalla> {
  final _numero = TextEditingController();
  final _nombre = TextEditingController();
  final _arete = TextEditingController();
  final _madre = TextEditingController();
  final _padre = TextEditingController();
  final _raza = TextEditingController();
  final _fecha = TextEditingController();
  final _edad = TextEditingController();
  final _peso = TextEditingController();
  final _precio = TextEditingController();
  final _scroll = ScrollController();

  /// Los animales de una misma compra van con el mismo `grupo_id`.
  final _grupoCompra = const Uuid().v4();
  String? _errorPrecio;

  String? _marcaId;
  TipoNuevo? _tipo;
  Sexo? _sexoCria;
  FilaAnimalLista? _filaMadre;
  FilaAnimalLista? _filaPadre;
  bool? _sena;
  UnidadEdad _unidad = UnidadEdad.anios;
  String? _loteId;
  late bool _opcionales = widget.compra != null;
  FotoComprimida? _foto;
  bool _guardando = false;
  Map<CampoNuevo, String> _errores = const {};
  Animal? _repetido;

  @override
  void dispose() {
    for (final c in [
      _numero,
      _nombre,
      _arete,
      _madre,
      _padre,
      _raza,
      _fecha,
      _edad,
      _peso,
      _precio,
    ]) {
      c.dispose();
    }
    _scroll.dispose();
    super.dispose();
  }

  // ------------------------------------------------------------ cambios

  /// Para que las piezas de la vista cambien el formulario.
  void _cambiar(VoidCallback cambio) => setState(cambio);

  void _alCambiarNumero(String _) {
    // La marca repetida se avisa al escribir, sin esperar a guardar.
    final marcas = ref.read(marcasProvider).value ?? const <Marca>[];
    final animales = ref.read(animalesProvider).value ?? const [];
    final marcaId = _marcaId ?? (marcas.length == 1 ? marcas.single.id : null);
    final repetido = animalRepetido(_numero.text, marcaId, [
      for (final a in animales) a.animal,
    ]);
    setState(() {
      _repetido = repetido;
      final errores = {..._errores}..remove(CampoNuevo.numero);
      if (repetido != null) {
        final sigla = marcas.firstWhere((m) => m.id == marcaId).sigla;
        errores[CampoNuevo.numero] = MensajesNuevo.repetido(
          sigla,
          limpiarNumero(_numero.text),
        );
      }
      _errores = errores;
    });
  }

  void _elegirTipo(TipoNuevo t) {
    setState(() {
      _tipo = t;
      if (!t.esCria) _sexoCria = null;
      _errores = {..._errores}
        ..remove(CampoNuevo.tipo)
        ..remove(CampoNuevo.sexo);
      if (_errores[CampoNuevo.numero] == MensajesNuevo.faltaNumero) {
        _errores.remove(CampoNuevo.numero);
      }
      _heredar();
    });
  }

  void _elegirSexo(Sexo s) => setState(() {
    _sexoCria = s;
    _errores = {..._errores}..remove(CampoNuevo.sexo);
  });

  void _elegirMarca(String id) {
    setState(() {
      _marcaId = id;
      _errores = {..._errores}..remove(CampoNuevo.marca);
    });
    _alCambiarNumero(_numero.text);
  }

  void _elegirMadre(FilaAnimalLista? fila) {
    setState(() {
      _filaMadre = fila;
      if (fila != null) {
        _madre.text = '${fila.sigla} ${fila.numeroTexto}'.trim();
        _loteId ??= fila.calculado.loteId;
      }
      _heredar();
    });
    _alCambiarNumero(_numero.text);
  }

  /// El ternero es del mismo dueño que su madre.
  void _heredar() {
    final marca = marcaHeredada(_borrador());
    if (marca != null) {
      _marcaId = marca;
      _errores = {..._errores}..remove(CampoNuevo.marca);
    }
  }

  void _elegirPadre(FilaAnimalLista? fila) => setState(() {
    _filaPadre = fila;
    if (fila != null) _padre.text = fila.nombre;
  });

  Future<void> _sacarFoto() async {
    final computadora = MuuvaMedidas.esComputadora(
      MediaQuery.sizeOf(context).width,
    );
    var fuente = ImageSource.gallery;
    if (!computadora) {
      final elegida = await elegirOpcion<ImageSource>(
        context,
        titulo: TextosAgregar.sacarFoto,
        opciones: const [
          (ImageSource.camera, TextosAgregar.deLaCamara),
          (ImageSource.gallery, TextosAgregar.deLaGaleria),
        ],
      );
      if (elegida == null || !mounted) return;
      fuente = elegida;
    }
    final avisos = ScaffoldMessenger.of(context);
    final archivo = await ImagePicker().pickImage(source: fuente);
    if (archivo == null) return;
    final foto = await comprimirFoto(await archivo.readAsBytes());
    if (!mounted) return;
    if (foto == null) {
      avisos.showSnackBar(
        const SnackBar(content: Text(TextosAgregar.fotoRara)),
      );
      return;
    }
    setState(() => _foto = foto);
  }

  BorradorAnimal _borrador() => BorradorAnimal(
    numero: _numero.text,
    marcaId: _marcaId,
    tipo: _tipo,
    sexoCria: _sexoCria,
    arete: _arete.text,
    nombre: _nombre.text,
    madre: _filaMadre?.animal,
    tieneSena: _sena,
    raza: _raza.text,
    fechaTexto: _fecha.text,
    edadTexto: _edad.text,
    unidadEdad: _unidad,
    pesoTexto: _peso.text,
    loteId: _loteId,
    padre: _filaPadre?.animal,
    padreTexto: _padre.text,
  );

  // ------------------------------------------------------------- guardar

  Future<void> _guardar({required bool otro}) async {
    if (_guardando) return;
    final finca = ref.read(fincaActivaProvider).value;
    final marcas = ref.read(marcasProvider).value;
    final animales = ref.read(animalesProvider).value;
    if (finca == null || marcas == null || animales == null) return;
    final compra = widget.compra;
    final revision = revisarNuevo(
      _borrador(),
      fincaId: finca.id,
      hoy: ref.read(hoyProvider),
      marcas: marcas,
      existentes: [for (final a in animales) a.animal],
      compradoEl: compra?.fecha,
    );
    final avisos = ScaffoldMessenger.of(context);
    int? precio;
    if (compra != null && ref.read(miRolProvider).value == 'dueno') {
      try {
        precio = leerMonto(_precio.text);
        _errorPrecio = null;
      } on FormatException {
        setState(() => _errorPrecio = TextosAgregar.precioRaro);
        avisos.showSnackBar(
          const SnackBar(content: Text(TextosAgregar.revisa)),
        );
        return;
      }
    }
    if (!revision.vale) {
      setState(() {
        _errores = revision.errores;
        _repetido = revision.repetido;
        // Si el error está en los opcionales, que se vean.
        if (revision.errores.keys.any(
          (c) =>
              c == CampoNuevo.nacimiento ||
              c == CampoNuevo.edad ||
              c == CampoNuevo.peso,
        )) {
          _opcionales = true;
        }
      });
      avisos.showSnackBar(const SnackBar(content: Text(TextosAgregar.revisa)));
      return;
    }
    setState(() => _guardando = true);
    try {
      final nuevo = await ref
          .read(eventosRepositorioProvider)
          .agregarAnimal(
            revision.animal!,
            pesoKg: revision.pesoKg,
            conParto: revision.conParto,
            foto: _foto,
            compra: compra == null
                ? null
                : CompraDeAnimal(
                    vendedor: compra.vendedor,
                    montoCentavos: precio,
                    grupoId: _grupoCompra,
                  ),
          );
      if (!mounted) return;
      final marca = marcas.firstWhere((m) => m.id == nuevo.marcaId);
      final madre = _filaMadre;
      final nombre = nuevo.numero != null
          ? '${marca.sigla} ${nuevo.numero}'
          : madre != null
          ? nombreEnLista(nuevo, madre: madre.animal)
          : ref
                .read(nombresCategoriasProvider)
                .nombre(nuevo.categoriaAlRegistrar);
      if (otro) {
        _limpiar();
        avisos.showSnackBar(
          SnackBar(content: Text(TextosAgregar.guardado(nombre))),
        );
        _scroll.jumpTo(0);
      } else {
        avisos.showSnackBar(
          SnackBar(content: Text(TextosAgregar.guardado(nombre))),
        );
        context.go(Rutas.fichaDe(nuevo.id));
      }
    } on NoSePuedeGuardar catch (e) {
      if (!mounted) return;
      setState(() {
        _guardando = false;
        _errores = {CampoNuevo.numero: e.mensaje};
      });
    }
  }

  /// "Guardar y agregar otro" deja la marca y el tipo elegidos.
  void _limpiar() {
    for (final c in [
      _numero,
      _nombre,
      _arete,
      _madre,
      _padre,
      _raza,
      _fecha,
      _edad,
      _peso,
      _precio,
    ]) {
      c.clear();
    }
    setState(() {
      _filaMadre = null;
      _filaPadre = null;
      _sena = null;
      _foto = null;
      _errores = const {};
      _repetido = null;
      _guardando = false;
    });
  }

  // --------------------------------------------------------------- vista

  void _volver() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(Rutas.animales);
    }
  }

  @override
  Widget build(BuildContext context) {
    final finca = ref.watch(fincaActivaProvider).value;
    final lotes = ref.watch(lotesProvider).value ?? const <Lote>[];
    final filas =
        ref.watch(filasAnimalesProvider).value ?? const <FilaAnimalLista>[];
    // La marca con más animales primero, igual que en Mis animales.
    final cuenta = contarPorMarca(filas);
    final marcas = [...ref.watch(marcasProvider).value ?? const <Marca>[]]
      ..sort((a, b) => (cuenta[b.id] ?? 0).compareTo(cuenta[a.id] ?? 0));
    final computadora = MuuvaMedidas.esComputadora(
      MediaQuery.sizeOf(context).width,
    );
    final datos = _Datos(
      estado: this,
      marcas: marcas,
      lotes: lotes,
      filas: filas,
      dueno: ref.watch(miRolProvider).value == 'dueno',
    );
    return ArmazonMuuva(
      actual: Destino.animales,
      nombreFinca: finca?.nombre ?? 'Mi finca',
      child: SafeArea(
        bottom: false,
        child: computadora
            ? _Computadora(datos: datos)
            : _Celular(datos: datos),
      ),
    );
  }
}

/// Lo que comparten las dos vistas.
class _Datos {
  const _Datos({
    required this.estado,
    required this.marcas,
    required this.lotes,
    required this.filas,
    required this.dueno,
  });

  final _AgregarPantallaState estado;

  /// Solo el dueño pone el precio de la compra.
  final bool dueno;

  DatosCompraAgregar? get compra => estado.widget.compra;
  final List<Marca> marcas;
  final List<Lote> lotes;
  final List<FilaAnimalLista> filas;

  Map<CampoNuevo, String> get errores => estado._errores;

  bool get variasMarcas => marcas.length > 1;

  /// "Igual que su madre · Ernesto" si el ternero heredó la marca.
  String? get herencia {
    final madre = estado._filaMadre;
    if (estado._tipo != TipoNuevo.ternero || madre == null) return null;
    if (estado._marcaId != madre.animal.marcaId) return null;
    final dueno = madre.marca?.duenoNombre;
    return dueno == null ? null : TextosAgregar.igualQueSuMadre(dueno);
  }

  /// Vacas y vaquillas de la finca, para "Su madre".
  List<FilaAnimalLista> get hembras => [
    for (final f in filas)
      if (f.calculado.enFinca.estado.esta &&
          f.animal.sexo == Sexo.hembra &&
          !f.calculado.categoria.esCria)
        f,
  ];

  /// Toros y toretes de la finca, para "Padre".
  List<FilaAnimalLista> get machos => [
    for (final f in filas)
      if (f.calculado.enFinca.estado.esta &&
          (f.calculado.categoria == Categoria.toro ||
              f.calculado.categoria == Categoria.torete))
        f,
  ];

  String? get nombreLote =>
      lotes.where((l) => l.id == estado._loteId).firstOrNull?.nombre;

  Future<void> elegirLoteDe(BuildContext context) async {
    final lote = await elegirLote(
      context,
      lotes: lotes,
      actual: estado._loteId,
    );
    if (lote != null) estado._cambiar(() => estado._loteId = lote.id);
  }
}

// ---------------------------------------------------------------- celular

class _Celular extends StatelessWidget {
  const _Celular({required this.datos});

  final _Datos datos;

  @override
  Widget build(BuildContext context) {
    final e = datos.estado;
    final abajo = MediaQuery.paddingOf(context).bottom;
    const margen = MuuvaMedidas.margenCelular;
    return SingleChildScrollView(
      controller: e._scroll,
      padding: EdgeInsets.fromLTRB(margen, 12, margen, 32 + abajo),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Transform.translate(
              offset: const Offset(-8, 0),
              child: BotonVolver(
                anterior: TextosAgregar.volver,
                onPressed: e._volver,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            datos.compra == null
                ? TextosAgregar.tituloCelular
                : TextosAgregar.tituloCompra,
            style: MuuvaTexto.titulo,
          ),
          const SizedBox(height: 16),
          if (datos.compra != null) ...[
            _CajaCompra(datos: datos),
            const SizedBox(height: 16),
          ],
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _BotonFoto(
                texto: TextosAgregar.sacarFoto,
                foto: e._foto,
                ancho: 112,
                alto: 76,
                onTap: e._sacarFoto,
              ),
              const SizedBox(width: 12),
              Expanded(child: _CampoNumero(datos: datos)),
            ],
          ),
          if (e._repetido case final repetido?)
            _VerFicha(
              id: repetido.id,
              mensaje: datos.errores[CampoNuevo.numero],
            ),
          const SizedBox(height: 14),
          _CampoNombre(datos: datos),
          const SizedBox(height: 18),
          _Tipos(datos: datos, columnas: 2),
          if (e._tipo == TipoNuevo.ternero) ...[
            const SizedBox(height: 14),
            _Sexo(datos: datos),
          ],
          const SizedBox(height: 18),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Campo(
                  etiqueta: TextosAgregar.arete,
                  pista: TextosAgregar.pistaArete,
                  controller: e._arete,
                  accionTeclado: TextInputAction.next,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Campo(
                  etiqueta: TextosAgregar.madre,
                  pista: TextosAgregar.pistaMadre,
                  controller: e._madre,
                  onChanged: (_) => e._cambiar(() {
                    if (e._filaMadre != null) e._filaMadre = null;
                  }),
                  accionTeclado: TextInputAction.next,
                ),
              ),
            ],
          ),
          _Sugerencias(
            controller: e._madre,
            elegida: e._filaMadre,
            opciones: datos.hembras,
            alElegir: e._elegirMadre,
          ),
          if (datos.variasMarcas) ...[
            const SizedBox(height: 18),
            _Duenos(datos: datos),
          ],
          const SizedBox(height: 18),
          _Sena(datos: datos),
          const SizedBox(height: 18),
          _Plegable(
            abierto: e._opcionales,
            onTap: () => e._cambiar(() => e._opcionales = !e._opcionales),
          ),
          if (e._opcionales) ...[
            const SizedBox(height: 14),
            _Opcionales(datos: datos),
          ],
          const SizedBox(height: 22),
          BotonPrincipal(
            texto: TextosAgregar.guardarAnimal,
            cargando: e._guardando,
            onPressed: () => e._guardar(otro: false),
          ),
          const SizedBox(height: 10),
          BotonSecundario(
            texto: TextosAgregar.guardarYOtro,
            onPressed: e._guardando ? null : () => e._guardar(otro: true),
          ),
          const SizedBox(height: 12),
          Text(
            TextosAgregar.ayuda,
            textAlign: TextAlign.center,
            style: MuuvaTexto.etiqueta.copyWith(
              color: MuuvaColores.textoSecundario,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

/// Raza, fecha o edad, peso, lote y padre (celular).
class _Opcionales extends StatelessWidget {
  const _Opcionales({required this.datos});

  final _Datos datos;

  @override
  Widget build(BuildContext context) {
    final e = datos.estado;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Campo(
          etiqueta: TextosAgregar.raza,
          pista: TextosAgregar.pistaRaza,
          controller: e._raza,
          accionTeclado: TextInputAction.next,
        ),
        const SizedBox(height: 14),
        _CampoFecha(datos: datos),
        const SizedBox(height: 14),
        _CampoEdad(datos: datos, etiqueta: TextosAgregar.edad),
        const SizedBox(height: 14),
        _CampoPeso(datos: datos),
        const SizedBox(height: 14),
        const Text(TextosAgregar.lote, style: MuuvaTexto.etiqueta),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ChipMuuva(
              texto: TextosAgregar.sinLote,
              activo: e._loteId == null,
              onTap: () => e._cambiar(() => e._loteId = null),
            ),
            for (final l in datos.lotes)
              ChipMuuva(
                texto: l.nombre,
                activo: e._loteId == l.id,
                onTap: () => e._cambiar(() => e._loteId = l.id),
              ),
          ],
        ),
        const SizedBox(height: 14),
        _CampoPadre(datos: datos),
      ],
    );
  }
}

// ------------------------------------------------------------ computadora

class _Computadora extends StatelessWidget {
  const _Computadora({required this.datos});

  final _Datos datos;

  @override
  Widget build(BuildContext context) {
    final e = datos.estado;
    const margen = MuuvaMedidas.margenComputadora;
    return SingleChildScrollView(
      controller: e._scroll,
      padding: const EdgeInsets.fromLTRB(margen, 20, margen, 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Transform.translate(
            offset: const Offset(-8, 0),
            child: BotonVolver(
              anterior: TextosAgregar.volver,
              onPressed: e._volver,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            datos.compra == null
                ? TextosAgregar.tituloComputadora
                : TextosAgregar.tituloCompra,
            style: MuuvaTexto.titulo,
          ),
          const SizedBox(height: 18),
          if (datos.compra != null)
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: _CajaCompra(datos: datos),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _Pestana(
                  texto: TextosAgregar.unoPorUno,
                  activa: true,
                  onTap: () {},
                ),
                _Pestana(
                  texto: TextosAgregar.variosExcel,
                  activa: false,
                  onTap: () => context.go(Rutas.importar),
                ),
              ],
            ),
          const SizedBox(height: 20),
          LayoutBuilder(
            builder: (context, c) {
              final lado = c.maxWidth >= 1000;
              final formulario = _Tarjeta(
                child: _FormularioAncho(datos: datos),
              );
              const excel = _Tarjeta(child: _CajaExcel());
              if (!lado) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [formulario, const SizedBox(height: 20), excel],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 7, child: formulario),
                  const SizedBox(width: 20),
                  const Expanded(flex: 4, child: excel),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _FormularioAncho extends StatelessWidget {
  const _FormularioAncho({required this.datos});

  final _Datos datos;

  @override
  Widget build(BuildContext context) {
    final e = datos.estado;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _BotonFoto(
              texto: TextosAgregar.subirFoto,
              foto: e._foto,
              ancho: 150,
              alto: 150,
              onTap: e._sacarFoto,
            ),
            const SizedBox(width: 18),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _CampoNumero(datos: datos),
                  if (e._repetido case final repetido?)
                    _VerFicha(
                      id: repetido.id,
                      mensaje: datos.errores[CampoNuevo.numero],
                    ),
                  const SizedBox(height: 14),
                  _CampoNombre(datos: datos),
                  const SizedBox(height: 14),
                  _Tipos(datos: datos, columnas: 5),
                  if (e._tipo == TipoNuevo.ternero) ...[
                    const SizedBox(height: 12),
                    _Sexo(datos: datos),
                  ],
                  if (datos.variasMarcas) ...[
                    const SizedBox(height: 14),
                    _Duenos(datos: datos),
                  ],
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 22),
        Text(
          TextosAgregar.opcional,
          style: MuuvaTexto.etiqueta.copyWith(
            color: MuuvaColores.textoSecundario,
          ),
        ),
        const SizedBox(height: 10),
        LayoutBuilder(
          builder: (context, c) {
            const espacio = 14.0;
            final columnas = c.maxWidth >= 560 ? 3 : 2;
            final ancho = (c.maxWidth - espacio * (columnas - 1)) / columnas;
            Widget celda(Widget hijo) => SizedBox(width: ancho, child: hijo);
            return Wrap(
              spacing: espacio,
              runSpacing: 14,
              children: [
                celda(_Sena(datos: datos, apilado: true)),
                celda(
                  Campo(
                    etiqueta: '${TextosAgregar.arete} ${TextosAgregar.siTiene}',
                    pista: TextosAgregar.pistaArete,
                    controller: e._arete,
                  ),
                ),
                celda(
                  Campo(
                    etiqueta: TextosAgregar.raza,
                    pista: TextosAgregar.pistaRaza,
                    controller: e._raza,
                  ),
                ),
                celda(_CampoFecha(datos: datos)),
                celda(
                  _CampoEdad(datos: datos, etiqueta: TextosAgregar.edadCorta),
                ),
                celda(_CampoPeso(datos: datos)),
                celda(_CampoLote(datos: datos)),
                celda(
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Campo(
                        etiqueta:
                            '${TextosAgregar.madreComputadora} '
                            '${TextosAgregar.enMarca}',
                        pista: TextosAgregar.pistaMadre,
                        controller: e._madre,
                        onChanged: (_) => e._cambiar(() {
                          if (e._filaMadre != null) e._filaMadre = null;
                        }),
                      ),
                      _Sugerencias(
                        controller: e._madre,
                        elegida: e._filaMadre,
                        opciones: datos.hembras,
                        alElegir: e._elegirMadre,
                      ),
                    ],
                  ),
                ),
                celda(_CampoPadre(datos: datos)),
              ],
            );
          },
        ),
        const SizedBox(height: 22),
        Wrap(
          alignment: WrapAlignment.end,
          spacing: 10,
          runSpacing: 10,
          children: [
            BotonSecundario(
              texto: TextosAgregar.guardarYOtro,
              expandido: false,
              onPressed: e._guardando ? null : () => e._guardar(otro: true),
            ),
            BotonPrincipal(
              texto: TextosAgregar.guardar,
              expandido: false,
              cargando: e._guardando,
              onPressed: () => e._guardar(otro: false),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          TextosAgregar.ayuda,
          textAlign: TextAlign.end,
          style: MuuvaTexto.detalle.copyWith(
            color: MuuvaColores.textoSecundario,
          ),
        ),
      ],
    );
  }
}

/// En una compra: de quién y cuándo, y el precio de cada animal (dueño).
class _CajaCompra extends StatelessWidget {
  const _CajaCompra({required this.datos});

  final _Datos datos;

  @override
  Widget build(BuildContext context) {
    final compra = datos.compra!;
    final e = datos.estado;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: TipoEventoVisual.compra.fondo,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                TipoEventoVisual.compra.icono,
                color: TipoEventoVisual.compra.tinta,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  TextosAgregar.compraA(
                    compra.vendedor,
                    fechaCorta(compra.fecha),
                  ),
                  style: MuuvaTexto.cuerpo.copyWith(
                    fontWeight: FontWeight.w700,
                    color: TipoEventoVisual.compra.tinta,
                  ),
                ),
              ),
            ],
          ),
          if (datos.dueno) ...[
            const SizedBox(height: 12),
            Campo(
              etiqueta: TextosAgregar.precioAnimal,
              pista: TextosAgregar.pistaPrecio,
              controller: e._precio,
              teclado: const TextInputType.numberWithOptions(decimal: true),
              formateadores: [
                FilteringTextInputFormatter.allow(RegExp('[0-9.,]')),
                LengthLimitingTextInputFormatter(14),
              ],
              error: e._errorPrecio,
            ),
          ],
        ],
      ),
    );
  }
}

class _Tarjeta extends StatelessWidget {
  const _Tarjeta({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: MuuvaColores.superficie,
        borderRadius: BorderRadius.circular(22),
      ),
      child: child,
    );
  }
}

class _Pestana extends StatelessWidget {
  const _Pestana({
    required this.texto,
    required this.activa,
    required this.onTap,
  });

  final String texto;
  final bool activa;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Presionable(
      onTap: onTap,
      seleccionado: activa,
      etiqueta: texto,
      child: Container(
        constraints: const BoxConstraints(minHeight: 48),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        decoration: BoxDecoration(
          color: activa ? MuuvaColores.seleccionFondo : MuuvaColores.superficie,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: activa ? MuuvaColores.primario : MuuvaColores.borde,
            width: MuuvaMedidas.borde,
          ),
        ),
        child: Text(
          texto,
          style: MuuvaTexto.cuerpo.copyWith(
            fontWeight: FontWeight.w700,
            color: activa ? MuuvaColores.primario : MuuvaColores.texto,
          ),
        ),
      ),
    );
  }
}

/// "¿Tienes muchos animales?": lleva a cargar desde Excel.
class _CajaExcel extends StatelessWidget {
  const _CajaExcel();

  @override
  Widget build(BuildContext context) {
    final secundario = MuuvaTexto.cuerpo.copyWith(
      color: MuuvaColores.textoSecundario,
      fontWeight: FontWeight.w500,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(TextosAgregar.muchos, style: MuuvaTexto.tarjetaTitulo),
        const SizedBox(height: 8),
        Text(TextosAgregar.muchosTexto, style: secundario),
        const SizedBox(height: 14),
        Presionable(
          onTap: () => context.go(Rutas.importar),
          etiqueta: TextosAgregar.arrastra,
          child: CustomPaint(
            painter: const _BordeRayado(
              color: MuuvaColores.primario,
              radio: 16,
            ),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
              decoration: BoxDecoration(
                color: MuuvaColores.seleccionFondo.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  const Icon(
                    LucideIcons.upload,
                    color: MuuvaColores.primario,
                    size: 28,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    TextosAgregar.arrastra,
                    textAlign: TextAlign.center,
                    style: MuuvaTexto.cuerpo.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    TextosAgregar.haceClic,
                    textAlign: TextAlign.center,
                    style: MuuvaTexto.detalle.copyWith(
                      color: MuuvaColores.textoSecundario,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Align(
          alignment: Alignment.centerLeft,
          child: BotonTexto(
            texto: TextosAgregar.planillaEjemplo,
            onPressed: () => context.go(Rutas.importar),
          ),
        ),
      ],
    );
  }
}

// ------------------------------------------------------------ piezas

class _CampoNumero extends StatelessWidget {
  const _CampoNumero({required this.datos});

  final _Datos datos;

  @override
  Widget build(BuildContext context) {
    final e = datos.estado;
    final esCria = e._tipo?.esCria ?? false;
    return Campo(
      etiqueta: TextosAgregar.marca,
      obligatorio: !esCria,
      pista: TextosAgregar.pistaMarca,
      controller: e._numero,
      onChanged: e._alCambiarNumero,
      // El aviso de repetida va debajo, a todo el ancho (es largo).
      error: e._repetido != null ? '' : datos.errores[CampoNuevo.numero],
      ayuda: esCria ? TextosAgregar.ayudaSinNumero : null,
      teclado: TextInputType.visiblePassword,
      formateadores: [
        FilteringTextInputFormatter.allow(RegExp('[0-9A-Za-zÑñ ]')),
        LengthLimitingTextInputFormatter(10),
      ],
      accionTeclado: TextInputAction.next,
    );
  }
}

/// Nombre (opcional), como "Pinta".
class _CampoNombre extends StatelessWidget {
  const _CampoNombre({required this.datos});

  final _Datos datos;

  @override
  Widget build(BuildContext context) {
    return Campo(
      etiqueta: '${TextosAgregar.nombre} ${TextosAgregar.siQuieres}',
      pista: TextosAgregar.pistaNombre,
      controller: datos.estado._nombre,
      teclado: TextInputType.name,
      formateadores: [LengthLimitingTextInputFormatter(40)],
      accionTeclado: TextInputAction.next,
    );
  }
}

/// "Ver su ficha" bajo el aviso de marca repetida.
class _VerFicha extends StatelessWidget {
  const _VerFicha({required this.id, this.mensaje});

  final String id;
  final String? mensaje;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Error(mensaje),
        Align(
          alignment: Alignment.centerRight,
          child: BotonTexto(
            texto: TextosAgregar.verSuFicha,
            iconoDespues: LucideIcons.chevronRight,
            onPressed: () => context.push(Rutas.fichaDe(id)),
          ),
        ),
      ],
    );
  }
}

class _Etiqueta extends StatelessWidget {
  const _Etiqueta(this.texto, {this.obligatorio = false, this.sub});

  final String texto;
  final bool obligatorio;
  final String? sub;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text.rich(
          TextSpan(
            text: texto,
            children: [
              if (obligatorio)
                TextSpan(
                  text: ' *',
                  style: TextStyle(color: Estado.problema.tinta),
                  semanticsLabel: ', obligatorio',
                ),
            ],
          ),
          style: MuuvaTexto.etiqueta,
        ),
        if (sub case final sub?)
          Text(
            sub,
            style: MuuvaTexto.etiqueta.copyWith(
              color: MuuvaColores.textoSecundario,
              fontWeight: FontWeight.w500,
            ),
          ),
      ],
    );
  }
}

class _Error extends StatelessWidget {
  const _Error(this.texto);

  final String? texto;

  @override
  Widget build(BuildContext context) {
    final t = texto;
    if (t == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Text(
        t,
        style: MuuvaTexto.detalle.copyWith(color: Estado.problema.tinta),
      ),
    );
  }
}

/// Un botón de elección grande (tipo, sexo, seña, dueño).
class _Eleccion extends StatelessWidget {
  const _Eleccion({
    required this.texto,
    required this.elegida,
    required this.onTap,
    this.punto,
    this.alto = 56,
    this.ancho,
    this.tono,
  });

  final String texto;
  final bool elegida;
  final VoidCallback onTap;
  final Color? punto;
  final double alto;
  final double? ancho;

  /// Colores de la marca elegida (dueño) en lugar del verde.
  final TonoMarca? tono;

  @override
  Widget build(BuildContext context) {
    final fondo = elegida
        ? (tono?.fondo ?? MuuvaColores.seleccionFondo)
        : MuuvaColores.superficie;
    final tinta = elegida
        ? (tono?.tinta ?? MuuvaColores.primario)
        : MuuvaColores.texto;
    return Presionable(
      onTap: onTap,
      seleccionado: elegida,
      etiqueta: texto,
      child: Container(
        width: ancho,
        constraints: BoxConstraints(minHeight: alto),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: fondo,
          borderRadius: BorderRadius.circular(MuuvaMedidas.radioBoton),
          border: Border.all(
            color: elegida ? tinta : MuuvaColores.borde,
            width: MuuvaMedidas.borde,
          ),
        ),
        child: Row(
          mainAxisSize: ancho == null ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: punto == null
              ? MainAxisAlignment.center
              : MainAxisAlignment.start,
          children: [
            if (punto case final color?) ...[
              Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
              const SizedBox(width: 12),
            ],
            Flexible(
              child: Text(
                texto,
                textAlign: TextAlign.center,
                style: MuuvaTexto.cuerpo.copyWith(
                  fontSize: punto == null ? 17 : 19,
                  fontWeight: FontWeight.w700,
                  color: tinta,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Tipos extends StatelessWidget {
  const _Tipos({required this.datos, required this.columnas});

  final _Datos datos;
  final int columnas;

  @override
  Widget build(BuildContext context) {
    final e = datos.estado;
    final ancha = columnas > 2;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _Etiqueta(TextosAgregar.queEs, obligatorio: true),
        const SizedBox(height: 8),
        LayoutBuilder(
          builder: (context, c) {
            const espacio = 10.0;
            // Con poco ancho, las 5 pasan a 3 por fila.
            final cols = ancha && c.maxWidth < 520 ? 3 : columnas;
            final ancho = (c.maxWidth - espacio * (cols - 1)) / cols;
            return Wrap(
              spacing: espacio,
              runSpacing: espacio,
              children: [
                for (final t in TipoNuevo.values)
                  SizedBox(
                    width: ancho,
                    child: _Eleccion(
                      texto: t.texto,
                      elegida: e._tipo == t,
                      punto: ancha ? null : colorDeTipoNuevo(t),
                      alto: ancha ? 48 : 56,
                      onTap: () => e._elegirTipo(t),
                    ),
                  ),
              ],
            );
          },
        ),
        _Error(datos.errores[CampoNuevo.tipo]),
      ],
    );
  }
}

class _Sexo extends StatelessWidget {
  const _Sexo({required this.datos});

  final _Datos datos;

  @override
  Widget build(BuildContext context) {
    final e = datos.estado;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _Etiqueta(TextosAgregar.machoOHembra, obligatorio: true),
        const SizedBox(height: 8),
        Row(
          children: [
            for (final (sexo, texto) in const [
              (Sexo.macho, TextosAgregar.macho),
              (Sexo.hembra, TextosAgregar.hembra),
            ]) ...[
              if (sexo == Sexo.hembra) const SizedBox(width: 10),
              Expanded(
                child: _Eleccion(
                  texto: texto,
                  elegida: e._sexoCria == sexo,
                  alto: 52,
                  onTap: () => e._elegirSexo(sexo),
                ),
              ),
            ],
          ],
        ),
        _Error(datos.errores[CampoNuevo.sexo]),
      ],
    );
  }
}

class _Duenos extends StatelessWidget {
  const _Duenos({required this.datos});

  final _Datos datos;

  @override
  Widget build(BuildContext context) {
    final e = datos.estado;
    final etiqueta = _Etiqueta(
      TextosAgregar.deQuien,
      obligatorio: true,
      sub: datos.herencia,
    );
    final botones = Wrap(
      spacing: 8,
      runSpacing: 8,
      alignment: WrapAlignment.end,
      children: [
        for (final m in datos.marcas)
          _Eleccion(
            texto: m.sigla,
            elegida: e._marcaId == m.id,
            ancho: 64,
            alto: 52,
            tono: TonoMarca.azul,
            onTap: () => e._elegirMarca(m.id),
          ),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, c) {
            // Con letra grande no cabe al lado: van debajo.
            final anchoBotones = datos.marcas.length * 72.0;
            if (c.maxWidth - anchoBotones < 120) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  etiqueta,
                  const SizedBox(height: 8),
                  Align(alignment: Alignment.centerLeft, child: botones),
                ],
              );
            }
            return Row(
              children: [
                Expanded(child: etiqueta),
                const SizedBox(width: 10),
                botones,
              ],
            );
          },
        ),
        _Error(datos.errores[CampoNuevo.marca]),
      ],
    );
  }
}

class _Sena extends StatelessWidget {
  const _Sena({required this.datos, this.apilado = false});

  final _Datos datos;

  /// En la grilla de la computadora: botones debajo de la etiqueta.
  final bool apilado;

  @override
  Widget build(BuildContext context) {
    final e = datos.estado;
    Widget boton(bool valor, String texto) => _Eleccion(
      texto: texto,
      elegida: e._sena == valor,
      alto: apilado ? 50 : 52,
      // Tocar el elegido lo deja en "no sé".
      onTap: () => e._cambiar(() => e._sena = e._sena == valor ? null : valor),
    );
    if (apilado) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _Etiqueta(TextosAgregar.sena),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(child: boton(true, TextosAgregar.si)),
              const SizedBox(width: 8),
              Expanded(child: boton(false, TextosAgregar.no)),
            ],
          ),
        ],
      );
    }
    return LayoutBuilder(
      builder: (context, c) {
        const etiqueta = _Etiqueta(
          TextosAgregar.sena,
          sub: TextosAgregar.cortes,
        );
        final botones = Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(width: 76, child: boton(true, TextosAgregar.si)),
            const SizedBox(width: 8),
            SizedBox(width: 76, child: boton(false, TextosAgregar.no)),
          ],
        );
        if (c.maxWidth < 330) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [etiqueta, const SizedBox(height: 8), botones],
          );
        }
        return Row(
          children: [
            const Expanded(child: etiqueta),
            const SizedBox(width: 10),
            botones,
          ],
        );
      },
    );
  }
}

class _Plegable extends StatelessWidget {
  const _Plegable({required this.abierto, required this.onTap});

  final bool abierto;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Presionable(
      onTap: onTap,
      etiqueta: TextosAgregar.masDatos,
      child: Container(
        constraints: const BoxConstraints(minHeight: 52),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        decoration: BoxDecoration(
          color: MuuvaColores.superficie,
          borderRadius: BorderRadius.circular(MuuvaMedidas.radioBoton),
          border: Border.all(
            color: MuuvaColores.borde,
            width: MuuvaMedidas.borde,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                abierto ? TextosAgregar.menosDatos : TextosAgregar.masDatos,
                style: MuuvaTexto.cuerpo.copyWith(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: MuuvaColores.primario,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              TextosAgregar.opcional,
              style: MuuvaTexto.etiqueta.copyWith(
                color: MuuvaColores.textoSecundario,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CampoFecha extends StatelessWidget {
  const _CampoFecha({required this.datos});

  final _Datos datos;

  @override
  Widget build(BuildContext context) {
    final e = datos.estado;
    return Campo(
      etiqueta: TextosAgregar.nacimiento,
      pista: TextosAgregar.pistaFecha,
      controller: e._fecha,
      teclado: TextInputType.datetime,
      formateadores: [
        FilteringTextInputFormatter.allow(RegExp(r'[0-9/\-.]')),
        LengthLimitingTextInputFormatter(10),
      ],
      error: datos.errores[CampoNuevo.nacimiento],
      accionTeclado: TextInputAction.next,
    );
  }
}

class _CampoEdad extends StatelessWidget {
  const _CampoEdad({required this.datos, required this.etiqueta});

  final _Datos datos;
  final String etiqueta;

  @override
  Widget build(BuildContext context) {
    final e = datos.estado;
    final otra = e._unidad == UnidadEdad.anios
        ? UnidadEdad.meses
        : UnidadEdad.anios;
    return Campo(
      etiqueta: etiqueta,
      pista: TextosAgregar.pistaEdad,
      controller: e._edad,
      teclado: TextInputType.number,
      formateadores: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(3),
      ],
      error: datos.errores[CampoNuevo.edad],
      accionTeclado: TextInputAction.next,
      // Tocar "años" lo cambia a "meses" y al revés.
      alFinal: Presionable(
        onTap: () => e._cambiar(() => e._unidad = otra),
        etiqueta: e._unidad.texto,
        child: Container(
          margin: const EdgeInsets.only(right: 6),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: MuuvaColores.seleccionFondo,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                e._unidad.texto,
                style: MuuvaTexto.etiqueta.copyWith(
                  color: MuuvaColores.primario,
                ),
              ),
              const SizedBox(width: 4),
              const Icon(
                LucideIcons.arrowLeftRight,
                size: 14,
                color: MuuvaColores.primario,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CampoPeso extends StatelessWidget {
  const _CampoPeso({required this.datos});

  final _Datos datos;

  @override
  Widget build(BuildContext context) {
    return Campo(
      etiqueta: TextosAgregar.peso,
      pista: TextosAgregar.pistaPeso,
      controller: datos.estado._peso,
      teclado: const TextInputType.numberWithOptions(decimal: true),
      formateadores: [
        FilteringTextInputFormatter.allow(RegExp('[0-9.,]')),
        LengthLimitingTextInputFormatter(7),
      ],
      error: datos.errores[CampoNuevo.peso],
      accionTeclado: TextInputAction.next,
    );
  }
}

/// Lote en la computadora: parece un campo y abre la lista.
class _CampoLote extends StatelessWidget {
  const _CampoLote({required this.datos});

  final _Datos datos;

  @override
  Widget build(BuildContext context) {
    final nombre = datos.nombreLote;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _Etiqueta(TextosAgregar.lote),
        const SizedBox(height: 6),
        Presionable(
          onTap: () => datos.elegirLoteDe(context),
          etiqueta: TextosAgregar.lote,
          child: Container(
            height: 50,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: MuuvaColores.superficie,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: MuuvaColores.borde,
                width: MuuvaMedidas.borde,
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    nombre ?? TextosAgregar.elegirLote,
                    overflow: TextOverflow.ellipsis,
                    style: MuuvaTexto.cuerpo.copyWith(
                      color: nombre == null
                          ? MuuvaColores.textoTerciario
                          : MuuvaColores.texto,
                    ),
                  ),
                ),
                const Icon(
                  LucideIcons.chevronDown,
                  size: 18,
                  color: MuuvaColores.textoSecundario,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _CampoPadre extends StatelessWidget {
  const _CampoPadre({required this.datos});

  final _Datos datos;

  @override
  Widget build(BuildContext context) {
    final e = datos.estado;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Campo(
          etiqueta: TextosAgregar.padre,
          pista: TextosAgregar.pistaPadre,
          controller: e._padre,
          onChanged: (_) => e._cambiar(() {
            if (e._filaPadre != null) e._filaPadre = null;
          }),
        ),
        _Sugerencias(
          controller: e._padre,
          elegida: e._filaPadre,
          opciones: datos.machos,
          alElegir: e._elegirPadre,
        ),
      ],
    );
  }
}

/// Los animales que coinciden con lo escrito en [controller], para tocar
/// uno. Se esconde al elegir.
class _Sugerencias extends StatelessWidget {
  const _Sugerencias({
    required this.controller,
    required this.elegida,
    required this.opciones,
    required this.alElegir,
  });

  final TextEditingController controller;
  final FilaAnimalLista? elegida;
  final List<FilaAnimalLista> opciones;
  final ValueChanged<FilaAnimalLista> alElegir;

  @override
  Widget build(BuildContext context) {
    final buscado = normalizarBusqueda(controller.text);
    if (elegida != null || buscado.isEmpty) return const SizedBox.shrink();
    final encontradas = [
      for (final f in opciones)
        if (f.coincidencia(buscado) case final nivel?) (f, nivel),
    ]..sort((a, b) => a.$2.compareTo(b.$2));
    if (encontradas.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Container(
        decoration: BoxDecoration(
          color: MuuvaColores.superficie,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: MuuvaColores.borde,
            width: MuuvaMedidas.borde,
          ),
        ),
        child: Column(
          children: [
            for (final (f, _) in encontradas.take(4))
              Presionable(
                onTap: () => alElegir(f),
                etiqueta: f.nombre,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  child: Row(
                    children: [
                      CuadroMarca(
                        sigla: f.sigla,
                        numero: f.animal.numero,
                        tono: tonoMarcaDe(f.calculado.categoria),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          f.nombre,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: MuuvaTexto.cuerpo.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _BotonFoto extends StatelessWidget {
  const _BotonFoto({
    required this.texto,
    required this.foto,
    required this.ancho,
    required this.alto,
    required this.onTap,
  });

  final String texto;
  final FotoComprimida? foto;
  final double ancho;
  final double alto;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final f = foto;
    return Presionable(
      onTap: onTap,
      etiqueta: f == null ? texto : TextosAgregar.cambiarFoto,
      child: SizedBox(
        width: ancho,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: alto),
          child: f != null
              ? ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: Image.memory(
                    f.miniatura,
                    width: ancho,
                    height: alto,
                    fit: BoxFit.cover,
                  ),
                )
              : CustomPaint(
                  painter: const _BordeRayado(
                    color: Color(0xFFC7C7CC),
                    radio: 18,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 12,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          LucideIcons.camera,
                          size: 26,
                          color: MuuvaColores.primario,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          texto,
                          textAlign: TextAlign.center,
                          style: MuuvaTexto.etiqueta,
                        ),
                      ],
                    ),
                  ),
                ),
        ),
      ),
    );
  }
}

/// Borde de rayas de 2 px con esquinas redondas.
class _BordeRayado extends CustomPainter {
  const _BordeRayado({required this.color, required this.radio});

  final Color color;
  final double radio;

  @override
  void paint(Canvas canvas, Size size) {
    final pincel = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final camino = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          (Offset.zero & size).deflate(1),
          Radius.circular(radio),
        ),
      );
    for (final metrica in camino.computeMetrics()) {
      var d = 0.0;
      while (d < metrica.length) {
        canvas.drawPath(metrica.extractPath(d, d + 6), pincel);
        d += 11;
      }
    }
  }

  @override
  bool shouldRepaint(_BordeRayado viejo) =>
      viejo.color != color || viejo.radio != radio;
}
