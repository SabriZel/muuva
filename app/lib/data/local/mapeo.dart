/// Pasa filas de Drift a modelos de `domain/` y modelos a filas: las de Drift
/// y las del servidor (para `cola_por_subir`), con las columnas de Postgres.
library;

import 'dart:convert';

import 'package:drift/drift.dart';

import '../../domain/domain.dart';
import 'base_local.dart';

/// Columnas de control que el dominio no guarda.
class Control {
  const Control({
    required this.creadoPor,
    required this.creadoEn,
    DateTime? actualizadoEn,
  }) : actualizadoEn = actualizadoEn ?? creadoEn;

  final String creadoPor;
  final DateTime creadoEn;
  final DateTime actualizadoEn;
}

String _momento(DateTime d) => d.toUtc().toIso8601String();
String? _dia(DateTime? d) => d == null ? null : escribirDia(d);
DateTime? _leerDia(String? t) => t == null ? null : leerDia(t);

// --- Finca ------------------------------------------------------------------

Finca fincaDesdeFila(FincaGuardada f) => Finca(
  id: f.id,
  nombre: f.nombre,
  ubicacion: f.ubicacion,
  tamanoAprox: TamanoFinca.desdeCodigo(f.tamanoAprox),
  edadDesteteMeses: f.edadDesteteMeses,
  edadAdultoMeses: f.edadAdultoMeses,
  nombresCategorias: leerNombresCategorias(f.nombresCategorias),
);

FincasCompanion filaDeFinca(Finca f, Control c) => FincasCompanion.insert(
  id: f.id,
  nombre: f.nombre,
  ubicacion: Value(f.ubicacion),
  tamanoAprox: Value(f.tamanoAprox?.codigo),
  edadDesteteMeses: Value(f.edadDesteteMeses),
  edadAdultoMeses: Value(f.edadAdultoMeses),
  nombresCategorias: Value(jsonEncode(nombresParaGuardar(f.nombresCategorias))),
  creadoEn: c.creadoEn,
  creadoPor: c.creadoPor,
  actualizadoEn: c.actualizadoEn,
);

Map<String, Object?> fincaParaServidor(Finca f, Control c) => {
  'id': f.id,
  'nombre': f.nombre,
  'ubicacion': f.ubicacion,
  'tamano_aprox': f.tamanoAprox?.codigo,
  'edad_destete_meses': f.edadDesteteMeses,
  'edad_adulto_meses': f.edadAdultoMeses,
  'nombres_categorias': nombresParaGuardar(f.nombresCategorias),
  'creado_en': _momento(c.creadoEn),
  'creado_por': c.creadoPor,
  'actualizado_en': _momento(c.actualizadoEn),
};

// --- Marca y lote -------------------------------------------------------------

Marca marcaDesdeFila(MarcaGuardada m) => Marca(
  id: m.id,
  fincaId: m.fincaId,
  sigla: m.sigla,
  duenoNombre: m.duenoNombre,
  duenoUsuarioId: m.duenoUsuarioId,
  fotoPath: m.fotoPath,
  conFierro: m.conFierro,
);

MarcasCompanion filaDeMarca(Marca m, Control c) => MarcasCompanion.insert(
  id: m.id,
  fincaId: m.fincaId,
  sigla: m.sigla,
  duenoNombre: m.duenoNombre,
  duenoUsuarioId: Value(m.duenoUsuarioId),
  fotoPath: Value(m.fotoPath),
  conFierro: Value(m.conFierro),
  creadoEn: c.creadoEn,
  creadoPor: c.creadoPor,
  actualizadoEn: c.actualizadoEn,
);

Map<String, Object?> marcaParaServidor(Marca m, Control c) => {
  'id': m.id,
  'finca_id': m.fincaId,
  'sigla': m.sigla,
  'dueno_nombre': m.duenoNombre,
  'dueno_usuario_id': m.duenoUsuarioId,
  'foto_path': m.fotoPath,
  'con_fierro': m.conFierro,
  'creado_en': _momento(c.creadoEn),
  'creado_por': c.creadoPor,
  'actualizado_en': _momento(c.actualizadoEn),
};

