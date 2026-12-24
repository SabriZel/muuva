/// Tablas de la base del celular (Drift). Mismos nombres de tabla y de
/// columna que en el servidor (ver docs/contexto/03-datos.md), más las tablas
/// propias del celular: `cola_por_subir`, `fotos_por_subir`, `sync_estado` y
/// `yo`.
///
/// Las fechas del campo (`fecha`, `fecha_nacimiento`, `fecha_registro`) se
/// guardan como texto `2026-12-19`; los momentos (`creado_en`…), como texto
/// ISO 8601 en UTC. `datos`, `antes`, `despues` y `payload` son JSON en texto.
library;

import 'package:drift/drift.dart';

/// Columnas de control de las "cosas" editables.
mixin _Control on Table {
  DateTimeColumn get creadoEn => dateTime()();
  TextColumn get creadoPor => text()();
  DateTimeColumn get actualizadoEn => dateTime()();

  /// Lo pone el servidor; null hasta que la fila baja del servidor.
  IntColumn get seq => integer().nullable()();
}

@DataClassName('PerfilGuardado')
class Perfiles extends Table {
  TextColumn get id => text()();
  TextColumn get nombre => text().nullable()();
  TextColumn get correo => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('FincaGuardada')
class Fincas extends Table with _Control {
  TextColumn get id => text()();
  TextColumn get nombre => text()();
  TextColumn get ubicacion => text().nullable()();
  TextColumn get tamanoAprox => text().nullable()();
  IntColumn get edadDesteteMeses => integer().withDefault(const Constant(8))();
  IntColumn get edadAdultoMeses => integer().withDefault(const Constant(24))();

  /// Cómo llama la finca a cada categoría, en JSON (`{"vaquilla": "…"}`).
  TextColumn get nombresCategorias =>
      text().withDefault(const Constant('{}'))();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('UsuarioFincaGuardado')
class UsuariosFinca extends Table {
  TextColumn get fincaId => text()();
  TextColumn get usuarioId => text()();
  TextColumn get rol => text()();
  BoolColumn get puedeSanidad => boolean().withDefault(const Constant(false))();
  BoolColumn get activo => boolean().withDefault(const Constant(true))();
  DateTimeColumn get creadoEn => dateTime()();
  IntColumn get seq => integer().nullable()();

  @override
  Set<Column> get primaryKey => {fincaId, usuarioId};
}

@DataClassName('InvitacionGuardada')
class Invitaciones extends Table {
  TextColumn get id => text()();
  TextColumn get fincaId => text()();
  TextColumn get correo => text()();
  TextColumn get rol => text()();
  TextColumn get creadoPor => text()();
  DateTimeColumn get creadoEn => dateTime()();
  DateTimeColumn get aceptadaEn => dateTime().nullable()();

  /// El dueño la retiró antes de que la aceptaran.
  DateTimeColumn get anuladaEn => dateTime().nullable()();
  IntColumn get seq => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('MarcaGuardada')
class Marcas extends Table with _Control {
  TextColumn get id => text()();
  TextColumn get fincaId => text()();
  TextColumn get sigla => text()();
  TextColumn get duenoNombre => text()();
  TextColumn get duenoUsuarioId => text().nullable()();
  TextColumn get fotoPath => text().nullable()();
  BoolColumn get conFierro => boolean().withDefault(const Constant(true))();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {fincaId, sigla},
  ];
}

@DataClassName('LoteGuardado')
class Lotes extends Table with _Control {
  TextColumn get id => text()();
  TextColumn get fincaId => text()();
  TextColumn get nombre => text()();
  BoolColumn get activo => boolean().withDefault(const Constant(true))();

