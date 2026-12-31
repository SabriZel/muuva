import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import '../../core/marca/muuva_colores.dart';
import '../../core/marca/muuva_medidas.dart';
import '../../core/marca/muuva_texto.dart';
import '../../core/rutas/rutas.dart';
import '../../core/widgets/widgets.dart';
import '../../data/carga/leer_archivos.dart';
import '../../data/exportar/excel_animales.dart';
import '../../data/proveedores.dart';
import '../../data/repositorios/carga_repositorio.dart';
import '../../data/repositorios/repositorio.dart';
import '../../domain/carga/informe.dart';
import '../../domain/carga/plan_carga.dart';
import '../../domain/carga/planilla.dart';
import '../../domain/carga/texto.dart';
import '../../domain/carga/toborochi.dart';
import '../../domain/domain.dart';
import '../animales/comun.dart';

abstract final class TextosImportar {
  static const volver = 'Mis animales';
  static const titulo = 'Cargar desde Excel';
  static const queTienes = '¿Qué tienes?';
  static const planilla = 'Una planilla de Excel';
  static const planillaDetalle = 'Archivo .xlsx o .csv con tus animales';
  static const toborochi = 'Una copia de Toborochi';
  static const toborochiDetalle = 'El .zip que exporta Toborochi, con fotos';
  static const bajarPlantilla = 'Bajar plantilla';
  static const plantillaDetalle =
      'Si quieres ordenar tu planilla antes, usa la plantilla: ya tiene los '
      'títulos que Muuva entiende.';
  static const nadaSeGuarda =
      'Nada se guarda hasta que toques "Cargar". Antes vas a ver todo.';
  static const leyendo = 'Leyendo el archivo…';
  static const hoja = '¿Qué hoja?';
  static const columnas = '¿Qué es cada columna?';
  static const columnasAyuda =
      'Muuva adivinó por el título. Toca una columna para cambiarla.';
  static const enTuPlanilla = 'En tu planilla';
  static const enMuuva = 'En Muuva';
  static const noCargar = 'No cargar';
  static const verVistaPrevia = 'Ver vista previa';
  static const faltaNumero =
      'Elige la columna de la Identificación de fierro (o di que no hay).';
  static const vistaPrevia = 'Vista previa';
  static const duenos = 'Dueños y siglas';
  static const duenosAyuda =
      'Cada dueño es una sigla. Toca la sigla para cambiarla.';
  static const tieneFierro = 'Tiene fierro';
  static const sinFierro = 'Sin fierro';
  static const yaEnFinca = 'ya está en la finca';
  static const paraRevisar = 'Para revisar';
  static const todas = 'Todas';
  static const corregir = 'Corregir';
  static const guardarCambio = 'Listo';
  static const cancelar = 'Cancelar';
  static const fechaAmbigua =
      'Hay fechas como 03/04/2020: se tomaron como día/mes (3 de abril).';
  static const queSeCarga = 'Lo que se va a cargar';
  static const noSeCarga = 'No se carga';
  static String desteteFinca(int meses) =>
      'La edad de destete de la finca pasa a $meses meses.';
  static String cargar(int n) =>
      n == 1 ? 'Cargar 1 animal' : 'Cargar $n animales';
  static const preparandoFotos = 'Preparando las fotos';
  static const guardando = 'Guardando todo junto…';
  static const noApagues = 'No cierres la app hasta que termine.';
  static const listo = 'Listo';
  static const comparacion = 'Muuva y Toborochi';
  static const comparacionAyuda =
      'Los números de Muuva al lado de los de Toborochi. Si no cuadran, '
      'abajo dice por qué.';
  static const verAnimales = 'Ver mis animales';
  static const bajarAfuera = 'Bajar los que quedaron afuera';
  static const otraVez = 'Cargar otro archivo';
  static const errorArchivo = 'No se pudo leer el archivo.';
  static String afuera(int n) =>
      n == 1 ? '1 quedó afuera' : '$n quedaron afuera';
  static String fila(int n) => 'Fila $n';
  static const editarIdentificacion = 'Identificación de fierro';
  static const editarSigla = 'Sigla';
}

/// Elige un archivo: devuelve su nombre y sus bytes, o `null` si no eligió.
typedef ElegirArchivo = Future<({String nombre, Uint8List bytes})?> Function(
  List<String> extensiones,
);

/// Cómo se elige el archivo (las pruebas lo cambian).
final elegirArchivoProvider = Provider<ElegirArchivo>(
  (ref) => (extensiones) async {
    final f = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: extensiones,
    );
    if (f == null) return null;
    return (nombre: f.name, bytes: await f.readAsBytes());
  },
);

final cargaRepositorioProvider = Provider<CargaRepositorio>(
  (ref) => CargaRepositorio(ref.watch(baseLocalProvider)),
);

enum _Paso { elegir, columnas, previa, cargando, listo }

class ImportarPantalla extends ConsumerStatefulWidget {
  const ImportarPantalla({super.key});

  @override
  ConsumerState<ImportarPantalla> createState() => _ImportarPantallaState();
}

class _ImportarPantallaState extends ConsumerState<ImportarPantalla> {
  final _uuid = const Uuid();
  _Paso _paso = _Paso.elegir;
  String? _error;
  bool _leyendo = false;

  // Planilla.
  Map<String, Hoja>? _hojas;
  String? _hoja;
  int _filaTitulos = 0;
  Map<int, CampoPlanilla> _columnas = {};
  List<FilaPlanilla> _filas = [];
  Map<String, String> _siglas = {};
  RevisionPlanilla? _revision;
  bool _verTodas = false;

  // Toborochi.
  CopiaToborochi? _copia;
  AjustesToborochi _ajustes = const AjustesToborochi();
  TraduccionToborochi? _traduccion;

  // Carga.
  (int, int)? _avance;
  ResultadoCarga? _resultado;
  List<FilaInforme>? _informe;
  List<FilaRevisada> _afuera = const [];

  void _cambiar(VoidCallback cb) {
    if (mounted) setState(cb);
  }

