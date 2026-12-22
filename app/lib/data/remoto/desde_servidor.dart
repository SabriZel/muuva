/// Filas del servidor (`snake_case`) convertidas en filas de Drift.
library;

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
  creadoEn: _momento(f['creado_en']),
  creadoPor: f['creado_por'] as String,
  actualizadoEn: _momento(f['actualizado_en']),
  seq: _seq(f['seq']),
);
