import '../modelos/animal.dart';
import '../modelos/fecha.dart';

/// Tipos de evento de la fase 1. [otro] guarda los de fases siguientes
/// (lluvia, ración, gasto…) sin perderlos.
enum TipoEvento {
  parto,
  destete,
  servicio,
  prenez,
  vacuna,
  tratamiento,
  pesaje,
  movimiento,
  castracion,
  reproductor,
  compra,
  venta,
  baja,
  aparecio,

  /// Malparió: la preñez se perdió.
  aborto,

  /// Una nota en la historia del animal.
  nota,
  anulacion,
  otro;

  /// El tipo de [codigo]; [otro] si no es de la fase 1.
  static TipoEvento desdeCodigo(String codigo) => values.firstWhere(
    (t) => t != otro && t.name == codigo,
    orElse: () => otro,
  );

  /// Compra y venta llevan un monto en `eventos_plata`.
  bool get llevaPlata => this == compra || this == venta;
}

/// Monta natural o inseminación a tiempo fijo.
enum FormaServicio { monta, iatf }

/// Resultado del tacto.
enum ResultadoPrenez {
  prenada('prenada'),
  vacia('vacia');

  const ResultadoPrenez(this.codigo);
  final String codigo;
}

/// Por qué un animal sale de la finca sin venderse.
enum CausaBaja {
  enfermedad,
  parto,
  noAparece('no_aparece'),
  accidente,
  robo,
  otra;

  const CausaBaja([this._codigo]);
  final String? _codigo;

  /// Valor guardado en la base.
  String get codigo => _codigo ?? name;

  /// La causa de [codigo]; [otra] si no se conoce.
  static CausaBaja desdeCodigo(String codigo) =>
      values.firstWhere((c) => c.codigo == codigo, orElse: () => otra);
}

/// Los datos de un evento según su tipo (columna `datos` de `eventos`).
sealed class DatosEvento {
  const DatosEvento();

  TipoEvento get tipo;

  /// Código de tipo que se guarda en la columna `tipo`.
  String get codigoTipo => tipo.name;

  /// Lo que va en la columna `datos` (sin valores vacíos).
  Map<String, Object?> aJson();

  /// Lee los datos de un evento de tipo [codigo]. Lanza [FormatException] si
  /// falta un dato obligatorio.
  static DatosEvento desdeJson(String codigo, Map<String, Object?> j) {
    final l = _Lector(codigo, j);
    return switch (TipoEvento.desdeCodigo(codigo)) {
      TipoEvento.parto => DatosParto(
        criaId: l.texto('cria_id'),
        sexo: switch (l.texto('sexo')) {
          final s? => Sexo.desdeCodigo(s),
          null => null,
        },
        pesoNacer: l.numero('peso_nacer'),
        nacioVivo: l.siNo('nacio_vivo') ?? true,
      ),
      TipoEvento.destete => DatosDestete(peso: l.numero('peso')),
      TipoEvento.servicio => DatosServicio(
        forma: switch (l.texto('forma')) {
          'monta' => FormaServicio.monta,
          'iatf' => FormaServicio.iatf,
          _ => null,
        },
        toroId: l.texto('toro_id'),
        pajuela: l.texto('pajuela'),
      ),
      TipoEvento.prenez => DatosPrenez(
        resultado: switch (l.requerido(l.texto, 'resultado')) {
          'prenada' => ResultadoPrenez.prenada,
          'vacia' => ResultadoPrenez.vacia,
          final r => throw FormatException('Resultado de tacto raro: $r'),
        },
        meses: l.numero('meses'),
        reviso: l.texto('reviso'),
      ),
      TipoEvento.vacuna => DatosVacuna(
        producto: l.requerido(l.texto, 'producto'),
        dosis: l.texto('dosis'),
        proxima: l.dia('proxima'),
        diasRetiro: l.numero('dias_retiro')?.round(),
      ),
      TipoEvento.tratamiento => DatosTratamiento(
        problema: l.texto('problema'),
        producto: l.texto('producto'),
        dosis: l.texto('dosis'),
        diasRetiro: l.numero('dias_retiro')?.round(),
      ),
      TipoEvento.pesaje => DatosPesaje(kg: l.requerido(l.numero, 'kg')),
      TipoEvento.movimiento => DatosMovimiento(
        loteNuevoId: l.requerido(l.texto, 'lote_nuevo_id'),
      ),
      TipoEvento.castracion => const DatosCastracion(),
      TipoEvento.reproductor => const DatosReproductor(),
      TipoEvento.compra => DatosCompra(
        vendedor: l.texto('vendedor'),
        kg: l.numero('kg'),
      ),
      TipoEvento.venta => DatosVenta(
        comprador: l.texto('comprador'),
        kg: l.numero('kg'),
      ),
      TipoEvento.baja => DatosBaja(
        causa: CausaBaja.desdeCodigo(l.requerido(l.texto, 'causa')),
        nota: l.texto('nota'),
        fotoPath: l.texto('foto_path'),
        lat: l.numero('lat'),
        lng: l.numero('lng'),
      ),
      TipoEvento.aparecio => const DatosAparecio(),
      TipoEvento.aborto => DatosAborto(nota: l.texto('nota')),
      TipoEvento.nota => DatosNota(texto: l.requerido(l.texto, 'texto')),
      TipoEvento.anulacion => DatosAnulacion(motivo: l.texto('motivo')),
      TipoEvento.otro => DatosOtro(codigo, Map.unmodifiable(j)),
    };
  }
}