  Finca? get _finca => ref.read(fincaActivaProvider).value;
  List<Marca> get _marcas => ref.read(marcasProvider).value ?? const [];
  List<Lote> get _lotes => ref.read(lotesProvider).value ?? const [];
  List<Animal> get _animales => [
    for (final a
        in ref.read(animalesProvider).value ?? const <AnimalCalculado>[])
      a.animal,
  ];

  // --- Elegir ---

  Future<void> _elegirPlanilla() async {
    final archivo = await ref.read(elegirArchivoProvider)(['xlsx', 'csv']);
    if (archivo == null) return;
    _cambiar(() {
      _leyendo = true;
      _error = null;
    });
    try {
      final hojas = leerPlanilla(archivo.bytes, archivo.nombre);
      _cambiar(() {
        _hojas = hojas;
        _elegirHoja(hojas.keys.first);
        _paso = _Paso.columnas;
      });
    } on ArchivoIlegible catch (e) {
      _cambiar(() => _error = e.mensaje);
    } finally {
      _cambiar(() => _leyendo = false);
    }
  }

  void _elegirHoja(String nombre) {
    final hoja = _hojas![nombre]!;
    _hoja = nombre;
    _filaTitulos = filaDeTitulos(hoja);
    _columnas = adivinarColumnas(
      hoja.isEmpty ? const [] : hoja[_filaTitulos],
      hoja.length > _filaTitulos ? hoja.sublist(_filaTitulos + 1) : const [],
    );
  }

  Future<void> _elegirToborochi() async {
    final archivo = await ref.read(elegirArchivoProvider)(['zip']);
    if (archivo == null) return;
    _cambiar(() {
      _leyendo = true;
      _error = null;
    });
    try {
      final copia = leerCopiaToborochi(archivo.bytes);
      _cambiar(() {
        _copia = copia;
        _ajustes = const AjustesToborochi();
        _traducir();
        _paso = _Paso.previa;
      });
    } on ArchivoIlegible catch (e) {
      _cambiar(() => _error = e.mensaje);
    } finally {
      _cambiar(() => _leyendo = false);
    }
  }

  Future<void> _bajarPlantilla() async {
    final avisos = ScaffoldMessenger.of(context);
    try {
      await FilePicker.saveFile(
        fileName: 'Plantilla Muuva.xlsx',
        bytes: plantillaExcel(),
        mimeType:
            'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
      );
    } on Exception catch (e) {
      debugPrint('Plantilla: $e');
      avisos.showSnackBar(const SnackBar(content: Text('No se pudo bajar.')));
    }
  }

  // --- Planilla ---

  Hoja get _hojaActual => _hojas?[_hoja] ?? const [];

  void _verPrevia() {
    _cambiar(() {
      _filas = filasDeHoja(_hojaActual, _filaTitulos, _columnas);
      _siglas = {};
      _revisarPlanilla();
      _paso = _Paso.previa;
    });
  }

  void _revisarPlanilla() {
    final finca = _finca;
    if (finca == null) return;
    _revision = revisarPlanilla(
      _filas,
      fincaId: finca.id,
      hoy: ref.read(hoyProvider),
      nuevoId: _uuid.v4,
      marcasFinca: _marcas,
      lotesFinca: _lotes,
      animalesFinca: _animales,
      siglas: _siglas,
    );
  }

  void _editarFila(FilaPlanilla fila, CampoPlanilla campo, String? valor) {
    _cambiar(() {
      _filas = [
        for (final f in _filas)
          f.numero == fila.numero ? f.con(campo, valor) : f,
      ];
      _revisarPlanilla();
    });
  }

  // --- Toborochi ---

  void _traducir() {
    final finca = _finca;
    final copia = _copia;
    if (finca == null || copia == null) return;
    _traduccion = traducirToborochi(
      copia.datos,
      fincaId: finca.id,
      nuevoId: _uuid.v4,
      marcasFinca: _marcas,
      lotesFinca: _lotes,
      animalesFinca: _animales,
      ajustes: _ajustes,
    );
  }

  void _ajustar(AjustesToborochi ajustes) => _cambiar(() {
    _ajustes = ajustes;
    _traducir();
  });

  // --- Cargar ---

  Future<void> _cargar() async {
    final finca = _finca;
    final plan = _traduccion?.plan ?? _revision?.plan;
    if (finca == null || plan == null) return;
    final copia = _copia;
    final traduccion = _traduccion;
    _cambiar(() {
      _paso = _Paso.cargando;
      _avance = null;
      _error = null;
    });
    try {
      final resultado = await ref
          .read(cargaRepositorioProvider)
          .cargar(
            finca.id,
            plan,
            leerFoto: copia == null ? null : (a) async => copia.archivo(a),
            avance: (h, t) => _cambiar(() => _avance = (h, t)),
          );
      List<FilaInforme>? informe;
      if (traduccion != null) {
        final hoy = ref.read(hoyProvider);
        final ids = {for (final a in plan.animales) a.id};
        final todos = await ref
            .read(animalesRepositorioProvider)
            .verAnimales(finca.id, hoy: hoy)
            .first;
        final destete = plan.edadDesteteMeses ?? finca.edadDesteteMeses;
        informe = compararConToborochi(
          traduccion.referencia,
          [
            for (final a in todos)
              if (ids.contains(a.id)) a,
          ],
          reglas: ReglasFinca(
            edadDesteteMeses: destete,
            edadAdultoMeses: finca.edadAdultoMeses,
          ),
          nombres: traduccion.nombres,
        );
      }
      _cambiar(() {
        _resultado = resultado;
        _informe = informe;
        _afuera = [
          for (final f in _revision?.filas ?? const <FilaRevisada>[])
            if (!f.entra) f,
        ];
        _paso = _Paso.listo;
      });
    } on NoSePuedeGuardar catch (e) {
      _cambiar(() {
        _error = e.mensaje;
        _paso = _Paso.previa;
      });
    }
  }