Lote loteDesdeFila(LoteGuardado l) => Lote(
  id: l.id,
  fincaId: l.fincaId,
  nombre: l.nombre,
  activo: l.activo,
  paraQue: ParaQueLote.desdeCodigo(l.paraQue),
);

LotesCompanion filaDeLote(Lote l, Control c) => LotesCompanion.insert(
  id: l.id,
  fincaId: l.fincaId,
  nombre: l.nombre,
  activo: Value(l.activo),
  paraQue: Value(l.paraQue?.codigo),
  creadoEn: c.creadoEn,
  creadoPor: c.creadoPor,
  actualizadoEn: c.actualizadoEn,
);

Map<String, Object?> loteParaServidor(Lote l, Control c) => {
  'id': l.id,
  'finca_id': l.fincaId,
  'nombre': l.nombre,
  'activo': l.activo,
  'para_que': l.paraQue?.codigo,
  'creado_en': _momento(c.creadoEn),
  'creado_por': c.creadoPor,
  'actualizado_en': _momento(c.actualizadoEn),
};

// --- Animal -----------------------------------------------------------------------

Animal animalDesdeFila(AnimalGuardado a) => Animal(
  id: a.id,
  fincaId: a.fincaId,
  marcaId: a.marcaId,
  numero: a.numero,
  arete: a.arete,
  nombre: a.nombre,
  sexo: Sexo.desdeCodigo(a.sexo),
  raza: a.raza,
  fechaNacimiento: _leerDia(a.fechaNacimiento),
  nacimientoAproximado: a.nacimientoAproximado,
  categoriaAlRegistrar: Categoria.desdeCodigo(a.categoriaAlRegistrar),
  fechaRegistro: leerDia(a.fechaRegistro),
  madreId: a.madreId,
  padreId: a.padreId,
  padreTexto: a.padreTexto,
  loteInicialId: a.loteInicialId,
  tieneSena: a.tieneSena,
  fierroPuesto: a.fierroPuesto,
  fotoPath: a.fotoPath,
  origen: OrigenAnimal.desdeCodigo(a.origen),
);

AnimalesCompanion filaDeAnimal(Animal a, Control c) => AnimalesCompanion.insert(
  id: a.id,
  fincaId: a.fincaId,
  marcaId: a.marcaId,
  numero: Value(a.numero),
  arete: Value(a.arete),
  nombre: Value(a.nombre),
  sexo: a.sexo.codigo,
  raza: Value(a.raza),
  fechaNacimiento: Value(_dia(a.fechaNacimiento)),
  nacimientoAproximado: Value(a.nacimientoAproximado),
  categoriaAlRegistrar: a.categoriaAlRegistrar.codigo,
  fechaRegistro: escribirDia(a.fechaRegistro),
  madreId: Value(a.madreId),
  padreId: Value(a.padreId),
  padreTexto: Value(a.padreTexto),
  loteInicialId: Value(a.loteInicialId),
  tieneSena: Value(a.tieneSena),
  fierroPuesto: Value(a.fierroPuesto),
  fotoPath: Value(a.fotoPath),
  origen: a.origen.codigo,
  creadoEn: c.creadoEn,
  creadoPor: c.creadoPor,
  actualizadoEn: c.actualizadoEn,
);

Map<String, Object?> animalParaServidor(Animal a, Control c) => {
  'id': a.id,
  'finca_id': a.fincaId,
  'marca_id': a.marcaId,
  'numero': a.numero,
  'arete': a.arete,
  'nombre': a.nombre,
  'sexo': a.sexo.codigo,
  'raza': a.raza,
  'fecha_nacimiento': _dia(a.fechaNacimiento),
  'nacimiento_aproximado': a.nacimientoAproximado,
  'categoria_al_registrar': a.categoriaAlRegistrar.codigo,
  'fecha_registro': escribirDia(a.fechaRegistro),
  'madre_id': a.madreId,
  'padre_id': a.padreId,
  'padre_texto': a.padreTexto,
  'lote_inicial_id': a.loteInicialId,
  'tiene_sena': a.tieneSena,
  'fierro_puesto': a.fierroPuesto,
  'foto_path': a.fotoPath,
  'origen': a.origen.codigo,
  'creado_en': _momento(c.creadoEn),
  'creado_por': c.creadoPor,
  'actualizado_en': _momento(c.actualizadoEn),
};

