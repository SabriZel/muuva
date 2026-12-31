import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/marca/muuva_colores.dart';
import '../../core/marca/muuva_medidas.dart';
import '../../core/marca/muuva_texto.dart';
import '../../core/rutas/rutas.dart';
import '../../core/widgets/widgets.dart';
import '../../data/fotos/comprimir_foto.dart';
import '../../data/proveedores.dart';
import '../../data/repositorios/repositorio.dart';
import '../../domain/domain.dart';
import '../animales/comun.dart';

abstract final class TextosAnotar {
  static const anotar = 'Anotar';
  static const quePaso = '¿Qué pasó?';
  static const aTodoUnLote = 'Anotar a todo un lote';
  static const cuando = '¿Cuándo?';
  static const buscar = 'Número o nombre';
  static const ultimos = 'Últimos usados';
  static const nadie = 'No hay ninguno que coincida.';
  static const todoUnLote = 'Todo un lote';
  static String todosLosDe(int meses, int n) =>
      'Todos los de $meses meses o más ($n)';
  static String loteCon(String lote, int n) =>
      '$lote · $n ${n == 1 ? 'animal' : 'animales'}';
  static const cambiar = 'Cambiar';
  static const quitar = 'Quitar';
  static const elTerneroEs = '¿El ternero es…?';
  static const macho = 'Macho';
  static const hembra = 'Hembra';
  static const masDatosParto = '+ Arete, peso al nacer y nota';
  static const areteCria = 'Arete del ternero (opcional)';
  static const pistaArete = 'Ej. 0645';
  static const ayudaArete = 'La identificación de fierro va después.';
  static const pesoNacer = 'Peso al nacer (opcional)';
  static const pesoDestete = 'Peso al destete (opcional)';
  static const kg = 'kg';
  static const nota = 'Nota (opcional)';
  static const pistaNota = 'Ej. parto difícil, ayudó el vaquero';
  static const pistaNotaBaja = 'Ej. cerca del río';
  static const queVacuna = '¿Qué vacuna?';
  static const pistaVacuna = 'Ej. Aftosa';
  static const vacunas = ['Aftosa', 'Rabia', 'Carbunclo', 'Brucelosis'];
  static const dosis = 'Dosis (opcional)';
  static const pistaDosis = 'Ej. 2 ml';
  static const proxima = 'Próxima dosis (opcional)';
  static const elegirDia = 'Elegir día';
  static const retiro = 'Días de retiro (opcional)';
  static const pistaRetiro = 'Ej. 35';
  static const queTiene = '¿Qué tiene?';
  static const pistaQueTiene = 'Ej. Bichera';
  static const queLePusiste = '¿Qué le pusiste?';
  static const pistaProducto = 'Ej. Ivermectina';
  static const peso = 'Peso (kg)';
  static const pesoTotal = 'Peso de todos juntos (kg, opcional)';
  static const pesoVenta = 'Peso (kg, opcional)';
  static const pistaPeso = 'Ej. 420';
  static String ultimoPeso(String kg, String fecha) => 'Último: $kg ($fecha)';
  static const resultadoTacto = 'Resultado del tacto';
  static const prenada = 'Preñada';
  static const vacia = 'Vacía';
  static const meses = 'Meses de preñez (si se sabe)';
  static const pistaMeses = 'Ej. 4';
  static const reviso = 'Quién revisó (opcional)';
  static const pistaReviso = 'Ej. Dr. Rojas';
  static const pistaVendedor = 'Ej. Feria de Montero, Don Raúl';
  static const comprador = 'Comprador (opcional)';
  static const pistaComprador = 'Ej. Frigorífico';
  static const precio = 'Precio (Bs, opcional)';
  static const precioTotal = 'Precio de todos juntos (Bs, opcional)';
  static const pistaPrecio = 'Ej. 4.500';
  static const quePasoBaja = '¿Qué pasó?';
  static const sacarFoto = 'Sacar foto';
  static const cambiarFoto = 'Cambiar foto';
  static const deLaCamara = 'Sacar con la cámara';
  static const deLaGaleria = 'Elegir de la galería';
  static const fotoRara = 'No pudimos leer esa foto. Prueba con otra.';
  static const guardar = 'Guardar';
  static const guardarBaja = 'Guardar baja';
  static const cargarComprados = 'Cargar los animales comprados';
  static const cancelar = 'Cancelar';
  static const revisa = 'Revisa lo que está en rojo.';
  static const sinSenal = 'Guardado en el celular. Se sube cuando haya señal.';
  static const deshacer = 'Deshacer';
  static const seDeshizo = 'Listo, se deshizo.';
}

/// Palabras de las causas de baja (boceto `AnotarBaja`).
String textoCausa(CausaBaja c) => switch (c) {
  CausaBaja.enfermedad => 'Enfermedad',
  CausaBaja.parto => 'Parto',
  CausaBaja.noAparece => 'No aparece',
  CausaBaja.accidente => 'Víbora o accidente',
  CausaBaja.robo => 'Robo',
  CausaBaja.otra => 'Otra',
};

/// El color y el ícono de cada mosaico.
TipoEventoVisual visualDe(QueAnotar q) => switch (q) {
  QueAnotar.parto => TipoEventoVisual.parto,
  QueAnotar.destete => TipoEventoVisual.destete,
  QueAnotar.vacuna => TipoEventoVisual.vacuna,
  QueAnotar.tratamiento => TipoEventoVisual.tratamiento,
  QueAnotar.pesaje => TipoEventoVisual.pesaje,
  QueAnotar.prenez => TipoEventoVisual.prenez,
  QueAnotar.compra => TipoEventoVisual.compra,
  QueAnotar.venta => TipoEventoVisual.venta,
  QueAnotar.baja => TipoEventoVisual.baja,
};

/// Orden de los mosaicos en computadora (boceto `Escritorio-Anotar`).
const _ordenComputadora = [
  QueAnotar.parto,
  QueAnotar.vacuna,
  QueAnotar.pesaje,
  QueAnotar.prenez,
  QueAnotar.venta,
  QueAnotar.baja,
  QueAnotar.destete,
  QueAnotar.tratamiento,
  QueAnotar.compra,
];

/// Anotar rápido (sección 7 de `02-pantallas.md`). Con [animalId] (desde la
/// ficha) abre con ese animal elegido y al guardar vuelve a la ficha.
class AnotarPantalla extends ConsumerStatefulWidget {
  const AnotarPantalla({
    this.animalId,
    this.que,
    this.animalIds = const [],
    this.producto,
    super.key,
  });

  /// Desde la ficha: ese animal ya elegido.
  final String? animalId;