  Future<void> _bajarAfuera() async {
    final titulos = [for (final c in _columnas.values) c.titulo];
    final filas = <List<Object>>[
      ['Fila', ...titulos, 'Revisar'],
      for (final f in _afuera)
        [
          f.fila.numero,
          for (final c in _columnas.values) f.fila.texto(c) ?? '',
          f.problemas.map((p) => p.texto).join(' '),
        ],
    ];
    await FilePicker.saveFile(
      fileName: 'Quedaron afuera.xlsx',
      bytes: excelDe(filas, hoja: 'Revisar'),
      mimeType:
          'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
    );
  }

  void _volver() {
    switch (_paso) {
      case _Paso.elegir || _Paso.listo:
        context.go(Rutas.animales);
      case _Paso.columnas:
        _cambiar(() => _paso = _Paso.elegir);
      case _Paso.previa:
        _cambiar(
          () => _paso = _copia != null && _hojas == null
              ? _Paso.elegir
              : _Paso.columnas,
        );
      case _Paso.cargando:
        break;
    }
  }

  void _empezarDeNuevo() => _cambiar(() {
    _paso = _Paso.elegir;
    _hojas = null;
    _copia = null;
    _traduccion = null;
    _revision = null;
    _resultado = null;
    _informe = null;
    _afuera = const [];
  });

  @override
  Widget build(BuildContext context) {
    final finca = ref.watch(fincaActivaProvider).value;
    // Que estén listos para revisar.
    ref
      ..watch(marcasProvider)
      ..watch(lotesProvider)
      ..watch(animalesProvider);
    final computadora = MuuvaMedidas.esComputadora(
      MediaQuery.sizeOf(context).width,
    );
    final margen = computadora
        ? MuuvaMedidas.margenComputadora
        : MuuvaMedidas.margenCelular;
    final abajo = MediaQuery.paddingOf(context).bottom;
    final contenido = switch (_paso) {
      _Paso.elegir => _Elegir(estado: this),
      _Paso.columnas => _Columnas(estado: this),
      _Paso.previa =>
        _traduccion != null && _hojas == null
            ? _PreviaToborochi(estado: this, ancha: computadora)
            : _PreviaPlanilla(estado: this, ancha: computadora),
      _Paso.cargando => _Cargando(avance: _avance),
      _Paso.listo => _Listo(estado: this, ancha: computadora),
    };
    return ArmazonMuuva(
      actual: Destino.animales,
      nombreFinca: finca?.nombre ?? 'Mi finca',
      child: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            margen,
            computadora ? 24 : 12,
            margen,
            (computadora ? 40 : 110) + abajo,
          ),
          child: Align(
            alignment: Alignment.topLeft,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: computadora ? 1040 : double.infinity,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_paso != _Paso.cargando)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Transform.translate(
                        offset: const Offset(-8, 0),
                        child: BotonVolver(
                          anterior: TextosImportar.volver,
                          onPressed: _volver,
                        ),
                      ),
                    ),
                  const SizedBox(height: 8),
                  const Text(TextosImportar.titulo, style: MuuvaTexto.titulo),
                  const SizedBox(height: 16),
                  if (_error case final error?) ...[
                    _Nota(estado: Estado.problema, texto: error),
                    const SizedBox(height: 16),
                  ],
                  contenido,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ------------------------------------------------------------------ elegir

class _Elegir extends StatelessWidget {
  const _Elegir({required this.estado});

  final _ImportarPantallaState estado;

  @override
  Widget build(BuildContext context) {
    if (estado._leyendo) {
      return const _Esperando(texto: TextosImportar.leyendo);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(TextosImportar.queTienes, style: MuuvaTexto.subtitulo),
        const SizedBox(height: 12),
        OpcionGrande(
          titulo: TextosImportar.planilla,
          subtitulo: TextosImportar.planillaDetalle,
          icono: LucideIcons.fileSpreadsheet,
          colorFondoIcono: Estado.bien.fondo,
          colorIcono: Estado.bien.tinta,
          onTap: estado._elegirPlanilla,
        ),
        const SizedBox(height: 10),
        OpcionGrande(
          titulo: TextosImportar.toborochi,
          subtitulo: TextosImportar.toborochiDetalle,
          icono: LucideIcons.folderArchive,
          colorFondoIcono: Estado.informacion.fondo,
          colorIcono: Estado.informacion.tinta,
          onTap: estado._elegirToborochi,
        ),
        const SizedBox(height: 20),
        const Text(TextosImportar.nadaSeGuarda, style: MuuvaTexto.detalle),
        const SizedBox(height: 24),
        const Text(TextosImportar.plantillaDetalle, style: MuuvaTexto.cuerpo),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerLeft,
          child: BotonSecundario(
            texto: TextosImportar.bajarPlantilla,
            icono: LucideIcons.download,
            expandido: false,
            onPressed: estado._bajarPlantilla,
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------- columnas

class _Columnas extends StatelessWidget {
  const _Columnas({required this.estado});

  final _ImportarPantallaState estado;

  @override
  Widget build(BuildContext context) {
    final hoja = estado._hojaActual;
    final titulos = hoja.isEmpty
        ? const <Object?>[]
        : hoja[estado._filaTitulos];
    final ejemplos = hoja.length > estado._filaTitulos + 1
        ? hoja.sublist(estado._filaTitulos + 1)
        : const <List<Object?>>[];
    String? ejemplo(int col) {
      for (final f in ejemplos) {
        if (col < f.length && f[col] != null) {
          final v = f[col];
          return v is DateTime ? escribirDia(v) : v.toString();
        }
      }
      return null;
    }

    final faltaNumero = !estado._columnas.containsValue(CampoPlanilla.numero);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if ((estado._hojas?.length ?? 0) > 1) ...[
          const Text(TextosImportar.hoja, style: MuuvaTexto.subtitulo),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final nombre in estado._hojas!.keys)
                ChipMuuva(
                  texto: nombre,
                  activo: nombre == estado._hoja,
                  onTap: () =>
                      estado._cambiar(() => estado._elegirHoja(nombre)),
                ),
            ],
          ),
          const SizedBox(height: 20),
        ],
        const Text(TextosImportar.columnas, style: MuuvaTexto.subtitulo),
        const SizedBox(height: 4),
        const Text(TextosImportar.columnasAyuda, style: MuuvaTexto.detalle),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: MuuvaColores.superficie,
            borderRadius: BorderRadius.circular(MuuvaMedidas.radioTarjeta),
          ),
          child: Column(
            children: [
              for (var i = 0; i < titulos.length; i++)
                if (texto(titulos[i]) != null || ejemplo(i) != null)
                  _FilaColumna(
                    titulo: texto(titulos[i]) ?? 'Columna ${i + 1}',
                    ejemplo: ejemplo(i),
                    campo: estado._columnas[i],
                    ultima: i == titulos.length - 1,
                    onTap: () async {
                      const nada = -1;
                      final elegido = await elegirOpcion<int>(
                        context,
                        titulo: texto(titulos[i]) ?? 'Columna ${i + 1}',
                        opciones: [
                          (nada, TextosImportar.noCargar),
                          for (final c in CampoPlanilla.values)
                            (c.index, c.titulo),
                        ],
                        actual: estado._columnas[i]?.index ?? nada,
                      );
                      if (elegido == null) return;
                      estado._cambiar(() {
                        if (elegido == nada) {
                          estado._columnas.remove(i);
                        } else {
                          final campo = CampoPlanilla.values[elegido];
                          estado._columnas
                            ..removeWhere((_, c) => c == campo)
                            ..[i] = campo;
                        }
                      });
                    },
                  ),
            ],
          ),
        ),
        if (faltaNumero) ...[
          const SizedBox(height: 12),
          const _Nota(
            estado: Estado.atencion,
            texto: TextosImportar.faltaNumero,
          ),
        ],
        const SizedBox(height: 20),
        BotonPrincipal(
          texto: TextosImportar.verVistaPrevia,
          onPressed: estado._columnas.isEmpty ? null : estado._verPrevia,
        ),
      ],
    );
  }
}