  /// Para qué es: cria, recria, engorde, toros, vacas_secas (opcional).
  TextColumn get paraQue => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('AnimalGuardado')
@TableIndex(name: 'animales_finca', columns: {#fincaId})
@TableIndex(name: 'animales_madre', columns: {#madreId})
class Animales extends Table with _Control {
  TextColumn get id => text()();
  TextColumn get fincaId => text()();
  TextColumn get marcaId => text()();
  TextColumn get numero => text().nullable()();
  TextColumn get arete => text().nullable()();
  TextColumn get nombre => text().nullable()();
  TextColumn get sexo => text()();
  TextColumn get raza => text().nullable()();
  TextColumn get fechaNacimiento => text().nullable()();
  BoolColumn get nacimientoAproximado =>
      boolean().withDefault(const Constant(false))();
  TextColumn get categoriaAlRegistrar => text()();
  TextColumn get fechaRegistro => text()();
  TextColumn get madreId => text().nullable()();
  TextColumn get padreId => text().nullable()();
  TextColumn get padreTexto => text().nullable()();
  TextColumn get loteInicialId => text().nullable()();
  BoolColumn get tieneSena => boolean().nullable()();
  BoolColumn get fierroPuesto => boolean().nullable()();
  TextColumn get fotoPath => text().nullable()();
  TextColumn get origen => text()();

  @override
  Set<Column> get primaryKey => {id};

  // Igual que en el servidor: marca + número no se repite (los terneros sin
  // número no chocan porque null no es igual a null).
  @override
  List<Set<Column>> get uniqueKeys => [
    {fincaId, marcaId, numero},
  ];
}

@DataClassName('EventoGuardado')
@TableIndex(name: 'eventos_finca', columns: {#fincaId})
@TableIndex(name: 'eventos_animal', columns: {#animalId, #fecha})
class Eventos extends Table {
  TextColumn get id => text()();
  TextColumn get fincaId => text()();
  TextColumn get tipo => text()();
  TextColumn get fecha => text()();
  TextColumn get animalId => text().nullable()();
  TextColumn get loteId => text().nullable()();
  TextColumn get grupoId => text().nullable()();
  TextColumn get datos => text().withDefault(const Constant('{}'))();
  TextColumn get anulaId => text().nullable()();
  TextColumn get creadoPor => text()();
  TextColumn get dispositivoId => text().nullable()();
  DateTimeColumn get creadoEn => dateTime()();
  IntColumn get seq => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('PlataGuardada')
class EventosPlata extends Table {
  TextColumn get eventoId => text()();
  TextColumn get fincaId => text()();
  IntColumn get montoCentavos => integer()();
  TextColumn get moneda => text().withDefault(const Constant('BOB'))();
  TextColumn get detalle => text().nullable()();
  TextColumn get creadoPor => text()();
  DateTimeColumn get creadoEn => dateTime()();
  IntColumn get seq => integer().nullable()();

  @override
  Set<Column> get primaryKey => {eventoId};
}

@DataClassName('CambioGuardado')
class Cambios extends Table {
  TextColumn get id => text()();
  TextColumn get fincaId => text()();
  TextColumn get tabla => text()();
  TextColumn get filaId => text()();
  TextColumn get campo => text()();
  TextColumn get antes => text().nullable()();
  TextColumn get despues => text().nullable()();
  TextColumn get creadoPor => text()();
  DateTimeColumn get creadoEn => dateTime()();
  IntColumn get seq => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

// --- Solo en el celular -------------------------------------------------------

/// Lo guardado en el celular que todavía no subió al servidor, en orden.
@DataClassName('EntradaCola')
class ColaPorSubir extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get tabla => text()();
  TextColumn get filaId => text()();

  /// 'insert' o 'update'.
  TextColumn get operacion => text()();

  /// La fila tal como va al servidor (columnas de Postgres), en JSON.
  TextColumn get payload => text()();
  IntColumn get intentos => integer().withDefault(const Constant(0))();
  TextColumn get ultimoError => text().nullable()();
  DateTimeColumn get creadoEn => dateTime()();
}

/// Las fotos de un animal (puede tener varias con el tiempo). La más nueva
/// queda además en `animales.foto_path`. No se editan ni se borran.
@DataClassName('FotoAnimalGuardada')
@TableIndex(name: 'fotos_animal_animal', columns: {#animalId})
class FotosAnimal extends Table {
  TextColumn get id => text()();
  TextColumn get fincaId => text()();
  TextColumn get animalId => text()();

  /// Ruta en el bucket `fotos`: `finca_id/animal_id/uuid.jpg`.
  TextColumn get ruta => text()();

  /// Día en que se sacó: `2026-11-03`.
  TextColumn get fecha => text()();
  TextColumn get creadoPor => text()();
  DateTimeColumn get creadoEn => dateTime()();
  IntColumn get seq => integer().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Las fotos guardadas en el celular (comprimidas), por su ruta del
/// servidor: así funciona igual en la web, donde no hay archivos.
@DataClassName('FotoLocal')
class FotosLocales extends Table {
  /// `finca_id/animal_id/uuid.jpg`, la misma que en Storage.
  TextColumn get ruta => text()();

  /// La foto de hasta 1.200 px.
  BlobColumn get bytes => blob()();

  /// La miniatura de 300 px, para las listas.
  BlobColumn get miniatura => blob()();
  DateTimeColumn get creadoEn => dateTime()();

  @override
  Set<Column> get primaryKey => {ruta};
}

@DataClassName('FotoPorSubir')
class FotosPorSubir extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get rutaLocal => text()();
  TextColumn get rutaServidor => text()();
  IntColumn get intentos => integer().withDefault(const Constant(0))();
  TextColumn get ultimoError => text().nullable()();
  DateTimeColumn get creadoEn => dateTime()();
}

/// Hasta qué `seq` se bajó cada tabla.
@DataClassName('EstadoSync')
class SyncEstado extends Table {
  TextColumn get tabla => text()();
  IntColumn get ultimoSeq => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {tabla};
}

/// Quién usa este celular y sus preferencias (una sola fila, id = 1).
@DataClassName('YoGuardado')
class Yo extends Table {
  IntColumn get id => integer().withDefault(const Constant(1))();
  TextColumn get usuarioId => text().nullable()();
  TextColumn get fincaActivaId => text().nullable()();

  /// De quién son los datos guardados en el celular (queda al cerrar la
  /// sesión). Si entra otra persona, se borran.
  TextColumn get datosDe => text().nullable()();

  /// Identifica este celular en `eventos.dispositivo_id`.
  TextColumn get dispositivoId => text()();
  BoolColumn get letraGrande => boolean().withDefault(const Constant(false))();
  BoolColumn get soloWifiFotos =>
      boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}