  /// Desde un aviso de Inicio: qué anotar, a quiénes y con qué producto
  /// ("Vacuna de Aftosa" a 25 animales).
  final QueAnotar? que;
  final List<String> animalIds;
  final String? producto;

  /// Abierta desde otra pantalla: al guardar o cancelar vuelve allí.
  bool get vuelve => animalId != null || que != null;

  @override
  ConsumerState<AnotarPantalla> createState() => _AnotarPantallaState();
}

class _AnotarPantallaState extends ConsumerState<AnotarPantalla> {
  final _buscar = TextEditingController();
  final _arete = TextEditingController();
  final _peso = TextEditingController();
  final _nota = TextEditingController();
  final _producto = TextEditingController();
  final _dosis = TextEditingController();
  final _problema = TextEditingController();
  final _retiro = TextEditingController();
  final _meses = TextEditingController();
  final _reviso = TextEditingController();
  final _persona = TextEditingController();
  final _monto = TextEditingController();

  List<TextEditingController> get _campos => [
    _buscar,
    _arete,
    _peso,
    _nota,
    _producto,
    _dosis,
    _problema,
    _retiro,
    _meses,
    _reviso,
    _persona,
    _monto,
  ];

  QueAnotar _que = QueAnotar.parto;
  Cuando _cuando = Cuando.hoy;
  DateTime? _otroDia;
  List<String> _elegidos = [];
  String? _loteId;
  Sexo? _sexo;
  ResultadoPrenez? _resultado;
  CausaBaja? _causa;
  DateTime? _proxima;
  FotoComprimida? _foto;
  bool _masParto = false;
  bool _guardando = false;
  bool _empezado = false;
  Map<CampoAnotar, String> _errores = const {};

  @override
  void dispose() {
    for (final c in _campos) {
      c.dispose();
    }
    super.dispose();
  }

  // ------------------------------------------------------------ cambios

  void _cambiar(VoidCallback cambio) => setState(cambio);

  void _sinError(CampoAnotar campo) {
    if (_errores.containsKey(campo)) {
      _errores = {..._errores}..remove(campo);
    }
  }

  /// Al abrir desde la ficha: el animal elegido y un mosaico que le sirva.
  void _empezar(List<FilaAnimalLista> filas) {
    if (_empezado) return;
    _empezado = true;
    if (widget.que case final que?) {
      final porId = {for (final f in filas) f.id: f};
      _que = que;
      _elegidos = [
        for (final id in widget.animalIds)
          if (porId[id] case final f? when sePuedeElegir(que, f.calculado)) id,
      ];
      if (!que.varios && _elegidos.length > 1) _elegidos = [_elegidos.first];
      if (widget.producto case final p?) _producto.text = p;
      return;
    }
    final id = widget.animalId;
    if (id == null) return;
    final fila = filas.where((f) => f.id == id).firstOrNull;
    if (fila == null) return;
    _que = QueAnotar.values.firstWhere(
      (q) => sePuedeElegir(q, fila.calculado),
      orElse: () => QueAnotar.pesaje,
    );
    _elegidos = [id];
  }

  void _elegirQue(QueAnotar q, List<FilaAnimalLista> filas) {
    setState(() {
      _que = q;
      _errores = const {};
      final porId = {for (final f in filas) f.id: f};
      _elegidos = [
        for (final id in _elegidos)
          if (porId[id] case final f? when sePuedeElegir(q, f.calculado)) id,
      ];
      if (!q.varios && _elegidos.length > 1) _elegidos = [_elegidos.first];
      if (!q.aLote) _loteId = null;
    });
  }

  void _elegirAnimal(String id) => setState(() {
    _elegidos = _que.varios ? [..._elegidos, id] : [id];
    _loteId = null;
    _buscar.clear();
    _sinError(CampoAnotar.animal);
  });

  void _quitarAnimal(String id) => setState(() {
    _elegidos = [..._elegidos]..remove(id);
  });

  void _elegirVarios(List<String> ids) => setState(() {
    _elegidos = {..._elegidos, ...ids}.toList();
    _loteId = null;
    _sinError(CampoAnotar.animal);
  });

  Future<void> _elegirLote() async {
    final lotes = ref.read(lotesProvider).value ?? const <Lote>[];
    final lote = await elegirLote(context, lotes: lotes, actual: _loteId);
    if (lote == null) return;
    setState(() {
      _loteId = lote.id;
      _elegidos = [];
      _sinError(CampoAnotar.animal);
    });
  }

  void _alternarLote() {
    if (_loteId != null) {
      setState(() => _loteId = null);
    } else {
      _elegirLote();
    }
  }

  Future<void> _elegirOtroDia() async {
    final hoy = ref.read(hoyProvider);
    final dia = await showDatePicker(
      context: context,
      initialDate: _otroDia ?? hoy,
      firstDate: DateTime(2000),
      lastDate: hoy,
      helpText: TextosAnotar.cuando,
    );
    if (dia == null) return;
    setState(() {
      _cuando = Cuando.otroDia;
      _otroDia = soloDia(DateTime.utc(dia.year, dia.month, dia.day));
      _sinError(CampoAnotar.fecha);
    });
  }

  Future<void> _elegirProxima() async {
    final desde = _fecha;
    final dia = await showDatePicker(
      context: context,
      initialDate: _proxima ?? sumarDias(desde, 180),
      firstDate: sumarDias(desde, 1),
      lastDate: sumarDias(desde, 3 * 365),
      helpText: TextosAnotar.proxima,
    );
    if (dia == null) return;
    setState(() {
      _proxima = DateTime.utc(dia.year, dia.month, dia.day);
      _sinError(CampoAnotar.proxima);
    });
  }