class _FilaColumna extends StatelessWidget {
  const _FilaColumna({
    required this.titulo,
    required this.ejemplo,
    required this.campo,
    required this.ultima,
    required this.onTap,
  });

  final String titulo;
  final String? ejemplo;
  final CampoPlanilla? campo;
  final bool ultima;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final columna = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(titulo, style: MuuvaTexto.tarjetaTitulo),
        if (ejemplo != null)
          Text(
            'Ej. $ejemplo',
            style: MuuvaTexto.detalle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
      ],
    );
    final destino = Text(
      campo?.titulo ?? TextosImportar.noCargar,
      style: MuuvaTexto.cuerpo.copyWith(
        fontWeight: FontWeight.w700,
        color: campo == null
            ? MuuvaColores.textoTerciario
            : MuuvaColores.primario,
      ),
    );
    const flecha = Icon(
      LucideIcons.arrowRight,
      size: 18,
      color: MuuvaColores.textoTerciario,
    );
    // Con letra grande no entran lado a lado: el dato va abajo.
    final apilar = MediaQuery.textScalerOf(context).scale(1) >= 1.15;
    return Presionable(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: MuuvaMedidas.altoFila),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          border: ultima
              ? null
              : const Border(bottom: BorderSide(color: MuuvaColores.separador)),
        ),
        child: Row(
          children: [
            if (apilar)
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    columna,
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        flecha,
                        const SizedBox(width: 8),
                        Expanded(child: destino),
                      ],
                    ),
                  ],
                ),
              )
            else ...[
              Expanded(child: columna),
              const SizedBox(width: 12),
              flecha,
              const SizedBox(width: 12),
              Expanded(child: destino),
            ],
            const SizedBox(width: 6),
            const Icon(
              LucideIcons.chevronDown,
              size: 18,
              color: MuuvaColores.textoSecundario,
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------- previa planilla

class _PreviaPlanilla extends StatelessWidget {
  const _PreviaPlanilla({required this.estado, required this.ancha});

  final _ImportarPantallaState estado;
  final bool ancha;

  @override
  Widget build(BuildContext context) {
    final r = estado._revision;
    if (r == null) return const SizedBox.shrink();
    final conAvisos = [
      for (final f in r.filas)
        if (f.tieneAvisos) f,
    ];
    final verTodas = estado._verTodas || conAvisos.isEmpty;
    final mostradas = verTodas ? r.filas : conAvisos;
    final campos = estado._columnas.values.toList()
      ..sort((a, b) => a.index.compareTo(b.index));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Resumen(
          datos: [
            ('Entran', '${r.entran}', Estado.bien),
            ('Quedan afuera', '${r.afuera}', Estado.problema),
            ('Para revisar', '${conAvisos.length}', Estado.atencion),
          ],
        ),
        if (r.fechaAmbigua) ...[
          const SizedBox(height: 12),
          const _Nota(
            estado: Estado.informacion,
            texto: TextosImportar.fechaAmbigua,
          ),
        ],
        if (r.duenos.isNotEmpty) ...[
          const SizedBox(height: 20),
          const Text(TextosImportar.duenos, style: MuuvaTexto.subtitulo),
          const SizedBox(height: 4),
          const Text(TextosImportar.duenosAyuda, style: MuuvaTexto.detalle),
          const SizedBox(height: 10),
          _Tarjeta(
            children: [
              for (final d in r.duenos)
                _FilaDueno(
                  nombre: d.marca.duenoNombre,
                  detalle: d.yaEnFinca
                      ? '${d.animales} animales · ${TextosImportar.yaEnFinca}'
                      : _animales(d.animales),
                  sigla: d.marca.sigla,
                  onSigla: () async {
                    final nueva = await _pedirTexto(
                      context,
                      titulo: TextosImportar.editarSigla,
                      valor: d.marca.sigla,
                    );
                    if (nueva == null || nueva.trim().isEmpty) return;
                    estado._cambiar(() {
                      estado._siglas = {
                        ...estado._siglas,
                        d.valor: nueva.trim().toUpperCase(),
                      };
                      estado._revisarPlanilla();
                    });
                  },
                ),
            ],
          ),
        ],
        const SizedBox(height: 20),
        const Text(TextosImportar.vistaPrevia, style: MuuvaTexto.subtitulo),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ChipMuuva(
              texto: '${TextosImportar.paraRevisar} (${conAvisos.length})',
              activo: !verTodas,
              onTap: conAvisos.isEmpty
                  ? null
                  : () => estado._cambiar(() => estado._verTodas = false),
            ),
            ChipMuuva(
              texto: '${TextosImportar.todas} (${r.filas.length})',
              activo: verTodas,
              onTap: () => estado._cambiar(() => estado._verTodas = true),
            ),
          ],
        ),
        const SizedBox(height: 10),
        for (final f in mostradas.take(200))
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _FilaPrevia(
              revisada: f,
              campos: campos,
              ancha: ancha,
              onEditar: (campo) async {
                final nuevo = await _pedirTexto(
                  context,
                  titulo: campo.titulo,
                  valor: f.fila.texto(campo) ?? '',
                );
                if (nuevo != null) estado._editarFila(f.fila, campo, nuevo);
              },
            ),
          ),
        if (mostradas.length > 200)
          Text(
            'Y ${mostradas.length - 200} filas más.',
            style: MuuvaTexto.detalle,
          ),
        const SizedBox(height: 12),
        BotonPrincipal(
          texto: TextosImportar.cargar(r.entran),
          tamano: TamanoBoton.grande,
          onPressed: r.entran == 0 ? null : estado._cargar,
        ),
      ],
    );
  }
}

