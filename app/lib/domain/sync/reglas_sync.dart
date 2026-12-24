/// Reglas de la sincronización (`06-sin-senal.md`): en qué orden sube la
/// cola, cuánto se espera para reintentar, desde dónde se baja, qué cambio
/// gana y qué ve la persona en el estado de guardado.
library;

/// Orden de las tablas en cada tanda, para no romper llaves foráneas.
const ordenDeTablas = [
  'fincas',
  'marcas',
  'lotes',
  'animales',
  'fotos_animal',
  'eventos',
  'eventos_plata',
  'cambios',
];

/// Tablas que solo se agregan: se suben ignorando duplicados (el servidor
/// no deja editarlas). Las demás se suben con upsert que actualiza.
const tablasSoloAgregar = {
  'eventos',
  'eventos_plata',
  'cambios',
  'fotos_animal',
};

/// Tablas que se editan: gana el `actualizado_en` más nuevo.
const tablasEditables = {'fincas', 'marcas', 'lotes', 'animales'};

/// La columna que identifica la fila en el servidor.
String columnaId(String tabla) => tabla == 'eventos_plata' ? 'evento_id' : 'id';

/// Cuántas entradas de la cola sube cada tanda.
const tamanoTanda = 50;

/// Cuántas filas baja cada pedido.
const tamanoPagina = 500;

/// Cuánto antes del último `seq` visto se vuelve a pedir: una transacción
/// lenta del servidor puede confirmar un `seq` menor después.
const margenSeq = 1000;

/// Desde qué `seq` (sin incluirlo) se pide lo nuevo.
int desdeSeq(int ultimoVisto) =>
    ultimoVisto > margenSeq ? ultimoVisto - margenSeq : 0;

/// Espera antes del reintento número [fallos] (1 = el primero) cuando falla
/// la red: 5 s, 30 s, 2 min y después cada 10 min.
Duration esperaReintento(int fallos) => switch (fallos) {
  <= 1 => const Duration(seconds: 5),
  2 => const Duration(seconds: 30),
  3 => const Duration(minutes: 2),
  _ => const Duration(minutes: 10),
};

/// Cada cuánto se sincroniza con la app abierta.
const cadaCuanto = Duration(minutes: 2);

/// Si al bajar una fila editable del servidor hay que guardarla: no, si la
/// copia del celular es más nueva (todavía no subió su cambio).
bool ganaElServidor({DateTime? local, required DateTime servidor}) =>
    local == null || !servidor.isBefore(local);

// ------------------------------------------------------------------ tandas

/// Una entrada de la cola por subir.
class EntradaParaSubir {
  const EntradaParaSubir({
    required this.id,
    required this.tabla,
    required this.filaId,
    required this.payload,
  });

  /// Orden de creación en la cola.
  final int id;
  final String tabla;
  final String filaId;

  /// La fila tal como va al servidor.
  final Map<String, Object?> payload;
}

/// Las filas de una tabla que suben juntas.
class GrupoParaSubir {
  const GrupoParaSubir({
    required this.tabla,
    required this.filas,
    required this.entradas,
  });

  final String tabla;

  /// Una fila por id (si una cosa se editó dos veces, va la última).
  final List<Map<String, Object?>> filas;

  /// Las entradas de la cola de cada fila de [filas], en el mismo orden:
  /// se borran cuando su fila sube.
  final List<List<int>> entradas;

  bool get soloAgregar => tablasSoloAgregar.contains(tabla);
}

/// Arma los grupos de una tanda: por tabla en [ordenDeTablas] (las que no
/// están, al final, por nombre), cada fila una sola vez con su última
/// versión, y dentro de cada tabla en orden de creación.
List<GrupoParaSubir> armarGrupos(List<EntradaParaSubir> tanda) {
  int lugar(String tabla) {
    final i = ordenDeTablas.indexOf(tabla);
    return i < 0 ? ordenDeTablas.length : i;
  }

  final porTabla = <String, List<EntradaParaSubir>>{};
  for (final e in [...tanda]..sort((a, b) => a.id.compareTo(b.id))) {
    (porTabla[e.tabla] ??= []).add(e);
  }
  final tablas = porTabla.keys.toList()
    ..sort((a, b) {
      final c = lugar(a).compareTo(lugar(b));
      return c != 0 ? c : a.compareTo(b);
    });

  return [
    for (final tabla in tablas)
      () {
        // Cada fila en el lugar de su primera entrada, con la última versión.
        final orden = <String>[];
        final ultima = <String, Map<String, Object?>>{};
        final entradas = <String, List<int>>{};
        for (final e in porTabla[tabla]!) {
          if (!ultima.containsKey(e.filaId)) orden.add(e.filaId);
          ultima[e.filaId] = e.payload;
          (entradas[e.filaId] ??= []).add(e.id);
        }
        return GrupoParaSubir(
          tabla: tabla,
          filas: [for (final id in orden) ultima[id]!],
          entradas: [for (final id in orden) entradas[id]!],
        );
      }(),
  ];
}