  Future<void> _sacarFoto() async {
    final computadora = MuuvaMedidas.esComputadora(
      MediaQuery.sizeOf(context).width,
    );
    var fuente = ImageSource.gallery;
    if (!computadora) {
      final elegida = await elegirOpcion<ImageSource>(
        context,
        titulo: TextosAnotar.sacarFoto,
        opciones: const [
          (ImageSource.camera, TextosAnotar.deLaCamara),
          (ImageSource.gallery, TextosAnotar.deLaGaleria),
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
      avisos.showSnackBar(const SnackBar(content: Text(TextosAnotar.fotoRara)));
      return;
    }
    setState(() => _foto = foto);
  }

  DateTime get _fecha =>
      fechaDe(_cuando, hoy: ref.read(hoyProvider), otro: _otroDia);

  /// Los animales a los que se anota: los elegidos, o los del lote.
  List<String> _ids(List<FilaAnimalLista> filas) {
    final lote = _loteId;
    if (lote == null) return _elegidos;
    return [
      for (final f in filas)
        if (f.calculado.loteId == lote && sePuedeElegir(_que, f.calculado))
          f.id,
    ];
  }

  BorradorAnotacion _borrador(List<FilaAnimalLista> filas) => BorradorAnotacion(
    que: _que,
    fecha: _fecha,
    animalIds: _ids(filas),
    loteId: _loteId,
    sexo: _sexo,
    areteCria: _arete.text,
    peso: _peso.text,
    nota: _nota.text,
    producto: _producto.text,
    dosis: _dosis.text,
    problema: _problema.text,
    diasRetiro: _retiro.text,
    proxima: _proxima,
    resultado: _resultado,
    meses: _meses.text,
    reviso: _reviso.text,
    otraPersona: _persona.text,
    monto: _monto.text,
    causa: _causa,
  );

  // ------------------------------------------------------------- guardar

  Future<void> _guardar() async {
    if (_guardando) return;
    final finca = ref.read(fincaActivaProvider).value;
    final filas = ref.read(filasAnimalesProvider).value;
    if (finca == null || filas == null) return;
    final dueno = ref.read(miRolProvider).value == 'dueno';
    final borrador = _borrador(filas);
    final revision = revisarAnotacion(
      borrador,
      hoy: ref.read(hoyProvider),
      rebano: [for (final f in filas) f.calculado],
      puedePlata: dueno,
    );
    final avisos = ScaffoldMessenger.of(context);
    if (!revision.vale) {
      setState(() {
        _errores = revision.errores;
        if (_errores.containsKey(CampoAnotar.peso) && _que == QueAnotar.parto) {
          _masParto = true;
        }
      });
      avisos.showSnackBar(const SnackBar(content: Text(TextosAnotar.revisa)));
      return;
    }
    final guardar = revision.guardar!;
    if (guardar is CargarCompra) {
      unawaited(
        context.push(
          Rutas.agregarCompra(
            vendedor: guardar.vendedor,
            fecha: borrador.fecha,
          ),
        ),
      );
      return;
    }
    setState(() => _guardando = true);
    final repo = ref.read(eventosRepositorioProvider);
    final List<Evento> guardados;
    try {
      switch (guardar) {
        case GuardarParto():
          final r = await repo.anotarParto(
            madreId: guardar.madreId,
            fecha: borrador.fecha,
            sexo: guardar.sexo,
            pesoNacer: guardar.pesoNacer,
            areteCria: guardar.areteCria,
            nota: guardar.nota,
          );
          guardados = [r.parto, ?r.nota];
        case GuardarEventos():
          guardados = await repo.anotarEventos(
            fincaId: finca.id,
            fecha: borrador.fecha,
            eventos: guardar.eventos,
            loteId: guardar.loteId,
            foto: _que == QueAnotar.baja ? _foto : null,
          );
        case CargarCompra():
          return;
      }
    } on NoSePuedeGuardar catch (e) {
      if (!mounted) return;
      setState(() => _guardando = false);
      avisos.showSnackBar(SnackBar(content: Text(e.mensaje)));
      return;
    }
    if (_loteId == null) {
      ref.read(ultimosUsadosProvider.notifier).usar(borrador.animalIds);
    }
    final haySenal = ref.read(haySenalProvider).value ?? true;
    final cuantos = borrador.animalIds.length;
    avisos.showSnackBar(
      SnackBar(
        content: Text(
          haySenal ? guardadoDe(_que, cuantos) : TextosAnotar.sinSenal,
        ),
        duration: const Duration(seconds: 5),
        persist: false,
        action: SnackBarAction(
          label: TextosAnotar.deshacer,
          onPressed: () async {
            await repo.anularTodos(guardados);
            avisos.showSnackBar(
              const SnackBar(content: Text(TextosAnotar.seDeshizo)),
            );
          },
        ),
      ),
    );
    if (!mounted) return;
    if (widget.vuelve) {
      // Vuelve a donde estaba: la ficha o Inicio.
      if (context.canPop()) {
        context.pop();
      } else {
        final animalId = widget.animalId;
        context.go(animalId == null ? Rutas.inicio : Rutas.fichaDe(animalId));
      }
      return;
    }
    _limpiar();
  }

  /// Después de guardar queda el mismo mosaico, listo para otro.
  void _limpiar() {
    for (final c in _campos) {
      c.clear();
    }
    setState(() {
      _cuando = Cuando.hoy;
      _otroDia = null;
      _elegidos = [];
      _loteId = null;
      _sexo = null;
      _resultado = null;
      _causa = null;
      _proxima = null;
      _foto = null;
      _masParto = false;
      _errores = const {};
      _guardando = false;
    });
  }

  void _cancelar() {
    if (widget.vuelve && context.canPop()) {
      context.pop();
      return;
    }
    _limpiar();
  }

  // --------------------------------------------------------------- vista

  @override
  Widget build(BuildContext context) {
    final finca = ref.watch(fincaActivaProvider).value;
    final filas = ref.watch(filasAnimalesProvider).value ?? const [];
    final lotes = ref.watch(lotesProvider).value ?? const <Lote>[];
    final dueno = ref.watch(miRolProvider).value == 'dueno';
    final haySenal = ref.watch(haySenalProvider).value ?? true;
    final ultimos = ref.watch(ultimosUsadosProvider);
    if (filas.isNotEmpty) _empezar(filas);
    final computadora = MuuvaMedidas.esComputadora(
      MediaQuery.sizeOf(context).width,
    );
    final datos = _Datos(
      estado: this,
      filas: filas,
      lotes: lotes,
      reglas: finca == null ? const ReglasFinca() : ReglasFinca.de(finca),
      dueno: dueno,
      haySenal: haySenal,
      ultimos: ultimos,
      computadora: computadora,
    );
    return ArmazonMuuva(
      actual: Destino.anotar,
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
  _Datos({
    required this.estado,
    required this.filas,
    required this.lotes,
    required this.reglas,
    required this.dueno,
    required this.haySenal,
    required this.ultimos,
    required this.computadora,
  }) : porId = {for (final f in filas) f.id: f};

  final _AnotarPantallaState estado;
  final List<FilaAnimalLista> filas;
  final Map<String, FilaAnimalLista> porId;
  final List<Lote> lotes;
  final ReglasFinca reglas;
  final bool dueno;
  final bool haySenal;
  final List<String> ultimos;
  final bool computadora;

  QueAnotar get que => estado._que;
  Map<CampoAnotar, String> get errores => estado._errores;

  /// Los que se pueden elegir para el mosaico elegido.
  List<FilaAnimalLista> get candidatos => [
    for (final f in filas)
      if (sePuedeElegir(que, f.calculado)) f,
  ];

  BorradorAnotacion get borrador => estado._borrador(filas);

  String get linea => queVaAPasar(
    borrador,
    reglas: reglas,
    rebano: [for (final f in filas) f.calculado],
  );

  String get textoGuardar => switch (que) {
    QueAnotar.compra => TextosAnotar.cargarComprados,
    QueAnotar.baja => TextosAnotar.guardarBaja,
    _ => TextosAnotar.guardar,
  };

  Lote? get lote => lotes.where((l) => l.id == estado._loteId).firstOrNull;
}

// ---------------------------------------------------------------- celular

class _Celular extends StatelessWidget {
  const _Celular({required this.datos});

  final _Datos datos;

  @override
  Widget build(BuildContext context) {
    final abajo = MediaQuery.paddingOf(context).bottom;
    const margen = MuuvaMedidas.margenCelular;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(margen, 20, margen, 32 + abajo),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(TextosAnotar.quePaso, style: MuuvaTexto.titulo),
          const SizedBox(height: 16),
          _Mosaicos(datos: datos, orden: QueAnotar.values),
          const SizedBox(height: 16),
          _Tarjeta(child: _Formulario(datos: datos)),
        ],
      ),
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
    final puedeLote = datos.que.aLote;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(margen, 24, margen, 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      TextosAnotar.anotar,
                      style: MuuvaTexto.etiqueta.copyWith(
                        color: MuuvaColores.textoSecundario,
                      ),
                    ),
                    const SizedBox(height: 2),
                    const Text(TextosAnotar.quePaso, style: MuuvaTexto.titulo),
                  ],
                ),
              ),
              if (puedeLote)
                _Casilla(
                  texto: TextosAnotar.aTodoUnLote,
                  marcada: e._loteId != null,
                  onTap: e._alternarLote,
                ),
            ],
          ),
          const SizedBox(height: 20),
          LayoutBuilder(
            builder: (context, c) {
              final mosaicos = _Mosaicos(
                datos: datos,
                orden: _ordenComputadora,
                ancho: true,
              );
              final formulario = _Tarjeta(child: _Formulario(datos: datos));
              if (c.maxWidth < 860) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [mosaicos, const SizedBox(height: 20), formulario],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 5, child: mosaicos),
                  const SizedBox(width: 20),
                  Expanded(flex: 6, child: formulario),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

/// "Anotar a todo un lote" (computadora).
class _Casilla extends StatelessWidget {
  const _Casilla({
    required this.texto,
    required this.marcada,
    required this.onTap,
  });

  final String texto;
  final bool marcada;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Presionable(
      onTap: onTap,
      seleccionado: marcada,
      etiqueta: texto,
      child: Container(
        height: 50,
        padding: const EdgeInsets.symmetric(horizontal: 18),
        decoration: BoxDecoration(
          color: marcada
              ? MuuvaColores.seleccionFondo
              : MuuvaColores.superficie,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: marcada ? MuuvaColores.primario : MuuvaColores.borde,
            width: MuuvaMedidas.borde,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              marcada ? LucideIcons.squareCheck : LucideIcons.scan,
              size: 20,
              color: MuuvaColores.primario,
            ),
            const SizedBox(width: 10),
            Text(
              texto,
              style: MuuvaTexto.cuerpo.copyWith(
                fontWeight: FontWeight.w700,
                color: marcada ? MuuvaColores.primario : MuuvaColores.texto,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- piezas

class _Mosaicos extends StatelessWidget {
  const _Mosaicos({
    required this.datos,
    required this.orden,
    this.ancho = false,
  });

  final _Datos datos;
  final List<QueAnotar> orden;

  /// En computadora, "Murió / se perdió".
  final bool ancho;

  @override
  Widget build(BuildContext context) {
    final e = datos.estado;
    return LayoutBuilder(
      builder: (context, c) {
        const espacio = 12.0;
        final lado = (c.maxWidth - espacio * 2) / 3;
        return Wrap(
          spacing: espacio,
          runSpacing: espacio,
          children: [
            for (final q in orden)
              SizedBox(
                width: lado,
                child: Mosaico(
                  tipo: visualDe(q),
                  palabra: ancho && q == QueAnotar.baja
                      ? 'Murió / se perdió'
                      : null,
                  elegido: e._que == q,
                  onTap: () => e._elegirQue(q, datos.filas),
                ),
              ),
          ],
        );
      },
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

/// El formulario del mosaico elegido.
class _Formulario extends StatelessWidget {
  const _Formulario({required this.datos});

  final _Datos datos;

  @override
  Widget build(BuildContext context) {
    final e = datos.estado;
    final que = datos.que;
    final errores = datos.errores;
    const espacio = SizedBox(height: 16);

    Widget quien() => que == QueAnotar.compra
        ? Campo(
            etiqueta: que.quien,
            pista: TextosAnotar.pistaVendedor,
            controller: e._persona,
          )
        : _ElegirAnimales(datos: datos);

    final campos = <Widget>[
      quien(),
      espacio,
      _CuandoElegir(datos: datos),
      ...switch (que) {
        QueAnotar.parto => _parto(context),
        QueAnotar.destete => _destete(),
        QueAnotar.vacuna => _vacuna(),
        QueAnotar.tratamiento => _tratamiento(),
        QueAnotar.pesaje => _pesaje(),
        QueAnotar.prenez => _prenez(),
        QueAnotar.compra => const <Widget>[],
        QueAnotar.venta => _venta(),
        QueAnotar.baja => _baja(),
      },
    ];

    final linea = Text(
      datos.linea,
      style: MuuvaTexto.detalle.copyWith(
        color: MuuvaColores.textoSecundario,
        fontWeight: FontWeight.w600,
      ),
    );
    final conRecuadro =
        (que == QueAnotar.baja && e._causa == CausaBaja.noAparece) ||
        enRetiroAlVender(datos.borrador, [
              for (final f in datos.filas) f.calculado,
            ]) !=
            null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          que.titulo,
          style: datos.computadora
              ? MuuvaTexto.subtitulo
              : MuuvaTexto.subtitulo.copyWith(fontSize: 24),
        ),
        const SizedBox(height: 14),
        ...campos,
        if (errores[CampoAnotar.fecha] case final error?) ...[
          const SizedBox(height: 6),
          _TextoError(error),
        ],
        const SizedBox(height: 14),
        if (conRecuadro)
          _Recuadro(texto: datos.linea, estado: Estado.atencion)
        else if (!datos.computadora)
          linea,
        const SizedBox(height: 16),
        if (datos.computadora)
          Wrap(
            alignment: WrapAlignment.end,
            spacing: 10,
            runSpacing: 10,
            children: [
              BotonSecundario(
                texto: TextosAnotar.cancelar,
                expandido: false,
                onPressed: e._guardando ? null : e._cancelar,
              ),
              BotonPrincipal(
                texto: datos.textoGuardar,
                expandido: false,
                cargando: e._guardando,
                onPressed: e._guardar,
              ),
            ],
          )
        else
          BotonPrincipal(
            texto: datos.textoGuardar,
            cargando: e._guardando,
            onPressed: e._guardar,
          ),
        if (datos.computadora && !conRecuadro) ...[
          const SizedBox(height: 14),
          linea,
        ],
        if (!datos.haySenal) ...[
          const SizedBox(height: 12),
          const Center(child: EstadoGuardado(estado: SinSenal())),
        ],
      ],
    );
  }

  List<Widget> _parto(BuildContext context) {
    final e = datos.estado;
    final opcionales = [
      Campo(
        etiqueta: TextosAnotar.areteCria,
        pista: TextosAnotar.pistaArete,
        ayuda: TextosAnotar.ayudaArete,
        controller: e._arete,
      ),
      _CampoKilos(
        etiqueta: TextosAnotar.pesoNacer,
        controller: e._peso,
        error: datos.errores[CampoAnotar.peso],
      ),
    ];
    return [
      const SizedBox(height: 16),
      _Pregunta(
        TextosAnotar.elTerneroEs,
        error: datos.errores[CampoAnotar.sexo],
      ),
      const SizedBox(height: 8),
      _Opciones(
        opciones: const [
          (Sexo.macho, TextosAnotar.macho),
          (Sexo.hembra, TextosAnotar.hembra),
        ],
        elegida: e._sexo,
        alElegir: (s) => e._cambiar(() {
          e._sexo = s;
          e._sinError(CampoAnotar.sexo);
        }),
      ),
      if (datos.computadora || e._masParto) ...[
        const SizedBox(height: 16),
        _DosColumnas(hijos: opcionales, juntos: datos.computadora),
        const SizedBox(height: 16),
        Campo(
          etiqueta: TextosAnotar.nota,
          pista: TextosAnotar.pistaNota,
          controller: e._nota,
        ),
      ] else ...[
        const SizedBox(height: 10),
        Align(
          alignment: Alignment.centerLeft,
          child: BotonTexto(
            texto: TextosAnotar.masDatosParto,
            onPressed: () => e._cambiar(() => e._masParto = true),
          ),
        ),
      ],
    ];
  }

  List<Widget> _destete() {
    final e = datos.estado;
    return [
      if (e._ids(datos.filas).length == 1) ...[
        const SizedBox(height: 16),
        _CampoKilos(
          etiqueta: TextosAnotar.pesoDestete,
          controller: e._peso,
          error: datos.errores[CampoAnotar.peso],
        ),
      ],
    ];
  }

  List<Widget> _vacuna() {
    final e = datos.estado;
    return [
      const SizedBox(height: 16),
      Campo(
        etiqueta: TextosAnotar.queVacuna,
        obligatorio: true,
        pista: TextosAnotar.pistaVacuna,
        controller: e._producto,
        error: datos.errores[CampoAnotar.producto],
        onChanged: (_) => e._cambiar(() => e._sinError(CampoAnotar.producto)),
      ),
      const SizedBox(height: 8),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final v in TextosAnotar.vacunas)
            ChipMuuva(
              texto: v,
              activo: e._producto.text.trim() == v,
              onTap: () => e._cambiar(() {
                e._producto.text = v;
                e._sinError(CampoAnotar.producto);
              }),
            ),
        ],
      ),
      const SizedBox(height: 16),
      _DosColumnas(
        juntos: datos.computadora,
        hijos: [
          Campo(
            etiqueta: TextosAnotar.dosis,
            pista: TextosAnotar.pistaDosis,
            controller: e._dosis,
          ),
          _CampoDia(
            etiqueta: TextosAnotar.proxima,
            dia: e._proxima,
            error: datos.errores[CampoAnotar.proxima],
            onTap: e._elegirProxima,
            onQuitar: e._proxima == null
                ? null
                : () => e._cambiar(() => e._proxima = null),
          ),
        ],
      ),
      const SizedBox(height: 16),
      _CampoDias(datos: datos),
    ];
  }

  List<Widget> _tratamiento() {
    final e = datos.estado;
    return [
      const SizedBox(height: 16),
      _DosColumnas(
        juntos: datos.computadora,
        hijos: [
          Campo(
            etiqueta: TextosAnotar.queTiene,
            pista: TextosAnotar.pistaQueTiene,
            controller: e._problema,
            error: datos.errores[CampoAnotar.problema],
            onChanged: (_) =>
                e._cambiar(() => e._sinError(CampoAnotar.problema)),
          ),
          Campo(
            etiqueta: TextosAnotar.queLePusiste,
            pista: TextosAnotar.pistaProducto,
            controller: e._producto,
            onChanged: (_) =>
                e._cambiar(() => e._sinError(CampoAnotar.problema)),
          ),
        ],
      ),
      const SizedBox(height: 16),
      _DosColumnas(
        juntos: datos.computadora,
        hijos: [
          Campo(
            etiqueta: TextosAnotar.dosis,
            pista: TextosAnotar.pistaDosis,
            controller: e._dosis,
          ),
          _CampoDias(datos: datos),
        ],
      ),
    ];
  }

  List<Widget> _pesaje() {
    final e = datos.estado;
    final ids = e._ids(datos.filas);
    final ultimo = ids.length == 1
        ? datos.porId[ids.single]?.calculado.ultimoPeso
        : null;
    return [
      const SizedBox(height: 16),
      _CampoKilos(
        etiqueta: TextosAnotar.peso,
        obligatorio: true,
        controller: e._peso,
        error: datos.errores[CampoAnotar.peso],
        ayuda: ultimo == null
            ? null
            : TextosAnotar.ultimoPeso(
                textoKilos(ultimo.kg),
                fechaCorta(ultimo.fecha),
              ),
        onChanged: () => e._cambiar(() => e._sinError(CampoAnotar.peso)),
      ),
    ];
  }

  List<Widget> _prenez() {
    final e = datos.estado;
    return [
      const SizedBox(height: 16),
      _Pregunta(
        TextosAnotar.resultadoTacto,
        error: datos.errores[CampoAnotar.resultado],
      ),
      const SizedBox(height: 8),
      _Opciones(
        opciones: const [
          (ResultadoPrenez.prenada, TextosAnotar.prenada),
          (ResultadoPrenez.vacia, TextosAnotar.vacia),
        ],
        elegida: e._resultado,
        alElegir: (r) => e._cambiar(() {
          e._resultado = r;
          e._sinError(CampoAnotar.resultado);
        }),
      ),
      const SizedBox(height: 16),
      _DosColumnas(
        juntos: datos.computadora,
        hijos: [
          if (e._resultado != ResultadoPrenez.vacia)
            Campo(
              etiqueta: TextosAnotar.meses,
              pista: TextosAnotar.pistaMeses,
              controller: e._meses,
              teclado: const TextInputType.numberWithOptions(decimal: true),
              formateadores: [
                FilteringTextInputFormatter.allow(RegExp('[0-9.,]')),
                LengthLimitingTextInputFormatter(3),
              ],
              error: datos.errores[CampoAnotar.meses],
              onChanged: (_) =>
                  e._cambiar(() => e._sinError(CampoAnotar.meses)),
            ),
          Campo(
            etiqueta: TextosAnotar.reviso,
            pista: TextosAnotar.pistaReviso,
            controller: e._reviso,
          ),
        ],
      ),
    ];
  }

  List<Widget> _venta() {
    final e = datos.estado;
    final varios = e._ids(datos.filas).length > 1;
    return [
      const SizedBox(height: 16),
      _DosColumnas(
        juntos: datos.computadora,
        hijos: [
          _CampoKilos(
            etiqueta: varios ? TextosAnotar.pesoTotal : TextosAnotar.pesoVenta,
            controller: e._peso,
            error: datos.errores[CampoAnotar.peso],
          ),
          Campo(
            etiqueta: TextosAnotar.comprador,
            pista: TextosAnotar.pistaComprador,
            controller: e._persona,
          ),
        ],
      ),
      if (datos.dueno) ...[
        const SizedBox(height: 16),
        _CampoPlata(
          etiqueta: varios ? TextosAnotar.precioTotal : TextosAnotar.precio,
          controller: e._monto,
          error: datos.errores[CampoAnotar.monto],
        ),
      ],
    ];
  }

  List<Widget> _baja() {
    final e = datos.estado;
    return [
      const SizedBox(height: 16),
      _Pregunta(
        TextosAnotar.quePasoBaja,
        error: datos.errores[CampoAnotar.causa],
      ),
      const SizedBox(height: 8),
      _Opciones(
        columnas: datos.computadora ? 3 : 2,
        opciones: [for (final c in CausaBaja.values) (c, textoCausa(c))],
        elegida: e._causa,
        alElegir: (c) => e._cambiar(() {
          e._causa = c;
          e._sinError(CampoAnotar.causa);
        }),
      ),
      const SizedBox(height: 12),
      _BotonFoto(foto: e._foto, onTap: e._sacarFoto),
      const SizedBox(height: 16),
      Campo(
        etiqueta: TextosAnotar.nota,
        pista: TextosAnotar.pistaNotaBaja,
        controller: e._nota,
      ),
    ];
  }
}

/// Elegir el animal (o varios, o un lote): lo elegido arriba, y un buscador
/// con los últimos usados.
class _ElegirAnimales extends StatelessWidget {
  const _ElegirAnimales({required this.datos});

  final _Datos datos;

  @override
  Widget build(BuildContext context) {
    final e = datos.estado;
    final que = datos.que;
    final error = datos.errores[CampoAnotar.animal];
    final elegidos = [for (final id in e._elegidos) ?datos.porId[id]];
    final lote = datos.lote;
    final completo = !que.varios && elegidos.isNotEmpty;

    final hijos = <Widget>[
      _Pregunta(que.quien, error: error),
      const SizedBox(height: 8),
      if (lote != null)
        _Elegido(
          titulo: TextosAnotar.loteCon(lote.nombre, e._ids(datos.filas).length),
          icono: LucideIcons.layers,
          onQuitar: () => e._cambiar(() => e._loteId = null),
        )
      else
        for (final f in elegidos) ...[
          _Elegido(
            titulo: _nombre(f),
            fila: f,
            onQuitar: () => e._quitarAnimal(f.id),
          ),
          const SizedBox(height: 8),
        ],
    ];
    if (lote == null && !completo) {
      hijos.addAll([
        Campo.buscador(
          pista: TextosAnotar.buscar,
          controller: e._buscar,
          onChanged: (_) => e._cambiar(() {}),
        ),
        _Busqueda(datos: datos),
      ]);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: hijos,
    );
  }
}

/// "EZ 212 · Mora" o "EZ 212 · Vaca".
String _nombre(FilaAnimalLista f) {
  final identificacion = f.animal.numero == null
      ? (f.animal.arete == null ? null : 'Arete ${f.animal.arete}')
      : '${f.sigla} ${f.animal.numero}';
  if (identificacion == null) return f.nombre;
  final nombre = f.animal.nombre ?? f.tipo;
  return '$identificacion · $nombre';
}

class _Busqueda extends StatelessWidget {
  const _Busqueda({required this.datos});

  final _Datos datos;

  @override
  Widget build(BuildContext context) {
    final e = datos.estado;
    final que = datos.que;
    final buscado = normalizarBusqueda(e._buscar.text);
    final candidatos = [
      for (final f in datos.candidatos)
        if (!e._elegidos.contains(f.id)) f,
    ];
    if (buscado.isNotEmpty) {
      final encontrados = [
        for (final f in candidatos)
          if (f.coincidencia(buscado) case final nivel?) (f, nivel),
      ]..sort((a, b) => a.$2.compareTo(b.$2));
      return Padding(
        padding: const EdgeInsets.only(top: 8),
        child: encontrados.isEmpty
            ? const Text(TextosAnotar.nadie, style: MuuvaTexto.detalle)
            : _Lista(
                filas: [for (final (f, _) in encontrados.take(5)) f],
                alElegir: e._elegirAnimal,
              ),
      );
    }
    final porId = {for (final f in candidatos) f.id: f};
    final ultimos = [for (final id in datos.ultimos) ?porId[id]];
    final paraDestetar = que == QueAnotar.destete
        ? cumplieronDestete([
            for (final f in candidatos) f.calculado,
          ], datos.reglas)
        : const <AnimalCalculado>[];
    final chips = <Widget>[
      if (paraDestetar.isNotEmpty)
        ChipMuuva(
          texto: TextosAnotar.todosLosDe(
            datos.reglas.edadDesteteMeses,
            paraDestetar.length,
          ),
          activo: false,
          onTap: () => e._elegirVarios([for (final a in paraDestetar) a.id]),
        ),
      if (que.aLote && !datos.computadora)
        ChipMuuva(
          texto: TextosAnotar.todoUnLote,
          activo: false,
          desplegable: true,
          onTap: e._elegirLote,
        ),
    ];
    if (ultimos.isEmpty && chips.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (chips.isNotEmpty)
            Wrap(spacing: 8, runSpacing: 8, children: chips),
          if (ultimos.isNotEmpty) ...[
            if (chips.isNotEmpty) const SizedBox(height: 12),
            Text(
              TextosAnotar.ultimos,
              style: MuuvaTexto.detalle.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            _Lista(filas: ultimos.take(4).toList(), alElegir: e._elegirAnimal),
          ],
        ],
      ),
    );
  }
}

class _Lista extends StatelessWidget {
  const _Lista({required this.filas, required this.alElegir});

  final List<FilaAnimalLista> filas;
  final ValueChanged<String> alElegir;

  @override
  Widget build(BuildContext context) {
    return Container(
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
          for (final f in filas)
            Presionable(
              onTap: () => alElegir(f.id),
              etiqueta: _nombre(f),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 9,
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
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            f.nombre,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: MuuvaTexto.cuerpo.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            f.detalle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: MuuvaTexto.detalle,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Lo elegido, en una caja como un campo, con la X para quitarlo.
class _Elegido extends StatelessWidget {
  const _Elegido({
    required this.titulo,
    required this.onQuitar,
    this.fila,
    this.icono,
  });

  final String titulo;
  final FilaAnimalLista? fila;
  final IconData? icono;
  final VoidCallback onQuitar;

  @override
  Widget build(BuildContext context) {
    final f = fila;
    return Container(
      constraints: const BoxConstraints(minHeight: 56),
      padding: const EdgeInsets.only(left: 12),
      decoration: BoxDecoration(
        color: MuuvaColores.superficie,
        borderRadius: BorderRadius.circular(MuuvaMedidas.radioCampo),
        border: Border.all(
          color: MuuvaColores.borde,
          width: MuuvaMedidas.borde,
        ),
      ),
      child: Row(
        children: [
          if (f != null)
            CuadroMarca(
              sigla: f.sigla,
              numero: f.animal.numero,
              tono: tonoMarcaDe(f.calculado.categoria),
            )
          else if (icono case final i?)
            Icon(i, color: MuuvaColores.primario),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              titulo,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: MuuvaTexto.cuerpo.copyWith(
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          IconButton(
            tooltip: TextosAnotar.quitar,
            onPressed: onQuitar,
            icon: const Icon(
              LucideIcons.x,
              color: MuuvaColores.textoSecundario,
            ),
          ),
        ],
      ),
    );
  }
}

/// "¿Cuándo?": Hoy, Ayer u Otro día (calendario, nunca después de hoy).
class _CuandoElegir extends StatelessWidget {
  const _CuandoElegir({required this.datos});

  final _Datos datos;

  @override
  Widget build(BuildContext context) {
    final e = datos.estado;
    final otro = e._otroDia;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _Pregunta(TextosAnotar.cuando),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ChipMuuva(
              texto: Cuando.hoy.texto,
              activo: e._cuando == Cuando.hoy,
              onTap: () => e._cambiar(() => e._cuando = Cuando.hoy),
            ),
            ChipMuuva(
              texto: Cuando.ayer.texto,
              activo: e._cuando == Cuando.ayer,
              onTap: () => e._cambiar(() => e._cuando = Cuando.ayer),
            ),
            ChipMuuva(
              texto: e._cuando == Cuando.otroDia && otro != null
                  ? fechaCorta(otro, hoy: e._fecha)
                  : Cuando.otroDia.texto,
              activo: e._cuando == Cuando.otroDia,
              desplegable: true,
              onTap: e._elegirOtroDia,
            ),
          ],
        ),
      ],
    );
  }
}

class _Pregunta extends StatelessWidget {
  const _Pregunta(this.texto, {this.error});

  final String texto;
  final String? error;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(texto, style: MuuvaTexto.etiqueta),
        if (error case final e?) ...[const SizedBox(height: 2), _TextoError(e)],
      ],
    );
  }
}