class _FilaPrevia extends StatelessWidget {
  const _FilaPrevia({
    required this.revisada,
    required this.campos,
    required this.ancha,
    required this.onEditar,
  });

  final FilaRevisada revisada;
  final List<CampoPlanilla> campos;
  final bool ancha;
  final ValueChanged<CampoPlanilla> onEditar;

  @override
  Widget build(BuildContext context) {
    final fila = revisada.fila;
    final rojo = !revisada.entra;
    final titulo = [
      fila.texto(CampoPlanilla.sigla),
      fila.texto(CampoPlanilla.numero) ?? fila.texto(CampoPlanilla.arete),
    ].nonNulls.join(' ');
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: BoxDecoration(
        color: MuuvaColores.superficie,
        borderRadius: BorderRadius.circular(MuuvaMedidas.radioFila),
        border: Border.all(
          color: rojo
              ? Estado.problema.tinta
              : revisada.tieneAvisos
              ? Estado.atencion.tinta.withValues(alpha: 0.5)
              : MuuvaColores.borde,
          width: rojo ? 2 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(TextosImportar.fila(fila.numero), style: MuuvaTexto.detalle),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  titulo.isEmpty ? '—' : titulo,
                  style: MuuvaTexto.tarjetaTitulo,
                ),
              ),
              if (rojo)
                const Pildora(texto: 'No entra', estado: Estado.problema)
              else if (revisada.tieneAvisos)
                const Pildora(texto: 'Revisar', estado: Estado.atencion),
            ],
          ),
          for (final p in revisada.problemas)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    p.gravedad == Gravedad.rojo
                        ? LucideIcons.circleX
                        : LucideIcons.triangleAlert,
                    size: 18,
                    color: p.gravedad == Gravedad.rojo
                        ? Estado.problema.tinta
                        : Estado.atencion.tinta,
                  ),
                  const SizedBox(width: 8),
                  Expanded(child: Text(p.texto, style: MuuvaTexto.cuerpo)),
                ],
              ),
            ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final c in campos)
                _Celda(
                  etiqueta: c.titulo,
                  valor: fila.texto(c),
                  ancha: ancha,
                  onTap: () => onEditar(c),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Celda extends StatelessWidget {
  const _Celda({
    required this.etiqueta,
    required this.valor,
    required this.ancha,
    required this.onTap,
  });

  final String etiqueta;
  final String? valor;
  final bool ancha;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Presionable(
      onTap: onTap,
      etiqueta: '$etiqueta: ${valor ?? 'vacío'}. Tocar para corregir.',
      child: Container(
        constraints: BoxConstraints(
          minHeight: MuuvaMedidas.altoMinimo,
          minWidth: ancha ? 130 : 96,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: MuuvaColores.fondo,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(etiqueta, style: MuuvaTexto.minimo),
            Text(
              valor ?? '—',
              style: MuuvaTexto.cuerpo.copyWith(
                fontWeight: FontWeight.w600,
                color: valor == null
                    ? MuuvaColores.textoTerciario
                    : MuuvaColores.texto,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// --------------------------------------------------------- previa Toborochi

class _PreviaToborochi extends StatelessWidget {
  const _PreviaToborochi({required this.estado, required this.ancha});

  final _ImportarPantallaState estado;
  final bool ancha;

  @override
  Widget build(BuildContext context) {
    final t = estado._traduccion;
    if (t == null) return const SizedBox.shrink();
    final plan = t.plan;
    String fecha(DateTime? f) =>
        f == null ? '' : ' · copia del ${fechaCorta(f)}';
    final resumen = [
      ('Animales', plan.animales.length),
      ('Pesajes', plan.cuantos(TipoEvento.pesaje)),
      ('Partos', plan.cuantos(TipoEvento.parto)),
      ('Tactos', plan.cuantos(TipoEvento.prenez)),
      ('Servicios', plan.cuantos(TipoEvento.servicio)),
      ('Vacunas', plan.cuantos(TipoEvento.vacuna)),
      ('Tratamientos', plan.cuantos(TipoEvento.tratamiento)),
      ('Malparió', plan.cuantos(TipoEvento.aborto)),
      ('Ventas', plan.cuantos(TipoEvento.venta)),
      ('Bajas', plan.cuantos(TipoEvento.baja)),
      ('Notas', plan.cuantos(TipoEvento.nota)),
      ('Fotos', plan.fotos.length),
    ];
    final grupos = <TipoRevision, List<Revision>>{};
    for (final r in t.revisiones) {
      (grupos[r.tipo] ??= []).add(r);
    }

    final listaDuenos = _Tarjeta(
      children: [
        for (final d in t.duenos)
          _FilaDueno(
            nombre: d.nombre,
            detalle: [
              _animales(d.animales),
              if (d.yaEnFinca) TextosImportar.yaEnFinca,
            ].join(' · '),
            sigla: d.sigla,
            conFierro: d.conFierro,
            onFierro: d.yaEnFinca
                ? null
                : (v) => estado._ajustar(
                    estado._ajustes.conFierroDe(d.clave, tiene: v),
                  ),
            onSigla: () async {
              final nueva = await _pedirTexto(
                context,
                titulo: TextosImportar.editarSigla,
                valor: d.sigla,
              );
              if (nueva == null || nueva.trim().isEmpty) return;
              estado._ajustar(estado._ajustes.conSigla(d.clave, nueva));
            },
          ),
      ],
    );

    final revisar = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final MapEntry(key: tipo, value: lista) in grupos.entries)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _GrupoRevision(
              tipo: tipo,
              revisiones: lista,
              onCorregir:
                  tipo == TipoRevision.numeroRaro ||
                      tipo == TipoRevision.repetido ||
                      tipo == TipoRevision.faltaNumero
                  ? (r) async {
                      final clave = r.clave;
                      if (clave == null) return;
                      final nuevo = await _pedirTexto(
                        context,
                        titulo: TextosImportar.editarIdentificacion,
                        valor: estado._ajustes.numeros[clave] ?? '',
                      );
                      if (nuevo == null || nuevo.trim().isEmpty) return;
                      estado._ajustar(estado._ajustes.conNumero(clave, nuevo));
                    }
                  : null,
            ),
          ),
      ],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          '${t.finca}${fecha(t.fecha)}',
          style: MuuvaTexto.cuerpo.copyWith(
            color: MuuvaColores.textoSecundario,
          ),
        ),
        const SizedBox(height: 14),
        const Text(TextosImportar.queSeCarga, style: MuuvaTexto.subtitulo),
        const SizedBox(height: 10),
        _Cifras(cifras: resumen, columnas: ancha ? 6 : 3),
        if (plan.edadDesteteMeses case final meses?) ...[
          const SizedBox(height: 10),
          _Nota(
            estado: Estado.informacion,
            texto: TextosImportar.desteteFinca(meses),
          ),
        ],
        const SizedBox(height: 20),
        if (ancha)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 5,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      TextosImportar.duenos,
                      style: MuuvaTexto.subtitulo,
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      TextosImportar.duenosAyuda,
                      style: MuuvaTexto.detalle,
                    ),
                    const SizedBox(height: 10),
                    listaDuenos,
                    const SizedBox(height: 20),
                    _NoSeCarga(items: t.noSeCargan),
                  ],
                ),
              ),
              const SizedBox(width: 24),
              Expanded(
                flex: 6,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      '${TextosImportar.paraRevisar} (${t.revisiones.length})',
                      style: MuuvaTexto.subtitulo,
                    ),
                    const SizedBox(height: 10),
                    revisar,
                  ],
                ),
              ),
            ],
          )
        else ...[
          const Text(TextosImportar.duenos, style: MuuvaTexto.subtitulo),
          const SizedBox(height: 4),
          const Text(TextosImportar.duenosAyuda, style: MuuvaTexto.detalle),
          const SizedBox(height: 10),
          listaDuenos,
          const SizedBox(height: 20),
          Text(
            '${TextosImportar.paraRevisar} (${t.revisiones.length})',
            style: MuuvaTexto.subtitulo,
          ),
          const SizedBox(height: 10),
          revisar,
          const SizedBox(height: 10),
          _NoSeCarga(items: t.noSeCargan),
        ],
        const SizedBox(height: 20),
        BotonPrincipal(
          texto: TextosImportar.cargar(plan.animales.length),
          tamano: TamanoBoton.grande,
          onPressed: t.puedeCargar ? estado._cargar : null,
        ),
      ],
    );
  }
}

