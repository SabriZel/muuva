/// Filas del servidor (`snake_case`) convertidas en filas de Drift.
library;

import 'dart:convert';

import '../local/base_local.dart';

typedef Fila = Map<String, dynamic>;

DateTime _momento(Object? valor) => DateTime.parse(valor! as String).toUtc();

int? _seq(Object? valor) => (valor as num?)?.toInt();

FincaGuardada fincaDelServidor(Fila f) => FincaGuardada(
  id: f['id'] as String,
  nombre: f['nombre'] as String,
  ubicacion: f['ubicacion'] as String?,
  tamanoAprox: f['tamano_aprox'] as String?,
  edadDesteteMeses: (f['edad_destete_meses'] as num?)?.toInt() ?? 8,
  edadAdultoMeses: (f['edad_adulto_meses'] as num?)?.toInt() ?? 24,
  nombresCategorias: _json(f['nombres_categorias']) ?? '{}',
  creadoEn: _momento(f['creado_en']),
  creadoPor: f['creado_por'] as String,
  actualizadoEn: _momento(f['actualizado_en']),
  seq: _seq(f['seq']),
);

UsuarioFincaGuardado usuarioFincaDelServidor(Fila f) => UsuarioFincaGuardado(
  fincaId: f['finca_id'] as String,
  usuarioId: f['usuario_id'] as String,
  rol: f['rol'] as String,
  puedeSanidad: f['puede_sanidad'] as bool? ?? false,
  activo: f['activo'] as bool? ?? true,
  creadoEn: _momento(f['creado_en']),
  seq: _seq(f['seq']),
);

MarcaGuardada marcaDelServidor(Fila f) => MarcaGuardada(
  id: f['id'] as String,
  fincaId: f['finca_id'] as String,
  sigla: f['sigla'] as String,
  duenoNombre: f['dueno_nombre'] as String,
  duenoUsuarioId: f['dueno_usuario_id'] as String?,
  fotoPath: f['foto_path'] as String?,
  conFierro: f['con_fierro'] as bool? ?? true,
  creadoEn: _momento(f['creado_en']),
  creadoPor: f['creado_por'] as String,
  actualizadoEn: _momento(f['actualizado_en']),
  seq: _seq(f['seq']),
);

LoteGuardado loteDelServidor(Fila f) => LoteGuardado(
  id: f['id'] as String,
  fincaId: f['finca_id'] as String,
  nombre: f['nombre'] as String,
  activo: f['activo'] as bool? ?? true,
  paraQue: f['para_que'] as String?,
  creadoEn: _momento(f['creado_en']),
  creadoPor: f['creado_por'] as String,
  actualizadoEn: _momento(f['actualizado_en']),
  seq: _seq(f['seq']),
);

DateTime? _momentoONulo(Object? valor) =>
    valor == null ? null : _momento(valor);

/// JSON del servidor (`jsonb`) como texto para Drift.
String? _json(Object? valor) => valor == null ? null : jsonEncode(valor);

PerfilGuardado perfilDelServidor(Fila f) => PerfilGuardado(
  id: f['id'] as String,
  nombre: f['nombre'] as String?,
  correo: f['correo'] as String?,
);

InvitacionGuardada invitacionDelServidor(Fila f) => InvitacionGuardada(
  id: f['id'] as String,
  fincaId: f['finca_id'] as String,
  correo: f['correo'] as String,
  rol: f['rol'] as String,
  creadoPor: f['creado_por'] as String,
  creadoEn: _momento(f['creado_en']),
  aceptadaEn: _momentoONulo(f['aceptada_en']),
  anuladaEn: _momentoONulo(f['anulada_en']),
  seq: _seq(f['seq']),
);

AnimalGuardado animalDelServidor(Fila f) => AnimalGuardado(
  id: f['id'] as String,
  fincaId: f['finca_id'] as String,
  marcaId: f['marca_id'] as String,
  numero: f['numero'] as String?,
  arete: f['arete'] as String?,
  nombre: f['nombre'] as String?,
  sexo: f['sexo'] as String,
  raza: f['raza'] as String?,
  fechaNacimiento: f['fecha_nacimiento'] as String?,
  nacimientoAproximado: f['nacimiento_aproximado'] as bool? ?? false,
  categoriaAlRegistrar: f['categoria_al_registrar'] as String,
  fechaRegistro: f['fecha_registro'] as String,
  madreId: f['madre_id'] as String?,
  padreId: f['padre_id'] as String?,
  padreTexto: f['padre_texto'] as String?,
  loteInicialId: f['lote_inicial_id'] as String?,
  tieneSena: f['tiene_sena'] as bool?,
  fierroPuesto: f['fierro_puesto'] as bool?,
  fotoPath: f['foto_path'] as String?,
  origen: f['origen'] as String,
  creadoEn: _momento(f['creado_en']),
  creadoPor: f['creado_por'] as String,
  actualizadoEn: _momento(f['actualizado_en']),
  seq: _seq(f['seq']),
);

EventoGuardado eventoDelServidor(Fila f) => EventoGuardado(
  id: f['id'] as String,
  fincaId: f['finca_id'] as String,
  tipo: f['tipo'] as String,
  fecha: f['fecha'] as String,
  animalId: f['animal_id'] as String?,
  loteId: f['lote_id'] as String?,
  grupoId: f['grupo_id'] as String?,
  datos: _json(f['datos']) ?? '{}',
  anulaId: f['anula_id'] as String?,
  creadoPor: f['creado_por'] as String,
  dispositivoId: f['dispositivo_id'] as String?,
  creadoEn: _momento(f['creado_en']),
  seq: _seq(f['seq']),
);

PlataGuardada plataDelServidor(Fila f) => PlataGuardada(
  eventoId: f['evento_id'] as String,
  fincaId: f['finca_id'] as String,
  montoCentavos: (f['monto_centavos'] as num).toInt(),
  moneda: f['moneda'] as String? ?? 'BOB',
  detalle: f['detalle'] as String?,
  creadoPor: f['creado_por'] as String,
  creadoEn: _momento(f['creado_en']),
  seq: _seq(f['seq']),
);

CambioGuardado cambioDelServidor(Fila f) => CambioGuardado(
  id: f['id'] as String,
  fincaId: f['finca_id'] as String,
  tabla: f['tabla'] as String,
  filaId: f['fila_id'] as String,
  campo: f['campo'] as String,
  antes: _json(f['antes']),
  despues: _json(f['despues']),
  creadoPor: f['creado_por'] as String,
  creadoEn: _momento(f['creado_en']),
  seq: _seq(f['seq']),
);

FotoAnimalGuardada fotoAnimalDelServidor(Fila f) => FotoAnimalGuardada(
  id: f['id'] as String,
  fincaId: f['finca_id'] as String,
  animalId: f['animal_id'] as String,
  ruta: f['ruta'] as String,
  fecha: f['fecha'] as String,
  creadoPor: f['creado_por'] as String,
  creadoEn: _momento(f['creado_en']),
  seq: _seq(f['seq']),
);