class _TextoError extends StatelessWidget {
  const _TextoError(this.texto);

  final String texto;

  @override
  Widget build(BuildContext context) {
    return Text(
      texto,
      style: MuuvaTexto.detalle.copyWith(
        color: Estado.problema.tinta,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}

/// Opciones grandes de a dos (Macho / Hembra, Preñada / Vacía, causas).
class _Opciones<T> extends StatelessWidget {
  const _Opciones({
    required this.opciones,
    required this.elegida,
    required this.alElegir,
    this.columnas = 2,
  });

  final List<(T, String)> opciones;
  final T? elegida;
  final ValueChanged<T> alElegir;
  final int columnas;

  /// Ancho de la palabra más larga, con la letra que se ve.
  double _palabraMasLarga(BuildContext context) {
    final estilo = DefaultTextStyle.of(context).style.merge(_Opcion.letra);
    var ancho = 0.0;
    for (final palabra in opciones.expand((o) => o.$2.split(' '))) {
      final medida = TextPainter(
        text: TextSpan(text: palabra, style: estilo),
        textDirection: TextDirection.ltr,
        textScaler: MediaQuery.textScalerOf(context),
      )..layout();
      ancho = math.max(ancho, medida.width);
      medida.dispose();
    }
    return ancho;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        const espacio = 12.0;
        // Con letra grande en un celular angosto, una debajo de otra si
        // alguna palabra no entra entera ("Enfermedad").
        final entra =
            _palabraMasLarga(context) + _Opcion.bordes <=
            (c.maxWidth - espacio * (this.columnas - 1)) / this.columnas;
        final columnas = entra ? this.columnas : 1;
        final ancho = (c.maxWidth - espacio * (columnas - 1)) / columnas;
        return Wrap(
          spacing: espacio,
          runSpacing: 10,
          children: [
            for (final (valor, texto) in opciones)
              SizedBox(
                width: ancho,
                child: _Opcion(
                  texto: texto,
                  elegida: valor == elegida,
                  onTap: () => alElegir(valor),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _Opcion extends StatelessWidget {
  const _Opcion({
    required this.texto,
    required this.elegida,
    required this.onTap,
  });

  final String texto;
  final bool elegida;
  final VoidCallback onTap;

  static const double _aire = 10;

  /// Lo que el botón ocupa a los costados del texto.
  static const double bordes = 2 * (_aire + MuuvaMedidas.borde) + 1;

  static final TextStyle letra = MuuvaTexto.cuerpo.copyWith(
    fontSize: 18,
    fontWeight: FontWeight.w800,
  );

  @override
  Widget build(BuildContext context) {
    final tinta = elegida ? MuuvaColores.primario : MuuvaColores.etiqueta;
    return Presionable(
      onTap: onTap,
      seleccionado: elegida,
      etiqueta: texto,
      child: Container(
        constraints: const BoxConstraints(minHeight: 54),
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: _aire, vertical: 6),
        decoration: BoxDecoration(
          color: elegida
              ? MuuvaColores.seleccionFondo
              : MuuvaColores.superficie,
          borderRadius: BorderRadius.circular(MuuvaMedidas.radioBoton),
          border: Border.all(
            color: elegida ? MuuvaColores.primario : MuuvaColores.borde,
            width: MuuvaMedidas.borde,
          ),
        ),
        child: Text(
          texto,
          textAlign: TextAlign.center,
          style: letra.copyWith(color: tinta),
        ),
      ),
    );
  }
}

/// Dos campos lado a lado en computadora; uno abajo del otro en celular.
class _DosColumnas extends StatelessWidget {
  const _DosColumnas({required this.hijos, required this.juntos});

  final List<Widget> hijos;
  final bool juntos;

  @override
  Widget build(BuildContext context) {
    if (hijos.length == 1) return hijos.single;
    if (!juntos) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < hijos.length; i++) ...[
            if (i > 0) const SizedBox(height: 16),
            hijos[i],
          ],
        ],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < hijos.length; i++) ...[
          if (i > 0) const SizedBox(width: 14),
          Expanded(child: hijos[i]),
        ],
      ],
    );
  }
}

class _CampoKilos extends StatelessWidget {
  const _CampoKilos({
    required this.etiqueta,
    required this.controller,
    this.error,
    this.ayuda,
    this.obligatorio = false,
    this.onChanged,
  });

  final String etiqueta;
  final TextEditingController controller;
  final String? error;
  final String? ayuda;
  final bool obligatorio;
  final VoidCallback? onChanged;

  @override
  Widget build(BuildContext context) {
    return Campo(
      etiqueta: etiqueta,
      obligatorio: obligatorio,
      pista: TextosAnotar.pistaPeso,
      controller: controller,
      teclado: const TextInputType.numberWithOptions(decimal: true),
      formateadores: [
        FilteringTextInputFormatter.allow(RegExp('[0-9.,]')),
        LengthLimitingTextInputFormatter(7),
      ],
      error: error,
      ayuda: ayuda,
      onChanged: onChanged == null ? null : (_) => onChanged!(),
      alFinal: Padding(
        padding: const EdgeInsets.only(right: 14, left: 6),
        child: Center(
          widthFactor: 1,
          child: Text(
            TextosAnotar.kg,
            style: MuuvaTexto.cuerpo.copyWith(
              color: MuuvaColores.textoTerciario,
            ),
          ),
        ),
      ),
    );
  }
}

class _CampoPlata extends StatelessWidget {
  const _CampoPlata({
    required this.etiqueta,
    required this.controller,
    this.error,
  });

  final String etiqueta;
  final TextEditingController controller;
  final String? error;

  @override
  Widget build(BuildContext context) {
    return Campo(
      etiqueta: etiqueta,
      pista: TextosAnotar.pistaPrecio,
      controller: controller,
      teclado: const TextInputType.numberWithOptions(decimal: true),
      formateadores: [
        FilteringTextInputFormatter.allow(RegExp('[0-9.,]')),
        LengthLimitingTextInputFormatter(14),
      ],
      error: error,
    );
  }
}

class _CampoDias extends StatelessWidget {
  const _CampoDias({required this.datos});

  final _Datos datos;

  @override
  Widget build(BuildContext context) {
    return Campo(
      etiqueta: TextosAnotar.retiro,
      pista: TextosAnotar.pistaRetiro,
      controller: datos.estado._retiro,
      teclado: TextInputType.number,
      formateadores: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(3),
      ],
      error: datos.errores[CampoAnotar.diasRetiro],
    );
  }
}

/// Un día que se elige en el calendario (la próxima dosis).
class _CampoDia extends StatelessWidget {
  const _CampoDia({
    required this.etiqueta,
    required this.dia,
    required this.onTap,
    this.onQuitar,
    this.error,
  });

  final String etiqueta;
  final DateTime? dia;
  final VoidCallback onTap;
  final VoidCallback? onQuitar;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final d = dia;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(etiqueta, style: MuuvaTexto.etiqueta),
        const SizedBox(height: 6),
        Presionable(
          onTap: onTap,
          etiqueta: etiqueta,
          child: Container(
            height: MuuvaMedidas.altoCampo,
            padding: const EdgeInsets.only(left: 14),
            decoration: BoxDecoration(
              color: MuuvaColores.superficie,
              borderRadius: BorderRadius.circular(MuuvaMedidas.radioCampo),
              border: Border.all(
                color: error == null
                    ? MuuvaColores.borde
                    : Estado.problema.tinta,
                width: MuuvaMedidas.borde,
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  LucideIcons.calendar,
                  size: 18,
                  color: MuuvaColores.textoSecundario,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    d == null
                        ? TextosAnotar.elegirDia
                        : '${d.day.toString().padLeft(2, '0')}/'
                              '${d.month.toString().padLeft(2, '0')}/${d.year}',
                    style: MuuvaTexto.cuerpo.copyWith(
                      color: d == null
                          ? MuuvaColores.textoTerciario
                          : MuuvaColores.texto,
                    ),
                  ),
                ),
                if (onQuitar != null)
                  IconButton(
                    tooltip: TextosAnotar.quitar,
                    onPressed: onQuitar,
                    icon: const Icon(LucideIcons.x, size: 18),
                  )
                else
                  const SizedBox(width: 14),
              ],
            ),
          ),
        ),
        if (error case final e?) ...[const SizedBox(height: 4), _TextoError(e)],
      ],
    );
  }
}