class _GrupoRevision extends StatefulWidget {
  const _GrupoRevision({
    required this.tipo,
    required this.revisiones,
    this.onCorregir,
  });

  final TipoRevision tipo;
  final List<Revision> revisiones;
  final ValueChanged<Revision>? onCorregir;

  @override
  State<_GrupoRevision> createState() => _GrupoRevisionState();
}

class _GrupoRevisionState extends State<_GrupoRevision> {
  late bool _abierto = widget.revisiones.length <= 3;

  @override
  Widget build(BuildContext context) {
    final rojo = widget.revisiones.any((r) => r.gravedad == Gravedad.rojo);
    final estado = rojo ? Estado.problema : Estado.atencion;
    return Container(
      decoration: BoxDecoration(
        color: MuuvaColores.superficie,
        borderRadius: BorderRadius.circular(MuuvaMedidas.radioTarjeta),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Presionable(
            onTap: () => setState(() => _abierto = !_abierto),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: estado.fondo,
                      borderRadius: BorderRadius.circular(
                        MuuvaMedidas.radioCuadroIcono,
                      ),
                    ),
                    child: Icon(
                      rojo ? LucideIcons.circleX : LucideIcons.triangleAlert,
                      size: 20,
                      color: estado.tinta,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      widget.tipo.titulo,
                      style: MuuvaTexto.tarjetaTitulo,
                    ),
                  ),
                  Text(
                    '${widget.revisiones.length}',
                    style: MuuvaTexto.tarjetaTitulo.copyWith(
                      color: estado.tinta,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Icon(
                    _abierto ? LucideIcons.chevronUp : LucideIcons.chevronDown,
                    size: 20,
                    color: MuuvaColores.textoSecundario,
                  ),
                ],
              ),
            ),
          ),
          if (_abierto)
            for (final r in widget.revisiones)
              Container(
                padding: const EdgeInsets.fromLTRB(16, 10, 12, 10),
                decoration: const BoxDecoration(
                  border: Border(
                    top: BorderSide(color: MuuvaColores.separador),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(child: Text(r.texto, style: MuuvaTexto.cuerpo)),
                    if (widget.onCorregir case final corregir?) ...[
                      const SizedBox(width: 8),
                      BotonTexto(
                        texto: TextosImportar.corregir,
                        onPressed: () => corregir(r),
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

class _NoSeCarga extends StatelessWidget {
  const _NoSeCarga({required this.items});

  final Map<String, int> items;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(TextosImportar.noSeCarga, style: MuuvaTexto.subtitulo),
        const SizedBox(height: 6),
        Text(
          items.entries.map((e) => '${e.key} (${e.value})').join(' · '),
          style: MuuvaTexto.detalle,
        ),
      ],
    );
  }
}

// ---------------------------------------------------------- cargando y listo

class _Cargando extends StatelessWidget {
  const _Cargando({required this.avance});

  final (int, int)? avance;

  @override
  Widget build(BuildContext context) {
    final (hechas, total) = avance ?? (0, 0);
    final fotos = total > 0 && hechas < total;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Column(
        children: [
          SizedBox(
            width: 260,
            child: LinearProgressIndicator(
              value: fotos ? hechas / total : null,
              minHeight: 8,
              borderRadius: BorderRadius.circular(4),
              color: MuuvaColores.primario,
              backgroundColor: MuuvaColores.borde,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            fotos
                ? '${TextosImportar.preparandoFotos} · $hechas de $total'
                : TextosImportar.guardando,
            style: MuuvaTexto.tarjetaTitulo,
          ),
          const SizedBox(height: 6),
          const Text(TextosImportar.noApagues, style: MuuvaTexto.detalle),
        ],
      ),
    );
  }
}

class _Listo extends StatelessWidget {
  const _Listo({required this.estado, required this.ancha});

  final _ImportarPantallaState estado;
  final bool ancha;

  @override
  Widget build(BuildContext context) {
    final r = estado._resultado!;
    final informe = estado._informe;
    final partes = [
      r.animales == 1 ? '1 animal' : '${r.animales} animales',
      if (r.eventos > 0) r.eventos == 1 ? '1 evento' : '${r.eventos} eventos',
      if (r.fotos > 0) r.fotos == 1 ? '1 foto' : '${r.fotos} fotos',
    ];
    final cargados = partes.length == 1
        ? partes.single
        : '${partes.sublist(0, partes.length - 1).join(', ')} y '
              '${partes.last}';
    final botones = [
      BotonPrincipal(
        texto: TextosImportar.verAnimales,
        expandido: !ancha,
        onPressed: () => context.go(Rutas.animales),
      ),
      if (estado._afuera.isNotEmpty)
        BotonSecundario(
          texto: TextosImportar.bajarAfuera,
          icono: LucideIcons.download,
          expandido: !ancha,
          onPressed: estado._bajarAfuera,
        ),
      BotonSecundario(
        texto: TextosImportar.otraVez,
        expandido: !ancha,
        onPressed: estado._empezarDeNuevo,
      ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Nota(
          estado: Estado.bien,
          icono: LucideIcons.circleCheck,
          texto:
              '${r.animales == 1 && partes.length == 1 ? 'Se cargó' : 'Se cargaron'} '
              '$cargados.',
        ),
        if (estado._afuera.isNotEmpty) ...[
          const SizedBox(height: 10),
          _Nota(
            estado: Estado.atencion,
            texto: '${TextosImportar.afuera(estado._afuera.length)}.',
          ),
        ],
        if (r.fotosQueNoSeLeyeron > 0) ...[
          const SizedBox(height: 10),
          _Nota(
            estado: Estado.atencion,
            texto:
                '${r.fotosQueNoSeLeyeron} fotos no se pudieron leer y no se '
                'cargaron.',
          ),
        ],
        if (r.montosSinGuardar > 0) ...[
          const SizedBox(height: 10),
          _Nota(
            estado: Estado.atencion,
            texto:
                'Los montos de ${r.montosSinGuardar} ventas no se guardaron: '
                'solo el dueño anota plata.',
          ),
        ],
        if (informe != null) ...[
          const SizedBox(height: 24),
          const Text(TextosImportar.comparacion, style: MuuvaTexto.subtitulo),
          const SizedBox(height: 4),
          const Text(
            TextosImportar.comparacionAyuda,
            style: MuuvaTexto.detalle,
          ),
          const SizedBox(height: 12),
          _Informe(filas: informe),
        ],
        const SizedBox(height: 24),
        Wrap(spacing: 12, runSpacing: 12, children: botones),
      ],
    );
  }
}

class _Informe extends StatelessWidget {
  const _Informe({required this.filas});

  final List<FilaInforme> filas;

  @override
  Widget build(BuildContext context) {
    TextStyle numero(Color color) => MuuvaTexto.tarjetaTitulo.copyWith(
      color: color,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return Container(
      decoration: BoxDecoration(
        color: MuuvaColores.superficie,
        borderRadius: BorderRadius.circular(MuuvaMedidas.radioTarjeta),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Row(
              children: [
                Expanded(child: SizedBox()),
                SizedBox(
                  width: 84,
                  child: Text(
                    'Toborochi',
                    textAlign: TextAlign.end,
                    style: MuuvaTexto.minimo,
                  ),
                ),
                SizedBox(
                  width: 64,
                  child: Text(
                    'Muuva',
                    textAlign: TextAlign.end,
                    style: MuuvaTexto.minimo,
                  ),
                ),
                SizedBox(width: 34),
              ],
            ),
          ),
          for (final f in filas)
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: MuuvaColores.separador)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(f.titulo, style: MuuvaTexto.tarjetaTitulo),
                      ),
                      SizedBox(
                        width: 84,
                        child: Text(
                          '${f.toborochi}',
                          textAlign: TextAlign.end,
                          style: numero(MuuvaColores.textoSecundario),
                        ),
                      ),
                      SizedBox(
                        width: 64,
                        child: Text(
                          '${f.muuva}',
                          textAlign: TextAlign.end,
                          style: numero(MuuvaColores.texto),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Icon(
                        f.cuadra ? LucideIcons.circleCheck : LucideIcons.info,
                        size: 22,
                        color: f.cuadra
                            ? Estado.bien.tinta
                            : Estado.informacion.tinta,
                      ),
                    ],
                  ),
                  for (final e in f.explicaciones)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Text(e, style: MuuvaTexto.detalle),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------------ piezas

class _Esperando extends StatelessWidget {
  const _Esperando({required this.texto});

  final String texto;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 40),
    child: Column(
      children: [
        const CircularProgressIndicator(color: MuuvaColores.primario),
        const SizedBox(height: 16),
        Text(texto, style: MuuvaTexto.cuerpo),
      ],
    ),
  );
}

class _Nota extends StatelessWidget {
  const _Nota({required this.estado, required this.texto, this.icono});

  final Estado estado;
  final String texto;
  final IconData? icono;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    decoration: BoxDecoration(
      color: estado.fondo,
      borderRadius: BorderRadius.circular(MuuvaMedidas.radioFila),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icono ??
              switch (estado) {
                Estado.problema => LucideIcons.circleX,
                Estado.atencion => LucideIcons.triangleAlert,
                _ => LucideIcons.info,
              },
          size: 20,
          color: estado.tinta,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            texto,
            style: MuuvaTexto.cuerpo.copyWith(color: estado.tintaFuerte),
          ),
        ),
      ],
    ),
  );
}