/// Los campos de un animal que se pueden editar y comparar, por columna.
Map<String, Object?> camposEditables(Animal a) => {
  'numero': a.numero,
  'arete': a.arete,
  'nombre': a.nombre,
  'raza': a.raza,
  'fecha_nacimiento': _dia(a.fechaNacimiento),
  'nacimiento_aproximado': a.nacimientoAproximado,
  'madre_id': a.madreId,
  'padre_id': a.padreId,
  'padre_texto': a.padreTexto,
  'lote_inicial_id': a.loteInicialId,
  'tiene_sena': a.tieneSena,
  'fierro_puesto': a.fierroPuesto,
  'foto_path': a.fotoPath,
  'marca_id': a.marcaId,
};

// --- Eventos ------------------------------------------------------------------------

Evento eventoDesdeFila(EventoGuardado e) => Evento(
  id: e.id,
  fincaId: e.fincaId,
  fecha: leerDia(e.fecha),
  datos: DatosEvento.desdeJson(
    e.tipo,
    (jsonDecode(e.datos) as Map).cast<String, Object?>(),
  ),
  creadoPor: e.creadoPor,
  creadoEn: e.creadoEn.toUtc(),
  animalId: e.animalId,
  loteId: e.loteId,
  grupoId: e.grupoId,
  anulaId: e.anulaId,
  dispositivoId: e.dispositivoId,
  seq: e.seq,
);

EventosCompanion filaDeEvento(Evento e) => EventosCompanion.insert(
  id: e.id,
  fincaId: e.fincaId,
  tipo: e.datos.codigoTipo,
  fecha: escribirDia(e.fecha),
  animalId: Value(e.animalId),
  loteId: Value(e.loteId),
  grupoId: Value(e.grupoId),
  datos: Value(jsonEncode(e.datos.aJson())),
  anulaId: Value(e.anulaId),
  creadoPor: e.creadoPor,
  dispositivoId: Value(e.dispositivoId),
  creadoEn: e.creadoEn,
  seq: Value(e.seq),
);

/// La fila para el servidor, sin `seq` (lo pone el servidor).
Map<String, Object?> eventoParaServidor(Evento e) => e.aMapa()..remove('seq');

EventosPlataCompanion filaDePlata(EventoPlata p, Control c) =>
    EventosPlataCompanion.insert(
      eventoId: p.eventoId,
      fincaId: p.fincaId,
      montoCentavos: p.montoCentavos,
      moneda: Value(p.moneda),
      detalle: Value(p.detalle),
      creadoPor: c.creadoPor,
      creadoEn: c.creadoEn,
    );

Map<String, Object?> plataParaServidor(EventoPlata p, Control c) => {
  'evento_id': p.eventoId,
  'finca_id': p.fincaId,
  'monto_centavos': p.montoCentavos,
  'moneda': p.moneda,
  'detalle': p.detalle,
  'creado_por': c.creadoPor,
  'creado_en': _momento(c.creadoEn),
};

// --- Fotos de un animal -------------------------------------------------------

FotosAnimalCompanion filaDeFotoAnimal({
  required String id,
  required String fincaId,
  required String animalId,
  required String ruta,
  required DateTime fecha,
  required Control c,
}) => FotosAnimalCompanion.insert(
  id: id,
  fincaId: fincaId,
  animalId: animalId,
  ruta: ruta,
  fecha: escribirDia(fecha),
  creadoPor: c.creadoPor,
  creadoEn: c.creadoEn,
);

Map<String, Object?> fotoAnimalParaServidor({
  required String id,
  required String fincaId,
  required String animalId,
  required String ruta,
  required DateTime fecha,
  required Control c,
}) => {
  'id': id,
  'finca_id': fincaId,
  'animal_id': animalId,
  'ruta': ruta,
  'fecha': escribirDia(fecha),
  'creado_por': c.creadoPor,
  'creado_en': _momento(c.creadoEn),
};