/// Parto. `animal_id` es la madre; la cría se crea en `animales`.
final class DatosParto extends DatosEvento {
  const DatosParto({
    this.criaId,
    this.sexo,
    this.pesoNacer,
    this.nacioVivo = true,
  });

  final String? criaId;
  final Sexo? sexo;
  final double? pesoNacer;
  final bool nacioVivo;

  @override
  TipoEvento get tipo => TipoEvento.parto;

  @override
  Map<String, Object?> aJson() => _sinVacios({
    'cria_id': criaId,
    'sexo': sexo?.codigo,
    'peso_nacer': pesoNacer,
    'nacio_vivo': nacioVivo,
  });
}

/// Destete. `animal_id` es el ternero.
final class DatosDestete extends DatosEvento {
  const DatosDestete({this.peso});

  final double? peso;

  @override
  TipoEvento get tipo => TipoEvento.destete;

  @override
  Map<String, Object?> aJson() => _sinVacios({'peso': peso});
}

/// Servicio (monta o IATF). Fecha base del parto.
final class DatosServicio extends DatosEvento {
  const DatosServicio({this.forma, this.toroId, this.pajuela});

  final FormaServicio? forma;
  final String? toroId;
  final String? pajuela;

  @override
  TipoEvento get tipo => TipoEvento.servicio;

  @override
  Map<String, Object?> aJson() =>
      _sinVacios({'forma': forma?.name, 'toro_id': toroId, 'pajuela': pajuela});
}

/// Tacto: preñada o vacía.
final class DatosPrenez extends DatosEvento {
  const DatosPrenez({required this.resultado, this.meses, this.reviso});

  final ResultadoPrenez resultado;

  /// Meses de preñez que estimó quien hizo el tacto.
  final double? meses;
  final String? reviso;

  @override
  TipoEvento get tipo => TipoEvento.prenez;

  @override
  Map<String, Object?> aJson() => _sinVacios({
    'resultado': resultado.codigo,
    'meses': meses,
    'reviso': reviso,
  });
}

/// Vacuna. [proxima] alimenta los avisos.
final class DatosVacuna extends DatosEvento {
  const DatosVacuna({
    required this.producto,
    this.dosis,
    this.proxima,
    this.diasRetiro,
  });

  final String producto;
  final String? dosis;
  final DateTime? proxima;

  /// Días sin vender ni ordeñar después de aplicarla.
  final int? diasRetiro;

  @override
  TipoEvento get tipo => TipoEvento.vacuna;

  @override
  Map<String, Object?> aJson() => _sinVacios({
    'producto': producto,
    'dosis': dosis,
    'proxima': proxima == null ? null : escribirDia(proxima!),
    'dias_retiro': diasRetiro,
  });
}

/// Tratamiento de un problema de salud.
final class DatosTratamiento extends DatosEvento {
  const DatosTratamiento({
    this.problema,
    this.producto,
    this.dosis,
    this.diasRetiro,
  });

  final String? problema;
  final String? producto;
  final String? dosis;

  /// Días sin vender ni ordeñar después del tratamiento.
  final int? diasRetiro;

  @override
  TipoEvento get tipo => TipoEvento.tratamiento;

  @override
  Map<String, Object?> aJson() => _sinVacios({
    'problema': problema,
    'producto': producto,
    'dosis': dosis,
    'dias_retiro': diasRetiro,
  });
}

/// Pesaje.
final class DatosPesaje extends DatosEvento {
  const DatosPesaje({required this.kg});

  final double kg;

  @override
  TipoEvento get tipo => TipoEvento.pesaje;

  @override
  Map<String, Object?> aJson() => {'kg': kg};
}

/// Cambio de lote.
final class DatosMovimiento extends DatosEvento {
  const DatosMovimiento({required this.loteNuevoId});

  final String loteNuevoId;

  @override
  TipoEvento get tipo => TipoEvento.movimiento;

  @override
  Map<String, Object?> aJson() => {'lote_nuevo_id': loteNuevoId};
}