class _Tarjeta extends StatelessWidget {
  const _Tarjeta({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: MuuvaColores.superficie,
      borderRadius: BorderRadius.circular(MuuvaMedidas.radioTarjeta),
    ),
    child: Column(
      children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0) const Divider(height: 1, color: MuuvaColores.separador),
          children[i],
        ],
      ],
    ),
  );
}

class _FilaDueno extends StatelessWidget {
  const _FilaDueno({
    required this.nombre,
    required this.detalle,
    required this.sigla,
    required this.onSigla,
    this.conFierro,
    this.onFierro,
  });

  final String nombre;
  final String detalle;
  final String sigla;
  final VoidCallback onSigla;
  final bool? conFierro;
  final ValueChanged<bool>? onFierro;

  @override
  Widget build(BuildContext context) {
    final fierro = conFierro;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
      child: Row(
        children: [
          Presionable(
            onTap: onSigla,
            etiqueta: 'Sigla $sigla. Tocar para cambiarla.',
            child: Container(
              constraints: const BoxConstraints(minWidth: 52, minHeight: 44),
              padding: const EdgeInsets.symmetric(horizontal: 10),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: MuuvaColores.seleccionFondo,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: MuuvaColores.primario, width: 1.5),
              ),
              child: Text(
                sigla,
                style: MuuvaTexto.tarjetaTitulo.copyWith(
                  color: MuuvaColores.primario,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(nombre, style: MuuvaTexto.tarjetaTitulo),
                Text(detalle, style: MuuvaTexto.detalle),
              ],
            ),
          ),
          if (fierro != null) ...[
            Text(
              fierro ? TextosImportar.tieneFierro : TextosImportar.sinFierro,
              style: MuuvaTexto.detalle,
            ),
            const SizedBox(width: 6),
            Switch(
              value: fierro,
              onChanged: onFierro,
              activeThumbColor: MuuvaColores.superficie,
              activeTrackColor: MuuvaColores.primario,
            ),
          ],
        ],
      ),
    );
  }
}