// ----------------------------------------------------------------- errores

/// Lo que dice la persona cuando el servidor no acepta una fila, según el
/// código de Postgres ([codigo]) y la tabla.
String mensajeDeRechazo(String? codigo, String tabla) {
  final cosa = switch (tabla) {
    'animales' => 'este animal',
    'eventos' || 'eventos_plata' => 'esto',
    'fincas' => 'la finca',
    'marcas' => 'este dueño',
    'lotes' => 'este lote',
    'fotos_animal' => 'esta foto',
    _ => 'esto',
  };
  return switch (codigo) {
    '23505' when tabla == 'animales' => mensajeAnimalRepetido,
    '23505' => 'Ya estaba cargado en el servidor.',
    '42501' => 'No tienes permiso para anotar $cosa en esta finca.',
    '23503' =>
      'Falta algo que $cosa necesita (por ejemplo, el animal no '
          'subió).',
    final c? when c.startsWith('22') || c.startsWith('23') =>
      'El servidor no acepta un dato de $cosa.',
    _ => 'El servidor no aceptó $cosa.',
  };
}

// ------------------------------------------------------- estado de guardado

/// Lo que ve la persona sobre lo guardado en este celular.
enum SituacionGuardado {
  /// Cola vacía y con señal: "Todo guardado · sincronizado".
  todoGuardado,

  /// Hay cosas en la cola y hay señal: "Subiendo 3…".
  subiendo,

  /// Hay cosas en la cola y hay señal, pero la red falla: "No se pudo
  /// subir. Se intenta de nuevo solo."
  reintentando,

  /// Sin señal: "Sin señal: 3 guardados en el celular".
  sinSenal,

  /// Filas que el servidor no aceptó: "1 no se pudo subir · ver".
  conError,

  /// No hay servidor configurado: todo queda en el celular.
  soloCelular,
}

/// La situación y cuántas cosas cuenta.
typedef EstadoDeGuardado = ({SituacionGuardado situacion, int cuantas});

/// El servidor ya tiene un animal con la misma marca y número.
const mensajeAnimalRepetido =
    'Ya había un animal con esa identificación en la finca. Revisa si es el '
    'mismo.';

/// Si una fila rechazada es un animal con la identificación repetida: se
/// resuelve con "Es el mismo" o "Es otro".
bool esAnimalRepetido({
  required String tabla,
  required String operacion,
  required String? error,
}) =>
    tabla == 'animales' &&
    operacion == 'insert' &&
    error == mensajeAnimalRepetido;

/// El estado de guardado: primero los errores, después lo que falta subir.
EstadoDeGuardado estadoDeGuardado({
  required int porSubir,
  required int conError,
  required bool haySenal,
  bool hayServidor = true,
  bool fallaLaRed = false,
}) {
  if (!hayServidor) {
    return (situacion: SituacionGuardado.soloCelular, cuantas: porSubir);
  }
  if (conError > 0) {
    return (situacion: SituacionGuardado.conError, cuantas: conError);
  }
  if (!haySenal) {
    return (situacion: SituacionGuardado.sinSenal, cuantas: porSubir);
  }
  if (porSubir > 0 && fallaLaRed) {
    return (situacion: SituacionGuardado.reintentando, cuantas: porSubir);
  }
  if (porSubir > 0) {
    return (situacion: SituacionGuardado.subiendo, cuantas: porSubir);
  }
  return (situacion: SituacionGuardado.todoGuardado, cuantas: 0);
}

/// Qué es una fila de la cola, en palabras: "El animal 157", "Algo
/// anotado", "Un lote".
String queEsLaFila(String tabla, Map<String, Object?> fila) {
  final numero = fila['numero'];
  final nombre = fila['nombre'];
  return switch (tabla) {
    'animales' when numero is String => 'El animal $numero',
    'animales' when nombre is String => 'El animal $nombre',
    'animales' => 'Un animal',
    'fincas' when nombre is String => 'La finca $nombre',
    'fincas' => 'La finca',
    'marcas' when fila['sigla'] is String => 'La marca ${fila['sigla']}',
    'marcas' => 'Una marca',
    'lotes' when nombre is String => 'El lote $nombre',
    'lotes' => 'Un lote',
    'eventos' => 'Algo anotado',
    'eventos_plata' => 'Un monto de plata',
    'cambios' => 'Un cambio de datos',
    'fotos_animal' => 'Una foto',
    _ => 'Un dato',
  };
}