/// Castración: el torete pasa a novillo.
final class DatosCastracion extends DatosEvento {
  const DatosCastracion();

  @override
  TipoEvento get tipo => TipoEvento.castracion;

  @override
  Map<String, Object?> aJson() => const {};
}

/// Queda como reproductor: el torete pasa a toro.
final class DatosReproductor extends DatosEvento {
  const DatosReproductor();

  @override
  TipoEvento get tipo => TipoEvento.reproductor;

  @override
  Map<String, Object?> aJson() => const {};
}

/// Compra. El monto va aparte, en `eventos_plata`.
final class DatosCompra extends DatosEvento {
  const DatosCompra({this.vendedor, this.kg});

  final String? vendedor;
  final double? kg;

  @override
  TipoEvento get tipo => TipoEvento.compra;

  @override
  Map<String, Object?> aJson() => _sinVacios({'vendedor': vendedor, 'kg': kg});
}

/// Venta. El monto va aparte, en `eventos_plata`.
final class DatosVenta extends DatosEvento {
  const DatosVenta({this.comprador, this.kg});

  final String? comprador;
  final double? kg;

  @override
  TipoEvento get tipo => TipoEvento.venta;

  @override
  Map<String, Object?> aJson() =>
      _sinVacios({'comprador': comprador, 'kg': kg});
}

/// Baja: murió, se perdió, lo robaron…
final class DatosBaja extends DatosEvento {
  const DatosBaja({
    required this.causa,
    this.nota,
    this.fotoPath,
    this.lat,
    this.lng,
  });

  final CausaBaja causa;
  final String? nota;
  final String? fotoPath;
  final double? lat;
  final double? lng;

  @override
  TipoEvento get tipo => TipoEvento.baja;

  @override
  Map<String, Object?> aJson() => _sinVacios({
    'causa': causa.codigo,
    'nota': nota,
    'foto_path': fotoPath,
    'lat': lat,
    'lng': lng,
  });
}

/// Volvió a aparecer después de un "no aparece".
final class DatosAparecio extends DatosEvento {
  const DatosAparecio();

  @override
  TipoEvento get tipo => TipoEvento.aparecio;

  @override
  Map<String, Object?> aJson() => const {};
}

/// Malparió: termina la preñez sin cría.
final class DatosAborto extends DatosEvento {
  const DatosAborto({this.nota});

  final String? nota;

  @override
  TipoEvento get tipo => TipoEvento.aborto;

  @override
  Map<String, Object?> aJson() => _sinVacios({'nota': nota});
}

/// Una nota escrita en la historia del animal.
final class DatosNota extends DatosEvento {
  const DatosNota({required this.texto});

  final String texto;

  @override
  TipoEvento get tipo => TipoEvento.nota;

  @override
  Map<String, Object?> aJson() => {'texto': texto};
}

/// Anula otro evento (el que dice `anula_id`).
final class DatosAnulacion extends DatosEvento {
  const DatosAnulacion({this.motivo});

  final String? motivo;

  @override
  TipoEvento get tipo => TipoEvento.anulacion;

  @override
  Map<String, Object?> aJson() => _sinVacios({'motivo': motivo});
}

/// Un evento de una fase siguiente: se guarda tal cual, sin interpretarlo.
final class DatosOtro extends DatosEvento {
  const DatosOtro(this.codigo, this.datos);

  final String codigo;
  final Map<String, Object?> datos;

  @override
  TipoEvento get tipo => TipoEvento.otro;

  @override
  String get codigoTipo => codigo;

  @override
  Map<String, Object?> aJson() => Map.of(datos);
}

Map<String, Object?> _sinVacios(Map<String, Object?> m) =>
    Map.fromEntries(m.entries.where((e) => e.value != null));

/// Lee valores de `datos` con tolerancia: números como texto, texto vacío
/// como si no estuviera.
class _Lector {
  const _Lector(this.tipo, this.j);

  final String tipo;
  final Map<String, Object?> j;

  String? texto(String clave) => switch (j[clave]) {
    null => null,
    final String s when s.trim().isEmpty => null,
    final String s => s.trim(),
    final Object o => o.toString(),
  };

  double? numero(String clave) => switch (j[clave]) {
    final num n => n.toDouble(),
    final String s => double.tryParse(s.trim().replaceAll(',', '.')),
    _ => null,
  };

  bool? siNo(String clave) => switch (j[clave]) {
    final bool b => b,
    'true' => true,
    'false' => false,
    _ => null,
  };

  DateTime? dia(String clave) {
    final t = texto(clave);
    return t == null ? null : leerDia(t);
  }

  T requerido<T extends Object>(T? Function(String) leer, String clave) =>
      leer(clave) ??
      (throw FormatException('Al evento "$tipo" le falta "$clave"'));
}