class _Resumen extends StatelessWidget {
  const _Resumen({required this.datos});

  final List<(String, String, Estado)> datos;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      for (var i = 0; i < datos.length; i++) ...[
        if (i > 0) const SizedBox(width: 10),
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: datos[i].$3.fondo,
              borderRadius: BorderRadius.circular(MuuvaMedidas.radioFila),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  datos[i].$2,
                  style: MuuvaTexto.numeroGrande.copyWith(
                    color: datos[i].$3.tintaFuerte,
                    fontSize: 26,
                  ),
                ),
                Text(
                  datos[i].$1,
                  style: MuuvaTexto.detalle.copyWith(color: datos[i].$3.tinta),
                ),
              ],
            ),
          ),
        ),
      ],
    ],
  );
}

class _Cifras extends StatelessWidget {
  const _Cifras({required this.cifras, required this.columnas});

  final List<(String, int)> cifras;
  final int columnas;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      const espacio = 8.0;
      final ancho = (c.maxWidth - espacio * (columnas - 1)) / columnas;
      return Wrap(
        spacing: espacio,
        runSpacing: espacio,
        children: [
          for (final (nombre, n) in cifras)
            Container(
              width: ancho,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: MuuvaColores.superficie,
                borderRadius: BorderRadius.circular(MuuvaMedidas.radioFila),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$n',
                    style: MuuvaTexto.tarjetaTitulo.copyWith(
                      fontSize: 22,
                      color: n == 0
                          ? MuuvaColores.textoTerciario
                          : MuuvaColores.texto,
                    ),
                  ),
                  Text(
                    nombre,
                    style: MuuvaTexto.detalle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
        ],
      );
    },
  );
}

/// Pide un texto en un diálogo; `null` si se cancela.
Future<String?> _pedirTexto(
  BuildContext context, {
  required String titulo,
  required String valor,
}) => showDialog<String>(
  context: context,
  builder: (context) => _DialogoTexto(titulo: titulo, valor: valor),
);

class _DialogoTexto extends StatefulWidget {
  const _DialogoTexto({required this.titulo, required this.valor});

  final String titulo;
  final String valor;

  @override
  State<_DialogoTexto> createState() => _DialogoTextoState();
}

class _DialogoTextoState extends State<_DialogoTexto> {
  late final _controller = TextEditingController(text: widget.valor);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    backgroundColor: MuuvaColores.fondo,
    title: Text(widget.titulo, style: MuuvaTexto.subtitulo),
    content: Campo(
      controller: _controller,
      autofocus: true,
      accionTeclado: TextInputAction.done,
      alEnviar: (v) => Navigator.of(context).pop(v),
    ),
    actions: [
      BotonTexto(
        texto: TextosImportar.cancelar,
        onPressed: () => Navigator.of(context).pop(),
      ),
      BotonPrincipal(
        texto: TextosImportar.guardarCambio,
        expandido: false,
        tamano: TamanoBoton.compacto,
        onPressed: () => Navigator.of(context).pop(_controller.text),
      ),
    ],
  );
}

String _animales(int n) => n == 1 ? '1 animal' : '$n animales';