/// "Sacar foto" de la baja (opcional).
class _BotonFoto extends StatelessWidget {
  const _BotonFoto({required this.foto, required this.onTap});

  final FotoComprimida? foto;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final f = foto;
    return Presionable(
      onTap: onTap,
      etiqueta: f == null ? TextosAnotar.sacarFoto : TextosAnotar.cambiarFoto,
      child: Container(
        height: 64,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: MuuvaColores.superficie,
          borderRadius: BorderRadius.circular(MuuvaMedidas.radioBoton),
          border: Border.all(
            color: MuuvaColores.borde,
            width: MuuvaMedidas.borde,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (f != null) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.memory(
                  f.miniatura,
                  width: 44,
                  height: 44,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 12),
            ] else ...[
              const Icon(LucideIcons.camera, color: MuuvaColores.etiqueta),
              const SizedBox(width: 10),
            ],
            Text(
              f == null ? TextosAnotar.sacarFoto : TextosAnotar.cambiarFoto,
              style: MuuvaTexto.cuerpo.copyWith(fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }
}

/// Recuadro de color con un texto (el aviso de "no aparece").
class _Recuadro extends StatelessWidget {
  const _Recuadro({required this.texto, required this.estado});

  final String texto;
  final Estado estado;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: estado.fondo,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        texto,
        style: MuuvaTexto.cuerpo.copyWith(
          color: estado.tinta,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
