// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'base_local.dart';

// ignore_for_file: type=lint
class $PerfilesTable extends Perfiles
    with TableInfo<$PerfilesTable, PerfilGuardado> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PerfilesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nombreMeta = const VerificationMeta('nombre');
  @override
  late final GeneratedColumn<String> nombre = GeneratedColumn<String>(
    'nombre',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _correoMeta = const VerificationMeta('correo');
  @override
  late final GeneratedColumn<String> correo = GeneratedColumn<String>(
    'correo',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, nombre, correo];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'perfiles';
  @override
  VerificationContext validateIntegrity(
    Insertable<PerfilGuardado> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('nombre')) {
      context.handle(
        _nombreMeta,
        nombre.isAcceptableOrUnknown(data['nombre']!, _nombreMeta),
      );
    }
    if (data.containsKey('correo')) {
      context.handle(
        _correoMeta,
        correo.isAcceptableOrUnknown(data['correo']!, _correoMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PerfilGuardado map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PerfilGuardado(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      nombre: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nombre'],
      ),
      correo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}correo'],
      ),
    );
  }

  @override
  $PerfilesTable createAlias(String alias) {
    return $PerfilesTable(attachedDatabase, alias);
  }
}

class PerfilGuardado extends DataClass implements Insertable<PerfilGuardado> {
  final String id;
  final String? nombre;
  final String? correo;
  const PerfilGuardado({required this.id, this.nombre, this.correo});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || nombre != null) {
      map['nombre'] = Variable<String>(nombre);
    }
    if (!nullToAbsent || correo != null) {
      map['correo'] = Variable<String>(correo);
    }
    return map;
  }

  PerfilesCompanion toCompanion(bool nullToAbsent) {
    return PerfilesCompanion(
      id: Value(id),
      nombre: nombre == null && nullToAbsent
          ? const Value.absent()
          : Value(nombre),
      correo: correo == null && nullToAbsent
          ? const Value.absent()
          : Value(correo),
    );
  }

  factory PerfilGuardado.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PerfilGuardado(
      id: serializer.fromJson<String>(json['id']),
      nombre: serializer.fromJson<String?>(json['nombre']),
      correo: serializer.fromJson<String?>(json['correo']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'nombre': serializer.toJson<String?>(nombre),
      'correo': serializer.toJson<String?>(correo),
    };
  }

  PerfilGuardado copyWith({
    String? id,
    Value<String?> nombre = const Value.absent(),
    Value<String?> correo = const Value.absent(),
  }) => PerfilGuardado(
    id: id ?? this.id,
    nombre: nombre.present ? nombre.value : this.nombre,
    correo: correo.present ? correo.value : this.correo,
  );
  PerfilGuardado copyWithCompanion(PerfilesCompanion data) {
    return PerfilGuardado(
      id: data.id.present ? data.id.value : this.id,
      nombre: data.nombre.present ? data.nombre.value : this.nombre,
      correo: data.correo.present ? data.correo.value : this.correo,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PerfilGuardado(')
          ..write('id: $id, ')
          ..write('nombre: $nombre, ')
          ..write('correo: $correo')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, nombre, correo);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PerfilGuardado &&
          other.id == this.id &&
          other.nombre == this.nombre &&
          other.correo == this.correo);
}

class PerfilesCompanion extends UpdateCompanion<PerfilGuardado> {
  final Value<String> id;
  final Value<String?> nombre;
  final Value<String?> correo;
  final Value<int> rowid;
  const PerfilesCompanion({
    this.id = const Value.absent(),
    this.nombre = const Value.absent(),
    this.correo = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PerfilesCompanion.insert({
    required String id,
    this.nombre = const Value.absent(),
    this.correo = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id);
  static Insertable<PerfilGuardado> custom({
    Expression<String>? id,
    Expression<String>? nombre,
    Expression<String>? correo,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nombre != null) 'nombre': nombre,
      if (correo != null) 'correo': correo,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PerfilesCompanion copyWith({
    Value<String>? id,
    Value<String?>? nombre,
    Value<String?>? correo,
    Value<int>? rowid,
  }) {
    return PerfilesCompanion(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      correo: correo ?? this.correo,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (nombre.present) {
      map['nombre'] = Variable<String>(nombre.value);
    }
    if (correo.present) {
      map['correo'] = Variable<String>(correo.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PerfilesCompanion(')
          ..write('id: $id, ')
          ..write('nombre: $nombre, ')
          ..write('correo: $correo, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FincasTable extends Fincas with TableInfo<$FincasTable, FincaGuardada> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FincasTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _creadoEnMeta = const VerificationMeta(
    'creadoEn',
  );
  @override
  late final GeneratedColumn<DateTime> creadoEn = GeneratedColumn<DateTime>(
    'creado_en',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _creadoPorMeta = const VerificationMeta(
    'creadoPor',
  );
  @override
  late final GeneratedColumn<String> creadoPor = GeneratedColumn<String>(
    'creado_por',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _actualizadoEnMeta = const VerificationMeta(
    'actualizadoEn',
  );
  @override
  late final GeneratedColumn<DateTime> actualizadoEn =
      GeneratedColumn<DateTime>(
        'actualizado_en',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _seqMeta = const VerificationMeta('seq');
  @override
  late final GeneratedColumn<int> seq = GeneratedColumn<int>(
    'seq',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nombreMeta = const VerificationMeta('nombre');
  @override
  late final GeneratedColumn<String> nombre = GeneratedColumn<String>(
    'nombre',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ubicacionMeta = const VerificationMeta(
    'ubicacion',
  );
  @override
  late final GeneratedColumn<String> ubicacion = GeneratedColumn<String>(
    'ubicacion',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tamanoAproxMeta = const VerificationMeta(
    'tamanoAprox',
  );
  @override
  late final GeneratedColumn<String> tamanoAprox = GeneratedColumn<String>(
    'tamano_aprox',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _edadDesteteMesesMeta = const VerificationMeta(
    'edadDesteteMeses',
  );
  @override
  late final GeneratedColumn<int> edadDesteteMeses = GeneratedColumn<int>(
    'edad_destete_meses',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(8),
  );
  static const VerificationMeta _edadAdultoMesesMeta = const VerificationMeta(
    'edadAdultoMeses',
  );
  @override
  late final GeneratedColumn<int> edadAdultoMeses = GeneratedColumn<int>(
    'edad_adulto_meses',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(24),
  );
  static const VerificationMeta _nombresCategoriasMeta = const VerificationMeta(
    'nombresCategorias',
  );
  @override
  late final GeneratedColumn<String> nombresCategorias =
      GeneratedColumn<String>(
        'nombres_categorias',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('{}'),
      );
  @override
  List<GeneratedColumn> get $columns => [
    creadoEn,
    creadoPor,
    actualizadoEn,
    seq,
    id,
    nombre,
    ubicacion,
    tamanoAprox,
    edadDesteteMeses,
    edadAdultoMeses,
    nombresCategorias,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'fincas';
  @override
  VerificationContext validateIntegrity(
    Insertable<FincaGuardada> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('creado_en')) {
      context.handle(
        _creadoEnMeta,
        creadoEn.isAcceptableOrUnknown(data['creado_en']!, _creadoEnMeta),
      );
    } else if (isInserting) {
      context.missing(_creadoEnMeta);
    }
    if (data.containsKey('creado_por')) {
      context.handle(
        _creadoPorMeta,
        creadoPor.isAcceptableOrUnknown(data['creado_por']!, _creadoPorMeta),
      );
    } else if (isInserting) {
      context.missing(_creadoPorMeta);
    }
    if (data.containsKey('actualizado_en')) {
      context.handle(
        _actualizadoEnMeta,
        actualizadoEn.isAcceptableOrUnknown(
          data['actualizado_en']!,
          _actualizadoEnMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_actualizadoEnMeta);
    }
    if (data.containsKey('seq')) {
      context.handle(
        _seqMeta,
        seq.isAcceptableOrUnknown(data['seq']!, _seqMeta),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('nombre')) {
      context.handle(
        _nombreMeta,
        nombre.isAcceptableOrUnknown(data['nombre']!, _nombreMeta),
      );
    } else if (isInserting) {
      context.missing(_nombreMeta);
    }
    if (data.containsKey('ubicacion')) {
      context.handle(
        _ubicacionMeta,
        ubicacion.isAcceptableOrUnknown(data['ubicacion']!, _ubicacionMeta),
      );
    }
    if (data.containsKey('tamano_aprox')) {
      context.handle(
        _tamanoAproxMeta,
        tamanoAprox.isAcceptableOrUnknown(
          data['tamano_aprox']!,
          _tamanoAproxMeta,
        ),
      );
    }
    if (data.containsKey('edad_destete_meses')) {
      context.handle(
        _edadDesteteMesesMeta,
        edadDesteteMeses.isAcceptableOrUnknown(
          data['edad_destete_meses']!,
          _edadDesteteMesesMeta,
        ),
      );
    }
    if (data.containsKey('edad_adulto_meses')) {
      context.handle(
        _edadAdultoMesesMeta,
        edadAdultoMeses.isAcceptableOrUnknown(
          data['edad_adulto_meses']!,
          _edadAdultoMesesMeta,
        ),
      );
    }
    if (data.containsKey('nombres_categorias')) {
      context.handle(
        _nombresCategoriasMeta,
        nombresCategorias.isAcceptableOrUnknown(
          data['nombres_categorias']!,
          _nombresCategoriasMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FincaGuardada map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FincaGuardada(
      creadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}creado_en'],
      )!,
      creadoPor: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}creado_por'],
      )!,
      actualizadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}actualizado_en'],
      )!,
      seq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seq'],
      ),
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      nombre: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nombre'],
      )!,
      ubicacion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ubicacion'],
      ),
      tamanoAprox: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tamano_aprox'],
      ),
      edadDesteteMeses: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}edad_destete_meses'],
      )!,
      edadAdultoMeses: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}edad_adulto_meses'],
      )!,
      nombresCategorias: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nombres_categorias'],
      )!,
    );
  }

  @override
  $FincasTable createAlias(String alias) {
    return $FincasTable(attachedDatabase, alias);
  }
}

class FincaGuardada extends DataClass implements Insertable<FincaGuardada> {
  final DateTime creadoEn;
  final String creadoPor;
  final DateTime actualizadoEn;

  /// Lo pone el servidor; null hasta que la fila baja del servidor.
  final int? seq;
  final String id;
  final String nombre;
  final String? ubicacion;
  final String? tamanoAprox;
  final int edadDesteteMeses;
  final int edadAdultoMeses;

  /// Cómo llama la finca a cada categoría, en JSON (`{"vaquilla": "…"}`).
  final String nombresCategorias;
  const FincaGuardada({
    required this.creadoEn,
    required this.creadoPor,
    required this.actualizadoEn,
    this.seq,
    required this.id,
    required this.nombre,
    this.ubicacion,
    this.tamanoAprox,
    required this.edadDesteteMeses,
    required this.edadAdultoMeses,
    required this.nombresCategorias,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['creado_en'] = Variable<DateTime>(creadoEn);
    map['creado_por'] = Variable<String>(creadoPor);
    map['actualizado_en'] = Variable<DateTime>(actualizadoEn);
    if (!nullToAbsent || seq != null) {
      map['seq'] = Variable<int>(seq);
    }
    map['id'] = Variable<String>(id);
    map['nombre'] = Variable<String>(nombre);
    if (!nullToAbsent || ubicacion != null) {
      map['ubicacion'] = Variable<String>(ubicacion);
    }
    if (!nullToAbsent || tamanoAprox != null) {
      map['tamano_aprox'] = Variable<String>(tamanoAprox);
    }
    map['edad_destete_meses'] = Variable<int>(edadDesteteMeses);
    map['edad_adulto_meses'] = Variable<int>(edadAdultoMeses);
    map['nombres_categorias'] = Variable<String>(nombresCategorias);
    return map;
  }

  FincasCompanion toCompanion(bool nullToAbsent) {
    return FincasCompanion(
      creadoEn: Value(creadoEn),
      creadoPor: Value(creadoPor),
      actualizadoEn: Value(actualizadoEn),
      seq: seq == null && nullToAbsent ? const Value.absent() : Value(seq),
      id: Value(id),
      nombre: Value(nombre),
      ubicacion: ubicacion == null && nullToAbsent
          ? const Value.absent()
          : Value(ubicacion),
      tamanoAprox: tamanoAprox == null && nullToAbsent
          ? const Value.absent()
          : Value(tamanoAprox),
      edadDesteteMeses: Value(edadDesteteMeses),
      edadAdultoMeses: Value(edadAdultoMeses),
      nombresCategorias: Value(nombresCategorias),
    );
  }

  factory FincaGuardada.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FincaGuardada(
      creadoEn: serializer.fromJson<DateTime>(json['creadoEn']),
      creadoPor: serializer.fromJson<String>(json['creadoPor']),
      actualizadoEn: serializer.fromJson<DateTime>(json['actualizadoEn']),
      seq: serializer.fromJson<int?>(json['seq']),
      id: serializer.fromJson<String>(json['id']),
      nombre: serializer.fromJson<String>(json['nombre']),
      ubicacion: serializer.fromJson<String?>(json['ubicacion']),
      tamanoAprox: serializer.fromJson<String?>(json['tamanoAprox']),
      edadDesteteMeses: serializer.fromJson<int>(json['edadDesteteMeses']),
      edadAdultoMeses: serializer.fromJson<int>(json['edadAdultoMeses']),
      nombresCategorias: serializer.fromJson<String>(json['nombresCategorias']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'creadoEn': serializer.toJson<DateTime>(creadoEn),
      'creadoPor': serializer.toJson<String>(creadoPor),
      'actualizadoEn': serializer.toJson<DateTime>(actualizadoEn),
      'seq': serializer.toJson<int?>(seq),
      'id': serializer.toJson<String>(id),
      'nombre': serializer.toJson<String>(nombre),
      'ubicacion': serializer.toJson<String?>(ubicacion),
      'tamanoAprox': serializer.toJson<String?>(tamanoAprox),
      'edadDesteteMeses': serializer.toJson<int>(edadDesteteMeses),
      'edadAdultoMeses': serializer.toJson<int>(edadAdultoMeses),
      'nombresCategorias': serializer.toJson<String>(nombresCategorias),
    };
  }

  FincaGuardada copyWith({
    DateTime? creadoEn,
    String? creadoPor,
    DateTime? actualizadoEn,
    Value<int?> seq = const Value.absent(),
    String? id,
    String? nombre,
    Value<String?> ubicacion = const Value.absent(),
    Value<String?> tamanoAprox = const Value.absent(),
    int? edadDesteteMeses,
    int? edadAdultoMeses,
    String? nombresCategorias,
  }) => FincaGuardada(
    creadoEn: creadoEn ?? this.creadoEn,
    creadoPor: creadoPor ?? this.creadoPor,
    actualizadoEn: actualizadoEn ?? this.actualizadoEn,
    seq: seq.present ? seq.value : this.seq,
    id: id ?? this.id,
    nombre: nombre ?? this.nombre,
    ubicacion: ubicacion.present ? ubicacion.value : this.ubicacion,
    tamanoAprox: tamanoAprox.present ? tamanoAprox.value : this.tamanoAprox,
    edadDesteteMeses: edadDesteteMeses ?? this.edadDesteteMeses,
    edadAdultoMeses: edadAdultoMeses ?? this.edadAdultoMeses,
    nombresCategorias: nombresCategorias ?? this.nombresCategorias,
  );
  FincaGuardada copyWithCompanion(FincasCompanion data) {
    return FincaGuardada(
      creadoEn: data.creadoEn.present ? data.creadoEn.value : this.creadoEn,
      creadoPor: data.creadoPor.present ? data.creadoPor.value : this.creadoPor,
      actualizadoEn: data.actualizadoEn.present
          ? data.actualizadoEn.value
          : this.actualizadoEn,
      seq: data.seq.present ? data.seq.value : this.seq,
      id: data.id.present ? data.id.value : this.id,
      nombre: data.nombre.present ? data.nombre.value : this.nombre,
      ubicacion: data.ubicacion.present ? data.ubicacion.value : this.ubicacion,
      tamanoAprox: data.tamanoAprox.present
          ? data.tamanoAprox.value
          : this.tamanoAprox,
      edadDesteteMeses: data.edadDesteteMeses.present
          ? data.edadDesteteMeses.value
          : this.edadDesteteMeses,
      edadAdultoMeses: data.edadAdultoMeses.present
          ? data.edadAdultoMeses.value
          : this.edadAdultoMeses,
      nombresCategorias: data.nombresCategorias.present
          ? data.nombresCategorias.value
          : this.nombresCategorias,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FincaGuardada(')
          ..write('creadoEn: $creadoEn, ')
          ..write('creadoPor: $creadoPor, ')
          ..write('actualizadoEn: $actualizadoEn, ')
          ..write('seq: $seq, ')
          ..write('id: $id, ')
          ..write('nombre: $nombre, ')
          ..write('ubicacion: $ubicacion, ')
          ..write('tamanoAprox: $tamanoAprox, ')
          ..write('edadDesteteMeses: $edadDesteteMeses, ')
          ..write('edadAdultoMeses: $edadAdultoMeses, ')
          ..write('nombresCategorias: $nombresCategorias')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    creadoEn,
    creadoPor,
    actualizadoEn,
    seq,
    id,
    nombre,
    ubicacion,
    tamanoAprox,
    edadDesteteMeses,
    edadAdultoMeses,
    nombresCategorias,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FincaGuardada &&
          other.creadoEn == this.creadoEn &&
          other.creadoPor == this.creadoPor &&
          other.actualizadoEn == this.actualizadoEn &&
          other.seq == this.seq &&
          other.id == this.id &&
          other.nombre == this.nombre &&
          other.ubicacion == this.ubicacion &&
          other.tamanoAprox == this.tamanoAprox &&
          other.edadDesteteMeses == this.edadDesteteMeses &&
          other.edadAdultoMeses == this.edadAdultoMeses &&
          other.nombresCategorias == this.nombresCategorias);
}

class FincasCompanion extends UpdateCompanion<FincaGuardada> {
  final Value<DateTime> creadoEn;
  final Value<String> creadoPor;
  final Value<DateTime> actualizadoEn;
  final Value<int?> seq;
  final Value<String> id;
  final Value<String> nombre;
  final Value<String?> ubicacion;
  final Value<String?> tamanoAprox;
  final Value<int> edadDesteteMeses;
  final Value<int> edadAdultoMeses;
  final Value<String> nombresCategorias;
  final Value<int> rowid;
  const FincasCompanion({
    this.creadoEn = const Value.absent(),
    this.creadoPor = const Value.absent(),
    this.actualizadoEn = const Value.absent(),
    this.seq = const Value.absent(),
    this.id = const Value.absent(),
    this.nombre = const Value.absent(),
    this.ubicacion = const Value.absent(),
    this.tamanoAprox = const Value.absent(),
    this.edadDesteteMeses = const Value.absent(),
    this.edadAdultoMeses = const Value.absent(),
    this.nombresCategorias = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FincasCompanion.insert({
    required DateTime creadoEn,
    required String creadoPor,
    required DateTime actualizadoEn,
    this.seq = const Value.absent(),
    required String id,
    required String nombre,
    this.ubicacion = const Value.absent(),
    this.tamanoAprox = const Value.absent(),
    this.edadDesteteMeses = const Value.absent(),
    this.edadAdultoMeses = const Value.absent(),
    this.nombresCategorias = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : creadoEn = Value(creadoEn),
       creadoPor = Value(creadoPor),
       actualizadoEn = Value(actualizadoEn),
       id = Value(id),
       nombre = Value(nombre);
  static Insertable<FincaGuardada> custom({
    Expression<DateTime>? creadoEn,
    Expression<String>? creadoPor,
    Expression<DateTime>? actualizadoEn,
    Expression<int>? seq,
    Expression<String>? id,
    Expression<String>? nombre,
    Expression<String>? ubicacion,
    Expression<String>? tamanoAprox,
    Expression<int>? edadDesteteMeses,
    Expression<int>? edadAdultoMeses,
    Expression<String>? nombresCategorias,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (creadoEn != null) 'creado_en': creadoEn,
      if (creadoPor != null) 'creado_por': creadoPor,
      if (actualizadoEn != null) 'actualizado_en': actualizadoEn,
      if (seq != null) 'seq': seq,
      if (id != null) 'id': id,
      if (nombre != null) 'nombre': nombre,
      if (ubicacion != null) 'ubicacion': ubicacion,
      if (tamanoAprox != null) 'tamano_aprox': tamanoAprox,
      if (edadDesteteMeses != null) 'edad_destete_meses': edadDesteteMeses,
      if (edadAdultoMeses != null) 'edad_adulto_meses': edadAdultoMeses,
      if (nombresCategorias != null) 'nombres_categorias': nombresCategorias,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FincasCompanion copyWith({
    Value<DateTime>? creadoEn,
    Value<String>? creadoPor,
    Value<DateTime>? actualizadoEn,
    Value<int?>? seq,
    Value<String>? id,
    Value<String>? nombre,
    Value<String?>? ubicacion,
    Value<String?>? tamanoAprox,
    Value<int>? edadDesteteMeses,
    Value<int>? edadAdultoMeses,
    Value<String>? nombresCategorias,
    Value<int>? rowid,
  }) {
    return FincasCompanion(
      creadoEn: creadoEn ?? this.creadoEn,
      creadoPor: creadoPor ?? this.creadoPor,
      actualizadoEn: actualizadoEn ?? this.actualizadoEn,
      seq: seq ?? this.seq,
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      ubicacion: ubicacion ?? this.ubicacion,
      tamanoAprox: tamanoAprox ?? this.tamanoAprox,
      edadDesteteMeses: edadDesteteMeses ?? this.edadDesteteMeses,
      edadAdultoMeses: edadAdultoMeses ?? this.edadAdultoMeses,
      nombresCategorias: nombresCategorias ?? this.nombresCategorias,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (creadoEn.present) {
      map['creado_en'] = Variable<DateTime>(creadoEn.value);
    }
    if (creadoPor.present) {
      map['creado_por'] = Variable<String>(creadoPor.value);
    }
    if (actualizadoEn.present) {
      map['actualizado_en'] = Variable<DateTime>(actualizadoEn.value);
    }
    if (seq.present) {
      map['seq'] = Variable<int>(seq.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (nombre.present) {
      map['nombre'] = Variable<String>(nombre.value);
    }
    if (ubicacion.present) {
      map['ubicacion'] = Variable<String>(ubicacion.value);
    }
    if (tamanoAprox.present) {
      map['tamano_aprox'] = Variable<String>(tamanoAprox.value);
    }
    if (edadDesteteMeses.present) {
      map['edad_destete_meses'] = Variable<int>(edadDesteteMeses.value);
    }
    if (edadAdultoMeses.present) {
      map['edad_adulto_meses'] = Variable<int>(edadAdultoMeses.value);
    }
    if (nombresCategorias.present) {
      map['nombres_categorias'] = Variable<String>(nombresCategorias.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FincasCompanion(')
          ..write('creadoEn: $creadoEn, ')
          ..write('creadoPor: $creadoPor, ')
          ..write('actualizadoEn: $actualizadoEn, ')
          ..write('seq: $seq, ')
          ..write('id: $id, ')
          ..write('nombre: $nombre, ')
          ..write('ubicacion: $ubicacion, ')
          ..write('tamanoAprox: $tamanoAprox, ')
          ..write('edadDesteteMeses: $edadDesteteMeses, ')
          ..write('edadAdultoMeses: $edadAdultoMeses, ')
          ..write('nombresCategorias: $nombresCategorias, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $UsuariosFincaTable extends UsuariosFinca
    with TableInfo<$UsuariosFincaTable, UsuarioFincaGuardado> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UsuariosFincaTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _fincaIdMeta = const VerificationMeta(
    'fincaId',
  );
  @override
  late final GeneratedColumn<String> fincaId = GeneratedColumn<String>(
    'finca_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _usuarioIdMeta = const VerificationMeta(
    'usuarioId',
  );
  @override
  late final GeneratedColumn<String> usuarioId = GeneratedColumn<String>(
    'usuario_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rolMeta = const VerificationMeta('rol');
  @override
  late final GeneratedColumn<String> rol = GeneratedColumn<String>(
    'rol',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _puedeSanidadMeta = const VerificationMeta(
    'puedeSanidad',
  );
  @override
  late final GeneratedColumn<bool> puedeSanidad = GeneratedColumn<bool>(
    'puede_sanidad',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("puede_sanidad" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _activoMeta = const VerificationMeta('activo');
  @override
  late final GeneratedColumn<bool> activo = GeneratedColumn<bool>(
    'activo',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("activo" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _creadoEnMeta = const VerificationMeta(
    'creadoEn',
  );
  @override
  late final GeneratedColumn<DateTime> creadoEn = GeneratedColumn<DateTime>(
    'creado_en',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _seqMeta = const VerificationMeta('seq');
  @override
  late final GeneratedColumn<int> seq = GeneratedColumn<int>(
    'seq',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    fincaId,
    usuarioId,
    rol,
    puedeSanidad,
    activo,
    creadoEn,
    seq,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'usuarios_finca';
  @override
  VerificationContext validateIntegrity(
    Insertable<UsuarioFincaGuardado> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('finca_id')) {
      context.handle(
        _fincaIdMeta,
        fincaId.isAcceptableOrUnknown(data['finca_id']!, _fincaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_fincaIdMeta);
    }
    if (data.containsKey('usuario_id')) {
      context.handle(
        _usuarioIdMeta,
        usuarioId.isAcceptableOrUnknown(data['usuario_id']!, _usuarioIdMeta),
      );
    } else if (isInserting) {
      context.missing(_usuarioIdMeta);
    }
    if (data.containsKey('rol')) {
      context.handle(
        _rolMeta,
        rol.isAcceptableOrUnknown(data['rol']!, _rolMeta),
      );
    } else if (isInserting) {
      context.missing(_rolMeta);
    }
    if (data.containsKey('puede_sanidad')) {
      context.handle(
        _puedeSanidadMeta,
        puedeSanidad.isAcceptableOrUnknown(
          data['puede_sanidad']!,
          _puedeSanidadMeta,
        ),
      );
    }
    if (data.containsKey('activo')) {
      context.handle(
        _activoMeta,
        activo.isAcceptableOrUnknown(data['activo']!, _activoMeta),
      );
    }
    if (data.containsKey('creado_en')) {
      context.handle(
        _creadoEnMeta,
        creadoEn.isAcceptableOrUnknown(data['creado_en']!, _creadoEnMeta),
      );
    } else if (isInserting) {
      context.missing(_creadoEnMeta);
    }
    if (data.containsKey('seq')) {
      context.handle(
        _seqMeta,
        seq.isAcceptableOrUnknown(data['seq']!, _seqMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {fincaId, usuarioId};
  @override
  UsuarioFincaGuardado map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UsuarioFincaGuardado(
      fincaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}finca_id'],
      )!,
      usuarioId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}usuario_id'],
      )!,
      rol: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rol'],
      )!,
      puedeSanidad: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}puede_sanidad'],
      )!,
      activo: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}activo'],
      )!,
      creadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}creado_en'],
      )!,
      seq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seq'],
      ),
    );
  }

  @override
  $UsuariosFincaTable createAlias(String alias) {
    return $UsuariosFincaTable(attachedDatabase, alias);
  }
}

class UsuarioFincaGuardado extends DataClass
    implements Insertable<UsuarioFincaGuardado> {
  final String fincaId;
  final String usuarioId;
  final String rol;
  final bool puedeSanidad;
  final bool activo;
  final DateTime creadoEn;
  final int? seq;
  const UsuarioFincaGuardado({
    required this.fincaId,
    required this.usuarioId,
    required this.rol,
    required this.puedeSanidad,
    required this.activo,
    required this.creadoEn,
    this.seq,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['finca_id'] = Variable<String>(fincaId);
    map['usuario_id'] = Variable<String>(usuarioId);
    map['rol'] = Variable<String>(rol);
    map['puede_sanidad'] = Variable<bool>(puedeSanidad);
    map['activo'] = Variable<bool>(activo);
    map['creado_en'] = Variable<DateTime>(creadoEn);
    if (!nullToAbsent || seq != null) {
      map['seq'] = Variable<int>(seq);
    }
    return map;
  }

  UsuariosFincaCompanion toCompanion(bool nullToAbsent) {
    return UsuariosFincaCompanion(
      fincaId: Value(fincaId),
      usuarioId: Value(usuarioId),
      rol: Value(rol),
      puedeSanidad: Value(puedeSanidad),
      activo: Value(activo),
      creadoEn: Value(creadoEn),
      seq: seq == null && nullToAbsent ? const Value.absent() : Value(seq),
    );
  }

  factory UsuarioFincaGuardado.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UsuarioFincaGuardado(
      fincaId: serializer.fromJson<String>(json['fincaId']),
      usuarioId: serializer.fromJson<String>(json['usuarioId']),
      rol: serializer.fromJson<String>(json['rol']),
      puedeSanidad: serializer.fromJson<bool>(json['puedeSanidad']),
      activo: serializer.fromJson<bool>(json['activo']),
      creadoEn: serializer.fromJson<DateTime>(json['creadoEn']),
      seq: serializer.fromJson<int?>(json['seq']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'fincaId': serializer.toJson<String>(fincaId),
      'usuarioId': serializer.toJson<String>(usuarioId),
      'rol': serializer.toJson<String>(rol),
      'puedeSanidad': serializer.toJson<bool>(puedeSanidad),
      'activo': serializer.toJson<bool>(activo),
      'creadoEn': serializer.toJson<DateTime>(creadoEn),
      'seq': serializer.toJson<int?>(seq),
    };
  }

  UsuarioFincaGuardado copyWith({
    String? fincaId,
    String? usuarioId,
    String? rol,
    bool? puedeSanidad,
    bool? activo,
    DateTime? creadoEn,
    Value<int?> seq = const Value.absent(),
  }) => UsuarioFincaGuardado(
    fincaId: fincaId ?? this.fincaId,
    usuarioId: usuarioId ?? this.usuarioId,
    rol: rol ?? this.rol,
    puedeSanidad: puedeSanidad ?? this.puedeSanidad,
    activo: activo ?? this.activo,
    creadoEn: creadoEn ?? this.creadoEn,
    seq: seq.present ? seq.value : this.seq,
  );
  UsuarioFincaGuardado copyWithCompanion(UsuariosFincaCompanion data) {
    return UsuarioFincaGuardado(
      fincaId: data.fincaId.present ? data.fincaId.value : this.fincaId,
      usuarioId: data.usuarioId.present ? data.usuarioId.value : this.usuarioId,
      rol: data.rol.present ? data.rol.value : this.rol,
      puedeSanidad: data.puedeSanidad.present
          ? data.puedeSanidad.value
          : this.puedeSanidad,
      activo: data.activo.present ? data.activo.value : this.activo,
      creadoEn: data.creadoEn.present ? data.creadoEn.value : this.creadoEn,
      seq: data.seq.present ? data.seq.value : this.seq,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UsuarioFincaGuardado(')
          ..write('fincaId: $fincaId, ')
          ..write('usuarioId: $usuarioId, ')
          ..write('rol: $rol, ')
          ..write('puedeSanidad: $puedeSanidad, ')
          ..write('activo: $activo, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('seq: $seq')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(fincaId, usuarioId, rol, puedeSanidad, activo, creadoEn, seq);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UsuarioFincaGuardado &&
          other.fincaId == this.fincaId &&
          other.usuarioId == this.usuarioId &&
          other.rol == this.rol &&
          other.puedeSanidad == this.puedeSanidad &&
          other.activo == this.activo &&
          other.creadoEn == this.creadoEn &&
          other.seq == this.seq);
}

class UsuariosFincaCompanion extends UpdateCompanion<UsuarioFincaGuardado> {
  final Value<String> fincaId;
  final Value<String> usuarioId;
  final Value<String> rol;
  final Value<bool> puedeSanidad;
  final Value<bool> activo;
  final Value<DateTime> creadoEn;
  final Value<int?> seq;
  final Value<int> rowid;
  const UsuariosFincaCompanion({
    this.fincaId = const Value.absent(),
    this.usuarioId = const Value.absent(),
    this.rol = const Value.absent(),
    this.puedeSanidad = const Value.absent(),
    this.activo = const Value.absent(),
    this.creadoEn = const Value.absent(),
    this.seq = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UsuariosFincaCompanion.insert({
    required String fincaId,
    required String usuarioId,
    required String rol,
    this.puedeSanidad = const Value.absent(),
    this.activo = const Value.absent(),
    required DateTime creadoEn,
    this.seq = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : fincaId = Value(fincaId),
       usuarioId = Value(usuarioId),
       rol = Value(rol),
       creadoEn = Value(creadoEn);
  static Insertable<UsuarioFincaGuardado> custom({
    Expression<String>? fincaId,
    Expression<String>? usuarioId,
    Expression<String>? rol,
    Expression<bool>? puedeSanidad,
    Expression<bool>? activo,
    Expression<DateTime>? creadoEn,
    Expression<int>? seq,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (fincaId != null) 'finca_id': fincaId,
      if (usuarioId != null) 'usuario_id': usuarioId,
      if (rol != null) 'rol': rol,
      if (puedeSanidad != null) 'puede_sanidad': puedeSanidad,
      if (activo != null) 'activo': activo,
      if (creadoEn != null) 'creado_en': creadoEn,
      if (seq != null) 'seq': seq,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UsuariosFincaCompanion copyWith({
    Value<String>? fincaId,
    Value<String>? usuarioId,
    Value<String>? rol,
    Value<bool>? puedeSanidad,
    Value<bool>? activo,
    Value<DateTime>? creadoEn,
    Value<int?>? seq,
    Value<int>? rowid,
  }) {
    return UsuariosFincaCompanion(
      fincaId: fincaId ?? this.fincaId,
      usuarioId: usuarioId ?? this.usuarioId,
      rol: rol ?? this.rol,
      puedeSanidad: puedeSanidad ?? this.puedeSanidad,
      activo: activo ?? this.activo,
      creadoEn: creadoEn ?? this.creadoEn,
      seq: seq ?? this.seq,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (fincaId.present) {
      map['finca_id'] = Variable<String>(fincaId.value);
    }
    if (usuarioId.present) {
      map['usuario_id'] = Variable<String>(usuarioId.value);
    }
    if (rol.present) {
      map['rol'] = Variable<String>(rol.value);
    }
    if (puedeSanidad.present) {
      map['puede_sanidad'] = Variable<bool>(puedeSanidad.value);
    }
    if (activo.present) {
      map['activo'] = Variable<bool>(activo.value);
    }
    if (creadoEn.present) {
      map['creado_en'] = Variable<DateTime>(creadoEn.value);
    }
    if (seq.present) {
      map['seq'] = Variable<int>(seq.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UsuariosFincaCompanion(')
          ..write('fincaId: $fincaId, ')
          ..write('usuarioId: $usuarioId, ')
          ..write('rol: $rol, ')
          ..write('puedeSanidad: $puedeSanidad, ')
          ..write('activo: $activo, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('seq: $seq, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $InvitacionesTable extends Invitaciones
    with TableInfo<$InvitacionesTable, InvitacionGuardada> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InvitacionesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fincaIdMeta = const VerificationMeta(
    'fincaId',
  );
  @override
  late final GeneratedColumn<String> fincaId = GeneratedColumn<String>(
    'finca_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _correoMeta = const VerificationMeta('correo');
  @override
  late final GeneratedColumn<String> correo = GeneratedColumn<String>(
    'correo',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rolMeta = const VerificationMeta('rol');
  @override
  late final GeneratedColumn<String> rol = GeneratedColumn<String>(
    'rol',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _creadoPorMeta = const VerificationMeta(
    'creadoPor',
  );
  @override
  late final GeneratedColumn<String> creadoPor = GeneratedColumn<String>(
    'creado_por',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _creadoEnMeta = const VerificationMeta(
    'creadoEn',
  );
  @override
  late final GeneratedColumn<DateTime> creadoEn = GeneratedColumn<DateTime>(
    'creado_en',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _aceptadaEnMeta = const VerificationMeta(
    'aceptadaEn',
  );
  @override
  late final GeneratedColumn<DateTime> aceptadaEn = GeneratedColumn<DateTime>(
    'aceptada_en',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _anuladaEnMeta = const VerificationMeta(
    'anuladaEn',
  );
  @override
  late final GeneratedColumn<DateTime> anuladaEn = GeneratedColumn<DateTime>(
    'anulada_en',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _seqMeta = const VerificationMeta('seq');
  @override
  late final GeneratedColumn<int> seq = GeneratedColumn<int>(
    'seq',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    fincaId,
    correo,
    rol,
    creadoPor,
    creadoEn,
    aceptadaEn,
    anuladaEn,
    seq,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'invitaciones';
  @override
  VerificationContext validateIntegrity(
    Insertable<InvitacionGuardada> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('finca_id')) {
      context.handle(
        _fincaIdMeta,
        fincaId.isAcceptableOrUnknown(data['finca_id']!, _fincaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_fincaIdMeta);
    }
    if (data.containsKey('correo')) {
      context.handle(
        _correoMeta,
        correo.isAcceptableOrUnknown(data['correo']!, _correoMeta),
      );
    } else if (isInserting) {
      context.missing(_correoMeta);
    }
    if (data.containsKey('rol')) {
      context.handle(
        _rolMeta,
        rol.isAcceptableOrUnknown(data['rol']!, _rolMeta),
      );
    } else if (isInserting) {
      context.missing(_rolMeta);
    }
    if (data.containsKey('creado_por')) {
      context.handle(
        _creadoPorMeta,
        creadoPor.isAcceptableOrUnknown(data['creado_por']!, _creadoPorMeta),
      );
    } else if (isInserting) {
      context.missing(_creadoPorMeta);
    }
    if (data.containsKey('creado_en')) {
      context.handle(
        _creadoEnMeta,
        creadoEn.isAcceptableOrUnknown(data['creado_en']!, _creadoEnMeta),
      );
    } else if (isInserting) {
      context.missing(_creadoEnMeta);
    }
    if (data.containsKey('aceptada_en')) {
      context.handle(
        _aceptadaEnMeta,
        aceptadaEn.isAcceptableOrUnknown(data['aceptada_en']!, _aceptadaEnMeta),
      );
    }
    if (data.containsKey('anulada_en')) {
      context.handle(
        _anuladaEnMeta,
        anuladaEn.isAcceptableOrUnknown(data['anulada_en']!, _anuladaEnMeta),
      );
    }
    if (data.containsKey('seq')) {
      context.handle(
        _seqMeta,
        seq.isAcceptableOrUnknown(data['seq']!, _seqMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  InvitacionGuardada map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return InvitacionGuardada(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      fincaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}finca_id'],
      )!,
      correo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}correo'],
      )!,
      rol: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rol'],
      )!,
      creadoPor: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}creado_por'],
      )!,
      creadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}creado_en'],
      )!,
      aceptadaEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}aceptada_en'],
      ),
      anuladaEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}anulada_en'],
      ),
      seq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seq'],
      ),
    );
  }

  @override
  $InvitacionesTable createAlias(String alias) {
    return $InvitacionesTable(attachedDatabase, alias);
  }
}

class InvitacionGuardada extends DataClass
    implements Insertable<InvitacionGuardada> {
  final String id;
  final String fincaId;
  final String correo;
  final String rol;
  final String creadoPor;
  final DateTime creadoEn;
  final DateTime? aceptadaEn;

  /// El dueño la retiró antes de que la aceptaran.
  final DateTime? anuladaEn;
  final int? seq;
  const InvitacionGuardada({
    required this.id,
    required this.fincaId,
    required this.correo,
    required this.rol,
    required this.creadoPor,
    required this.creadoEn,
    this.aceptadaEn,
    this.anuladaEn,
    this.seq,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['finca_id'] = Variable<String>(fincaId);
    map['correo'] = Variable<String>(correo);
    map['rol'] = Variable<String>(rol);
    map['creado_por'] = Variable<String>(creadoPor);
    map['creado_en'] = Variable<DateTime>(creadoEn);
    if (!nullToAbsent || aceptadaEn != null) {
      map['aceptada_en'] = Variable<DateTime>(aceptadaEn);
    }
    if (!nullToAbsent || anuladaEn != null) {
      map['anulada_en'] = Variable<DateTime>(anuladaEn);
    }
    if (!nullToAbsent || seq != null) {
      map['seq'] = Variable<int>(seq);
    }
    return map;
  }

  InvitacionesCompanion toCompanion(bool nullToAbsent) {
    return InvitacionesCompanion(
      id: Value(id),
      fincaId: Value(fincaId),
      correo: Value(correo),
      rol: Value(rol),
      creadoPor: Value(creadoPor),
      creadoEn: Value(creadoEn),
      aceptadaEn: aceptadaEn == null && nullToAbsent
          ? const Value.absent()
          : Value(aceptadaEn),
      anuladaEn: anuladaEn == null && nullToAbsent
          ? const Value.absent()
          : Value(anuladaEn),
      seq: seq == null && nullToAbsent ? const Value.absent() : Value(seq),
    );
  }

  factory InvitacionGuardada.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return InvitacionGuardada(
      id: serializer.fromJson<String>(json['id']),
      fincaId: serializer.fromJson<String>(json['fincaId']),
      correo: serializer.fromJson<String>(json['correo']),
      rol: serializer.fromJson<String>(json['rol']),
      creadoPor: serializer.fromJson<String>(json['creadoPor']),
      creadoEn: serializer.fromJson<DateTime>(json['creadoEn']),
      aceptadaEn: serializer.fromJson<DateTime?>(json['aceptadaEn']),
      anuladaEn: serializer.fromJson<DateTime?>(json['anuladaEn']),
      seq: serializer.fromJson<int?>(json['seq']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'fincaId': serializer.toJson<String>(fincaId),
      'correo': serializer.toJson<String>(correo),
      'rol': serializer.toJson<String>(rol),
      'creadoPor': serializer.toJson<String>(creadoPor),
      'creadoEn': serializer.toJson<DateTime>(creadoEn),
      'aceptadaEn': serializer.toJson<DateTime?>(aceptadaEn),
      'anuladaEn': serializer.toJson<DateTime?>(anuladaEn),
      'seq': serializer.toJson<int?>(seq),
    };
  }

  InvitacionGuardada copyWith({
    String? id,
    String? fincaId,
    String? correo,
    String? rol,
    String? creadoPor,
    DateTime? creadoEn,
    Value<DateTime?> aceptadaEn = const Value.absent(),
    Value<DateTime?> anuladaEn = const Value.absent(),
    Value<int?> seq = const Value.absent(),
  }) => InvitacionGuardada(
    id: id ?? this.id,
    fincaId: fincaId ?? this.fincaId,
    correo: correo ?? this.correo,
    rol: rol ?? this.rol,
    creadoPor: creadoPor ?? this.creadoPor,
    creadoEn: creadoEn ?? this.creadoEn,
    aceptadaEn: aceptadaEn.present ? aceptadaEn.value : this.aceptadaEn,
    anuladaEn: anuladaEn.present ? anuladaEn.value : this.anuladaEn,
    seq: seq.present ? seq.value : this.seq,
  );
  InvitacionGuardada copyWithCompanion(InvitacionesCompanion data) {
    return InvitacionGuardada(
      id: data.id.present ? data.id.value : this.id,
      fincaId: data.fincaId.present ? data.fincaId.value : this.fincaId,
      correo: data.correo.present ? data.correo.value : this.correo,
      rol: data.rol.present ? data.rol.value : this.rol,
      creadoPor: data.creadoPor.present ? data.creadoPor.value : this.creadoPor,
      creadoEn: data.creadoEn.present ? data.creadoEn.value : this.creadoEn,
      aceptadaEn: data.aceptadaEn.present
          ? data.aceptadaEn.value
          : this.aceptadaEn,
      anuladaEn: data.anuladaEn.present ? data.anuladaEn.value : this.anuladaEn,
      seq: data.seq.present ? data.seq.value : this.seq,
    );
  }

  @override
  String toString() {
    return (StringBuffer('InvitacionGuardada(')
          ..write('id: $id, ')
          ..write('fincaId: $fincaId, ')
          ..write('correo: $correo, ')
          ..write('rol: $rol, ')
          ..write('creadoPor: $creadoPor, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('aceptadaEn: $aceptadaEn, ')
          ..write('anuladaEn: $anuladaEn, ')
          ..write('seq: $seq')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    fincaId,
    correo,
    rol,
    creadoPor,
    creadoEn,
    aceptadaEn,
    anuladaEn,
    seq,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is InvitacionGuardada &&
          other.id == this.id &&
          other.fincaId == this.fincaId &&
          other.correo == this.correo &&
          other.rol == this.rol &&
          other.creadoPor == this.creadoPor &&
          other.creadoEn == this.creadoEn &&
          other.aceptadaEn == this.aceptadaEn &&
          other.anuladaEn == this.anuladaEn &&
          other.seq == this.seq);
}

class InvitacionesCompanion extends UpdateCompanion<InvitacionGuardada> {
  final Value<String> id;
  final Value<String> fincaId;
  final Value<String> correo;
  final Value<String> rol;
  final Value<String> creadoPor;
  final Value<DateTime> creadoEn;
  final Value<DateTime?> aceptadaEn;
  final Value<DateTime?> anuladaEn;
  final Value<int?> seq;
  final Value<int> rowid;
  const InvitacionesCompanion({
    this.id = const Value.absent(),
    this.fincaId = const Value.absent(),
    this.correo = const Value.absent(),
    this.rol = const Value.absent(),
    this.creadoPor = const Value.absent(),
    this.creadoEn = const Value.absent(),
    this.aceptadaEn = const Value.absent(),
    this.anuladaEn = const Value.absent(),
    this.seq = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  InvitacionesCompanion.insert({
    required String id,
    required String fincaId,
    required String correo,
    required String rol,
    required String creadoPor,
    required DateTime creadoEn,
    this.aceptadaEn = const Value.absent(),
    this.anuladaEn = const Value.absent(),
    this.seq = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       fincaId = Value(fincaId),
       correo = Value(correo),
       rol = Value(rol),
       creadoPor = Value(creadoPor),
       creadoEn = Value(creadoEn);
  static Insertable<InvitacionGuardada> custom({
    Expression<String>? id,
    Expression<String>? fincaId,
    Expression<String>? correo,
    Expression<String>? rol,
    Expression<String>? creadoPor,
    Expression<DateTime>? creadoEn,
    Expression<DateTime>? aceptadaEn,
    Expression<DateTime>? anuladaEn,
    Expression<int>? seq,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (fincaId != null) 'finca_id': fincaId,
      if (correo != null) 'correo': correo,
      if (rol != null) 'rol': rol,
      if (creadoPor != null) 'creado_por': creadoPor,
      if (creadoEn != null) 'creado_en': creadoEn,
      if (aceptadaEn != null) 'aceptada_en': aceptadaEn,
      if (anuladaEn != null) 'anulada_en': anuladaEn,
      if (seq != null) 'seq': seq,
      if (rowid != null) 'rowid': rowid,
    });
  }

  InvitacionesCompanion copyWith({
    Value<String>? id,
    Value<String>? fincaId,
    Value<String>? correo,
    Value<String>? rol,
    Value<String>? creadoPor,
    Value<DateTime>? creadoEn,
    Value<DateTime?>? aceptadaEn,
    Value<DateTime?>? anuladaEn,
    Value<int?>? seq,
    Value<int>? rowid,
  }) {
    return InvitacionesCompanion(
      id: id ?? this.id,
      fincaId: fincaId ?? this.fincaId,
      correo: correo ?? this.correo,
      rol: rol ?? this.rol,
      creadoPor: creadoPor ?? this.creadoPor,
      creadoEn: creadoEn ?? this.creadoEn,
      aceptadaEn: aceptadaEn ?? this.aceptadaEn,
      anuladaEn: anuladaEn ?? this.anuladaEn,
      seq: seq ?? this.seq,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (fincaId.present) {
      map['finca_id'] = Variable<String>(fincaId.value);
    }
    if (correo.present) {
      map['correo'] = Variable<String>(correo.value);
    }
    if (rol.present) {
      map['rol'] = Variable<String>(rol.value);
    }
    if (creadoPor.present) {
      map['creado_por'] = Variable<String>(creadoPor.value);
    }
    if (creadoEn.present) {
      map['creado_en'] = Variable<DateTime>(creadoEn.value);
    }
    if (aceptadaEn.present) {
      map['aceptada_en'] = Variable<DateTime>(aceptadaEn.value);
    }
    if (anuladaEn.present) {
      map['anulada_en'] = Variable<DateTime>(anuladaEn.value);
    }
    if (seq.present) {
      map['seq'] = Variable<int>(seq.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('InvitacionesCompanion(')
          ..write('id: $id, ')
          ..write('fincaId: $fincaId, ')
          ..write('correo: $correo, ')
          ..write('rol: $rol, ')
          ..write('creadoPor: $creadoPor, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('aceptadaEn: $aceptadaEn, ')
          ..write('anuladaEn: $anuladaEn, ')
          ..write('seq: $seq, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MarcasTable extends Marcas with TableInfo<$MarcasTable, MarcaGuardada> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MarcasTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _creadoEnMeta = const VerificationMeta(
    'creadoEn',
  );
  @override
  late final GeneratedColumn<DateTime> creadoEn = GeneratedColumn<DateTime>(
    'creado_en',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _creadoPorMeta = const VerificationMeta(
    'creadoPor',
  );
  @override
  late final GeneratedColumn<String> creadoPor = GeneratedColumn<String>(
    'creado_por',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _actualizadoEnMeta = const VerificationMeta(
    'actualizadoEn',
  );
  @override
  late final GeneratedColumn<DateTime> actualizadoEn =
      GeneratedColumn<DateTime>(
        'actualizado_en',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _seqMeta = const VerificationMeta('seq');
  @override
  late final GeneratedColumn<int> seq = GeneratedColumn<int>(
    'seq',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fincaIdMeta = const VerificationMeta(
    'fincaId',
  );
  @override
  late final GeneratedColumn<String> fincaId = GeneratedColumn<String>(
    'finca_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _siglaMeta = const VerificationMeta('sigla');
  @override
  late final GeneratedColumn<String> sigla = GeneratedColumn<String>(
    'sigla',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _duenoNombreMeta = const VerificationMeta(
    'duenoNombre',
  );
  @override
  late final GeneratedColumn<String> duenoNombre = GeneratedColumn<String>(
    'dueno_nombre',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _duenoUsuarioIdMeta = const VerificationMeta(
    'duenoUsuarioId',
  );
  @override
  late final GeneratedColumn<String> duenoUsuarioId = GeneratedColumn<String>(
    'dueno_usuario_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fotoPathMeta = const VerificationMeta(
    'fotoPath',
  );
  @override
  late final GeneratedColumn<String> fotoPath = GeneratedColumn<String>(
    'foto_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _conFierroMeta = const VerificationMeta(
    'conFierro',
  );
  @override
  late final GeneratedColumn<bool> conFierro = GeneratedColumn<bool>(
    'con_fierro',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("con_fierro" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    creadoEn,
    creadoPor,
    actualizadoEn,
    seq,
    id,
    fincaId,
    sigla,
    duenoNombre,
    duenoUsuarioId,
    fotoPath,
    conFierro,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'marcas';
  @override
  VerificationContext validateIntegrity(
    Insertable<MarcaGuardada> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('creado_en')) {
      context.handle(
        _creadoEnMeta,
        creadoEn.isAcceptableOrUnknown(data['creado_en']!, _creadoEnMeta),
      );
    } else if (isInserting) {
      context.missing(_creadoEnMeta);
    }
    if (data.containsKey('creado_por')) {
      context.handle(
        _creadoPorMeta,
        creadoPor.isAcceptableOrUnknown(data['creado_por']!, _creadoPorMeta),
      );
    } else if (isInserting) {
      context.missing(_creadoPorMeta);
    }
    if (data.containsKey('actualizado_en')) {
      context.handle(
        _actualizadoEnMeta,
        actualizadoEn.isAcceptableOrUnknown(
          data['actualizado_en']!,
          _actualizadoEnMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_actualizadoEnMeta);
    }
    if (data.containsKey('seq')) {
      context.handle(
        _seqMeta,
        seq.isAcceptableOrUnknown(data['seq']!, _seqMeta),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('finca_id')) {
      context.handle(
        _fincaIdMeta,
        fincaId.isAcceptableOrUnknown(data['finca_id']!, _fincaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_fincaIdMeta);
    }
    if (data.containsKey('sigla')) {
      context.handle(
        _siglaMeta,
        sigla.isAcceptableOrUnknown(data['sigla']!, _siglaMeta),
      );
    } else if (isInserting) {
      context.missing(_siglaMeta);
    }
    if (data.containsKey('dueno_nombre')) {
      context.handle(
        _duenoNombreMeta,
        duenoNombre.isAcceptableOrUnknown(
          data['dueno_nombre']!,
          _duenoNombreMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_duenoNombreMeta);
    }
    if (data.containsKey('dueno_usuario_id')) {
      context.handle(
        _duenoUsuarioIdMeta,
        duenoUsuarioId.isAcceptableOrUnknown(
          data['dueno_usuario_id']!,
          _duenoUsuarioIdMeta,
        ),
      );
    }
    if (data.containsKey('foto_path')) {
      context.handle(
        _fotoPathMeta,
        fotoPath.isAcceptableOrUnknown(data['foto_path']!, _fotoPathMeta),
      );
    }
    if (data.containsKey('con_fierro')) {
      context.handle(
        _conFierroMeta,
        conFierro.isAcceptableOrUnknown(data['con_fierro']!, _conFierroMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {fincaId, sigla},
  ];
  @override
  MarcaGuardada map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MarcaGuardada(
      creadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}creado_en'],
      )!,
      creadoPor: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}creado_por'],
      )!,
      actualizadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}actualizado_en'],
      )!,
      seq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seq'],
      ),
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      fincaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}finca_id'],
      )!,
      sigla: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sigla'],
      )!,
      duenoNombre: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dueno_nombre'],
      )!,
      duenoUsuarioId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dueno_usuario_id'],
      ),
      fotoPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}foto_path'],
      ),
      conFierro: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}con_fierro'],
      )!,
    );
  }

  @override
  $MarcasTable createAlias(String alias) {
    return $MarcasTable(attachedDatabase, alias);
  }
}

class MarcaGuardada extends DataClass implements Insertable<MarcaGuardada> {
  final DateTime creadoEn;
  final String creadoPor;
  final DateTime actualizadoEn;

  /// Lo pone el servidor; null hasta que la fila baja del servidor.
  final int? seq;
  final String id;
  final String fincaId;
  final String sigla;
  final String duenoNombre;
  final String? duenoUsuarioId;
  final String? fotoPath;
  final bool conFierro;
  const MarcaGuardada({
    required this.creadoEn,
    required this.creadoPor,
    required this.actualizadoEn,
    this.seq,
    required this.id,
    required this.fincaId,
    required this.sigla,
    required this.duenoNombre,
    this.duenoUsuarioId,
    this.fotoPath,
    required this.conFierro,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['creado_en'] = Variable<DateTime>(creadoEn);
    map['creado_por'] = Variable<String>(creadoPor);
    map['actualizado_en'] = Variable<DateTime>(actualizadoEn);
    if (!nullToAbsent || seq != null) {
      map['seq'] = Variable<int>(seq);
    }
    map['id'] = Variable<String>(id);
    map['finca_id'] = Variable<String>(fincaId);
    map['sigla'] = Variable<String>(sigla);
    map['dueno_nombre'] = Variable<String>(duenoNombre);
    if (!nullToAbsent || duenoUsuarioId != null) {
      map['dueno_usuario_id'] = Variable<String>(duenoUsuarioId);
    }
    if (!nullToAbsent || fotoPath != null) {
      map['foto_path'] = Variable<String>(fotoPath);
    }
    map['con_fierro'] = Variable<bool>(conFierro);
    return map;
  }

  MarcasCompanion toCompanion(bool nullToAbsent) {
    return MarcasCompanion(
      creadoEn: Value(creadoEn),
      creadoPor: Value(creadoPor),
      actualizadoEn: Value(actualizadoEn),
      seq: seq == null && nullToAbsent ? const Value.absent() : Value(seq),
      id: Value(id),
      fincaId: Value(fincaId),
      sigla: Value(sigla),
      duenoNombre: Value(duenoNombre),
      duenoUsuarioId: duenoUsuarioId == null && nullToAbsent
          ? const Value.absent()
          : Value(duenoUsuarioId),
      fotoPath: fotoPath == null && nullToAbsent
          ? const Value.absent()
          : Value(fotoPath),
      conFierro: Value(conFierro),
    );
  }

  factory MarcaGuardada.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MarcaGuardada(
      creadoEn: serializer.fromJson<DateTime>(json['creadoEn']),
      creadoPor: serializer.fromJson<String>(json['creadoPor']),
      actualizadoEn: serializer.fromJson<DateTime>(json['actualizadoEn']),
      seq: serializer.fromJson<int?>(json['seq']),
      id: serializer.fromJson<String>(json['id']),
      fincaId: serializer.fromJson<String>(json['fincaId']),
      sigla: serializer.fromJson<String>(json['sigla']),
      duenoNombre: serializer.fromJson<String>(json['duenoNombre']),
      duenoUsuarioId: serializer.fromJson<String?>(json['duenoUsuarioId']),
      fotoPath: serializer.fromJson<String?>(json['fotoPath']),
      conFierro: serializer.fromJson<bool>(json['conFierro']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'creadoEn': serializer.toJson<DateTime>(creadoEn),
      'creadoPor': serializer.toJson<String>(creadoPor),
      'actualizadoEn': serializer.toJson<DateTime>(actualizadoEn),
      'seq': serializer.toJson<int?>(seq),
      'id': serializer.toJson<String>(id),
      'fincaId': serializer.toJson<String>(fincaId),
      'sigla': serializer.toJson<String>(sigla),
      'duenoNombre': serializer.toJson<String>(duenoNombre),
      'duenoUsuarioId': serializer.toJson<String?>(duenoUsuarioId),
      'fotoPath': serializer.toJson<String?>(fotoPath),
      'conFierro': serializer.toJson<bool>(conFierro),
    };
  }

  MarcaGuardada copyWith({
    DateTime? creadoEn,
    String? creadoPor,
    DateTime? actualizadoEn,
    Value<int?> seq = const Value.absent(),
    String? id,
    String? fincaId,
    String? sigla,
    String? duenoNombre,
    Value<String?> duenoUsuarioId = const Value.absent(),
    Value<String?> fotoPath = const Value.absent(),
    bool? conFierro,
  }) => MarcaGuardada(
    creadoEn: creadoEn ?? this.creadoEn,
    creadoPor: creadoPor ?? this.creadoPor,
    actualizadoEn: actualizadoEn ?? this.actualizadoEn,
    seq: seq.present ? seq.value : this.seq,
    id: id ?? this.id,
    fincaId: fincaId ?? this.fincaId,
    sigla: sigla ?? this.sigla,
    duenoNombre: duenoNombre ?? this.duenoNombre,
    duenoUsuarioId: duenoUsuarioId.present
        ? duenoUsuarioId.value
        : this.duenoUsuarioId,
    fotoPath: fotoPath.present ? fotoPath.value : this.fotoPath,
    conFierro: conFierro ?? this.conFierro,
  );
  MarcaGuardada copyWithCompanion(MarcasCompanion data) {
    return MarcaGuardada(
      creadoEn: data.creadoEn.present ? data.creadoEn.value : this.creadoEn,
      creadoPor: data.creadoPor.present ? data.creadoPor.value : this.creadoPor,
      actualizadoEn: data.actualizadoEn.present
          ? data.actualizadoEn.value
          : this.actualizadoEn,
      seq: data.seq.present ? data.seq.value : this.seq,
      id: data.id.present ? data.id.value : this.id,
      fincaId: data.fincaId.present ? data.fincaId.value : this.fincaId,
      sigla: data.sigla.present ? data.sigla.value : this.sigla,
      duenoNombre: data.duenoNombre.present
          ? data.duenoNombre.value
          : this.duenoNombre,
      duenoUsuarioId: data.duenoUsuarioId.present
          ? data.duenoUsuarioId.value
          : this.duenoUsuarioId,
      fotoPath: data.fotoPath.present ? data.fotoPath.value : this.fotoPath,
      conFierro: data.conFierro.present ? data.conFierro.value : this.conFierro,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MarcaGuardada(')
          ..write('creadoEn: $creadoEn, ')
          ..write('creadoPor: $creadoPor, ')
          ..write('actualizadoEn: $actualizadoEn, ')
          ..write('seq: $seq, ')
          ..write('id: $id, ')
          ..write('fincaId: $fincaId, ')
          ..write('sigla: $sigla, ')
          ..write('duenoNombre: $duenoNombre, ')
          ..write('duenoUsuarioId: $duenoUsuarioId, ')
          ..write('fotoPath: $fotoPath, ')
          ..write('conFierro: $conFierro')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    creadoEn,
    creadoPor,
    actualizadoEn,
    seq,
    id,
    fincaId,
    sigla,
    duenoNombre,
    duenoUsuarioId,
    fotoPath,
    conFierro,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MarcaGuardada &&
          other.creadoEn == this.creadoEn &&
          other.creadoPor == this.creadoPor &&
          other.actualizadoEn == this.actualizadoEn &&
          other.seq == this.seq &&
          other.id == this.id &&
          other.fincaId == this.fincaId &&
          other.sigla == this.sigla &&
          other.duenoNombre == this.duenoNombre &&
          other.duenoUsuarioId == this.duenoUsuarioId &&
          other.fotoPath == this.fotoPath &&
          other.conFierro == this.conFierro);
}

class MarcasCompanion extends UpdateCompanion<MarcaGuardada> {
  final Value<DateTime> creadoEn;
  final Value<String> creadoPor;
  final Value<DateTime> actualizadoEn;
  final Value<int?> seq;
  final Value<String> id;
  final Value<String> fincaId;
  final Value<String> sigla;
  final Value<String> duenoNombre;
  final Value<String?> duenoUsuarioId;
  final Value<String?> fotoPath;
  final Value<bool> conFierro;
  final Value<int> rowid;
  const MarcasCompanion({
    this.creadoEn = const Value.absent(),
    this.creadoPor = const Value.absent(),
    this.actualizadoEn = const Value.absent(),
    this.seq = const Value.absent(),
    this.id = const Value.absent(),
    this.fincaId = const Value.absent(),
    this.sigla = const Value.absent(),
    this.duenoNombre = const Value.absent(),
    this.duenoUsuarioId = const Value.absent(),
    this.fotoPath = const Value.absent(),
    this.conFierro = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MarcasCompanion.insert({
    required DateTime creadoEn,
    required String creadoPor,
    required DateTime actualizadoEn,
    this.seq = const Value.absent(),
    required String id,
    required String fincaId,
    required String sigla,
    required String duenoNombre,
    this.duenoUsuarioId = const Value.absent(),
    this.fotoPath = const Value.absent(),
    this.conFierro = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : creadoEn = Value(creadoEn),
       creadoPor = Value(creadoPor),
       actualizadoEn = Value(actualizadoEn),
       id = Value(id),
       fincaId = Value(fincaId),
       sigla = Value(sigla),
       duenoNombre = Value(duenoNombre);
  static Insertable<MarcaGuardada> custom({
    Expression<DateTime>? creadoEn,
    Expression<String>? creadoPor,
    Expression<DateTime>? actualizadoEn,
    Expression<int>? seq,
    Expression<String>? id,
    Expression<String>? fincaId,
    Expression<String>? sigla,
    Expression<String>? duenoNombre,
    Expression<String>? duenoUsuarioId,
    Expression<String>? fotoPath,
    Expression<bool>? conFierro,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (creadoEn != null) 'creado_en': creadoEn,
      if (creadoPor != null) 'creado_por': creadoPor,
      if (actualizadoEn != null) 'actualizado_en': actualizadoEn,
      if (seq != null) 'seq': seq,
      if (id != null) 'id': id,
      if (fincaId != null) 'finca_id': fincaId,
      if (sigla != null) 'sigla': sigla,
      if (duenoNombre != null) 'dueno_nombre': duenoNombre,
      if (duenoUsuarioId != null) 'dueno_usuario_id': duenoUsuarioId,
      if (fotoPath != null) 'foto_path': fotoPath,
      if (conFierro != null) 'con_fierro': conFierro,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MarcasCompanion copyWith({
    Value<DateTime>? creadoEn,
    Value<String>? creadoPor,
    Value<DateTime>? actualizadoEn,
    Value<int?>? seq,
    Value<String>? id,
    Value<String>? fincaId,
    Value<String>? sigla,
    Value<String>? duenoNombre,
    Value<String?>? duenoUsuarioId,
    Value<String?>? fotoPath,
    Value<bool>? conFierro,
    Value<int>? rowid,
  }) {
    return MarcasCompanion(
      creadoEn: creadoEn ?? this.creadoEn,
      creadoPor: creadoPor ?? this.creadoPor,
      actualizadoEn: actualizadoEn ?? this.actualizadoEn,
      seq: seq ?? this.seq,
      id: id ?? this.id,
      fincaId: fincaId ?? this.fincaId,
      sigla: sigla ?? this.sigla,
      duenoNombre: duenoNombre ?? this.duenoNombre,
      duenoUsuarioId: duenoUsuarioId ?? this.duenoUsuarioId,
      fotoPath: fotoPath ?? this.fotoPath,
      conFierro: conFierro ?? this.conFierro,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (creadoEn.present) {
      map['creado_en'] = Variable<DateTime>(creadoEn.value);
    }
    if (creadoPor.present) {
      map['creado_por'] = Variable<String>(creadoPor.value);
    }
    if (actualizadoEn.present) {
      map['actualizado_en'] = Variable<DateTime>(actualizadoEn.value);
    }
    if (seq.present) {
      map['seq'] = Variable<int>(seq.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (fincaId.present) {
      map['finca_id'] = Variable<String>(fincaId.value);
    }
    if (sigla.present) {
      map['sigla'] = Variable<String>(sigla.value);
    }
    if (duenoNombre.present) {
      map['dueno_nombre'] = Variable<String>(duenoNombre.value);
    }
    if (duenoUsuarioId.present) {
      map['dueno_usuario_id'] = Variable<String>(duenoUsuarioId.value);
    }
    if (fotoPath.present) {
      map['foto_path'] = Variable<String>(fotoPath.value);
    }
    if (conFierro.present) {
      map['con_fierro'] = Variable<bool>(conFierro.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MarcasCompanion(')
          ..write('creadoEn: $creadoEn, ')
          ..write('creadoPor: $creadoPor, ')
          ..write('actualizadoEn: $actualizadoEn, ')
          ..write('seq: $seq, ')
          ..write('id: $id, ')
          ..write('fincaId: $fincaId, ')
          ..write('sigla: $sigla, ')
          ..write('duenoNombre: $duenoNombre, ')
          ..write('duenoUsuarioId: $duenoUsuarioId, ')
          ..write('fotoPath: $fotoPath, ')
          ..write('conFierro: $conFierro, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LotesTable extends Lotes with TableInfo<$LotesTable, LoteGuardado> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LotesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _creadoEnMeta = const VerificationMeta(
    'creadoEn',
  );
  @override
  late final GeneratedColumn<DateTime> creadoEn = GeneratedColumn<DateTime>(
    'creado_en',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _creadoPorMeta = const VerificationMeta(
    'creadoPor',
  );
  @override
  late final GeneratedColumn<String> creadoPor = GeneratedColumn<String>(
    'creado_por',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _actualizadoEnMeta = const VerificationMeta(
    'actualizadoEn',
  );
  @override
  late final GeneratedColumn<DateTime> actualizadoEn =
      GeneratedColumn<DateTime>(
        'actualizado_en',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _seqMeta = const VerificationMeta('seq');
  @override
  late final GeneratedColumn<int> seq = GeneratedColumn<int>(
    'seq',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fincaIdMeta = const VerificationMeta(
    'fincaId',
  );
  @override
  late final GeneratedColumn<String> fincaId = GeneratedColumn<String>(
    'finca_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nombreMeta = const VerificationMeta('nombre');
  @override
  late final GeneratedColumn<String> nombre = GeneratedColumn<String>(
    'nombre',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _activoMeta = const VerificationMeta('activo');
  @override
  late final GeneratedColumn<bool> activo = GeneratedColumn<bool>(
    'activo',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("activo" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _paraQueMeta = const VerificationMeta(
    'paraQue',
  );
  @override
  late final GeneratedColumn<String> paraQue = GeneratedColumn<String>(
    'para_que',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    creadoEn,
    creadoPor,
    actualizadoEn,
    seq,
    id,
    fincaId,
    nombre,
    activo,
    paraQue,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'lotes';
  @override
  VerificationContext validateIntegrity(
    Insertable<LoteGuardado> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('creado_en')) {
      context.handle(
        _creadoEnMeta,
        creadoEn.isAcceptableOrUnknown(data['creado_en']!, _creadoEnMeta),
      );
    } else if (isInserting) {
      context.missing(_creadoEnMeta);
    }
    if (data.containsKey('creado_por')) {
      context.handle(
        _creadoPorMeta,
        creadoPor.isAcceptableOrUnknown(data['creado_por']!, _creadoPorMeta),
      );
    } else if (isInserting) {
      context.missing(_creadoPorMeta);
    }
    if (data.containsKey('actualizado_en')) {
      context.handle(
        _actualizadoEnMeta,
        actualizadoEn.isAcceptableOrUnknown(
          data['actualizado_en']!,
          _actualizadoEnMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_actualizadoEnMeta);
    }
    if (data.containsKey('seq')) {
      context.handle(
        _seqMeta,
        seq.isAcceptableOrUnknown(data['seq']!, _seqMeta),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('finca_id')) {
      context.handle(
        _fincaIdMeta,
        fincaId.isAcceptableOrUnknown(data['finca_id']!, _fincaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_fincaIdMeta);
    }
    if (data.containsKey('nombre')) {
      context.handle(
        _nombreMeta,
        nombre.isAcceptableOrUnknown(data['nombre']!, _nombreMeta),
      );
    } else if (isInserting) {
      context.missing(_nombreMeta);
    }
    if (data.containsKey('activo')) {
      context.handle(
        _activoMeta,
        activo.isAcceptableOrUnknown(data['activo']!, _activoMeta),
      );
    }
    if (data.containsKey('para_que')) {
      context.handle(
        _paraQueMeta,
        paraQue.isAcceptableOrUnknown(data['para_que']!, _paraQueMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LoteGuardado map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LoteGuardado(
      creadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}creado_en'],
      )!,
      creadoPor: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}creado_por'],
      )!,
      actualizadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}actualizado_en'],
      )!,
      seq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seq'],
      ),
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      fincaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}finca_id'],
      )!,
      nombre: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nombre'],
      )!,
      activo: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}activo'],
      )!,
      paraQue: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}para_que'],
      ),
    );
  }

  @override
  $LotesTable createAlias(String alias) {
    return $LotesTable(attachedDatabase, alias);
  }
}

class LoteGuardado extends DataClass implements Insertable<LoteGuardado> {
  final DateTime creadoEn;
  final String creadoPor;
  final DateTime actualizadoEn;

  /// Lo pone el servidor; null hasta que la fila baja del servidor.
  final int? seq;
  final String id;
  final String fincaId;
  final String nombre;
  final bool activo;

  /// Para qué es: cria, recria, engorde, toros, vacas_secas (opcional).
  final String? paraQue;
  const LoteGuardado({
    required this.creadoEn,
    required this.creadoPor,
    required this.actualizadoEn,
    this.seq,
    required this.id,
    required this.fincaId,
    required this.nombre,
    required this.activo,
    this.paraQue,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['creado_en'] = Variable<DateTime>(creadoEn);
    map['creado_por'] = Variable<String>(creadoPor);
    map['actualizado_en'] = Variable<DateTime>(actualizadoEn);
    if (!nullToAbsent || seq != null) {
      map['seq'] = Variable<int>(seq);
    }
    map['id'] = Variable<String>(id);
    map['finca_id'] = Variable<String>(fincaId);
    map['nombre'] = Variable<String>(nombre);
    map['activo'] = Variable<bool>(activo);
    if (!nullToAbsent || paraQue != null) {
      map['para_que'] = Variable<String>(paraQue);
    }
    return map;
  }

  LotesCompanion toCompanion(bool nullToAbsent) {
    return LotesCompanion(
      creadoEn: Value(creadoEn),
      creadoPor: Value(creadoPor),
      actualizadoEn: Value(actualizadoEn),
      seq: seq == null && nullToAbsent ? const Value.absent() : Value(seq),
      id: Value(id),
      fincaId: Value(fincaId),
      nombre: Value(nombre),
      activo: Value(activo),
      paraQue: paraQue == null && nullToAbsent
          ? const Value.absent()
          : Value(paraQue),
    );
  }

  factory LoteGuardado.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LoteGuardado(
      creadoEn: serializer.fromJson<DateTime>(json['creadoEn']),
      creadoPor: serializer.fromJson<String>(json['creadoPor']),
      actualizadoEn: serializer.fromJson<DateTime>(json['actualizadoEn']),
      seq: serializer.fromJson<int?>(json['seq']),
      id: serializer.fromJson<String>(json['id']),
      fincaId: serializer.fromJson<String>(json['fincaId']),
      nombre: serializer.fromJson<String>(json['nombre']),
      activo: serializer.fromJson<bool>(json['activo']),
      paraQue: serializer.fromJson<String?>(json['paraQue']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'creadoEn': serializer.toJson<DateTime>(creadoEn),
      'creadoPor': serializer.toJson<String>(creadoPor),
      'actualizadoEn': serializer.toJson<DateTime>(actualizadoEn),
      'seq': serializer.toJson<int?>(seq),
      'id': serializer.toJson<String>(id),
      'fincaId': serializer.toJson<String>(fincaId),
      'nombre': serializer.toJson<String>(nombre),
      'activo': serializer.toJson<bool>(activo),
      'paraQue': serializer.toJson<String?>(paraQue),
    };
  }

  LoteGuardado copyWith({
    DateTime? creadoEn,
    String? creadoPor,
    DateTime? actualizadoEn,
    Value<int?> seq = const Value.absent(),
    String? id,
    String? fincaId,
    String? nombre,
    bool? activo,
    Value<String?> paraQue = const Value.absent(),
  }) => LoteGuardado(
    creadoEn: creadoEn ?? this.creadoEn,
    creadoPor: creadoPor ?? this.creadoPor,
    actualizadoEn: actualizadoEn ?? this.actualizadoEn,
    seq: seq.present ? seq.value : this.seq,
    id: id ?? this.id,
    fincaId: fincaId ?? this.fincaId,
    nombre: nombre ?? this.nombre,
    activo: activo ?? this.activo,
    paraQue: paraQue.present ? paraQue.value : this.paraQue,
  );
  LoteGuardado copyWithCompanion(LotesCompanion data) {
    return LoteGuardado(
      creadoEn: data.creadoEn.present ? data.creadoEn.value : this.creadoEn,
      creadoPor: data.creadoPor.present ? data.creadoPor.value : this.creadoPor,
      actualizadoEn: data.actualizadoEn.present
          ? data.actualizadoEn.value
          : this.actualizadoEn,
      seq: data.seq.present ? data.seq.value : this.seq,
      id: data.id.present ? data.id.value : this.id,
      fincaId: data.fincaId.present ? data.fincaId.value : this.fincaId,
      nombre: data.nombre.present ? data.nombre.value : this.nombre,
      activo: data.activo.present ? data.activo.value : this.activo,
      paraQue: data.paraQue.present ? data.paraQue.value : this.paraQue,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LoteGuardado(')
          ..write('creadoEn: $creadoEn, ')
          ..write('creadoPor: $creadoPor, ')
          ..write('actualizadoEn: $actualizadoEn, ')
          ..write('seq: $seq, ')
          ..write('id: $id, ')
          ..write('fincaId: $fincaId, ')
          ..write('nombre: $nombre, ')
          ..write('activo: $activo, ')
          ..write('paraQue: $paraQue')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    creadoEn,
    creadoPor,
    actualizadoEn,
    seq,
    id,
    fincaId,
    nombre,
    activo,
    paraQue,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LoteGuardado &&
          other.creadoEn == this.creadoEn &&
          other.creadoPor == this.creadoPor &&
          other.actualizadoEn == this.actualizadoEn &&
          other.seq == this.seq &&
          other.id == this.id &&
          other.fincaId == this.fincaId &&
          other.nombre == this.nombre &&
          other.activo == this.activo &&
          other.paraQue == this.paraQue);
}

class LotesCompanion extends UpdateCompanion<LoteGuardado> {
  final Value<DateTime> creadoEn;
  final Value<String> creadoPor;
  final Value<DateTime> actualizadoEn;
  final Value<int?> seq;
  final Value<String> id;
  final Value<String> fincaId;
  final Value<String> nombre;
  final Value<bool> activo;
  final Value<String?> paraQue;
  final Value<int> rowid;
  const LotesCompanion({
    this.creadoEn = const Value.absent(),
    this.creadoPor = const Value.absent(),
    this.actualizadoEn = const Value.absent(),
    this.seq = const Value.absent(),
    this.id = const Value.absent(),
    this.fincaId = const Value.absent(),
    this.nombre = const Value.absent(),
    this.activo = const Value.absent(),
    this.paraQue = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LotesCompanion.insert({
    required DateTime creadoEn,
    required String creadoPor,
    required DateTime actualizadoEn,
    this.seq = const Value.absent(),
    required String id,
    required String fincaId,
    required String nombre,
    this.activo = const Value.absent(),
    this.paraQue = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : creadoEn = Value(creadoEn),
       creadoPor = Value(creadoPor),
       actualizadoEn = Value(actualizadoEn),
       id = Value(id),
       fincaId = Value(fincaId),
       nombre = Value(nombre);
  static Insertable<LoteGuardado> custom({
    Expression<DateTime>? creadoEn,
    Expression<String>? creadoPor,
    Expression<DateTime>? actualizadoEn,
    Expression<int>? seq,
    Expression<String>? id,
    Expression<String>? fincaId,
    Expression<String>? nombre,
    Expression<bool>? activo,
    Expression<String>? paraQue,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (creadoEn != null) 'creado_en': creadoEn,
      if (creadoPor != null) 'creado_por': creadoPor,
      if (actualizadoEn != null) 'actualizado_en': actualizadoEn,
      if (seq != null) 'seq': seq,
      if (id != null) 'id': id,
      if (fincaId != null) 'finca_id': fincaId,
      if (nombre != null) 'nombre': nombre,
      if (activo != null) 'activo': activo,
      if (paraQue != null) 'para_que': paraQue,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LotesCompanion copyWith({
    Value<DateTime>? creadoEn,
    Value<String>? creadoPor,
    Value<DateTime>? actualizadoEn,
    Value<int?>? seq,
    Value<String>? id,
    Value<String>? fincaId,
    Value<String>? nombre,
    Value<bool>? activo,
    Value<String?>? paraQue,
    Value<int>? rowid,
  }) {
    return LotesCompanion(
      creadoEn: creadoEn ?? this.creadoEn,
      creadoPor: creadoPor ?? this.creadoPor,
      actualizadoEn: actualizadoEn ?? this.actualizadoEn,
      seq: seq ?? this.seq,
      id: id ?? this.id,
      fincaId: fincaId ?? this.fincaId,
      nombre: nombre ?? this.nombre,
      activo: activo ?? this.activo,
      paraQue: paraQue ?? this.paraQue,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (creadoEn.present) {
      map['creado_en'] = Variable<DateTime>(creadoEn.value);
    }
    if (creadoPor.present) {
      map['creado_por'] = Variable<String>(creadoPor.value);
    }
    if (actualizadoEn.present) {
      map['actualizado_en'] = Variable<DateTime>(actualizadoEn.value);
    }
    if (seq.present) {
      map['seq'] = Variable<int>(seq.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (fincaId.present) {
      map['finca_id'] = Variable<String>(fincaId.value);
    }
    if (nombre.present) {
      map['nombre'] = Variable<String>(nombre.value);
    }
    if (activo.present) {
      map['activo'] = Variable<bool>(activo.value);
    }
    if (paraQue.present) {
      map['para_que'] = Variable<String>(paraQue.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LotesCompanion(')
          ..write('creadoEn: $creadoEn, ')
          ..write('creadoPor: $creadoPor, ')
          ..write('actualizadoEn: $actualizadoEn, ')
          ..write('seq: $seq, ')
          ..write('id: $id, ')
          ..write('fincaId: $fincaId, ')
          ..write('nombre: $nombre, ')
          ..write('activo: $activo, ')
          ..write('paraQue: $paraQue, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AnimalesTable extends Animales
    with TableInfo<$AnimalesTable, AnimalGuardado> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AnimalesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _creadoEnMeta = const VerificationMeta(
    'creadoEn',
  );
  @override
  late final GeneratedColumn<DateTime> creadoEn = GeneratedColumn<DateTime>(
    'creado_en',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _creadoPorMeta = const VerificationMeta(
    'creadoPor',
  );
  @override
  late final GeneratedColumn<String> creadoPor = GeneratedColumn<String>(
    'creado_por',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _actualizadoEnMeta = const VerificationMeta(
    'actualizadoEn',
  );
  @override
  late final GeneratedColumn<DateTime> actualizadoEn =
      GeneratedColumn<DateTime>(
        'actualizado_en',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _seqMeta = const VerificationMeta('seq');
  @override
  late final GeneratedColumn<int> seq = GeneratedColumn<int>(
    'seq',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fincaIdMeta = const VerificationMeta(
    'fincaId',
  );
  @override
  late final GeneratedColumn<String> fincaId = GeneratedColumn<String>(
    'finca_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _marcaIdMeta = const VerificationMeta(
    'marcaId',
  );
  @override
  late final GeneratedColumn<String> marcaId = GeneratedColumn<String>(
    'marca_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _numeroMeta = const VerificationMeta('numero');
  @override
  late final GeneratedColumn<String> numero = GeneratedColumn<String>(
    'numero',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _areteMeta = const VerificationMeta('arete');
  @override
  late final GeneratedColumn<String> arete = GeneratedColumn<String>(
    'arete',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nombreMeta = const VerificationMeta('nombre');
  @override
  late final GeneratedColumn<String> nombre = GeneratedColumn<String>(
    'nombre',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sexoMeta = const VerificationMeta('sexo');
  @override
  late final GeneratedColumn<String> sexo = GeneratedColumn<String>(
    'sexo',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _razaMeta = const VerificationMeta('raza');
  @override
  late final GeneratedColumn<String> raza = GeneratedColumn<String>(
    'raza',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fechaNacimientoMeta = const VerificationMeta(
    'fechaNacimiento',
  );
  @override
  late final GeneratedColumn<String> fechaNacimiento = GeneratedColumn<String>(
    'fecha_nacimiento',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nacimientoAproximadoMeta =
      const VerificationMeta('nacimientoAproximado');
  @override
  late final GeneratedColumn<bool> nacimientoAproximado = GeneratedColumn<bool>(
    'nacimiento_aproximado',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("nacimiento_aproximado" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _categoriaAlRegistrarMeta =
      const VerificationMeta('categoriaAlRegistrar');
  @override
  late final GeneratedColumn<String> categoriaAlRegistrar =
      GeneratedColumn<String>(
        'categoria_al_registrar',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _fechaRegistroMeta = const VerificationMeta(
    'fechaRegistro',
  );
  @override
  late final GeneratedColumn<String> fechaRegistro = GeneratedColumn<String>(
    'fecha_registro',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _madreIdMeta = const VerificationMeta(
    'madreId',
  );
  @override
  late final GeneratedColumn<String> madreId = GeneratedColumn<String>(
    'madre_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _padreIdMeta = const VerificationMeta(
    'padreId',
  );
  @override
  late final GeneratedColumn<String> padreId = GeneratedColumn<String>(
    'padre_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _padreTextoMeta = const VerificationMeta(
    'padreTexto',
  );
  @override
  late final GeneratedColumn<String> padreTexto = GeneratedColumn<String>(
    'padre_texto',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _loteInicialIdMeta = const VerificationMeta(
    'loteInicialId',
  );
  @override
  late final GeneratedColumn<String> loteInicialId = GeneratedColumn<String>(
    'lote_inicial_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tieneSenaMeta = const VerificationMeta(
    'tieneSena',
  );
  @override
  late final GeneratedColumn<bool> tieneSena = GeneratedColumn<bool>(
    'tiene_sena',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("tiene_sena" IN (0, 1))',
    ),
  );
  static const VerificationMeta _fierroPuestoMeta = const VerificationMeta(
    'fierroPuesto',
  );
  @override
  late final GeneratedColumn<bool> fierroPuesto = GeneratedColumn<bool>(
    'fierro_puesto',
    aliasedName,
    true,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("fierro_puesto" IN (0, 1))',
    ),
  );
  static const VerificationMeta _fotoPathMeta = const VerificationMeta(
    'fotoPath',
  );
  @override
  late final GeneratedColumn<String> fotoPath = GeneratedColumn<String>(
    'foto_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _origenMeta = const VerificationMeta('origen');
  @override
  late final GeneratedColumn<String> origen = GeneratedColumn<String>(
    'origen',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    creadoEn,
    creadoPor,
    actualizadoEn,
    seq,
    id,
    fincaId,
    marcaId,
    numero,
    arete,
    nombre,
    sexo,
    raza,
    fechaNacimiento,
    nacimientoAproximado,
    categoriaAlRegistrar,
    fechaRegistro,
    madreId,
    padreId,
    padreTexto,
    loteInicialId,
    tieneSena,
    fierroPuesto,
    fotoPath,
    origen,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'animales';
  @override
  VerificationContext validateIntegrity(
    Insertable<AnimalGuardado> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('creado_en')) {
      context.handle(
        _creadoEnMeta,
        creadoEn.isAcceptableOrUnknown(data['creado_en']!, _creadoEnMeta),
      );
    } else if (isInserting) {
      context.missing(_creadoEnMeta);
    }
    if (data.containsKey('creado_por')) {
      context.handle(
        _creadoPorMeta,
        creadoPor.isAcceptableOrUnknown(data['creado_por']!, _creadoPorMeta),
      );
    } else if (isInserting) {
      context.missing(_creadoPorMeta);
    }
    if (data.containsKey('actualizado_en')) {
      context.handle(
        _actualizadoEnMeta,
        actualizadoEn.isAcceptableOrUnknown(
          data['actualizado_en']!,
          _actualizadoEnMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_actualizadoEnMeta);
    }
    if (data.containsKey('seq')) {
      context.handle(
        _seqMeta,
        seq.isAcceptableOrUnknown(data['seq']!, _seqMeta),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('finca_id')) {
      context.handle(
        _fincaIdMeta,
        fincaId.isAcceptableOrUnknown(data['finca_id']!, _fincaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_fincaIdMeta);
    }
    if (data.containsKey('marca_id')) {
      context.handle(
        _marcaIdMeta,
        marcaId.isAcceptableOrUnknown(data['marca_id']!, _marcaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_marcaIdMeta);
    }
    if (data.containsKey('numero')) {
      context.handle(
        _numeroMeta,
        numero.isAcceptableOrUnknown(data['numero']!, _numeroMeta),
      );
    }
    if (data.containsKey('arete')) {
      context.handle(
        _areteMeta,
        arete.isAcceptableOrUnknown(data['arete']!, _areteMeta),
      );
    }
    if (data.containsKey('nombre')) {
      context.handle(
        _nombreMeta,
        nombre.isAcceptableOrUnknown(data['nombre']!, _nombreMeta),
      );
    }
    if (data.containsKey('sexo')) {
      context.handle(
        _sexoMeta,
        sexo.isAcceptableOrUnknown(data['sexo']!, _sexoMeta),
      );
    } else if (isInserting) {
      context.missing(_sexoMeta);
    }
    if (data.containsKey('raza')) {
      context.handle(
        _razaMeta,
        raza.isAcceptableOrUnknown(data['raza']!, _razaMeta),
      );
    }
    if (data.containsKey('fecha_nacimiento')) {
      context.handle(
        _fechaNacimientoMeta,
        fechaNacimiento.isAcceptableOrUnknown(
          data['fecha_nacimiento']!,
          _fechaNacimientoMeta,
        ),
      );
    }
    if (data.containsKey('nacimiento_aproximado')) {
      context.handle(
        _nacimientoAproximadoMeta,
        nacimientoAproximado.isAcceptableOrUnknown(
          data['nacimiento_aproximado']!,
          _nacimientoAproximadoMeta,
        ),
      );
    }
    if (data.containsKey('categoria_al_registrar')) {
      context.handle(
        _categoriaAlRegistrarMeta,
        categoriaAlRegistrar.isAcceptableOrUnknown(
          data['categoria_al_registrar']!,
          _categoriaAlRegistrarMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_categoriaAlRegistrarMeta);
    }
    if (data.containsKey('fecha_registro')) {
      context.handle(
        _fechaRegistroMeta,
        fechaRegistro.isAcceptableOrUnknown(
          data['fecha_registro']!,
          _fechaRegistroMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_fechaRegistroMeta);
    }
    if (data.containsKey('madre_id')) {
      context.handle(
        _madreIdMeta,
        madreId.isAcceptableOrUnknown(data['madre_id']!, _madreIdMeta),
      );
    }
    if (data.containsKey('padre_id')) {
      context.handle(
        _padreIdMeta,
        padreId.isAcceptableOrUnknown(data['padre_id']!, _padreIdMeta),
      );
    }
    if (data.containsKey('padre_texto')) {
      context.handle(
        _padreTextoMeta,
        padreTexto.isAcceptableOrUnknown(data['padre_texto']!, _padreTextoMeta),
      );
    }
    if (data.containsKey('lote_inicial_id')) {
      context.handle(
        _loteInicialIdMeta,
        loteInicialId.isAcceptableOrUnknown(
          data['lote_inicial_id']!,
          _loteInicialIdMeta,
        ),
      );
    }
    if (data.containsKey('tiene_sena')) {
      context.handle(
        _tieneSenaMeta,
        tieneSena.isAcceptableOrUnknown(data['tiene_sena']!, _tieneSenaMeta),
      );
    }
    if (data.containsKey('fierro_puesto')) {
      context.handle(
        _fierroPuestoMeta,
        fierroPuesto.isAcceptableOrUnknown(
          data['fierro_puesto']!,
          _fierroPuestoMeta,
        ),
      );
    }
    if (data.containsKey('foto_path')) {
      context.handle(
        _fotoPathMeta,
        fotoPath.isAcceptableOrUnknown(data['foto_path']!, _fotoPathMeta),
      );
    }
    if (data.containsKey('origen')) {
      context.handle(
        _origenMeta,
        origen.isAcceptableOrUnknown(data['origen']!, _origenMeta),
      );
    } else if (isInserting) {
      context.missing(_origenMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {fincaId, marcaId, numero},
  ];
  @override
  AnimalGuardado map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AnimalGuardado(
      creadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}creado_en'],
      )!,
      creadoPor: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}creado_por'],
      )!,
      actualizadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}actualizado_en'],
      )!,
      seq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seq'],
      ),
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      fincaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}finca_id'],
      )!,
      marcaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}marca_id'],
      )!,
      numero: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}numero'],
      ),
      arete: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}arete'],
      ),
      nombre: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nombre'],
      ),
      sexo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sexo'],
      )!,
      raza: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}raza'],
      ),
      fechaNacimiento: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fecha_nacimiento'],
      ),
      nacimientoAproximado: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}nacimiento_aproximado'],
      )!,
      categoriaAlRegistrar: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}categoria_al_registrar'],
      )!,
      fechaRegistro: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fecha_registro'],
      )!,
      madreId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}madre_id'],
      ),
      padreId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}padre_id'],
      ),
      padreTexto: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}padre_texto'],
      ),
      loteInicialId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lote_inicial_id'],
      ),
      tieneSena: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}tiene_sena'],
      ),
      fierroPuesto: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}fierro_puesto'],
      ),
      fotoPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}foto_path'],
      ),
      origen: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}origen'],
      )!,
    );
  }

  @override
  $AnimalesTable createAlias(String alias) {
    return $AnimalesTable(attachedDatabase, alias);
  }
}

class AnimalGuardado extends DataClass implements Insertable<AnimalGuardado> {
  final DateTime creadoEn;
  final String creadoPor;
  final DateTime actualizadoEn;

  /// Lo pone el servidor; null hasta que la fila baja del servidor.
  final int? seq;
  final String id;
  final String fincaId;
  final String marcaId;
  final String? numero;
  final String? arete;
  final String? nombre;
  final String sexo;
  final String? raza;
  final String? fechaNacimiento;
  final bool nacimientoAproximado;
  final String categoriaAlRegistrar;
  final String fechaRegistro;
  final String? madreId;
  final String? padreId;
  final String? padreTexto;
  final String? loteInicialId;
  final bool? tieneSena;
  final bool? fierroPuesto;
  final String? fotoPath;
  final String origen;
  const AnimalGuardado({
    required this.creadoEn,
    required this.creadoPor,
    required this.actualizadoEn,
    this.seq,
    required this.id,
    required this.fincaId,
    required this.marcaId,
    this.numero,
    this.arete,
    this.nombre,
    required this.sexo,
    this.raza,
    this.fechaNacimiento,
    required this.nacimientoAproximado,
    required this.categoriaAlRegistrar,
    required this.fechaRegistro,
    this.madreId,
    this.padreId,
    this.padreTexto,
    this.loteInicialId,
    this.tieneSena,
    this.fierroPuesto,
    this.fotoPath,
    required this.origen,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['creado_en'] = Variable<DateTime>(creadoEn);
    map['creado_por'] = Variable<String>(creadoPor);
    map['actualizado_en'] = Variable<DateTime>(actualizadoEn);
    if (!nullToAbsent || seq != null) {
      map['seq'] = Variable<int>(seq);
    }
    map['id'] = Variable<String>(id);
    map['finca_id'] = Variable<String>(fincaId);
    map['marca_id'] = Variable<String>(marcaId);
    if (!nullToAbsent || numero != null) {
      map['numero'] = Variable<String>(numero);
    }
    if (!nullToAbsent || arete != null) {
      map['arete'] = Variable<String>(arete);
    }
    if (!nullToAbsent || nombre != null) {
      map['nombre'] = Variable<String>(nombre);
    }
    map['sexo'] = Variable<String>(sexo);
    if (!nullToAbsent || raza != null) {
      map['raza'] = Variable<String>(raza);
    }
    if (!nullToAbsent || fechaNacimiento != null) {
      map['fecha_nacimiento'] = Variable<String>(fechaNacimiento);
    }
    map['nacimiento_aproximado'] = Variable<bool>(nacimientoAproximado);
    map['categoria_al_registrar'] = Variable<String>(categoriaAlRegistrar);
    map['fecha_registro'] = Variable<String>(fechaRegistro);
    if (!nullToAbsent || madreId != null) {
      map['madre_id'] = Variable<String>(madreId);
    }
    if (!nullToAbsent || padreId != null) {
      map['padre_id'] = Variable<String>(padreId);
    }
    if (!nullToAbsent || padreTexto != null) {
      map['padre_texto'] = Variable<String>(padreTexto);
    }
    if (!nullToAbsent || loteInicialId != null) {
      map['lote_inicial_id'] = Variable<String>(loteInicialId);
    }
    if (!nullToAbsent || tieneSena != null) {
      map['tiene_sena'] = Variable<bool>(tieneSena);
    }
    if (!nullToAbsent || fierroPuesto != null) {
      map['fierro_puesto'] = Variable<bool>(fierroPuesto);
    }
    if (!nullToAbsent || fotoPath != null) {
      map['foto_path'] = Variable<String>(fotoPath);
    }
    map['origen'] = Variable<String>(origen);
    return map;
  }

  AnimalesCompanion toCompanion(bool nullToAbsent) {
    return AnimalesCompanion(
      creadoEn: Value(creadoEn),
      creadoPor: Value(creadoPor),
      actualizadoEn: Value(actualizadoEn),
      seq: seq == null && nullToAbsent ? const Value.absent() : Value(seq),
      id: Value(id),
      fincaId: Value(fincaId),
      marcaId: Value(marcaId),
      numero: numero == null && nullToAbsent
          ? const Value.absent()
          : Value(numero),
      arete: arete == null && nullToAbsent
          ? const Value.absent()
          : Value(arete),
      nombre: nombre == null && nullToAbsent
          ? const Value.absent()
          : Value(nombre),
      sexo: Value(sexo),
      raza: raza == null && nullToAbsent ? const Value.absent() : Value(raza),
      fechaNacimiento: fechaNacimiento == null && nullToAbsent
          ? const Value.absent()
          : Value(fechaNacimiento),
      nacimientoAproximado: Value(nacimientoAproximado),
      categoriaAlRegistrar: Value(categoriaAlRegistrar),
      fechaRegistro: Value(fechaRegistro),
      madreId: madreId == null && nullToAbsent
          ? const Value.absent()
          : Value(madreId),
      padreId: padreId == null && nullToAbsent
          ? const Value.absent()
          : Value(padreId),
      padreTexto: padreTexto == null && nullToAbsent
          ? const Value.absent()
          : Value(padreTexto),
      loteInicialId: loteInicialId == null && nullToAbsent
          ? const Value.absent()
          : Value(loteInicialId),
      tieneSena: tieneSena == null && nullToAbsent
          ? const Value.absent()
          : Value(tieneSena),
      fierroPuesto: fierroPuesto == null && nullToAbsent
          ? const Value.absent()
          : Value(fierroPuesto),
      fotoPath: fotoPath == null && nullToAbsent
          ? const Value.absent()
          : Value(fotoPath),
      origen: Value(origen),
    );
  }

  factory AnimalGuardado.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AnimalGuardado(
      creadoEn: serializer.fromJson<DateTime>(json['creadoEn']),
      creadoPor: serializer.fromJson<String>(json['creadoPor']),
      actualizadoEn: serializer.fromJson<DateTime>(json['actualizadoEn']),
      seq: serializer.fromJson<int?>(json['seq']),
      id: serializer.fromJson<String>(json['id']),
      fincaId: serializer.fromJson<String>(json['fincaId']),
      marcaId: serializer.fromJson<String>(json['marcaId']),
      numero: serializer.fromJson<String?>(json['numero']),
      arete: serializer.fromJson<String?>(json['arete']),
      nombre: serializer.fromJson<String?>(json['nombre']),
      sexo: serializer.fromJson<String>(json['sexo']),
      raza: serializer.fromJson<String?>(json['raza']),
      fechaNacimiento: serializer.fromJson<String?>(json['fechaNacimiento']),
      nacimientoAproximado: serializer.fromJson<bool>(
        json['nacimientoAproximado'],
      ),
      categoriaAlRegistrar: serializer.fromJson<String>(
        json['categoriaAlRegistrar'],
      ),
      fechaRegistro: serializer.fromJson<String>(json['fechaRegistro']),
      madreId: serializer.fromJson<String?>(json['madreId']),
      padreId: serializer.fromJson<String?>(json['padreId']),
      padreTexto: serializer.fromJson<String?>(json['padreTexto']),
      loteInicialId: serializer.fromJson<String?>(json['loteInicialId']),
      tieneSena: serializer.fromJson<bool?>(json['tieneSena']),
      fierroPuesto: serializer.fromJson<bool?>(json['fierroPuesto']),
      fotoPath: serializer.fromJson<String?>(json['fotoPath']),
      origen: serializer.fromJson<String>(json['origen']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'creadoEn': serializer.toJson<DateTime>(creadoEn),
      'creadoPor': serializer.toJson<String>(creadoPor),
      'actualizadoEn': serializer.toJson<DateTime>(actualizadoEn),
      'seq': serializer.toJson<int?>(seq),
      'id': serializer.toJson<String>(id),
      'fincaId': serializer.toJson<String>(fincaId),
      'marcaId': serializer.toJson<String>(marcaId),
      'numero': serializer.toJson<String?>(numero),
      'arete': serializer.toJson<String?>(arete),
      'nombre': serializer.toJson<String?>(nombre),
      'sexo': serializer.toJson<String>(sexo),
      'raza': serializer.toJson<String?>(raza),
      'fechaNacimiento': serializer.toJson<String?>(fechaNacimiento),
      'nacimientoAproximado': serializer.toJson<bool>(nacimientoAproximado),
      'categoriaAlRegistrar': serializer.toJson<String>(categoriaAlRegistrar),
      'fechaRegistro': serializer.toJson<String>(fechaRegistro),
      'madreId': serializer.toJson<String?>(madreId),
      'padreId': serializer.toJson<String?>(padreId),
      'padreTexto': serializer.toJson<String?>(padreTexto),
      'loteInicialId': serializer.toJson<String?>(loteInicialId),
      'tieneSena': serializer.toJson<bool?>(tieneSena),
      'fierroPuesto': serializer.toJson<bool?>(fierroPuesto),
      'fotoPath': serializer.toJson<String?>(fotoPath),
      'origen': serializer.toJson<String>(origen),
    };
  }

  AnimalGuardado copyWith({
    DateTime? creadoEn,
    String? creadoPor,
    DateTime? actualizadoEn,
    Value<int?> seq = const Value.absent(),
    String? id,
    String? fincaId,
    String? marcaId,
    Value<String?> numero = const Value.absent(),
    Value<String?> arete = const Value.absent(),
    Value<String?> nombre = const Value.absent(),
    String? sexo,
    Value<String?> raza = const Value.absent(),
    Value<String?> fechaNacimiento = const Value.absent(),
    bool? nacimientoAproximado,
    String? categoriaAlRegistrar,
    String? fechaRegistro,
    Value<String?> madreId = const Value.absent(),
    Value<String?> padreId = const Value.absent(),
    Value<String?> padreTexto = const Value.absent(),
    Value<String?> loteInicialId = const Value.absent(),
    Value<bool?> tieneSena = const Value.absent(),
    Value<bool?> fierroPuesto = const Value.absent(),
    Value<String?> fotoPath = const Value.absent(),
    String? origen,
  }) => AnimalGuardado(
    creadoEn: creadoEn ?? this.creadoEn,
    creadoPor: creadoPor ?? this.creadoPor,
    actualizadoEn: actualizadoEn ?? this.actualizadoEn,
    seq: seq.present ? seq.value : this.seq,
    id: id ?? this.id,
    fincaId: fincaId ?? this.fincaId,
    marcaId: marcaId ?? this.marcaId,
    numero: numero.present ? numero.value : this.numero,
    arete: arete.present ? arete.value : this.arete,
    nombre: nombre.present ? nombre.value : this.nombre,
    sexo: sexo ?? this.sexo,
    raza: raza.present ? raza.value : this.raza,
    fechaNacimiento: fechaNacimiento.present
        ? fechaNacimiento.value
        : this.fechaNacimiento,
    nacimientoAproximado: nacimientoAproximado ?? this.nacimientoAproximado,
    categoriaAlRegistrar: categoriaAlRegistrar ?? this.categoriaAlRegistrar,
    fechaRegistro: fechaRegistro ?? this.fechaRegistro,
    madreId: madreId.present ? madreId.value : this.madreId,
    padreId: padreId.present ? padreId.value : this.padreId,
    padreTexto: padreTexto.present ? padreTexto.value : this.padreTexto,
    loteInicialId: loteInicialId.present
        ? loteInicialId.value
        : this.loteInicialId,
    tieneSena: tieneSena.present ? tieneSena.value : this.tieneSena,
    fierroPuesto: fierroPuesto.present ? fierroPuesto.value : this.fierroPuesto,
    fotoPath: fotoPath.present ? fotoPath.value : this.fotoPath,
    origen: origen ?? this.origen,
  );
  AnimalGuardado copyWithCompanion(AnimalesCompanion data) {
    return AnimalGuardado(
      creadoEn: data.creadoEn.present ? data.creadoEn.value : this.creadoEn,
      creadoPor: data.creadoPor.present ? data.creadoPor.value : this.creadoPor,
      actualizadoEn: data.actualizadoEn.present
          ? data.actualizadoEn.value
          : this.actualizadoEn,
      seq: data.seq.present ? data.seq.value : this.seq,
      id: data.id.present ? data.id.value : this.id,
      fincaId: data.fincaId.present ? data.fincaId.value : this.fincaId,
      marcaId: data.marcaId.present ? data.marcaId.value : this.marcaId,
      numero: data.numero.present ? data.numero.value : this.numero,
      arete: data.arete.present ? data.arete.value : this.arete,
      nombre: data.nombre.present ? data.nombre.value : this.nombre,
      sexo: data.sexo.present ? data.sexo.value : this.sexo,
      raza: data.raza.present ? data.raza.value : this.raza,
      fechaNacimiento: data.fechaNacimiento.present
          ? data.fechaNacimiento.value
          : this.fechaNacimiento,
      nacimientoAproximado: data.nacimientoAproximado.present
          ? data.nacimientoAproximado.value
          : this.nacimientoAproximado,
      categoriaAlRegistrar: data.categoriaAlRegistrar.present
          ? data.categoriaAlRegistrar.value
          : this.categoriaAlRegistrar,
      fechaRegistro: data.fechaRegistro.present
          ? data.fechaRegistro.value
          : this.fechaRegistro,
      madreId: data.madreId.present ? data.madreId.value : this.madreId,
      padreId: data.padreId.present ? data.padreId.value : this.padreId,
      padreTexto: data.padreTexto.present
          ? data.padreTexto.value
          : this.padreTexto,
      loteInicialId: data.loteInicialId.present
          ? data.loteInicialId.value
          : this.loteInicialId,
      tieneSena: data.tieneSena.present ? data.tieneSena.value : this.tieneSena,
      fierroPuesto: data.fierroPuesto.present
          ? data.fierroPuesto.value
          : this.fierroPuesto,
      fotoPath: data.fotoPath.present ? data.fotoPath.value : this.fotoPath,
      origen: data.origen.present ? data.origen.value : this.origen,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AnimalGuardado(')
          ..write('creadoEn: $creadoEn, ')
          ..write('creadoPor: $creadoPor, ')
          ..write('actualizadoEn: $actualizadoEn, ')
          ..write('seq: $seq, ')
          ..write('id: $id, ')
          ..write('fincaId: $fincaId, ')
          ..write('marcaId: $marcaId, ')
          ..write('numero: $numero, ')
          ..write('arete: $arete, ')
          ..write('nombre: $nombre, ')
          ..write('sexo: $sexo, ')
          ..write('raza: $raza, ')
          ..write('fechaNacimiento: $fechaNacimiento, ')
          ..write('nacimientoAproximado: $nacimientoAproximado, ')
          ..write('categoriaAlRegistrar: $categoriaAlRegistrar, ')
          ..write('fechaRegistro: $fechaRegistro, ')
          ..write('madreId: $madreId, ')
          ..write('padreId: $padreId, ')
          ..write('padreTexto: $padreTexto, ')
          ..write('loteInicialId: $loteInicialId, ')
          ..write('tieneSena: $tieneSena, ')
          ..write('fierroPuesto: $fierroPuesto, ')
          ..write('fotoPath: $fotoPath, ')
          ..write('origen: $origen')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    creadoEn,
    creadoPor,
    actualizadoEn,
    seq,
    id,
    fincaId,
    marcaId,
    numero,
    arete,
    nombre,
    sexo,
    raza,
    fechaNacimiento,
    nacimientoAproximado,
    categoriaAlRegistrar,
    fechaRegistro,
    madreId,
    padreId,
    padreTexto,
    loteInicialId,
    tieneSena,
    fierroPuesto,
    fotoPath,
    origen,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AnimalGuardado &&
          other.creadoEn == this.creadoEn &&
          other.creadoPor == this.creadoPor &&
          other.actualizadoEn == this.actualizadoEn &&
          other.seq == this.seq &&
          other.id == this.id &&
          other.fincaId == this.fincaId &&
          other.marcaId == this.marcaId &&
          other.numero == this.numero &&
          other.arete == this.arete &&
          other.nombre == this.nombre &&
          other.sexo == this.sexo &&
          other.raza == this.raza &&
          other.fechaNacimiento == this.fechaNacimiento &&
          other.nacimientoAproximado == this.nacimientoAproximado &&
          other.categoriaAlRegistrar == this.categoriaAlRegistrar &&
          other.fechaRegistro == this.fechaRegistro &&
          other.madreId == this.madreId &&
          other.padreId == this.padreId &&
          other.padreTexto == this.padreTexto &&
          other.loteInicialId == this.loteInicialId &&
          other.tieneSena == this.tieneSena &&
          other.fierroPuesto == this.fierroPuesto &&
          other.fotoPath == this.fotoPath &&
          other.origen == this.origen);
}

class AnimalesCompanion extends UpdateCompanion<AnimalGuardado> {
  final Value<DateTime> creadoEn;
  final Value<String> creadoPor;
  final Value<DateTime> actualizadoEn;
  final Value<int?> seq;
  final Value<String> id;
  final Value<String> fincaId;
  final Value<String> marcaId;
  final Value<String?> numero;
  final Value<String?> arete;
  final Value<String?> nombre;
  final Value<String> sexo;
  final Value<String?> raza;
  final Value<String?> fechaNacimiento;
  final Value<bool> nacimientoAproximado;
  final Value<String> categoriaAlRegistrar;
  final Value<String> fechaRegistro;
  final Value<String?> madreId;
  final Value<String?> padreId;
  final Value<String?> padreTexto;
  final Value<String?> loteInicialId;
  final Value<bool?> tieneSena;
  final Value<bool?> fierroPuesto;
  final Value<String?> fotoPath;
  final Value<String> origen;
  final Value<int> rowid;
  const AnimalesCompanion({
    this.creadoEn = const Value.absent(),
    this.creadoPor = const Value.absent(),
    this.actualizadoEn = const Value.absent(),
    this.seq = const Value.absent(),
    this.id = const Value.absent(),
    this.fincaId = const Value.absent(),
    this.marcaId = const Value.absent(),
    this.numero = const Value.absent(),
    this.arete = const Value.absent(),
    this.nombre = const Value.absent(),
    this.sexo = const Value.absent(),
    this.raza = const Value.absent(),
    this.fechaNacimiento = const Value.absent(),
    this.nacimientoAproximado = const Value.absent(),
    this.categoriaAlRegistrar = const Value.absent(),
    this.fechaRegistro = const Value.absent(),
    this.madreId = const Value.absent(),
    this.padreId = const Value.absent(),
    this.padreTexto = const Value.absent(),
    this.loteInicialId = const Value.absent(),
    this.tieneSena = const Value.absent(),
    this.fierroPuesto = const Value.absent(),
    this.fotoPath = const Value.absent(),
    this.origen = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AnimalesCompanion.insert({
    required DateTime creadoEn,
    required String creadoPor,
    required DateTime actualizadoEn,
    this.seq = const Value.absent(),
    required String id,
    required String fincaId,
    required String marcaId,
    this.numero = const Value.absent(),
    this.arete = const Value.absent(),
    this.nombre = const Value.absent(),
    required String sexo,
    this.raza = const Value.absent(),
    this.fechaNacimiento = const Value.absent(),
    this.nacimientoAproximado = const Value.absent(),
    required String categoriaAlRegistrar,
    required String fechaRegistro,
    this.madreId = const Value.absent(),
    this.padreId = const Value.absent(),
    this.padreTexto = const Value.absent(),
    this.loteInicialId = const Value.absent(),
    this.tieneSena = const Value.absent(),
    this.fierroPuesto = const Value.absent(),
    this.fotoPath = const Value.absent(),
    required String origen,
    this.rowid = const Value.absent(),
  }) : creadoEn = Value(creadoEn),
       creadoPor = Value(creadoPor),
       actualizadoEn = Value(actualizadoEn),
       id = Value(id),
       fincaId = Value(fincaId),
       marcaId = Value(marcaId),
       sexo = Value(sexo),
       categoriaAlRegistrar = Value(categoriaAlRegistrar),
       fechaRegistro = Value(fechaRegistro),
       origen = Value(origen);
  static Insertable<AnimalGuardado> custom({
    Expression<DateTime>? creadoEn,
    Expression<String>? creadoPor,
    Expression<DateTime>? actualizadoEn,
    Expression<int>? seq,
    Expression<String>? id,
    Expression<String>? fincaId,
    Expression<String>? marcaId,
    Expression<String>? numero,
    Expression<String>? arete,
    Expression<String>? nombre,
    Expression<String>? sexo,
    Expression<String>? raza,
    Expression<String>? fechaNacimiento,
    Expression<bool>? nacimientoAproximado,
    Expression<String>? categoriaAlRegistrar,
    Expression<String>? fechaRegistro,
    Expression<String>? madreId,
    Expression<String>? padreId,
    Expression<String>? padreTexto,
    Expression<String>? loteInicialId,
    Expression<bool>? tieneSena,
    Expression<bool>? fierroPuesto,
    Expression<String>? fotoPath,
    Expression<String>? origen,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (creadoEn != null) 'creado_en': creadoEn,
      if (creadoPor != null) 'creado_por': creadoPor,
      if (actualizadoEn != null) 'actualizado_en': actualizadoEn,
      if (seq != null) 'seq': seq,
      if (id != null) 'id': id,
      if (fincaId != null) 'finca_id': fincaId,
      if (marcaId != null) 'marca_id': marcaId,
      if (numero != null) 'numero': numero,
      if (arete != null) 'arete': arete,
      if (nombre != null) 'nombre': nombre,
      if (sexo != null) 'sexo': sexo,
      if (raza != null) 'raza': raza,
      if (fechaNacimiento != null) 'fecha_nacimiento': fechaNacimiento,
      if (nacimientoAproximado != null)
        'nacimiento_aproximado': nacimientoAproximado,
      if (categoriaAlRegistrar != null)
        'categoria_al_registrar': categoriaAlRegistrar,
      if (fechaRegistro != null) 'fecha_registro': fechaRegistro,
      if (madreId != null) 'madre_id': madreId,
      if (padreId != null) 'padre_id': padreId,
      if (padreTexto != null) 'padre_texto': padreTexto,
      if (loteInicialId != null) 'lote_inicial_id': loteInicialId,
      if (tieneSena != null) 'tiene_sena': tieneSena,
      if (fierroPuesto != null) 'fierro_puesto': fierroPuesto,
      if (fotoPath != null) 'foto_path': fotoPath,
      if (origen != null) 'origen': origen,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AnimalesCompanion copyWith({
    Value<DateTime>? creadoEn,
    Value<String>? creadoPor,
    Value<DateTime>? actualizadoEn,
    Value<int?>? seq,
    Value<String>? id,
    Value<String>? fincaId,
    Value<String>? marcaId,
    Value<String?>? numero,
    Value<String?>? arete,
    Value<String?>? nombre,
    Value<String>? sexo,
    Value<String?>? raza,
    Value<String?>? fechaNacimiento,
    Value<bool>? nacimientoAproximado,
    Value<String>? categoriaAlRegistrar,
    Value<String>? fechaRegistro,
    Value<String?>? madreId,
    Value<String?>? padreId,
    Value<String?>? padreTexto,
    Value<String?>? loteInicialId,
    Value<bool?>? tieneSena,
    Value<bool?>? fierroPuesto,
    Value<String?>? fotoPath,
    Value<String>? origen,
    Value<int>? rowid,
  }) {
    return AnimalesCompanion(
      creadoEn: creadoEn ?? this.creadoEn,
      creadoPor: creadoPor ?? this.creadoPor,
      actualizadoEn: actualizadoEn ?? this.actualizadoEn,
      seq: seq ?? this.seq,
      id: id ?? this.id,
      fincaId: fincaId ?? this.fincaId,
      marcaId: marcaId ?? this.marcaId,
      numero: numero ?? this.numero,
      arete: arete ?? this.arete,
      nombre: nombre ?? this.nombre,
      sexo: sexo ?? this.sexo,
      raza: raza ?? this.raza,
      fechaNacimiento: fechaNacimiento ?? this.fechaNacimiento,
      nacimientoAproximado: nacimientoAproximado ?? this.nacimientoAproximado,
      categoriaAlRegistrar: categoriaAlRegistrar ?? this.categoriaAlRegistrar,
      fechaRegistro: fechaRegistro ?? this.fechaRegistro,
      madreId: madreId ?? this.madreId,
      padreId: padreId ?? this.padreId,
      padreTexto: padreTexto ?? this.padreTexto,
      loteInicialId: loteInicialId ?? this.loteInicialId,
      tieneSena: tieneSena ?? this.tieneSena,
      fierroPuesto: fierroPuesto ?? this.fierroPuesto,
      fotoPath: fotoPath ?? this.fotoPath,
      origen: origen ?? this.origen,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (creadoEn.present) {
      map['creado_en'] = Variable<DateTime>(creadoEn.value);
    }
    if (creadoPor.present) {
      map['creado_por'] = Variable<String>(creadoPor.value);
    }
    if (actualizadoEn.present) {
      map['actualizado_en'] = Variable<DateTime>(actualizadoEn.value);
    }
    if (seq.present) {
      map['seq'] = Variable<int>(seq.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (fincaId.present) {
      map['finca_id'] = Variable<String>(fincaId.value);
    }
    if (marcaId.present) {
      map['marca_id'] = Variable<String>(marcaId.value);
    }
    if (numero.present) {
      map['numero'] = Variable<String>(numero.value);
    }
    if (arete.present) {
      map['arete'] = Variable<String>(arete.value);
    }
    if (nombre.present) {
      map['nombre'] = Variable<String>(nombre.value);
    }
    if (sexo.present) {
      map['sexo'] = Variable<String>(sexo.value);
    }
    if (raza.present) {
      map['raza'] = Variable<String>(raza.value);
    }
    if (fechaNacimiento.present) {
      map['fecha_nacimiento'] = Variable<String>(fechaNacimiento.value);
    }
    if (nacimientoAproximado.present) {
      map['nacimiento_aproximado'] = Variable<bool>(nacimientoAproximado.value);
    }
    if (categoriaAlRegistrar.present) {
      map['categoria_al_registrar'] = Variable<String>(
        categoriaAlRegistrar.value,
      );
    }
    if (fechaRegistro.present) {
      map['fecha_registro'] = Variable<String>(fechaRegistro.value);
    }
    if (madreId.present) {
      map['madre_id'] = Variable<String>(madreId.value);
    }
    if (padreId.present) {
      map['padre_id'] = Variable<String>(padreId.value);
    }
    if (padreTexto.present) {
      map['padre_texto'] = Variable<String>(padreTexto.value);
    }
    if (loteInicialId.present) {
      map['lote_inicial_id'] = Variable<String>(loteInicialId.value);
    }
    if (tieneSena.present) {
      map['tiene_sena'] = Variable<bool>(tieneSena.value);
    }
    if (fierroPuesto.present) {
      map['fierro_puesto'] = Variable<bool>(fierroPuesto.value);
    }
    if (fotoPath.present) {
      map['foto_path'] = Variable<String>(fotoPath.value);
    }
    if (origen.present) {
      map['origen'] = Variable<String>(origen.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AnimalesCompanion(')
          ..write('creadoEn: $creadoEn, ')
          ..write('creadoPor: $creadoPor, ')
          ..write('actualizadoEn: $actualizadoEn, ')
          ..write('seq: $seq, ')
          ..write('id: $id, ')
          ..write('fincaId: $fincaId, ')
          ..write('marcaId: $marcaId, ')
          ..write('numero: $numero, ')
          ..write('arete: $arete, ')
          ..write('nombre: $nombre, ')
          ..write('sexo: $sexo, ')
          ..write('raza: $raza, ')
          ..write('fechaNacimiento: $fechaNacimiento, ')
          ..write('nacimientoAproximado: $nacimientoAproximado, ')
          ..write('categoriaAlRegistrar: $categoriaAlRegistrar, ')
          ..write('fechaRegistro: $fechaRegistro, ')
          ..write('madreId: $madreId, ')
          ..write('padreId: $padreId, ')
          ..write('padreTexto: $padreTexto, ')
          ..write('loteInicialId: $loteInicialId, ')
          ..write('tieneSena: $tieneSena, ')
          ..write('fierroPuesto: $fierroPuesto, ')
          ..write('fotoPath: $fotoPath, ')
          ..write('origen: $origen, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $EventosTable extends Eventos
    with TableInfo<$EventosTable, EventoGuardado> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EventosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fincaIdMeta = const VerificationMeta(
    'fincaId',
  );
  @override
  late final GeneratedColumn<String> fincaId = GeneratedColumn<String>(
    'finca_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tipoMeta = const VerificationMeta('tipo');
  @override
  late final GeneratedColumn<String> tipo = GeneratedColumn<String>(
    'tipo',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fechaMeta = const VerificationMeta('fecha');
  @override
  late final GeneratedColumn<String> fecha = GeneratedColumn<String>(
    'fecha',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _animalIdMeta = const VerificationMeta(
    'animalId',
  );
  @override
  late final GeneratedColumn<String> animalId = GeneratedColumn<String>(
    'animal_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _loteIdMeta = const VerificationMeta('loteId');
  @override
  late final GeneratedColumn<String> loteId = GeneratedColumn<String>(
    'lote_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _grupoIdMeta = const VerificationMeta(
    'grupoId',
  );
  @override
  late final GeneratedColumn<String> grupoId = GeneratedColumn<String>(
    'grupo_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _datosMeta = const VerificationMeta('datos');
  @override
  late final GeneratedColumn<String> datos = GeneratedColumn<String>(
    'datos',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _anulaIdMeta = const VerificationMeta(
    'anulaId',
  );
  @override
  late final GeneratedColumn<String> anulaId = GeneratedColumn<String>(
    'anula_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _creadoPorMeta = const VerificationMeta(
    'creadoPor',
  );
  @override
  late final GeneratedColumn<String> creadoPor = GeneratedColumn<String>(
    'creado_por',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dispositivoIdMeta = const VerificationMeta(
    'dispositivoId',
  );
  @override
  late final GeneratedColumn<String> dispositivoId = GeneratedColumn<String>(
    'dispositivo_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _creadoEnMeta = const VerificationMeta(
    'creadoEn',
  );
  @override
  late final GeneratedColumn<DateTime> creadoEn = GeneratedColumn<DateTime>(
    'creado_en',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _seqMeta = const VerificationMeta('seq');
  @override
  late final GeneratedColumn<int> seq = GeneratedColumn<int>(
    'seq',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    fincaId,
    tipo,
    fecha,
    animalId,
    loteId,
    grupoId,
    datos,
    anulaId,
    creadoPor,
    dispositivoId,
    creadoEn,
    seq,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'eventos';
  @override
  VerificationContext validateIntegrity(
    Insertable<EventoGuardado> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('finca_id')) {
      context.handle(
        _fincaIdMeta,
        fincaId.isAcceptableOrUnknown(data['finca_id']!, _fincaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_fincaIdMeta);
    }
    if (data.containsKey('tipo')) {
      context.handle(
        _tipoMeta,
        tipo.isAcceptableOrUnknown(data['tipo']!, _tipoMeta),
      );
    } else if (isInserting) {
      context.missing(_tipoMeta);
    }
    if (data.containsKey('fecha')) {
      context.handle(
        _fechaMeta,
        fecha.isAcceptableOrUnknown(data['fecha']!, _fechaMeta),
      );
    } else if (isInserting) {
      context.missing(_fechaMeta);
    }
    if (data.containsKey('animal_id')) {
      context.handle(
        _animalIdMeta,
        animalId.isAcceptableOrUnknown(data['animal_id']!, _animalIdMeta),
      );
    }
    if (data.containsKey('lote_id')) {
      context.handle(
        _loteIdMeta,
        loteId.isAcceptableOrUnknown(data['lote_id']!, _loteIdMeta),
      );
    }
    if (data.containsKey('grupo_id')) {
      context.handle(
        _grupoIdMeta,
        grupoId.isAcceptableOrUnknown(data['grupo_id']!, _grupoIdMeta),
      );
    }
    if (data.containsKey('datos')) {
      context.handle(
        _datosMeta,
        datos.isAcceptableOrUnknown(data['datos']!, _datosMeta),
      );
    }
    if (data.containsKey('anula_id')) {
      context.handle(
        _anulaIdMeta,
        anulaId.isAcceptableOrUnknown(data['anula_id']!, _anulaIdMeta),
      );
    }
    if (data.containsKey('creado_por')) {
      context.handle(
        _creadoPorMeta,
        creadoPor.isAcceptableOrUnknown(data['creado_por']!, _creadoPorMeta),
      );
    } else if (isInserting) {
      context.missing(_creadoPorMeta);
    }
    if (data.containsKey('dispositivo_id')) {
      context.handle(
        _dispositivoIdMeta,
        dispositivoId.isAcceptableOrUnknown(
          data['dispositivo_id']!,
          _dispositivoIdMeta,
        ),
      );
    }
    if (data.containsKey('creado_en')) {
      context.handle(
        _creadoEnMeta,
        creadoEn.isAcceptableOrUnknown(data['creado_en']!, _creadoEnMeta),
      );
    } else if (isInserting) {
      context.missing(_creadoEnMeta);
    }
    if (data.containsKey('seq')) {
      context.handle(
        _seqMeta,
        seq.isAcceptableOrUnknown(data['seq']!, _seqMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  EventoGuardado map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EventoGuardado(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      fincaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}finca_id'],
      )!,
      tipo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tipo'],
      )!,
      fecha: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fecha'],
      )!,
      animalId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}animal_id'],
      ),
      loteId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lote_id'],
      ),
      grupoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}grupo_id'],
      ),
      datos: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}datos'],
      )!,
      anulaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}anula_id'],
      ),
      creadoPor: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}creado_por'],
      )!,
      dispositivoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dispositivo_id'],
      ),
      creadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}creado_en'],
      )!,
      seq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seq'],
      ),
    );
  }

  @override
  $EventosTable createAlias(String alias) {
    return $EventosTable(attachedDatabase, alias);
  }
}

class EventoGuardado extends DataClass implements Insertable<EventoGuardado> {
  final String id;
  final String fincaId;
  final String tipo;
  final String fecha;
  final String? animalId;
  final String? loteId;
  final String? grupoId;
  final String datos;
  final String? anulaId;
  final String creadoPor;
  final String? dispositivoId;
  final DateTime creadoEn;
  final int? seq;
  const EventoGuardado({
    required this.id,
    required this.fincaId,
    required this.tipo,
    required this.fecha,
    this.animalId,
    this.loteId,
    this.grupoId,
    required this.datos,
    this.anulaId,
    required this.creadoPor,
    this.dispositivoId,
    required this.creadoEn,
    this.seq,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['finca_id'] = Variable<String>(fincaId);
    map['tipo'] = Variable<String>(tipo);
    map['fecha'] = Variable<String>(fecha);
    if (!nullToAbsent || animalId != null) {
      map['animal_id'] = Variable<String>(animalId);
    }
    if (!nullToAbsent || loteId != null) {
      map['lote_id'] = Variable<String>(loteId);
    }
    if (!nullToAbsent || grupoId != null) {
      map['grupo_id'] = Variable<String>(grupoId);
    }
    map['datos'] = Variable<String>(datos);
    if (!nullToAbsent || anulaId != null) {
      map['anula_id'] = Variable<String>(anulaId);
    }
    map['creado_por'] = Variable<String>(creadoPor);
    if (!nullToAbsent || dispositivoId != null) {
      map['dispositivo_id'] = Variable<String>(dispositivoId);
    }
    map['creado_en'] = Variable<DateTime>(creadoEn);
    if (!nullToAbsent || seq != null) {
      map['seq'] = Variable<int>(seq);
    }
    return map;
  }

  EventosCompanion toCompanion(bool nullToAbsent) {
    return EventosCompanion(
      id: Value(id),
      fincaId: Value(fincaId),
      tipo: Value(tipo),
      fecha: Value(fecha),
      animalId: animalId == null && nullToAbsent
          ? const Value.absent()
          : Value(animalId),
      loteId: loteId == null && nullToAbsent
          ? const Value.absent()
          : Value(loteId),
      grupoId: grupoId == null && nullToAbsent
          ? const Value.absent()
          : Value(grupoId),
      datos: Value(datos),
      anulaId: anulaId == null && nullToAbsent
          ? const Value.absent()
          : Value(anulaId),
      creadoPor: Value(creadoPor),
      dispositivoId: dispositivoId == null && nullToAbsent
          ? const Value.absent()
          : Value(dispositivoId),
      creadoEn: Value(creadoEn),
      seq: seq == null && nullToAbsent ? const Value.absent() : Value(seq),
    );
  }

  factory EventoGuardado.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EventoGuardado(
      id: serializer.fromJson<String>(json['id']),
      fincaId: serializer.fromJson<String>(json['fincaId']),
      tipo: serializer.fromJson<String>(json['tipo']),
      fecha: serializer.fromJson<String>(json['fecha']),
      animalId: serializer.fromJson<String?>(json['animalId']),
      loteId: serializer.fromJson<String?>(json['loteId']),
      grupoId: serializer.fromJson<String?>(json['grupoId']),
      datos: serializer.fromJson<String>(json['datos']),
      anulaId: serializer.fromJson<String?>(json['anulaId']),
      creadoPor: serializer.fromJson<String>(json['creadoPor']),
      dispositivoId: serializer.fromJson<String?>(json['dispositivoId']),
      creadoEn: serializer.fromJson<DateTime>(json['creadoEn']),
      seq: serializer.fromJson<int?>(json['seq']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'fincaId': serializer.toJson<String>(fincaId),
      'tipo': serializer.toJson<String>(tipo),
      'fecha': serializer.toJson<String>(fecha),
      'animalId': serializer.toJson<String?>(animalId),
      'loteId': serializer.toJson<String?>(loteId),
      'grupoId': serializer.toJson<String?>(grupoId),
      'datos': serializer.toJson<String>(datos),
      'anulaId': serializer.toJson<String?>(anulaId),
      'creadoPor': serializer.toJson<String>(creadoPor),
      'dispositivoId': serializer.toJson<String?>(dispositivoId),
      'creadoEn': serializer.toJson<DateTime>(creadoEn),
      'seq': serializer.toJson<int?>(seq),
    };
  }

  EventoGuardado copyWith({
    String? id,
    String? fincaId,
    String? tipo,
    String? fecha,
    Value<String?> animalId = const Value.absent(),
    Value<String?> loteId = const Value.absent(),
    Value<String?> grupoId = const Value.absent(),
    String? datos,
    Value<String?> anulaId = const Value.absent(),
    String? creadoPor,
    Value<String?> dispositivoId = const Value.absent(),
    DateTime? creadoEn,
    Value<int?> seq = const Value.absent(),
  }) => EventoGuardado(
    id: id ?? this.id,
    fincaId: fincaId ?? this.fincaId,
    tipo: tipo ?? this.tipo,
    fecha: fecha ?? this.fecha,
    animalId: animalId.present ? animalId.value : this.animalId,
    loteId: loteId.present ? loteId.value : this.loteId,
    grupoId: grupoId.present ? grupoId.value : this.grupoId,
    datos: datos ?? this.datos,
    anulaId: anulaId.present ? anulaId.value : this.anulaId,
    creadoPor: creadoPor ?? this.creadoPor,
    dispositivoId: dispositivoId.present
        ? dispositivoId.value
        : this.dispositivoId,
    creadoEn: creadoEn ?? this.creadoEn,
    seq: seq.present ? seq.value : this.seq,
  );
  EventoGuardado copyWithCompanion(EventosCompanion data) {
    return EventoGuardado(
      id: data.id.present ? data.id.value : this.id,
      fincaId: data.fincaId.present ? data.fincaId.value : this.fincaId,
      tipo: data.tipo.present ? data.tipo.value : this.tipo,
      fecha: data.fecha.present ? data.fecha.value : this.fecha,
      animalId: data.animalId.present ? data.animalId.value : this.animalId,
      loteId: data.loteId.present ? data.loteId.value : this.loteId,
      grupoId: data.grupoId.present ? data.grupoId.value : this.grupoId,
      datos: data.datos.present ? data.datos.value : this.datos,
      anulaId: data.anulaId.present ? data.anulaId.value : this.anulaId,
      creadoPor: data.creadoPor.present ? data.creadoPor.value : this.creadoPor,
      dispositivoId: data.dispositivoId.present
          ? data.dispositivoId.value
          : this.dispositivoId,
      creadoEn: data.creadoEn.present ? data.creadoEn.value : this.creadoEn,
      seq: data.seq.present ? data.seq.value : this.seq,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EventoGuardado(')
          ..write('id: $id, ')
          ..write('fincaId: $fincaId, ')
          ..write('tipo: $tipo, ')
          ..write('fecha: $fecha, ')
          ..write('animalId: $animalId, ')
          ..write('loteId: $loteId, ')
          ..write('grupoId: $grupoId, ')
          ..write('datos: $datos, ')
          ..write('anulaId: $anulaId, ')
          ..write('creadoPor: $creadoPor, ')
          ..write('dispositivoId: $dispositivoId, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('seq: $seq')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    fincaId,
    tipo,
    fecha,
    animalId,
    loteId,
    grupoId,
    datos,
    anulaId,
    creadoPor,
    dispositivoId,
    creadoEn,
    seq,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EventoGuardado &&
          other.id == this.id &&
          other.fincaId == this.fincaId &&
          other.tipo == this.tipo &&
          other.fecha == this.fecha &&
          other.animalId == this.animalId &&
          other.loteId == this.loteId &&
          other.grupoId == this.grupoId &&
          other.datos == this.datos &&
          other.anulaId == this.anulaId &&
          other.creadoPor == this.creadoPor &&
          other.dispositivoId == this.dispositivoId &&
          other.creadoEn == this.creadoEn &&
          other.seq == this.seq);
}

class EventosCompanion extends UpdateCompanion<EventoGuardado> {
  final Value<String> id;
  final Value<String> fincaId;
  final Value<String> tipo;
  final Value<String> fecha;
  final Value<String?> animalId;
  final Value<String?> loteId;
  final Value<String?> grupoId;
  final Value<String> datos;
  final Value<String?> anulaId;
  final Value<String> creadoPor;
  final Value<String?> dispositivoId;
  final Value<DateTime> creadoEn;
  final Value<int?> seq;
  final Value<int> rowid;
  const EventosCompanion({
    this.id = const Value.absent(),
    this.fincaId = const Value.absent(),
    this.tipo = const Value.absent(),
    this.fecha = const Value.absent(),
    this.animalId = const Value.absent(),
    this.loteId = const Value.absent(),
    this.grupoId = const Value.absent(),
    this.datos = const Value.absent(),
    this.anulaId = const Value.absent(),
    this.creadoPor = const Value.absent(),
    this.dispositivoId = const Value.absent(),
    this.creadoEn = const Value.absent(),
    this.seq = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EventosCompanion.insert({
    required String id,
    required String fincaId,
    required String tipo,
    required String fecha,
    this.animalId = const Value.absent(),
    this.loteId = const Value.absent(),
    this.grupoId = const Value.absent(),
    this.datos = const Value.absent(),
    this.anulaId = const Value.absent(),
    required String creadoPor,
    this.dispositivoId = const Value.absent(),
    required DateTime creadoEn,
    this.seq = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       fincaId = Value(fincaId),
       tipo = Value(tipo),
       fecha = Value(fecha),
       creadoPor = Value(creadoPor),
       creadoEn = Value(creadoEn);
  static Insertable<EventoGuardado> custom({
    Expression<String>? id,
    Expression<String>? fincaId,
    Expression<String>? tipo,
    Expression<String>? fecha,
    Expression<String>? animalId,
    Expression<String>? loteId,
    Expression<String>? grupoId,
    Expression<String>? datos,
    Expression<String>? anulaId,
    Expression<String>? creadoPor,
    Expression<String>? dispositivoId,
    Expression<DateTime>? creadoEn,
    Expression<int>? seq,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (fincaId != null) 'finca_id': fincaId,
      if (tipo != null) 'tipo': tipo,
      if (fecha != null) 'fecha': fecha,
      if (animalId != null) 'animal_id': animalId,
      if (loteId != null) 'lote_id': loteId,
      if (grupoId != null) 'grupo_id': grupoId,
      if (datos != null) 'datos': datos,
      if (anulaId != null) 'anula_id': anulaId,
      if (creadoPor != null) 'creado_por': creadoPor,
      if (dispositivoId != null) 'dispositivo_id': dispositivoId,
      if (creadoEn != null) 'creado_en': creadoEn,
      if (seq != null) 'seq': seq,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EventosCompanion copyWith({
    Value<String>? id,
    Value<String>? fincaId,
    Value<String>? tipo,
    Value<String>? fecha,
    Value<String?>? animalId,
    Value<String?>? loteId,
    Value<String?>? grupoId,
    Value<String>? datos,
    Value<String?>? anulaId,
    Value<String>? creadoPor,
    Value<String?>? dispositivoId,
    Value<DateTime>? creadoEn,
    Value<int?>? seq,
    Value<int>? rowid,
  }) {
    return EventosCompanion(
      id: id ?? this.id,
      fincaId: fincaId ?? this.fincaId,
      tipo: tipo ?? this.tipo,
      fecha: fecha ?? this.fecha,
      animalId: animalId ?? this.animalId,
      loteId: loteId ?? this.loteId,
      grupoId: grupoId ?? this.grupoId,
      datos: datos ?? this.datos,
      anulaId: anulaId ?? this.anulaId,
      creadoPor: creadoPor ?? this.creadoPor,
      dispositivoId: dispositivoId ?? this.dispositivoId,
      creadoEn: creadoEn ?? this.creadoEn,
      seq: seq ?? this.seq,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (fincaId.present) {
      map['finca_id'] = Variable<String>(fincaId.value);
    }
    if (tipo.present) {
      map['tipo'] = Variable<String>(tipo.value);
    }
    if (fecha.present) {
      map['fecha'] = Variable<String>(fecha.value);
    }
    if (animalId.present) {
      map['animal_id'] = Variable<String>(animalId.value);
    }
    if (loteId.present) {
      map['lote_id'] = Variable<String>(loteId.value);
    }
    if (grupoId.present) {
      map['grupo_id'] = Variable<String>(grupoId.value);
    }
    if (datos.present) {
      map['datos'] = Variable<String>(datos.value);
    }
    if (anulaId.present) {
      map['anula_id'] = Variable<String>(anulaId.value);
    }
    if (creadoPor.present) {
      map['creado_por'] = Variable<String>(creadoPor.value);
    }
    if (dispositivoId.present) {
      map['dispositivo_id'] = Variable<String>(dispositivoId.value);
    }
    if (creadoEn.present) {
      map['creado_en'] = Variable<DateTime>(creadoEn.value);
    }
    if (seq.present) {
      map['seq'] = Variable<int>(seq.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EventosCompanion(')
          ..write('id: $id, ')
          ..write('fincaId: $fincaId, ')
          ..write('tipo: $tipo, ')
          ..write('fecha: $fecha, ')
          ..write('animalId: $animalId, ')
          ..write('loteId: $loteId, ')
          ..write('grupoId: $grupoId, ')
          ..write('datos: $datos, ')
          ..write('anulaId: $anulaId, ')
          ..write('creadoPor: $creadoPor, ')
          ..write('dispositivoId: $dispositivoId, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('seq: $seq, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $EventosPlataTable extends EventosPlata
    with TableInfo<$EventosPlataTable, PlataGuardada> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EventosPlataTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _eventoIdMeta = const VerificationMeta(
    'eventoId',
  );
  @override
  late final GeneratedColumn<String> eventoId = GeneratedColumn<String>(
    'evento_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fincaIdMeta = const VerificationMeta(
    'fincaId',
  );
  @override
  late final GeneratedColumn<String> fincaId = GeneratedColumn<String>(
    'finca_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _montoCentavosMeta = const VerificationMeta(
    'montoCentavos',
  );
  @override
  late final GeneratedColumn<int> montoCentavos = GeneratedColumn<int>(
    'monto_centavos',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _monedaMeta = const VerificationMeta('moneda');
  @override
  late final GeneratedColumn<String> moneda = GeneratedColumn<String>(
    'moneda',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('BOB'),
  );
  static const VerificationMeta _detalleMeta = const VerificationMeta(
    'detalle',
  );
  @override
  late final GeneratedColumn<String> detalle = GeneratedColumn<String>(
    'detalle',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _creadoPorMeta = const VerificationMeta(
    'creadoPor',
  );
  @override
  late final GeneratedColumn<String> creadoPor = GeneratedColumn<String>(
    'creado_por',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _creadoEnMeta = const VerificationMeta(
    'creadoEn',
  );
  @override
  late final GeneratedColumn<DateTime> creadoEn = GeneratedColumn<DateTime>(
    'creado_en',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _seqMeta = const VerificationMeta('seq');
  @override
  late final GeneratedColumn<int> seq = GeneratedColumn<int>(
    'seq',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    eventoId,
    fincaId,
    montoCentavos,
    moneda,
    detalle,
    creadoPor,
    creadoEn,
    seq,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'eventos_plata';
  @override
  VerificationContext validateIntegrity(
    Insertable<PlataGuardada> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('evento_id')) {
      context.handle(
        _eventoIdMeta,
        eventoId.isAcceptableOrUnknown(data['evento_id']!, _eventoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_eventoIdMeta);
    }
    if (data.containsKey('finca_id')) {
      context.handle(
        _fincaIdMeta,
        fincaId.isAcceptableOrUnknown(data['finca_id']!, _fincaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_fincaIdMeta);
    }
    if (data.containsKey('monto_centavos')) {
      context.handle(
        _montoCentavosMeta,
        montoCentavos.isAcceptableOrUnknown(
          data['monto_centavos']!,
          _montoCentavosMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_montoCentavosMeta);
    }
    if (data.containsKey('moneda')) {
      context.handle(
        _monedaMeta,
        moneda.isAcceptableOrUnknown(data['moneda']!, _monedaMeta),
      );
    }
    if (data.containsKey('detalle')) {
      context.handle(
        _detalleMeta,
        detalle.isAcceptableOrUnknown(data['detalle']!, _detalleMeta),
      );
    }
    if (data.containsKey('creado_por')) {
      context.handle(
        _creadoPorMeta,
        creadoPor.isAcceptableOrUnknown(data['creado_por']!, _creadoPorMeta),
      );
    } else if (isInserting) {
      context.missing(_creadoPorMeta);
    }
    if (data.containsKey('creado_en')) {
      context.handle(
        _creadoEnMeta,
        creadoEn.isAcceptableOrUnknown(data['creado_en']!, _creadoEnMeta),
      );
    } else if (isInserting) {
      context.missing(_creadoEnMeta);
    }
    if (data.containsKey('seq')) {
      context.handle(
        _seqMeta,
        seq.isAcceptableOrUnknown(data['seq']!, _seqMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {eventoId};
  @override
  PlataGuardada map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PlataGuardada(
      eventoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}evento_id'],
      )!,
      fincaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}finca_id'],
      )!,
      montoCentavos: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}monto_centavos'],
      )!,
      moneda: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}moneda'],
      )!,
      detalle: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}detalle'],
      ),
      creadoPor: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}creado_por'],
      )!,
      creadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}creado_en'],
      )!,
      seq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seq'],
      ),
    );
  }

  @override
  $EventosPlataTable createAlias(String alias) {
    return $EventosPlataTable(attachedDatabase, alias);
  }
}

class PlataGuardada extends DataClass implements Insertable<PlataGuardada> {
  final String eventoId;
  final String fincaId;
  final int montoCentavos;
  final String moneda;
  final String? detalle;
  final String creadoPor;
  final DateTime creadoEn;
  final int? seq;
  const PlataGuardada({
    required this.eventoId,
    required this.fincaId,
    required this.montoCentavos,
    required this.moneda,
    this.detalle,
    required this.creadoPor,
    required this.creadoEn,
    this.seq,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['evento_id'] = Variable<String>(eventoId);
    map['finca_id'] = Variable<String>(fincaId);
    map['monto_centavos'] = Variable<int>(montoCentavos);
    map['moneda'] = Variable<String>(moneda);
    if (!nullToAbsent || detalle != null) {
      map['detalle'] = Variable<String>(detalle);
    }
    map['creado_por'] = Variable<String>(creadoPor);
    map['creado_en'] = Variable<DateTime>(creadoEn);
    if (!nullToAbsent || seq != null) {
      map['seq'] = Variable<int>(seq);
    }
    return map;
  }

  EventosPlataCompanion toCompanion(bool nullToAbsent) {
    return EventosPlataCompanion(
      eventoId: Value(eventoId),
      fincaId: Value(fincaId),
      montoCentavos: Value(montoCentavos),
      moneda: Value(moneda),
      detalle: detalle == null && nullToAbsent
          ? const Value.absent()
          : Value(detalle),
      creadoPor: Value(creadoPor),
      creadoEn: Value(creadoEn),
      seq: seq == null && nullToAbsent ? const Value.absent() : Value(seq),
    );
  }

  factory PlataGuardada.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PlataGuardada(
      eventoId: serializer.fromJson<String>(json['eventoId']),
      fincaId: serializer.fromJson<String>(json['fincaId']),
      montoCentavos: serializer.fromJson<int>(json['montoCentavos']),
      moneda: serializer.fromJson<String>(json['moneda']),
      detalle: serializer.fromJson<String?>(json['detalle']),
      creadoPor: serializer.fromJson<String>(json['creadoPor']),
      creadoEn: serializer.fromJson<DateTime>(json['creadoEn']),
      seq: serializer.fromJson<int?>(json['seq']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'eventoId': serializer.toJson<String>(eventoId),
      'fincaId': serializer.toJson<String>(fincaId),
      'montoCentavos': serializer.toJson<int>(montoCentavos),
      'moneda': serializer.toJson<String>(moneda),
      'detalle': serializer.toJson<String?>(detalle),
      'creadoPor': serializer.toJson<String>(creadoPor),
      'creadoEn': serializer.toJson<DateTime>(creadoEn),
      'seq': serializer.toJson<int?>(seq),
    };
  }

  PlataGuardada copyWith({
    String? eventoId,
    String? fincaId,
    int? montoCentavos,
    String? moneda,
    Value<String?> detalle = const Value.absent(),
    String? creadoPor,
    DateTime? creadoEn,
    Value<int?> seq = const Value.absent(),
  }) => PlataGuardada(
    eventoId: eventoId ?? this.eventoId,
    fincaId: fincaId ?? this.fincaId,
    montoCentavos: montoCentavos ?? this.montoCentavos,
    moneda: moneda ?? this.moneda,
    detalle: detalle.present ? detalle.value : this.detalle,
    creadoPor: creadoPor ?? this.creadoPor,
    creadoEn: creadoEn ?? this.creadoEn,
    seq: seq.present ? seq.value : this.seq,
  );
  PlataGuardada copyWithCompanion(EventosPlataCompanion data) {
    return PlataGuardada(
      eventoId: data.eventoId.present ? data.eventoId.value : this.eventoId,
      fincaId: data.fincaId.present ? data.fincaId.value : this.fincaId,
      montoCentavos: data.montoCentavos.present
          ? data.montoCentavos.value
          : this.montoCentavos,
      moneda: data.moneda.present ? data.moneda.value : this.moneda,
      detalle: data.detalle.present ? data.detalle.value : this.detalle,
      creadoPor: data.creadoPor.present ? data.creadoPor.value : this.creadoPor,
      creadoEn: data.creadoEn.present ? data.creadoEn.value : this.creadoEn,
      seq: data.seq.present ? data.seq.value : this.seq,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PlataGuardada(')
          ..write('eventoId: $eventoId, ')
          ..write('fincaId: $fincaId, ')
          ..write('montoCentavos: $montoCentavos, ')
          ..write('moneda: $moneda, ')
          ..write('detalle: $detalle, ')
          ..write('creadoPor: $creadoPor, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('seq: $seq')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    eventoId,
    fincaId,
    montoCentavos,
    moneda,
    detalle,
    creadoPor,
    creadoEn,
    seq,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PlataGuardada &&
          other.eventoId == this.eventoId &&
          other.fincaId == this.fincaId &&
          other.montoCentavos == this.montoCentavos &&
          other.moneda == this.moneda &&
          other.detalle == this.detalle &&
          other.creadoPor == this.creadoPor &&
          other.creadoEn == this.creadoEn &&
          other.seq == this.seq);
}

class EventosPlataCompanion extends UpdateCompanion<PlataGuardada> {
  final Value<String> eventoId;
  final Value<String> fincaId;
  final Value<int> montoCentavos;
  final Value<String> moneda;
  final Value<String?> detalle;
  final Value<String> creadoPor;
  final Value<DateTime> creadoEn;
  final Value<int?> seq;
  final Value<int> rowid;
  const EventosPlataCompanion({
    this.eventoId = const Value.absent(),
    this.fincaId = const Value.absent(),
    this.montoCentavos = const Value.absent(),
    this.moneda = const Value.absent(),
    this.detalle = const Value.absent(),
    this.creadoPor = const Value.absent(),
    this.creadoEn = const Value.absent(),
    this.seq = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EventosPlataCompanion.insert({
    required String eventoId,
    required String fincaId,
    required int montoCentavos,
    this.moneda = const Value.absent(),
    this.detalle = const Value.absent(),
    required String creadoPor,
    required DateTime creadoEn,
    this.seq = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : eventoId = Value(eventoId),
       fincaId = Value(fincaId),
       montoCentavos = Value(montoCentavos),
       creadoPor = Value(creadoPor),
       creadoEn = Value(creadoEn);
  static Insertable<PlataGuardada> custom({
    Expression<String>? eventoId,
    Expression<String>? fincaId,
    Expression<int>? montoCentavos,
    Expression<String>? moneda,
    Expression<String>? detalle,
    Expression<String>? creadoPor,
    Expression<DateTime>? creadoEn,
    Expression<int>? seq,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (eventoId != null) 'evento_id': eventoId,
      if (fincaId != null) 'finca_id': fincaId,
      if (montoCentavos != null) 'monto_centavos': montoCentavos,
      if (moneda != null) 'moneda': moneda,
      if (detalle != null) 'detalle': detalle,
      if (creadoPor != null) 'creado_por': creadoPor,
      if (creadoEn != null) 'creado_en': creadoEn,
      if (seq != null) 'seq': seq,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EventosPlataCompanion copyWith({
    Value<String>? eventoId,
    Value<String>? fincaId,
    Value<int>? montoCentavos,
    Value<String>? moneda,
    Value<String?>? detalle,
    Value<String>? creadoPor,
    Value<DateTime>? creadoEn,
    Value<int?>? seq,
    Value<int>? rowid,
  }) {
    return EventosPlataCompanion(
      eventoId: eventoId ?? this.eventoId,
      fincaId: fincaId ?? this.fincaId,
      montoCentavos: montoCentavos ?? this.montoCentavos,
      moneda: moneda ?? this.moneda,
      detalle: detalle ?? this.detalle,
      creadoPor: creadoPor ?? this.creadoPor,
      creadoEn: creadoEn ?? this.creadoEn,
      seq: seq ?? this.seq,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (eventoId.present) {
      map['evento_id'] = Variable<String>(eventoId.value);
    }
    if (fincaId.present) {
      map['finca_id'] = Variable<String>(fincaId.value);
    }
    if (montoCentavos.present) {
      map['monto_centavos'] = Variable<int>(montoCentavos.value);
    }
    if (moneda.present) {
      map['moneda'] = Variable<String>(moneda.value);
    }
    if (detalle.present) {
      map['detalle'] = Variable<String>(detalle.value);
    }
    if (creadoPor.present) {
      map['creado_por'] = Variable<String>(creadoPor.value);
    }
    if (creadoEn.present) {
      map['creado_en'] = Variable<DateTime>(creadoEn.value);
    }
    if (seq.present) {
      map['seq'] = Variable<int>(seq.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EventosPlataCompanion(')
          ..write('eventoId: $eventoId, ')
          ..write('fincaId: $fincaId, ')
          ..write('montoCentavos: $montoCentavos, ')
          ..write('moneda: $moneda, ')
          ..write('detalle: $detalle, ')
          ..write('creadoPor: $creadoPor, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('seq: $seq, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CambiosTable extends Cambios
    with TableInfo<$CambiosTable, CambioGuardado> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CambiosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fincaIdMeta = const VerificationMeta(
    'fincaId',
  );
  @override
  late final GeneratedColumn<String> fincaId = GeneratedColumn<String>(
    'finca_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tablaMeta = const VerificationMeta('tabla');
  @override
  late final GeneratedColumn<String> tabla = GeneratedColumn<String>(
    'tabla',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _filaIdMeta = const VerificationMeta('filaId');
  @override
  late final GeneratedColumn<String> filaId = GeneratedColumn<String>(
    'fila_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _campoMeta = const VerificationMeta('campo');
  @override
  late final GeneratedColumn<String> campo = GeneratedColumn<String>(
    'campo',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _antesMeta = const VerificationMeta('antes');
  @override
  late final GeneratedColumn<String> antes = GeneratedColumn<String>(
    'antes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _despuesMeta = const VerificationMeta(
    'despues',
  );
  @override
  late final GeneratedColumn<String> despues = GeneratedColumn<String>(
    'despues',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _creadoPorMeta = const VerificationMeta(
    'creadoPor',
  );
  @override
  late final GeneratedColumn<String> creadoPor = GeneratedColumn<String>(
    'creado_por',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _creadoEnMeta = const VerificationMeta(
    'creadoEn',
  );
  @override
  late final GeneratedColumn<DateTime> creadoEn = GeneratedColumn<DateTime>(
    'creado_en',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _seqMeta = const VerificationMeta('seq');
  @override
  late final GeneratedColumn<int> seq = GeneratedColumn<int>(
    'seq',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    fincaId,
    tabla,
    filaId,
    campo,
    antes,
    despues,
    creadoPor,
    creadoEn,
    seq,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cambios';
  @override
  VerificationContext validateIntegrity(
    Insertable<CambioGuardado> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('finca_id')) {
      context.handle(
        _fincaIdMeta,
        fincaId.isAcceptableOrUnknown(data['finca_id']!, _fincaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_fincaIdMeta);
    }
    if (data.containsKey('tabla')) {
      context.handle(
        _tablaMeta,
        tabla.isAcceptableOrUnknown(data['tabla']!, _tablaMeta),
      );
    } else if (isInserting) {
      context.missing(_tablaMeta);
    }
    if (data.containsKey('fila_id')) {
      context.handle(
        _filaIdMeta,
        filaId.isAcceptableOrUnknown(data['fila_id']!, _filaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_filaIdMeta);
    }
    if (data.containsKey('campo')) {
      context.handle(
        _campoMeta,
        campo.isAcceptableOrUnknown(data['campo']!, _campoMeta),
      );
    } else if (isInserting) {
      context.missing(_campoMeta);
    }
    if (data.containsKey('antes')) {
      context.handle(
        _antesMeta,
        antes.isAcceptableOrUnknown(data['antes']!, _antesMeta),
      );
    }
    if (data.containsKey('despues')) {
      context.handle(
        _despuesMeta,
        despues.isAcceptableOrUnknown(data['despues']!, _despuesMeta),
      );
    }
    if (data.containsKey('creado_por')) {
      context.handle(
        _creadoPorMeta,
        creadoPor.isAcceptableOrUnknown(data['creado_por']!, _creadoPorMeta),
      );
    } else if (isInserting) {
      context.missing(_creadoPorMeta);
    }
    if (data.containsKey('creado_en')) {
      context.handle(
        _creadoEnMeta,
        creadoEn.isAcceptableOrUnknown(data['creado_en']!, _creadoEnMeta),
      );
    } else if (isInserting) {
      context.missing(_creadoEnMeta);
    }
    if (data.containsKey('seq')) {
      context.handle(
        _seqMeta,
        seq.isAcceptableOrUnknown(data['seq']!, _seqMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CambioGuardado map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CambioGuardado(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      fincaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}finca_id'],
      )!,
      tabla: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tabla'],
      )!,
      filaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fila_id'],
      )!,
      campo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}campo'],
      )!,
      antes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}antes'],
      ),
      despues: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}despues'],
      ),
      creadoPor: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}creado_por'],
      )!,
      creadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}creado_en'],
      )!,
      seq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seq'],
      ),
    );
  }

  @override
  $CambiosTable createAlias(String alias) {
    return $CambiosTable(attachedDatabase, alias);
  }
}

class CambioGuardado extends DataClass implements Insertable<CambioGuardado> {
  final String id;
  final String fincaId;
  final String tabla;
  final String filaId;
  final String campo;
  final String? antes;
  final String? despues;
  final String creadoPor;
  final DateTime creadoEn;
  final int? seq;
  const CambioGuardado({
    required this.id,
    required this.fincaId,
    required this.tabla,
    required this.filaId,
    required this.campo,
    this.antes,
    this.despues,
    required this.creadoPor,
    required this.creadoEn,
    this.seq,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['finca_id'] = Variable<String>(fincaId);
    map['tabla'] = Variable<String>(tabla);
    map['fila_id'] = Variable<String>(filaId);
    map['campo'] = Variable<String>(campo);
    if (!nullToAbsent || antes != null) {
      map['antes'] = Variable<String>(antes);
    }
    if (!nullToAbsent || despues != null) {
      map['despues'] = Variable<String>(despues);
    }
    map['creado_por'] = Variable<String>(creadoPor);
    map['creado_en'] = Variable<DateTime>(creadoEn);
    if (!nullToAbsent || seq != null) {
      map['seq'] = Variable<int>(seq);
    }
    return map;
  }

  CambiosCompanion toCompanion(bool nullToAbsent) {
    return CambiosCompanion(
      id: Value(id),
      fincaId: Value(fincaId),
      tabla: Value(tabla),
      filaId: Value(filaId),
      campo: Value(campo),
      antes: antes == null && nullToAbsent
          ? const Value.absent()
          : Value(antes),
      despues: despues == null && nullToAbsent
          ? const Value.absent()
          : Value(despues),
      creadoPor: Value(creadoPor),
      creadoEn: Value(creadoEn),
      seq: seq == null && nullToAbsent ? const Value.absent() : Value(seq),
    );
  }

  factory CambioGuardado.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CambioGuardado(
      id: serializer.fromJson<String>(json['id']),
      fincaId: serializer.fromJson<String>(json['fincaId']),
      tabla: serializer.fromJson<String>(json['tabla']),
      filaId: serializer.fromJson<String>(json['filaId']),
      campo: serializer.fromJson<String>(json['campo']),
      antes: serializer.fromJson<String?>(json['antes']),
      despues: serializer.fromJson<String?>(json['despues']),
      creadoPor: serializer.fromJson<String>(json['creadoPor']),
      creadoEn: serializer.fromJson<DateTime>(json['creadoEn']),
      seq: serializer.fromJson<int?>(json['seq']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'fincaId': serializer.toJson<String>(fincaId),
      'tabla': serializer.toJson<String>(tabla),
      'filaId': serializer.toJson<String>(filaId),
      'campo': serializer.toJson<String>(campo),
      'antes': serializer.toJson<String?>(antes),
      'despues': serializer.toJson<String?>(despues),
      'creadoPor': serializer.toJson<String>(creadoPor),
      'creadoEn': serializer.toJson<DateTime>(creadoEn),
      'seq': serializer.toJson<int?>(seq),
    };
  }

  CambioGuardado copyWith({
    String? id,
    String? fincaId,
    String? tabla,
    String? filaId,
    String? campo,
    Value<String?> antes = const Value.absent(),
    Value<String?> despues = const Value.absent(),
    String? creadoPor,
    DateTime? creadoEn,
    Value<int?> seq = const Value.absent(),
  }) => CambioGuardado(
    id: id ?? this.id,
    fincaId: fincaId ?? this.fincaId,
    tabla: tabla ?? this.tabla,
    filaId: filaId ?? this.filaId,
    campo: campo ?? this.campo,
    antes: antes.present ? antes.value : this.antes,
    despues: despues.present ? despues.value : this.despues,
    creadoPor: creadoPor ?? this.creadoPor,
    creadoEn: creadoEn ?? this.creadoEn,
    seq: seq.present ? seq.value : this.seq,
  );
  CambioGuardado copyWithCompanion(CambiosCompanion data) {
    return CambioGuardado(
      id: data.id.present ? data.id.value : this.id,
      fincaId: data.fincaId.present ? data.fincaId.value : this.fincaId,
      tabla: data.tabla.present ? data.tabla.value : this.tabla,
      filaId: data.filaId.present ? data.filaId.value : this.filaId,
      campo: data.campo.present ? data.campo.value : this.campo,
      antes: data.antes.present ? data.antes.value : this.antes,
      despues: data.despues.present ? data.despues.value : this.despues,
      creadoPor: data.creadoPor.present ? data.creadoPor.value : this.creadoPor,
      creadoEn: data.creadoEn.present ? data.creadoEn.value : this.creadoEn,
      seq: data.seq.present ? data.seq.value : this.seq,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CambioGuardado(')
          ..write('id: $id, ')
          ..write('fincaId: $fincaId, ')
          ..write('tabla: $tabla, ')
          ..write('filaId: $filaId, ')
          ..write('campo: $campo, ')
          ..write('antes: $antes, ')
          ..write('despues: $despues, ')
          ..write('creadoPor: $creadoPor, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('seq: $seq')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    fincaId,
    tabla,
    filaId,
    campo,
    antes,
    despues,
    creadoPor,
    creadoEn,
    seq,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CambioGuardado &&
          other.id == this.id &&
          other.fincaId == this.fincaId &&
          other.tabla == this.tabla &&
          other.filaId == this.filaId &&
          other.campo == this.campo &&
          other.antes == this.antes &&
          other.despues == this.despues &&
          other.creadoPor == this.creadoPor &&
          other.creadoEn == this.creadoEn &&
          other.seq == this.seq);
}

class CambiosCompanion extends UpdateCompanion<CambioGuardado> {
  final Value<String> id;
  final Value<String> fincaId;
  final Value<String> tabla;
  final Value<String> filaId;
  final Value<String> campo;
  final Value<String?> antes;
  final Value<String?> despues;
  final Value<String> creadoPor;
  final Value<DateTime> creadoEn;
  final Value<int?> seq;
  final Value<int> rowid;
  const CambiosCompanion({
    this.id = const Value.absent(),
    this.fincaId = const Value.absent(),
    this.tabla = const Value.absent(),
    this.filaId = const Value.absent(),
    this.campo = const Value.absent(),
    this.antes = const Value.absent(),
    this.despues = const Value.absent(),
    this.creadoPor = const Value.absent(),
    this.creadoEn = const Value.absent(),
    this.seq = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CambiosCompanion.insert({
    required String id,
    required String fincaId,
    required String tabla,
    required String filaId,
    required String campo,
    this.antes = const Value.absent(),
    this.despues = const Value.absent(),
    required String creadoPor,
    required DateTime creadoEn,
    this.seq = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       fincaId = Value(fincaId),
       tabla = Value(tabla),
       filaId = Value(filaId),
       campo = Value(campo),
       creadoPor = Value(creadoPor),
       creadoEn = Value(creadoEn);
  static Insertable<CambioGuardado> custom({
    Expression<String>? id,
    Expression<String>? fincaId,
    Expression<String>? tabla,
    Expression<String>? filaId,
    Expression<String>? campo,
    Expression<String>? antes,
    Expression<String>? despues,
    Expression<String>? creadoPor,
    Expression<DateTime>? creadoEn,
    Expression<int>? seq,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (fincaId != null) 'finca_id': fincaId,
      if (tabla != null) 'tabla': tabla,
      if (filaId != null) 'fila_id': filaId,
      if (campo != null) 'campo': campo,
      if (antes != null) 'antes': antes,
      if (despues != null) 'despues': despues,
      if (creadoPor != null) 'creado_por': creadoPor,
      if (creadoEn != null) 'creado_en': creadoEn,
      if (seq != null) 'seq': seq,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CambiosCompanion copyWith({
    Value<String>? id,
    Value<String>? fincaId,
    Value<String>? tabla,
    Value<String>? filaId,
    Value<String>? campo,
    Value<String?>? antes,
    Value<String?>? despues,
    Value<String>? creadoPor,
    Value<DateTime>? creadoEn,
    Value<int?>? seq,
    Value<int>? rowid,
  }) {
    return CambiosCompanion(
      id: id ?? this.id,
      fincaId: fincaId ?? this.fincaId,
      tabla: tabla ?? this.tabla,
      filaId: filaId ?? this.filaId,
      campo: campo ?? this.campo,
      antes: antes ?? this.antes,
      despues: despues ?? this.despues,
      creadoPor: creadoPor ?? this.creadoPor,
      creadoEn: creadoEn ?? this.creadoEn,
      seq: seq ?? this.seq,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (fincaId.present) {
      map['finca_id'] = Variable<String>(fincaId.value);
    }
    if (tabla.present) {
      map['tabla'] = Variable<String>(tabla.value);
    }
    if (filaId.present) {
      map['fila_id'] = Variable<String>(filaId.value);
    }
    if (campo.present) {
      map['campo'] = Variable<String>(campo.value);
    }
    if (antes.present) {
      map['antes'] = Variable<String>(antes.value);
    }
    if (despues.present) {
      map['despues'] = Variable<String>(despues.value);
    }
    if (creadoPor.present) {
      map['creado_por'] = Variable<String>(creadoPor.value);
    }
    if (creadoEn.present) {
      map['creado_en'] = Variable<DateTime>(creadoEn.value);
    }
    if (seq.present) {
      map['seq'] = Variable<int>(seq.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CambiosCompanion(')
          ..write('id: $id, ')
          ..write('fincaId: $fincaId, ')
          ..write('tabla: $tabla, ')
          ..write('filaId: $filaId, ')
          ..write('campo: $campo, ')
          ..write('antes: $antes, ')
          ..write('despues: $despues, ')
          ..write('creadoPor: $creadoPor, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('seq: $seq, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ColaPorSubirTable extends ColaPorSubir
    with TableInfo<$ColaPorSubirTable, EntradaCola> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ColaPorSubirTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _tablaMeta = const VerificationMeta('tabla');
  @override
  late final GeneratedColumn<String> tabla = GeneratedColumn<String>(
    'tabla',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _filaIdMeta = const VerificationMeta('filaId');
  @override
  late final GeneratedColumn<String> filaId = GeneratedColumn<String>(
    'fila_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _operacionMeta = const VerificationMeta(
    'operacion',
  );
  @override
  late final GeneratedColumn<String> operacion = GeneratedColumn<String>(
    'operacion',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _intentosMeta = const VerificationMeta(
    'intentos',
  );
  @override
  late final GeneratedColumn<int> intentos = GeneratedColumn<int>(
    'intentos',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _ultimoErrorMeta = const VerificationMeta(
    'ultimoError',
  );
  @override
  late final GeneratedColumn<String> ultimoError = GeneratedColumn<String>(
    'ultimo_error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _creadoEnMeta = const VerificationMeta(
    'creadoEn',
  );
  @override
  late final GeneratedColumn<DateTime> creadoEn = GeneratedColumn<DateTime>(
    'creado_en',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    tabla,
    filaId,
    operacion,
    payload,
    intentos,
    ultimoError,
    creadoEn,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cola_por_subir';
  @override
  VerificationContext validateIntegrity(
    Insertable<EntradaCola> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('tabla')) {
      context.handle(
        _tablaMeta,
        tabla.isAcceptableOrUnknown(data['tabla']!, _tablaMeta),
      );
    } else if (isInserting) {
      context.missing(_tablaMeta);
    }
    if (data.containsKey('fila_id')) {
      context.handle(
        _filaIdMeta,
        filaId.isAcceptableOrUnknown(data['fila_id']!, _filaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_filaIdMeta);
    }
    if (data.containsKey('operacion')) {
      context.handle(
        _operacionMeta,
        operacion.isAcceptableOrUnknown(data['operacion']!, _operacionMeta),
      );
    } else if (isInserting) {
      context.missing(_operacionMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    if (data.containsKey('intentos')) {
      context.handle(
        _intentosMeta,
        intentos.isAcceptableOrUnknown(data['intentos']!, _intentosMeta),
      );
    }
    if (data.containsKey('ultimo_error')) {
      context.handle(
        _ultimoErrorMeta,
        ultimoError.isAcceptableOrUnknown(
          data['ultimo_error']!,
          _ultimoErrorMeta,
        ),
      );
    }
    if (data.containsKey('creado_en')) {
      context.handle(
        _creadoEnMeta,
        creadoEn.isAcceptableOrUnknown(data['creado_en']!, _creadoEnMeta),
      );
    } else if (isInserting) {
      context.missing(_creadoEnMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  EntradaCola map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EntradaCola(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      tabla: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tabla'],
      )!,
      filaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fila_id'],
      )!,
      operacion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}operacion'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
      intentos: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}intentos'],
      )!,
      ultimoError: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ultimo_error'],
      ),
      creadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}creado_en'],
      )!,
    );
  }

  @override
  $ColaPorSubirTable createAlias(String alias) {
    return $ColaPorSubirTable(attachedDatabase, alias);
  }
}

class EntradaCola extends DataClass implements Insertable<EntradaCola> {
  final int id;
  final String tabla;
  final String filaId;

  /// 'insert' o 'update'.
  final String operacion;

  /// La fila tal como va al servidor (columnas de Postgres), en JSON.
  final String payload;
  final int intentos;
  final String? ultimoError;
  final DateTime creadoEn;
  const EntradaCola({
    required this.id,
    required this.tabla,
    required this.filaId,
    required this.operacion,
    required this.payload,
    required this.intentos,
    this.ultimoError,
    required this.creadoEn,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['tabla'] = Variable<String>(tabla);
    map['fila_id'] = Variable<String>(filaId);
    map['operacion'] = Variable<String>(operacion);
    map['payload'] = Variable<String>(payload);
    map['intentos'] = Variable<int>(intentos);
    if (!nullToAbsent || ultimoError != null) {
      map['ultimo_error'] = Variable<String>(ultimoError);
    }
    map['creado_en'] = Variable<DateTime>(creadoEn);
    return map;
  }

  ColaPorSubirCompanion toCompanion(bool nullToAbsent) {
    return ColaPorSubirCompanion(
      id: Value(id),
      tabla: Value(tabla),
      filaId: Value(filaId),
      operacion: Value(operacion),
      payload: Value(payload),
      intentos: Value(intentos),
      ultimoError: ultimoError == null && nullToAbsent
          ? const Value.absent()
          : Value(ultimoError),
      creadoEn: Value(creadoEn),
    );
  }

  factory EntradaCola.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EntradaCola(
      id: serializer.fromJson<int>(json['id']),
      tabla: serializer.fromJson<String>(json['tabla']),
      filaId: serializer.fromJson<String>(json['filaId']),
      operacion: serializer.fromJson<String>(json['operacion']),
      payload: serializer.fromJson<String>(json['payload']),
      intentos: serializer.fromJson<int>(json['intentos']),
      ultimoError: serializer.fromJson<String?>(json['ultimoError']),
      creadoEn: serializer.fromJson<DateTime>(json['creadoEn']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'tabla': serializer.toJson<String>(tabla),
      'filaId': serializer.toJson<String>(filaId),
      'operacion': serializer.toJson<String>(operacion),
      'payload': serializer.toJson<String>(payload),
      'intentos': serializer.toJson<int>(intentos),
      'ultimoError': serializer.toJson<String?>(ultimoError),
      'creadoEn': serializer.toJson<DateTime>(creadoEn),
    };
  }

  EntradaCola copyWith({
    int? id,
    String? tabla,
    String? filaId,
    String? operacion,
    String? payload,
    int? intentos,
    Value<String?> ultimoError = const Value.absent(),
    DateTime? creadoEn,
  }) => EntradaCola(
    id: id ?? this.id,
    tabla: tabla ?? this.tabla,
    filaId: filaId ?? this.filaId,
    operacion: operacion ?? this.operacion,
    payload: payload ?? this.payload,
    intentos: intentos ?? this.intentos,
    ultimoError: ultimoError.present ? ultimoError.value : this.ultimoError,
    creadoEn: creadoEn ?? this.creadoEn,
  );
  EntradaCola copyWithCompanion(ColaPorSubirCompanion data) {
    return EntradaCola(
      id: data.id.present ? data.id.value : this.id,
      tabla: data.tabla.present ? data.tabla.value : this.tabla,
      filaId: data.filaId.present ? data.filaId.value : this.filaId,
      operacion: data.operacion.present ? data.operacion.value : this.operacion,
      payload: data.payload.present ? data.payload.value : this.payload,
      intentos: data.intentos.present ? data.intentos.value : this.intentos,
      ultimoError: data.ultimoError.present
          ? data.ultimoError.value
          : this.ultimoError,
      creadoEn: data.creadoEn.present ? data.creadoEn.value : this.creadoEn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EntradaCola(')
          ..write('id: $id, ')
          ..write('tabla: $tabla, ')
          ..write('filaId: $filaId, ')
          ..write('operacion: $operacion, ')
          ..write('payload: $payload, ')
          ..write('intentos: $intentos, ')
          ..write('ultimoError: $ultimoError, ')
          ..write('creadoEn: $creadoEn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    tabla,
    filaId,
    operacion,
    payload,
    intentos,
    ultimoError,
    creadoEn,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EntradaCola &&
          other.id == this.id &&
          other.tabla == this.tabla &&
          other.filaId == this.filaId &&
          other.operacion == this.operacion &&
          other.payload == this.payload &&
          other.intentos == this.intentos &&
          other.ultimoError == this.ultimoError &&
          other.creadoEn == this.creadoEn);
}

class ColaPorSubirCompanion extends UpdateCompanion<EntradaCola> {
  final Value<int> id;
  final Value<String> tabla;
  final Value<String> filaId;
  final Value<String> operacion;
  final Value<String> payload;
  final Value<int> intentos;
  final Value<String?> ultimoError;
  final Value<DateTime> creadoEn;
  const ColaPorSubirCompanion({
    this.id = const Value.absent(),
    this.tabla = const Value.absent(),
    this.filaId = const Value.absent(),
    this.operacion = const Value.absent(),
    this.payload = const Value.absent(),
    this.intentos = const Value.absent(),
    this.ultimoError = const Value.absent(),
    this.creadoEn = const Value.absent(),
  });
  ColaPorSubirCompanion.insert({
    this.id = const Value.absent(),
    required String tabla,
    required String filaId,
    required String operacion,
    required String payload,
    this.intentos = const Value.absent(),
    this.ultimoError = const Value.absent(),
    required DateTime creadoEn,
  }) : tabla = Value(tabla),
       filaId = Value(filaId),
       operacion = Value(operacion),
       payload = Value(payload),
       creadoEn = Value(creadoEn);
  static Insertable<EntradaCola> custom({
    Expression<int>? id,
    Expression<String>? tabla,
    Expression<String>? filaId,
    Expression<String>? operacion,
    Expression<String>? payload,
    Expression<int>? intentos,
    Expression<String>? ultimoError,
    Expression<DateTime>? creadoEn,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (tabla != null) 'tabla': tabla,
      if (filaId != null) 'fila_id': filaId,
      if (operacion != null) 'operacion': operacion,
      if (payload != null) 'payload': payload,
      if (intentos != null) 'intentos': intentos,
      if (ultimoError != null) 'ultimo_error': ultimoError,
      if (creadoEn != null) 'creado_en': creadoEn,
    });
  }

  ColaPorSubirCompanion copyWith({
    Value<int>? id,
    Value<String>? tabla,
    Value<String>? filaId,
    Value<String>? operacion,
    Value<String>? payload,
    Value<int>? intentos,
    Value<String?>? ultimoError,
    Value<DateTime>? creadoEn,
  }) {
    return ColaPorSubirCompanion(
      id: id ?? this.id,
      tabla: tabla ?? this.tabla,
      filaId: filaId ?? this.filaId,
      operacion: operacion ?? this.operacion,
      payload: payload ?? this.payload,
      intentos: intentos ?? this.intentos,
      ultimoError: ultimoError ?? this.ultimoError,
      creadoEn: creadoEn ?? this.creadoEn,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (tabla.present) {
      map['tabla'] = Variable<String>(tabla.value);
    }
    if (filaId.present) {
      map['fila_id'] = Variable<String>(filaId.value);
    }
    if (operacion.present) {
      map['operacion'] = Variable<String>(operacion.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (intentos.present) {
      map['intentos'] = Variable<int>(intentos.value);
    }
    if (ultimoError.present) {
      map['ultimo_error'] = Variable<String>(ultimoError.value);
    }
    if (creadoEn.present) {
      map['creado_en'] = Variable<DateTime>(creadoEn.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ColaPorSubirCompanion(')
          ..write('id: $id, ')
          ..write('tabla: $tabla, ')
          ..write('filaId: $filaId, ')
          ..write('operacion: $operacion, ')
          ..write('payload: $payload, ')
          ..write('intentos: $intentos, ')
          ..write('ultimoError: $ultimoError, ')
          ..write('creadoEn: $creadoEn')
          ..write(')'))
        .toString();
  }
}

class $FotosPorSubirTable extends FotosPorSubir
    with TableInfo<$FotosPorSubirTable, FotoPorSubir> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FotosPorSubirTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _rutaLocalMeta = const VerificationMeta(
    'rutaLocal',
  );
  @override
  late final GeneratedColumn<String> rutaLocal = GeneratedColumn<String>(
    'ruta_local',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rutaServidorMeta = const VerificationMeta(
    'rutaServidor',
  );
  @override
  late final GeneratedColumn<String> rutaServidor = GeneratedColumn<String>(
    'ruta_servidor',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _intentosMeta = const VerificationMeta(
    'intentos',
  );
  @override
  late final GeneratedColumn<int> intentos = GeneratedColumn<int>(
    'intentos',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _ultimoErrorMeta = const VerificationMeta(
    'ultimoError',
  );
  @override
  late final GeneratedColumn<String> ultimoError = GeneratedColumn<String>(
    'ultimo_error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _creadoEnMeta = const VerificationMeta(
    'creadoEn',
  );
  @override
  late final GeneratedColumn<DateTime> creadoEn = GeneratedColumn<DateTime>(
    'creado_en',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    rutaLocal,
    rutaServidor,
    intentos,
    ultimoError,
    creadoEn,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'fotos_por_subir';
  @override
  VerificationContext validateIntegrity(
    Insertable<FotoPorSubir> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('ruta_local')) {
      context.handle(
        _rutaLocalMeta,
        rutaLocal.isAcceptableOrUnknown(data['ruta_local']!, _rutaLocalMeta),
      );
    } else if (isInserting) {
      context.missing(_rutaLocalMeta);
    }
    if (data.containsKey('ruta_servidor')) {
      context.handle(
        _rutaServidorMeta,
        rutaServidor.isAcceptableOrUnknown(
          data['ruta_servidor']!,
          _rutaServidorMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_rutaServidorMeta);
    }
    if (data.containsKey('intentos')) {
      context.handle(
        _intentosMeta,
        intentos.isAcceptableOrUnknown(data['intentos']!, _intentosMeta),
      );
    }
    if (data.containsKey('ultimo_error')) {
      context.handle(
        _ultimoErrorMeta,
        ultimoError.isAcceptableOrUnknown(
          data['ultimo_error']!,
          _ultimoErrorMeta,
        ),
      );
    }
    if (data.containsKey('creado_en')) {
      context.handle(
        _creadoEnMeta,
        creadoEn.isAcceptableOrUnknown(data['creado_en']!, _creadoEnMeta),
      );
    } else if (isInserting) {
      context.missing(_creadoEnMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FotoPorSubir map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FotoPorSubir(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      rutaLocal: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ruta_local'],
      )!,
      rutaServidor: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ruta_servidor'],
      )!,
      intentos: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}intentos'],
      )!,
      ultimoError: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ultimo_error'],
      ),
      creadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}creado_en'],
      )!,
    );
  }

  @override
  $FotosPorSubirTable createAlias(String alias) {
    return $FotosPorSubirTable(attachedDatabase, alias);
  }
}

class FotoPorSubir extends DataClass implements Insertable<FotoPorSubir> {
  final int id;
  final String rutaLocal;
  final String rutaServidor;
  final int intentos;
  final String? ultimoError;
  final DateTime creadoEn;
  const FotoPorSubir({
    required this.id,
    required this.rutaLocal,
    required this.rutaServidor,
    required this.intentos,
    this.ultimoError,
    required this.creadoEn,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['ruta_local'] = Variable<String>(rutaLocal);
    map['ruta_servidor'] = Variable<String>(rutaServidor);
    map['intentos'] = Variable<int>(intentos);
    if (!nullToAbsent || ultimoError != null) {
      map['ultimo_error'] = Variable<String>(ultimoError);
    }
    map['creado_en'] = Variable<DateTime>(creadoEn);
    return map;
  }

  FotosPorSubirCompanion toCompanion(bool nullToAbsent) {
    return FotosPorSubirCompanion(
      id: Value(id),
      rutaLocal: Value(rutaLocal),
      rutaServidor: Value(rutaServidor),
      intentos: Value(intentos),
      ultimoError: ultimoError == null && nullToAbsent
          ? const Value.absent()
          : Value(ultimoError),
      creadoEn: Value(creadoEn),
    );
  }

  factory FotoPorSubir.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FotoPorSubir(
      id: serializer.fromJson<int>(json['id']),
      rutaLocal: serializer.fromJson<String>(json['rutaLocal']),
      rutaServidor: serializer.fromJson<String>(json['rutaServidor']),
      intentos: serializer.fromJson<int>(json['intentos']),
      ultimoError: serializer.fromJson<String?>(json['ultimoError']),
      creadoEn: serializer.fromJson<DateTime>(json['creadoEn']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'rutaLocal': serializer.toJson<String>(rutaLocal),
      'rutaServidor': serializer.toJson<String>(rutaServidor),
      'intentos': serializer.toJson<int>(intentos),
      'ultimoError': serializer.toJson<String?>(ultimoError),
      'creadoEn': serializer.toJson<DateTime>(creadoEn),
    };
  }

  FotoPorSubir copyWith({
    int? id,
    String? rutaLocal,
    String? rutaServidor,
    int? intentos,
    Value<String?> ultimoError = const Value.absent(),
    DateTime? creadoEn,
  }) => FotoPorSubir(
    id: id ?? this.id,
    rutaLocal: rutaLocal ?? this.rutaLocal,
    rutaServidor: rutaServidor ?? this.rutaServidor,
    intentos: intentos ?? this.intentos,
    ultimoError: ultimoError.present ? ultimoError.value : this.ultimoError,
    creadoEn: creadoEn ?? this.creadoEn,
  );
  FotoPorSubir copyWithCompanion(FotosPorSubirCompanion data) {
    return FotoPorSubir(
      id: data.id.present ? data.id.value : this.id,
      rutaLocal: data.rutaLocal.present ? data.rutaLocal.value : this.rutaLocal,
      rutaServidor: data.rutaServidor.present
          ? data.rutaServidor.value
          : this.rutaServidor,
      intentos: data.intentos.present ? data.intentos.value : this.intentos,
      ultimoError: data.ultimoError.present
          ? data.ultimoError.value
          : this.ultimoError,
      creadoEn: data.creadoEn.present ? data.creadoEn.value : this.creadoEn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FotoPorSubir(')
          ..write('id: $id, ')
          ..write('rutaLocal: $rutaLocal, ')
          ..write('rutaServidor: $rutaServidor, ')
          ..write('intentos: $intentos, ')
          ..write('ultimoError: $ultimoError, ')
          ..write('creadoEn: $creadoEn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, rutaLocal, rutaServidor, intentos, ultimoError, creadoEn);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FotoPorSubir &&
          other.id == this.id &&
          other.rutaLocal == this.rutaLocal &&
          other.rutaServidor == this.rutaServidor &&
          other.intentos == this.intentos &&
          other.ultimoError == this.ultimoError &&
          other.creadoEn == this.creadoEn);
}

class FotosPorSubirCompanion extends UpdateCompanion<FotoPorSubir> {
  final Value<int> id;
  final Value<String> rutaLocal;
  final Value<String> rutaServidor;
  final Value<int> intentos;
  final Value<String?> ultimoError;
  final Value<DateTime> creadoEn;
  const FotosPorSubirCompanion({
    this.id = const Value.absent(),
    this.rutaLocal = const Value.absent(),
    this.rutaServidor = const Value.absent(),
    this.intentos = const Value.absent(),
    this.ultimoError = const Value.absent(),
    this.creadoEn = const Value.absent(),
  });
  FotosPorSubirCompanion.insert({
    this.id = const Value.absent(),
    required String rutaLocal,
    required String rutaServidor,
    this.intentos = const Value.absent(),
    this.ultimoError = const Value.absent(),
    required DateTime creadoEn,
  }) : rutaLocal = Value(rutaLocal),
       rutaServidor = Value(rutaServidor),
       creadoEn = Value(creadoEn);
  static Insertable<FotoPorSubir> custom({
    Expression<int>? id,
    Expression<String>? rutaLocal,
    Expression<String>? rutaServidor,
    Expression<int>? intentos,
    Expression<String>? ultimoError,
    Expression<DateTime>? creadoEn,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (rutaLocal != null) 'ruta_local': rutaLocal,
      if (rutaServidor != null) 'ruta_servidor': rutaServidor,
      if (intentos != null) 'intentos': intentos,
      if (ultimoError != null) 'ultimo_error': ultimoError,
      if (creadoEn != null) 'creado_en': creadoEn,
    });
  }

  FotosPorSubirCompanion copyWith({
    Value<int>? id,
    Value<String>? rutaLocal,
    Value<String>? rutaServidor,
    Value<int>? intentos,
    Value<String?>? ultimoError,
    Value<DateTime>? creadoEn,
  }) {
    return FotosPorSubirCompanion(
      id: id ?? this.id,
      rutaLocal: rutaLocal ?? this.rutaLocal,
      rutaServidor: rutaServidor ?? this.rutaServidor,
      intentos: intentos ?? this.intentos,
      ultimoError: ultimoError ?? this.ultimoError,
      creadoEn: creadoEn ?? this.creadoEn,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (rutaLocal.present) {
      map['ruta_local'] = Variable<String>(rutaLocal.value);
    }
    if (rutaServidor.present) {
      map['ruta_servidor'] = Variable<String>(rutaServidor.value);
    }
    if (intentos.present) {
      map['intentos'] = Variable<int>(intentos.value);
    }
    if (ultimoError.present) {
      map['ultimo_error'] = Variable<String>(ultimoError.value);
    }
    if (creadoEn.present) {
      map['creado_en'] = Variable<DateTime>(creadoEn.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FotosPorSubirCompanion(')
          ..write('id: $id, ')
          ..write('rutaLocal: $rutaLocal, ')
          ..write('rutaServidor: $rutaServidor, ')
          ..write('intentos: $intentos, ')
          ..write('ultimoError: $ultimoError, ')
          ..write('creadoEn: $creadoEn')
          ..write(')'))
        .toString();
  }
}

class $FotosLocalesTable extends FotosLocales
    with TableInfo<$FotosLocalesTable, FotoLocal> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FotosLocalesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _rutaMeta = const VerificationMeta('ruta');
  @override
  late final GeneratedColumn<String> ruta = GeneratedColumn<String>(
    'ruta',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bytesMeta = const VerificationMeta('bytes');
  @override
  late final GeneratedColumn<Uint8List> bytes = GeneratedColumn<Uint8List>(
    'bytes',
    aliasedName,
    false,
    type: DriftSqlType.blob,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _miniaturaMeta = const VerificationMeta(
    'miniatura',
  );
  @override
  late final GeneratedColumn<Uint8List> miniatura = GeneratedColumn<Uint8List>(
    'miniatura',
    aliasedName,
    false,
    type: DriftSqlType.blob,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _creadoEnMeta = const VerificationMeta(
    'creadoEn',
  );
  @override
  late final GeneratedColumn<DateTime> creadoEn = GeneratedColumn<DateTime>(
    'creado_en',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [ruta, bytes, miniatura, creadoEn];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'fotos_locales';
  @override
  VerificationContext validateIntegrity(
    Insertable<FotoLocal> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('ruta')) {
      context.handle(
        _rutaMeta,
        ruta.isAcceptableOrUnknown(data['ruta']!, _rutaMeta),
      );
    } else if (isInserting) {
      context.missing(_rutaMeta);
    }
    if (data.containsKey('bytes')) {
      context.handle(
        _bytesMeta,
        bytes.isAcceptableOrUnknown(data['bytes']!, _bytesMeta),
      );
    } else if (isInserting) {
      context.missing(_bytesMeta);
    }
    if (data.containsKey('miniatura')) {
      context.handle(
        _miniaturaMeta,
        miniatura.isAcceptableOrUnknown(data['miniatura']!, _miniaturaMeta),
      );
    } else if (isInserting) {
      context.missing(_miniaturaMeta);
    }
    if (data.containsKey('creado_en')) {
      context.handle(
        _creadoEnMeta,
        creadoEn.isAcceptableOrUnknown(data['creado_en']!, _creadoEnMeta),
      );
    } else if (isInserting) {
      context.missing(_creadoEnMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {ruta};
  @override
  FotoLocal map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FotoLocal(
      ruta: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ruta'],
      )!,
      bytes: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}bytes'],
      )!,
      miniatura: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}miniatura'],
      )!,
      creadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}creado_en'],
      )!,
    );
  }

  @override
  $FotosLocalesTable createAlias(String alias) {
    return $FotosLocalesTable(attachedDatabase, alias);
  }
}

class FotoLocal extends DataClass implements Insertable<FotoLocal> {
  /// `finca_id/animal_id/uuid.jpg`, la misma que en Storage.
  final String ruta;

  /// La foto de hasta 1.200 px.
  final Uint8List bytes;

  /// La miniatura de 300 px, para las listas.
  final Uint8List miniatura;
  final DateTime creadoEn;
  const FotoLocal({
    required this.ruta,
    required this.bytes,
    required this.miniatura,
    required this.creadoEn,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['ruta'] = Variable<String>(ruta);
    map['bytes'] = Variable<Uint8List>(bytes);
    map['miniatura'] = Variable<Uint8List>(miniatura);
    map['creado_en'] = Variable<DateTime>(creadoEn);
    return map;
  }

  FotosLocalesCompanion toCompanion(bool nullToAbsent) {
    return FotosLocalesCompanion(
      ruta: Value(ruta),
      bytes: Value(bytes),
      miniatura: Value(miniatura),
      creadoEn: Value(creadoEn),
    );
  }

  factory FotoLocal.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FotoLocal(
      ruta: serializer.fromJson<String>(json['ruta']),
      bytes: serializer.fromJson<Uint8List>(json['bytes']),
      miniatura: serializer.fromJson<Uint8List>(json['miniatura']),
      creadoEn: serializer.fromJson<DateTime>(json['creadoEn']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'ruta': serializer.toJson<String>(ruta),
      'bytes': serializer.toJson<Uint8List>(bytes),
      'miniatura': serializer.toJson<Uint8List>(miniatura),
      'creadoEn': serializer.toJson<DateTime>(creadoEn),
    };
  }

  FotoLocal copyWith({
    String? ruta,
    Uint8List? bytes,
    Uint8List? miniatura,
    DateTime? creadoEn,
  }) => FotoLocal(
    ruta: ruta ?? this.ruta,
    bytes: bytes ?? this.bytes,
    miniatura: miniatura ?? this.miniatura,
    creadoEn: creadoEn ?? this.creadoEn,
  );
  FotoLocal copyWithCompanion(FotosLocalesCompanion data) {
    return FotoLocal(
      ruta: data.ruta.present ? data.ruta.value : this.ruta,
      bytes: data.bytes.present ? data.bytes.value : this.bytes,
      miniatura: data.miniatura.present ? data.miniatura.value : this.miniatura,
      creadoEn: data.creadoEn.present ? data.creadoEn.value : this.creadoEn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FotoLocal(')
          ..write('ruta: $ruta, ')
          ..write('bytes: $bytes, ')
          ..write('miniatura: $miniatura, ')
          ..write('creadoEn: $creadoEn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    ruta,
    $driftBlobEquality.hash(bytes),
    $driftBlobEquality.hash(miniatura),
    creadoEn,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FotoLocal &&
          other.ruta == this.ruta &&
          $driftBlobEquality.equals(other.bytes, this.bytes) &&
          $driftBlobEquality.equals(other.miniatura, this.miniatura) &&
          other.creadoEn == this.creadoEn);
}

class FotosLocalesCompanion extends UpdateCompanion<FotoLocal> {
  final Value<String> ruta;
  final Value<Uint8List> bytes;
  final Value<Uint8List> miniatura;
  final Value<DateTime> creadoEn;
  final Value<int> rowid;
  const FotosLocalesCompanion({
    this.ruta = const Value.absent(),
    this.bytes = const Value.absent(),
    this.miniatura = const Value.absent(),
    this.creadoEn = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FotosLocalesCompanion.insert({
    required String ruta,
    required Uint8List bytes,
    required Uint8List miniatura,
    required DateTime creadoEn,
    this.rowid = const Value.absent(),
  }) : ruta = Value(ruta),
       bytes = Value(bytes),
       miniatura = Value(miniatura),
       creadoEn = Value(creadoEn);
  static Insertable<FotoLocal> custom({
    Expression<String>? ruta,
    Expression<Uint8List>? bytes,
    Expression<Uint8List>? miniatura,
    Expression<DateTime>? creadoEn,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (ruta != null) 'ruta': ruta,
      if (bytes != null) 'bytes': bytes,
      if (miniatura != null) 'miniatura': miniatura,
      if (creadoEn != null) 'creado_en': creadoEn,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FotosLocalesCompanion copyWith({
    Value<String>? ruta,
    Value<Uint8List>? bytes,
    Value<Uint8List>? miniatura,
    Value<DateTime>? creadoEn,
    Value<int>? rowid,
  }) {
    return FotosLocalesCompanion(
      ruta: ruta ?? this.ruta,
      bytes: bytes ?? this.bytes,
      miniatura: miniatura ?? this.miniatura,
      creadoEn: creadoEn ?? this.creadoEn,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (ruta.present) {
      map['ruta'] = Variable<String>(ruta.value);
    }
    if (bytes.present) {
      map['bytes'] = Variable<Uint8List>(bytes.value);
    }
    if (miniatura.present) {
      map['miniatura'] = Variable<Uint8List>(miniatura.value);
    }
    if (creadoEn.present) {
      map['creado_en'] = Variable<DateTime>(creadoEn.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FotosLocalesCompanion(')
          ..write('ruta: $ruta, ')
          ..write('bytes: $bytes, ')
          ..write('miniatura: $miniatura, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FotosAnimalTable extends FotosAnimal
    with TableInfo<$FotosAnimalTable, FotoAnimalGuardada> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FotosAnimalTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fincaIdMeta = const VerificationMeta(
    'fincaId',
  );
  @override
  late final GeneratedColumn<String> fincaId = GeneratedColumn<String>(
    'finca_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _animalIdMeta = const VerificationMeta(
    'animalId',
  );
  @override
  late final GeneratedColumn<String> animalId = GeneratedColumn<String>(
    'animal_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rutaMeta = const VerificationMeta('ruta');
  @override
  late final GeneratedColumn<String> ruta = GeneratedColumn<String>(
    'ruta',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fechaMeta = const VerificationMeta('fecha');
  @override
  late final GeneratedColumn<String> fecha = GeneratedColumn<String>(
    'fecha',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _creadoPorMeta = const VerificationMeta(
    'creadoPor',
  );
  @override
  late final GeneratedColumn<String> creadoPor = GeneratedColumn<String>(
    'creado_por',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _creadoEnMeta = const VerificationMeta(
    'creadoEn',
  );
  @override
  late final GeneratedColumn<DateTime> creadoEn = GeneratedColumn<DateTime>(
    'creado_en',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _seqMeta = const VerificationMeta('seq');
  @override
  late final GeneratedColumn<int> seq = GeneratedColumn<int>(
    'seq',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    fincaId,
    animalId,
    ruta,
    fecha,
    creadoPor,
    creadoEn,
    seq,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'fotos_animal';
  @override
  VerificationContext validateIntegrity(
    Insertable<FotoAnimalGuardada> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('finca_id')) {
      context.handle(
        _fincaIdMeta,
        fincaId.isAcceptableOrUnknown(data['finca_id']!, _fincaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_fincaIdMeta);
    }
    if (data.containsKey('animal_id')) {
      context.handle(
        _animalIdMeta,
        animalId.isAcceptableOrUnknown(data['animal_id']!, _animalIdMeta),
      );
    } else if (isInserting) {
      context.missing(_animalIdMeta);
    }
    if (data.containsKey('ruta')) {
      context.handle(
        _rutaMeta,
        ruta.isAcceptableOrUnknown(data['ruta']!, _rutaMeta),
      );
    } else if (isInserting) {
      context.missing(_rutaMeta);
    }
    if (data.containsKey('fecha')) {
      context.handle(
        _fechaMeta,
        fecha.isAcceptableOrUnknown(data['fecha']!, _fechaMeta),
      );
    } else if (isInserting) {
      context.missing(_fechaMeta);
    }
    if (data.containsKey('creado_por')) {
      context.handle(
        _creadoPorMeta,
        creadoPor.isAcceptableOrUnknown(data['creado_por']!, _creadoPorMeta),
      );
    } else if (isInserting) {
      context.missing(_creadoPorMeta);
    }
    if (data.containsKey('creado_en')) {
      context.handle(
        _creadoEnMeta,
        creadoEn.isAcceptableOrUnknown(data['creado_en']!, _creadoEnMeta),
      );
    } else if (isInserting) {
      context.missing(_creadoEnMeta);
    }
    if (data.containsKey('seq')) {
      context.handle(
        _seqMeta,
        seq.isAcceptableOrUnknown(data['seq']!, _seqMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FotoAnimalGuardada map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FotoAnimalGuardada(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      fincaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}finca_id'],
      )!,
      animalId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}animal_id'],
      )!,
      ruta: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ruta'],
      )!,
      fecha: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fecha'],
      )!,
      creadoPor: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}creado_por'],
      )!,
      creadoEn: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}creado_en'],
      )!,
      seq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seq'],
      ),
    );
  }

  @override
  $FotosAnimalTable createAlias(String alias) {
    return $FotosAnimalTable(attachedDatabase, alias);
  }
}

class FotoAnimalGuardada extends DataClass
    implements Insertable<FotoAnimalGuardada> {
  final String id;
  final String fincaId;
  final String animalId;

  /// Ruta en el bucket `fotos`: `finca_id/animal_id/uuid.jpg`.
  final String ruta;

  /// Día en que se sacó: `2026-11-03`.
  final String fecha;
  final String creadoPor;
  final DateTime creadoEn;
  final int? seq;
  const FotoAnimalGuardada({
    required this.id,
    required this.fincaId,
    required this.animalId,
    required this.ruta,
    required this.fecha,
    required this.creadoPor,
    required this.creadoEn,
    this.seq,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['finca_id'] = Variable<String>(fincaId);
    map['animal_id'] = Variable<String>(animalId);
    map['ruta'] = Variable<String>(ruta);
    map['fecha'] = Variable<String>(fecha);
    map['creado_por'] = Variable<String>(creadoPor);
    map['creado_en'] = Variable<DateTime>(creadoEn);
    if (!nullToAbsent || seq != null) {
      map['seq'] = Variable<int>(seq);
    }
    return map;
  }

  FotosAnimalCompanion toCompanion(bool nullToAbsent) {
    return FotosAnimalCompanion(
      id: Value(id),
      fincaId: Value(fincaId),
      animalId: Value(animalId),
      ruta: Value(ruta),
      fecha: Value(fecha),
      creadoPor: Value(creadoPor),
      creadoEn: Value(creadoEn),
      seq: seq == null && nullToAbsent ? const Value.absent() : Value(seq),
    );
  }

  factory FotoAnimalGuardada.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FotoAnimalGuardada(
      id: serializer.fromJson<String>(json['id']),
      fincaId: serializer.fromJson<String>(json['fincaId']),
      animalId: serializer.fromJson<String>(json['animalId']),
      ruta: serializer.fromJson<String>(json['ruta']),
      fecha: serializer.fromJson<String>(json['fecha']),
      creadoPor: serializer.fromJson<String>(json['creadoPor']),
      creadoEn: serializer.fromJson<DateTime>(json['creadoEn']),
      seq: serializer.fromJson<int?>(json['seq']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'fincaId': serializer.toJson<String>(fincaId),
      'animalId': serializer.toJson<String>(animalId),
      'ruta': serializer.toJson<String>(ruta),
      'fecha': serializer.toJson<String>(fecha),
      'creadoPor': serializer.toJson<String>(creadoPor),
      'creadoEn': serializer.toJson<DateTime>(creadoEn),
      'seq': serializer.toJson<int?>(seq),
    };
  }

  FotoAnimalGuardada copyWith({
    String? id,
    String? fincaId,
    String? animalId,
    String? ruta,
    String? fecha,
    String? creadoPor,
    DateTime? creadoEn,
    Value<int?> seq = const Value.absent(),
  }) => FotoAnimalGuardada(
    id: id ?? this.id,
    fincaId: fincaId ?? this.fincaId,
    animalId: animalId ?? this.animalId,
    ruta: ruta ?? this.ruta,
    fecha: fecha ?? this.fecha,
    creadoPor: creadoPor ?? this.creadoPor,
    creadoEn: creadoEn ?? this.creadoEn,
    seq: seq.present ? seq.value : this.seq,
  );
  FotoAnimalGuardada copyWithCompanion(FotosAnimalCompanion data) {
    return FotoAnimalGuardada(
      id: data.id.present ? data.id.value : this.id,
      fincaId: data.fincaId.present ? data.fincaId.value : this.fincaId,
      animalId: data.animalId.present ? data.animalId.value : this.animalId,
      ruta: data.ruta.present ? data.ruta.value : this.ruta,
      fecha: data.fecha.present ? data.fecha.value : this.fecha,
      creadoPor: data.creadoPor.present ? data.creadoPor.value : this.creadoPor,
      creadoEn: data.creadoEn.present ? data.creadoEn.value : this.creadoEn,
      seq: data.seq.present ? data.seq.value : this.seq,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FotoAnimalGuardada(')
          ..write('id: $id, ')
          ..write('fincaId: $fincaId, ')
          ..write('animalId: $animalId, ')
          ..write('ruta: $ruta, ')
          ..write('fecha: $fecha, ')
          ..write('creadoPor: $creadoPor, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('seq: $seq')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, fincaId, animalId, ruta, fecha, creadoPor, creadoEn, seq);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FotoAnimalGuardada &&
          other.id == this.id &&
          other.fincaId == this.fincaId &&
          other.animalId == this.animalId &&
          other.ruta == this.ruta &&
          other.fecha == this.fecha &&
          other.creadoPor == this.creadoPor &&
          other.creadoEn == this.creadoEn &&
          other.seq == this.seq);
}

class FotosAnimalCompanion extends UpdateCompanion<FotoAnimalGuardada> {
  final Value<String> id;
  final Value<String> fincaId;
  final Value<String> animalId;
  final Value<String> ruta;
  final Value<String> fecha;
  final Value<String> creadoPor;
  final Value<DateTime> creadoEn;
  final Value<int?> seq;
  final Value<int> rowid;
  const FotosAnimalCompanion({
    this.id = const Value.absent(),
    this.fincaId = const Value.absent(),
    this.animalId = const Value.absent(),
    this.ruta = const Value.absent(),
    this.fecha = const Value.absent(),
    this.creadoPor = const Value.absent(),
    this.creadoEn = const Value.absent(),
    this.seq = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FotosAnimalCompanion.insert({
    required String id,
    required String fincaId,
    required String animalId,
    required String ruta,
    required String fecha,
    required String creadoPor,
    required DateTime creadoEn,
    this.seq = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       fincaId = Value(fincaId),
       animalId = Value(animalId),
       ruta = Value(ruta),
       fecha = Value(fecha),
       creadoPor = Value(creadoPor),
       creadoEn = Value(creadoEn);
  static Insertable<FotoAnimalGuardada> custom({
    Expression<String>? id,
    Expression<String>? fincaId,
    Expression<String>? animalId,
    Expression<String>? ruta,
    Expression<String>? fecha,
    Expression<String>? creadoPor,
    Expression<DateTime>? creadoEn,
    Expression<int>? seq,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (fincaId != null) 'finca_id': fincaId,
      if (animalId != null) 'animal_id': animalId,
      if (ruta != null) 'ruta': ruta,
      if (fecha != null) 'fecha': fecha,
      if (creadoPor != null) 'creado_por': creadoPor,
      if (creadoEn != null) 'creado_en': creadoEn,
      if (seq != null) 'seq': seq,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FotosAnimalCompanion copyWith({
    Value<String>? id,
    Value<String>? fincaId,
    Value<String>? animalId,
    Value<String>? ruta,
    Value<String>? fecha,
    Value<String>? creadoPor,
    Value<DateTime>? creadoEn,
    Value<int?>? seq,
    Value<int>? rowid,
  }) {
    return FotosAnimalCompanion(
      id: id ?? this.id,
      fincaId: fincaId ?? this.fincaId,
      animalId: animalId ?? this.animalId,
      ruta: ruta ?? this.ruta,
      fecha: fecha ?? this.fecha,
      creadoPor: creadoPor ?? this.creadoPor,
      creadoEn: creadoEn ?? this.creadoEn,
      seq: seq ?? this.seq,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (fincaId.present) {
      map['finca_id'] = Variable<String>(fincaId.value);
    }
    if (animalId.present) {
      map['animal_id'] = Variable<String>(animalId.value);
    }
    if (ruta.present) {
      map['ruta'] = Variable<String>(ruta.value);
    }
    if (fecha.present) {
      map['fecha'] = Variable<String>(fecha.value);
    }
    if (creadoPor.present) {
      map['creado_por'] = Variable<String>(creadoPor.value);
    }
    if (creadoEn.present) {
      map['creado_en'] = Variable<DateTime>(creadoEn.value);
    }
    if (seq.present) {
      map['seq'] = Variable<int>(seq.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FotosAnimalCompanion(')
          ..write('id: $id, ')
          ..write('fincaId: $fincaId, ')
          ..write('animalId: $animalId, ')
          ..write('ruta: $ruta, ')
          ..write('fecha: $fecha, ')
          ..write('creadoPor: $creadoPor, ')
          ..write('creadoEn: $creadoEn, ')
          ..write('seq: $seq, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncEstadoTable extends SyncEstado
    with TableInfo<$SyncEstadoTable, EstadoSync> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncEstadoTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _tablaMeta = const VerificationMeta('tabla');
  @override
  late final GeneratedColumn<String> tabla = GeneratedColumn<String>(
    'tabla',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ultimoSeqMeta = const VerificationMeta(
    'ultimoSeq',
  );
  @override
  late final GeneratedColumn<int> ultimoSeq = GeneratedColumn<int>(
    'ultimo_seq',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [tabla, ultimoSeq];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_estado';
  @override
  VerificationContext validateIntegrity(
    Insertable<EstadoSync> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('tabla')) {
      context.handle(
        _tablaMeta,
        tabla.isAcceptableOrUnknown(data['tabla']!, _tablaMeta),
      );
    } else if (isInserting) {
      context.missing(_tablaMeta);
    }
    if (data.containsKey('ultimo_seq')) {
      context.handle(
        _ultimoSeqMeta,
        ultimoSeq.isAcceptableOrUnknown(data['ultimo_seq']!, _ultimoSeqMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {tabla};
  @override
  EstadoSync map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EstadoSync(
      tabla: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tabla'],
      )!,
      ultimoSeq: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ultimo_seq'],
      )!,
    );
  }

  @override
  $SyncEstadoTable createAlias(String alias) {
    return $SyncEstadoTable(attachedDatabase, alias);
  }
}

class EstadoSync extends DataClass implements Insertable<EstadoSync> {
  final String tabla;
  final int ultimoSeq;
  const EstadoSync({required this.tabla, required this.ultimoSeq});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['tabla'] = Variable<String>(tabla);
    map['ultimo_seq'] = Variable<int>(ultimoSeq);
    return map;
  }

  SyncEstadoCompanion toCompanion(bool nullToAbsent) {
    return SyncEstadoCompanion(
      tabla: Value(tabla),
      ultimoSeq: Value(ultimoSeq),
    );
  }

  factory EstadoSync.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EstadoSync(
      tabla: serializer.fromJson<String>(json['tabla']),
      ultimoSeq: serializer.fromJson<int>(json['ultimoSeq']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'tabla': serializer.toJson<String>(tabla),
      'ultimoSeq': serializer.toJson<int>(ultimoSeq),
    };
  }

  EstadoSync copyWith({String? tabla, int? ultimoSeq}) => EstadoSync(
    tabla: tabla ?? this.tabla,
    ultimoSeq: ultimoSeq ?? this.ultimoSeq,
  );
  EstadoSync copyWithCompanion(SyncEstadoCompanion data) {
    return EstadoSync(
      tabla: data.tabla.present ? data.tabla.value : this.tabla,
      ultimoSeq: data.ultimoSeq.present ? data.ultimoSeq.value : this.ultimoSeq,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EstadoSync(')
          ..write('tabla: $tabla, ')
          ..write('ultimoSeq: $ultimoSeq')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(tabla, ultimoSeq);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EstadoSync &&
          other.tabla == this.tabla &&
          other.ultimoSeq == this.ultimoSeq);
}

class SyncEstadoCompanion extends UpdateCompanion<EstadoSync> {
  final Value<String> tabla;
  final Value<int> ultimoSeq;
  final Value<int> rowid;
  const SyncEstadoCompanion({
    this.tabla = const Value.absent(),
    this.ultimoSeq = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncEstadoCompanion.insert({
    required String tabla,
    this.ultimoSeq = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : tabla = Value(tabla);
  static Insertable<EstadoSync> custom({
    Expression<String>? tabla,
    Expression<int>? ultimoSeq,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (tabla != null) 'tabla': tabla,
      if (ultimoSeq != null) 'ultimo_seq': ultimoSeq,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncEstadoCompanion copyWith({
    Value<String>? tabla,
    Value<int>? ultimoSeq,
    Value<int>? rowid,
  }) {
    return SyncEstadoCompanion(
      tabla: tabla ?? this.tabla,
      ultimoSeq: ultimoSeq ?? this.ultimoSeq,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (tabla.present) {
      map['tabla'] = Variable<String>(tabla.value);
    }
    if (ultimoSeq.present) {
      map['ultimo_seq'] = Variable<int>(ultimoSeq.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncEstadoCompanion(')
          ..write('tabla: $tabla, ')
          ..write('ultimoSeq: $ultimoSeq, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $YoTable extends Yo with TableInfo<$YoTable, YoGuardado> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $YoTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _usuarioIdMeta = const VerificationMeta(
    'usuarioId',
  );
  @override
  late final GeneratedColumn<String> usuarioId = GeneratedColumn<String>(
    'usuario_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fincaActivaIdMeta = const VerificationMeta(
    'fincaActivaId',
  );
  @override
  late final GeneratedColumn<String> fincaActivaId = GeneratedColumn<String>(
    'finca_activa_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _datosDeMeta = const VerificationMeta(
    'datosDe',
  );
  @override
  late final GeneratedColumn<String> datosDe = GeneratedColumn<String>(
    'datos_de',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dispositivoIdMeta = const VerificationMeta(
    'dispositivoId',
  );
  @override
  late final GeneratedColumn<String> dispositivoId = GeneratedColumn<String>(
    'dispositivo_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _letraGrandeMeta = const VerificationMeta(
    'letraGrande',
  );
  @override
  late final GeneratedColumn<bool> letraGrande = GeneratedColumn<bool>(
    'letra_grande',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("letra_grande" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _soloWifiFotosMeta = const VerificationMeta(
    'soloWifiFotos',
  );
  @override
  late final GeneratedColumn<bool> soloWifiFotos = GeneratedColumn<bool>(
    'solo_wifi_fotos',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("solo_wifi_fotos" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    usuarioId,
    fincaActivaId,
    datosDe,
    dispositivoId,
    letraGrande,
    soloWifiFotos,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'yo';
  @override
  VerificationContext validateIntegrity(
    Insertable<YoGuardado> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('usuario_id')) {
      context.handle(
        _usuarioIdMeta,
        usuarioId.isAcceptableOrUnknown(data['usuario_id']!, _usuarioIdMeta),
      );
    }
    if (data.containsKey('finca_activa_id')) {
      context.handle(
        _fincaActivaIdMeta,
        fincaActivaId.isAcceptableOrUnknown(
          data['finca_activa_id']!,
          _fincaActivaIdMeta,
        ),
      );
    }
    if (data.containsKey('datos_de')) {
      context.handle(
        _datosDeMeta,
        datosDe.isAcceptableOrUnknown(data['datos_de']!, _datosDeMeta),
      );
    }
    if (data.containsKey('dispositivo_id')) {
      context.handle(
        _dispositivoIdMeta,
        dispositivoId.isAcceptableOrUnknown(
          data['dispositivo_id']!,
          _dispositivoIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_dispositivoIdMeta);
    }
    if (data.containsKey('letra_grande')) {
      context.handle(
        _letraGrandeMeta,
        letraGrande.isAcceptableOrUnknown(
          data['letra_grande']!,
          _letraGrandeMeta,
        ),
      );
    }
    if (data.containsKey('solo_wifi_fotos')) {
      context.handle(
        _soloWifiFotosMeta,
        soloWifiFotos.isAcceptableOrUnknown(
          data['solo_wifi_fotos']!,
          _soloWifiFotosMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  YoGuardado map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return YoGuardado(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      usuarioId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}usuario_id'],
      ),
      fincaActivaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}finca_activa_id'],
      ),
      datosDe: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}datos_de'],
      ),
      dispositivoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dispositivo_id'],
      )!,
      letraGrande: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}letra_grande'],
      )!,
      soloWifiFotos: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}solo_wifi_fotos'],
      )!,
    );
  }

  @override
  $YoTable createAlias(String alias) {
    return $YoTable(attachedDatabase, alias);
  }
}

class YoGuardado extends DataClass implements Insertable<YoGuardado> {
  final int id;
  final String? usuarioId;
  final String? fincaActivaId;

  /// De quién son los datos guardados en el celular (queda al cerrar la
  /// sesión). Si entra otra persona, se borran.
  final String? datosDe;

  /// Identifica este celular en `eventos.dispositivo_id`.
  final String dispositivoId;
  final bool letraGrande;
  final bool soloWifiFotos;
  const YoGuardado({
    required this.id,
    this.usuarioId,
    this.fincaActivaId,
    this.datosDe,
    required this.dispositivoId,
    required this.letraGrande,
    required this.soloWifiFotos,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || usuarioId != null) {
      map['usuario_id'] = Variable<String>(usuarioId);
    }
    if (!nullToAbsent || fincaActivaId != null) {
      map['finca_activa_id'] = Variable<String>(fincaActivaId);
    }
    if (!nullToAbsent || datosDe != null) {
      map['datos_de'] = Variable<String>(datosDe);
    }
    map['dispositivo_id'] = Variable<String>(dispositivoId);
    map['letra_grande'] = Variable<bool>(letraGrande);
    map['solo_wifi_fotos'] = Variable<bool>(soloWifiFotos);
    return map;
  }

  YoCompanion toCompanion(bool nullToAbsent) {
    return YoCompanion(
      id: Value(id),
      usuarioId: usuarioId == null && nullToAbsent
          ? const Value.absent()
          : Value(usuarioId),
      fincaActivaId: fincaActivaId == null && nullToAbsent
          ? const Value.absent()
          : Value(fincaActivaId),
      datosDe: datosDe == null && nullToAbsent
          ? const Value.absent()
          : Value(datosDe),
      dispositivoId: Value(dispositivoId),
      letraGrande: Value(letraGrande),
      soloWifiFotos: Value(soloWifiFotos),
    );
  }

  factory YoGuardado.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return YoGuardado(
      id: serializer.fromJson<int>(json['id']),
      usuarioId: serializer.fromJson<String?>(json['usuarioId']),
      fincaActivaId: serializer.fromJson<String?>(json['fincaActivaId']),
      datosDe: serializer.fromJson<String?>(json['datosDe']),
      dispositivoId: serializer.fromJson<String>(json['dispositivoId']),
      letraGrande: serializer.fromJson<bool>(json['letraGrande']),
      soloWifiFotos: serializer.fromJson<bool>(json['soloWifiFotos']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'usuarioId': serializer.toJson<String?>(usuarioId),
      'fincaActivaId': serializer.toJson<String?>(fincaActivaId),
      'datosDe': serializer.toJson<String?>(datosDe),
      'dispositivoId': serializer.toJson<String>(dispositivoId),
      'letraGrande': serializer.toJson<bool>(letraGrande),
      'soloWifiFotos': serializer.toJson<bool>(soloWifiFotos),
    };
  }

  YoGuardado copyWith({
    int? id,
    Value<String?> usuarioId = const Value.absent(),
    Value<String?> fincaActivaId = const Value.absent(),
    Value<String?> datosDe = const Value.absent(),
    String? dispositivoId,
    bool? letraGrande,
    bool? soloWifiFotos,
  }) => YoGuardado(
    id: id ?? this.id,
    usuarioId: usuarioId.present ? usuarioId.value : this.usuarioId,
    fincaActivaId: fincaActivaId.present
        ? fincaActivaId.value
        : this.fincaActivaId,
    datosDe: datosDe.present ? datosDe.value : this.datosDe,
    dispositivoId: dispositivoId ?? this.dispositivoId,
    letraGrande: letraGrande ?? this.letraGrande,
    soloWifiFotos: soloWifiFotos ?? this.soloWifiFotos,
  );
  YoGuardado copyWithCompanion(YoCompanion data) {
    return YoGuardado(
      id: data.id.present ? data.id.value : this.id,
      usuarioId: data.usuarioId.present ? data.usuarioId.value : this.usuarioId,
      fincaActivaId: data.fincaActivaId.present
          ? data.fincaActivaId.value
          : this.fincaActivaId,
      datosDe: data.datosDe.present ? data.datosDe.value : this.datosDe,
      dispositivoId: data.dispositivoId.present
          ? data.dispositivoId.value
          : this.dispositivoId,
      letraGrande: data.letraGrande.present
          ? data.letraGrande.value
          : this.letraGrande,
      soloWifiFotos: data.soloWifiFotos.present
          ? data.soloWifiFotos.value
          : this.soloWifiFotos,
    );
  }

  @override
  String toString() {
    return (StringBuffer('YoGuardado(')
          ..write('id: $id, ')
          ..write('usuarioId: $usuarioId, ')
          ..write('fincaActivaId: $fincaActivaId, ')
          ..write('datosDe: $datosDe, ')
          ..write('dispositivoId: $dispositivoId, ')
          ..write('letraGrande: $letraGrande, ')
          ..write('soloWifiFotos: $soloWifiFotos')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    usuarioId,
    fincaActivaId,
    datosDe,
    dispositivoId,
    letraGrande,
    soloWifiFotos,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is YoGuardado &&
          other.id == this.id &&
          other.usuarioId == this.usuarioId &&
          other.fincaActivaId == this.fincaActivaId &&
          other.datosDe == this.datosDe &&
          other.dispositivoId == this.dispositivoId &&
          other.letraGrande == this.letraGrande &&
          other.soloWifiFotos == this.soloWifiFotos);
}

class YoCompanion extends UpdateCompanion<YoGuardado> {
  final Value<int> id;
  final Value<String?> usuarioId;
  final Value<String?> fincaActivaId;
  final Value<String?> datosDe;
  final Value<String> dispositivoId;
  final Value<bool> letraGrande;
  final Value<bool> soloWifiFotos;
  const YoCompanion({
    this.id = const Value.absent(),
    this.usuarioId = const Value.absent(),
    this.fincaActivaId = const Value.absent(),
    this.datosDe = const Value.absent(),
    this.dispositivoId = const Value.absent(),
    this.letraGrande = const Value.absent(),
    this.soloWifiFotos = const Value.absent(),
  });
  YoCompanion.insert({
    this.id = const Value.absent(),
    this.usuarioId = const Value.absent(),
    this.fincaActivaId = const Value.absent(),
    this.datosDe = const Value.absent(),
    required String dispositivoId,
    this.letraGrande = const Value.absent(),
    this.soloWifiFotos = const Value.absent(),
  }) : dispositivoId = Value(dispositivoId);
  static Insertable<YoGuardado> custom({
    Expression<int>? id,
    Expression<String>? usuarioId,
    Expression<String>? fincaActivaId,
    Expression<String>? datosDe,
    Expression<String>? dispositivoId,
    Expression<bool>? letraGrande,
    Expression<bool>? soloWifiFotos,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (usuarioId != null) 'usuario_id': usuarioId,
      if (fincaActivaId != null) 'finca_activa_id': fincaActivaId,
      if (datosDe != null) 'datos_de': datosDe,
      if (dispositivoId != null) 'dispositivo_id': dispositivoId,
      if (letraGrande != null) 'letra_grande': letraGrande,
      if (soloWifiFotos != null) 'solo_wifi_fotos': soloWifiFotos,
    });
  }

  YoCompanion copyWith({
    Value<int>? id,
    Value<String?>? usuarioId,
    Value<String?>? fincaActivaId,
    Value<String?>? datosDe,
    Value<String>? dispositivoId,
    Value<bool>? letraGrande,
    Value<bool>? soloWifiFotos,
  }) {
    return YoCompanion(
      id: id ?? this.id,
      usuarioId: usuarioId ?? this.usuarioId,
      fincaActivaId: fincaActivaId ?? this.fincaActivaId,
      datosDe: datosDe ?? this.datosDe,
      dispositivoId: dispositivoId ?? this.dispositivoId,
      letraGrande: letraGrande ?? this.letraGrande,
      soloWifiFotos: soloWifiFotos ?? this.soloWifiFotos,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (usuarioId.present) {
      map['usuario_id'] = Variable<String>(usuarioId.value);
    }
    if (fincaActivaId.present) {
      map['finca_activa_id'] = Variable<String>(fincaActivaId.value);
    }
    if (datosDe.present) {
      map['datos_de'] = Variable<String>(datosDe.value);
    }
    if (dispositivoId.present) {
      map['dispositivo_id'] = Variable<String>(dispositivoId.value);
    }
    if (letraGrande.present) {
      map['letra_grande'] = Variable<bool>(letraGrande.value);
    }
    if (soloWifiFotos.present) {
      map['solo_wifi_fotos'] = Variable<bool>(soloWifiFotos.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('YoCompanion(')
          ..write('id: $id, ')
          ..write('usuarioId: $usuarioId, ')
          ..write('fincaActivaId: $fincaActivaId, ')
          ..write('datosDe: $datosDe, ')
          ..write('dispositivoId: $dispositivoId, ')
          ..write('letraGrande: $letraGrande, ')
          ..write('soloWifiFotos: $soloWifiFotos')
          ..write(')'))
        .toString();
  }
}

abstract class _$BaseLocal extends GeneratedDatabase {
  _$BaseLocal(QueryExecutor e) : super(e);
  $BaseLocalManager get managers => $BaseLocalManager(this);
  late final $PerfilesTable perfiles = $PerfilesTable(this);
  late final $FincasTable fincas = $FincasTable(this);
  late final $UsuariosFincaTable usuariosFinca = $UsuariosFincaTable(this);
  late final $InvitacionesTable invitaciones = $InvitacionesTable(this);
  late final $MarcasTable marcas = $MarcasTable(this);
  late final $LotesTable lotes = $LotesTable(this);
  late final $AnimalesTable animales = $AnimalesTable(this);
  late final $EventosTable eventos = $EventosTable(this);
  late final $EventosPlataTable eventosPlata = $EventosPlataTable(this);
  late final $CambiosTable cambios = $CambiosTable(this);
  late final $ColaPorSubirTable colaPorSubir = $ColaPorSubirTable(this);
  late final $FotosPorSubirTable fotosPorSubir = $FotosPorSubirTable(this);
  late final $FotosLocalesTable fotosLocales = $FotosLocalesTable(this);
  late final $FotosAnimalTable fotosAnimal = $FotosAnimalTable(this);
  late final $SyncEstadoTable syncEstado = $SyncEstadoTable(this);
  late final $YoTable yo = $YoTable(this);
  late final Index animalesFinca = Index(
    'animales_finca',
    'CREATE INDEX animales_finca ON animales (finca_id)',
  );
  late final Index animalesMadre = Index(
    'animales_madre',
    'CREATE INDEX animales_madre ON animales (madre_id)',
  );
  late final Index eventosFinca = Index(
    'eventos_finca',
    'CREATE INDEX eventos_finca ON eventos (finca_id)',
  );
  late final Index eventosAnimal = Index(
    'eventos_animal',
    'CREATE INDEX eventos_animal ON eventos (animal_id, fecha)',
  );
  late final Index fotosAnimalAnimal = Index(
    'fotos_animal_animal',
    'CREATE INDEX fotos_animal_animal ON fotos_animal (animal_id)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    perfiles,
    fincas,
    usuariosFinca,
    invitaciones,
    marcas,
    lotes,
    animales,
    eventos,
    eventosPlata,
    cambios,
    colaPorSubir,
    fotosPorSubir,
    fotosLocales,
    fotosAnimal,
    syncEstado,
    yo,
    animalesFinca,
    animalesMadre,
    eventosFinca,
    eventosAnimal,
    fotosAnimalAnimal,
  ];
  @override
  DriftDatabaseOptions get options =>
      const DriftDatabaseOptions(storeDateTimeAsText: true);
}

typedef $$PerfilesTableCreateCompanionBuilder = PerfilesCompanion Function({
  required String id,
  Value<String?> nombre,
  Value<String?> correo,
  Value<int> rowid,
});
typedef $$PerfilesTableUpdateCompanionBuilder = PerfilesCompanion Function({
  Value<String> id,
  Value<String?> nombre,
  Value<String?> correo,
  Value<int> rowid,
});

class $$PerfilesTableFilterComposer
    extends Composer<_$BaseLocal, $PerfilesTable> {
  $$PerfilesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get correo => $composableBuilder(
    column: $table.correo,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PerfilesTableOrderingComposer
    extends Composer<_$BaseLocal, $PerfilesTable> {
  $$PerfilesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get correo => $composableBuilder(
    column: $table.correo,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PerfilesTableAnnotationComposer
    extends Composer<_$BaseLocal, $PerfilesTable> {
  $$PerfilesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nombre =>
      $composableBuilder(column: $table.nombre, builder: (column) => column);

  GeneratedColumn<String> get correo =>
      $composableBuilder(column: $table.correo, builder: (column) => column);
}

class $$PerfilesTableTableManager
    extends
        RootTableManager<
          _$BaseLocal,
          $PerfilesTable,
          PerfilGuardado,
          $$PerfilesTableFilterComposer,
          $$PerfilesTableOrderingComposer,
          $$PerfilesTableAnnotationComposer,
          $$PerfilesTableCreateCompanionBuilder,
          $$PerfilesTableUpdateCompanionBuilder,
          (
            PerfilGuardado,
            BaseReferences<_$BaseLocal, $PerfilesTable, PerfilGuardado>,
          ),
          PerfilGuardado,
          PrefetchHooks Function()
        > {
  $$PerfilesTableTableManager(_$BaseLocal db, $PerfilesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PerfilesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PerfilesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PerfilesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> nombre = const Value.absent(),
                Value<String?> correo = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PerfilesCompanion(
                id: id,
                nombre: nombre,
                correo: correo,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> nombre = const Value.absent(),
                Value<String?> correo = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PerfilesCompanion.insert(
                id: id,
                nombre: nombre,
                correo: correo,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PerfilesTable, PerfilGuardado>(table),
                  BaseReferences<_$BaseLocal, $PerfilesTable, PerfilGuardado>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PerfilesTableProcessedTableManager =
    ProcessedTableManager<
      _$BaseLocal,
      $PerfilesTable,
      PerfilGuardado,
      $$PerfilesTableFilterComposer,
      $$PerfilesTableOrderingComposer,
      $$PerfilesTableAnnotationComposer,
      $$PerfilesTableCreateCompanionBuilder,
      $$PerfilesTableUpdateCompanionBuilder,
      (
        PerfilGuardado,
        BaseReferences<_$BaseLocal, $PerfilesTable, PerfilGuardado>,
      ),
      PerfilGuardado,
      PrefetchHooks Function()
    >;
typedef $$FincasTableCreateCompanionBuilder = FincasCompanion Function({
  required DateTime creadoEn,
  required String creadoPor,
  required DateTime actualizadoEn,
  Value<int?> seq,
  required String id,
  required String nombre,
  Value<String?> ubicacion,
  Value<String?> tamanoAprox,
  Value<int> edadDesteteMeses,
  Value<int> edadAdultoMeses,
  Value<String> nombresCategorias,
  Value<int> rowid,
});
typedef $$FincasTableUpdateCompanionBuilder = FincasCompanion Function({
  Value<DateTime> creadoEn,
  Value<String> creadoPor,
  Value<DateTime> actualizadoEn,
  Value<int?> seq,
  Value<String> id,
  Value<String> nombre,
  Value<String?> ubicacion,
  Value<String?> tamanoAprox,
  Value<int> edadDesteteMeses,
  Value<int> edadAdultoMeses,
  Value<String> nombresCategorias,
  Value<int> rowid,
});

class $$FincasTableFilterComposer extends Composer<_$BaseLocal, $FincasTable> {
  $$FincasTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<DateTime> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get creadoPor => $composableBuilder(
    column: $table.creadoPor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ubicacion => $composableBuilder(
    column: $table.ubicacion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tamanoAprox => $composableBuilder(
    column: $table.tamanoAprox,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get edadDesteteMeses => $composableBuilder(
    column: $table.edadDesteteMeses,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get edadAdultoMeses => $composableBuilder(
    column: $table.edadAdultoMeses,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nombresCategorias => $composableBuilder(
    column: $table.nombresCategorias,
    builder: (column) => ColumnFilters(column),
  );
}

class $$FincasTableOrderingComposer
    extends Composer<_$BaseLocal, $FincasTable> {
  $$FincasTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<DateTime> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get creadoPor => $composableBuilder(
    column: $table.creadoPor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ubicacion => $composableBuilder(
    column: $table.ubicacion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tamanoAprox => $composableBuilder(
    column: $table.tamanoAprox,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get edadDesteteMeses => $composableBuilder(
    column: $table.edadDesteteMeses,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get edadAdultoMeses => $composableBuilder(
    column: $table.edadAdultoMeses,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nombresCategorias => $composableBuilder(
    column: $table.nombresCategorias,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FincasTableAnnotationComposer
    extends Composer<_$BaseLocal, $FincasTable> {
  $$FincasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<DateTime> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => column);

  GeneratedColumn<String> get creadoPor =>
      $composableBuilder(column: $table.creadoPor, builder: (column) => column);

  GeneratedColumn<DateTime> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => column,
  );

  GeneratedColumn<int> get seq =>
      $composableBuilder(column: $table.seq, builder: (column) => column);

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nombre =>
      $composableBuilder(column: $table.nombre, builder: (column) => column);

  GeneratedColumn<String> get ubicacion =>
      $composableBuilder(column: $table.ubicacion, builder: (column) => column);

  GeneratedColumn<String> get tamanoAprox => $composableBuilder(
    column: $table.tamanoAprox,
    builder: (column) => column,
  );

  GeneratedColumn<int> get edadDesteteMeses => $composableBuilder(
    column: $table.edadDesteteMeses,
    builder: (column) => column,
  );

  GeneratedColumn<int> get edadAdultoMeses => $composableBuilder(
    column: $table.edadAdultoMeses,
    builder: (column) => column,
  );

  GeneratedColumn<String> get nombresCategorias => $composableBuilder(
    column: $table.nombresCategorias,
    builder: (column) => column,
  );
}

class $$FincasTableTableManager
    extends
        RootTableManager<
          _$BaseLocal,
          $FincasTable,
          FincaGuardada,
          $$FincasTableFilterComposer,
          $$FincasTableOrderingComposer,
          $$FincasTableAnnotationComposer,
          $$FincasTableCreateCompanionBuilder,
          $$FincasTableUpdateCompanionBuilder,
          (
            FincaGuardada,
            BaseReferences<_$BaseLocal, $FincasTable, FincaGuardada>,
          ),
          FincaGuardada,
          PrefetchHooks Function()
        > {
  $$FincasTableTableManager(_$BaseLocal db, $FincasTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FincasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FincasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FincasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<DateTime> creadoEn = const Value.absent(),
                Value<String> creadoPor = const Value.absent(),
                Value<DateTime> actualizadoEn = const Value.absent(),
                Value<int?> seq = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> nombre = const Value.absent(),
                Value<String?> ubicacion = const Value.absent(),
                Value<String?> tamanoAprox = const Value.absent(),
                Value<int> edadDesteteMeses = const Value.absent(),
                Value<int> edadAdultoMeses = const Value.absent(),
                Value<String> nombresCategorias = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FincasCompanion(
                creadoEn: creadoEn,
                creadoPor: creadoPor,
                actualizadoEn: actualizadoEn,
                seq: seq,
                id: id,
                nombre: nombre,
                ubicacion: ubicacion,
                tamanoAprox: tamanoAprox,
                edadDesteteMeses: edadDesteteMeses,
                edadAdultoMeses: edadAdultoMeses,
                nombresCategorias: nombresCategorias,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required DateTime creadoEn,
                required String creadoPor,
                required DateTime actualizadoEn,
                Value<int?> seq = const Value.absent(),
                required String id,
                required String nombre,
                Value<String?> ubicacion = const Value.absent(),
                Value<String?> tamanoAprox = const Value.absent(),
                Value<int> edadDesteteMeses = const Value.absent(),
                Value<int> edadAdultoMeses = const Value.absent(),
                Value<String> nombresCategorias = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FincasCompanion.insert(
                creadoEn: creadoEn,
                creadoPor: creadoPor,
                actualizadoEn: actualizadoEn,
                seq: seq,
                id: id,
                nombre: nombre,
                ubicacion: ubicacion,
                tamanoAprox: tamanoAprox,
                edadDesteteMeses: edadDesteteMeses,
                edadAdultoMeses: edadAdultoMeses,
                nombresCategorias: nombresCategorias,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FincasTable, FincaGuardada>(table),
                  BaseReferences<_$BaseLocal, $FincasTable, FincaGuardada>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$FincasTableProcessedTableManager =
    ProcessedTableManager<
      _$BaseLocal,
      $FincasTable,
      FincaGuardada,
      $$FincasTableFilterComposer,
      $$FincasTableOrderingComposer,
      $$FincasTableAnnotationComposer,
      $$FincasTableCreateCompanionBuilder,
      $$FincasTableUpdateCompanionBuilder,
      (FincaGuardada, BaseReferences<_$BaseLocal, $FincasTable, FincaGuardada>),
      FincaGuardada,
      PrefetchHooks Function()
    >;
typedef $$UsuariosFincaTableCreateCompanionBuilder =
    UsuariosFincaCompanion Function({
      required String fincaId,
      required String usuarioId,
      required String rol,
      Value<bool> puedeSanidad,
      Value<bool> activo,
      required DateTime creadoEn,
      Value<int?> seq,
      Value<int> rowid,
    });
typedef $$UsuariosFincaTableUpdateCompanionBuilder =
    UsuariosFincaCompanion Function({
      Value<String> fincaId,
      Value<String> usuarioId,
      Value<String> rol,
      Value<bool> puedeSanidad,
      Value<bool> activo,
      Value<DateTime> creadoEn,
      Value<int?> seq,
      Value<int> rowid,
    });

class $$UsuariosFincaTableFilterComposer
    extends Composer<_$BaseLocal, $UsuariosFincaTable> {
  $$UsuariosFincaTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get fincaId => $composableBuilder(
    column: $table.fincaId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get usuarioId => $composableBuilder(
    column: $table.usuarioId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rol => $composableBuilder(
    column: $table.rol,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get puedeSanidad => $composableBuilder(
    column: $table.puedeSanidad,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get activo => $composableBuilder(
    column: $table.activo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnFilters(column),
  );
}

class $$UsuariosFincaTableOrderingComposer
    extends Composer<_$BaseLocal, $UsuariosFincaTable> {
  $$UsuariosFincaTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get fincaId => $composableBuilder(
    column: $table.fincaId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get usuarioId => $composableBuilder(
    column: $table.usuarioId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rol => $composableBuilder(
    column: $table.rol,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get puedeSanidad => $composableBuilder(
    column: $table.puedeSanidad,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get activo => $composableBuilder(
    column: $table.activo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UsuariosFincaTableAnnotationComposer
    extends Composer<_$BaseLocal, $UsuariosFincaTable> {
  $$UsuariosFincaTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get fincaId =>
      $composableBuilder(column: $table.fincaId, builder: (column) => column);

  GeneratedColumn<String> get usuarioId =>
      $composableBuilder(column: $table.usuarioId, builder: (column) => column);

  GeneratedColumn<String> get rol =>
      $composableBuilder(column: $table.rol, builder: (column) => column);

  GeneratedColumn<bool> get puedeSanidad => $composableBuilder(
    column: $table.puedeSanidad,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get activo =>
      $composableBuilder(column: $table.activo, builder: (column) => column);

  GeneratedColumn<DateTime> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => column);

  GeneratedColumn<int> get seq =>
      $composableBuilder(column: $table.seq, builder: (column) => column);
}

class $$UsuariosFincaTableTableManager
    extends
        RootTableManager<
          _$BaseLocal,
          $UsuariosFincaTable,
          UsuarioFincaGuardado,
          $$UsuariosFincaTableFilterComposer,
          $$UsuariosFincaTableOrderingComposer,
          $$UsuariosFincaTableAnnotationComposer,
          $$UsuariosFincaTableCreateCompanionBuilder,
          $$UsuariosFincaTableUpdateCompanionBuilder,
          (
            UsuarioFincaGuardado,
            BaseReferences<
              _$BaseLocal,
              $UsuariosFincaTable,
              UsuarioFincaGuardado
            >,
          ),
          UsuarioFincaGuardado,
          PrefetchHooks Function()
        > {
  $$UsuariosFincaTableTableManager(_$BaseLocal db, $UsuariosFincaTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UsuariosFincaTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UsuariosFincaTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UsuariosFincaTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> fincaId = const Value.absent(),
                Value<String> usuarioId = const Value.absent(),
                Value<String> rol = const Value.absent(),
                Value<bool> puedeSanidad = const Value.absent(),
                Value<bool> activo = const Value.absent(),
                Value<DateTime> creadoEn = const Value.absent(),
                Value<int?> seq = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UsuariosFincaCompanion(
                fincaId: fincaId,
                usuarioId: usuarioId,
                rol: rol,
                puedeSanidad: puedeSanidad,
                activo: activo,
                creadoEn: creadoEn,
                seq: seq,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String fincaId,
                required String usuarioId,
                required String rol,
                Value<bool> puedeSanidad = const Value.absent(),
                Value<bool> activo = const Value.absent(),
                required DateTime creadoEn,
                Value<int?> seq = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UsuariosFincaCompanion.insert(
                fincaId: fincaId,
                usuarioId: usuarioId,
                rol: rol,
                puedeSanidad: puedeSanidad,
                activo: activo,
                creadoEn: creadoEn,
                seq: seq,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$UsuariosFincaTable, UsuarioFincaGuardado>(table),
                  BaseReferences<
                    _$BaseLocal,
                    $UsuariosFincaTable,
                    UsuarioFincaGuardado
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$UsuariosFincaTableProcessedTableManager =
    ProcessedTableManager<
      _$BaseLocal,
      $UsuariosFincaTable,
      UsuarioFincaGuardado,
      $$UsuariosFincaTableFilterComposer,
      $$UsuariosFincaTableOrderingComposer,
      $$UsuariosFincaTableAnnotationComposer,
      $$UsuariosFincaTableCreateCompanionBuilder,
      $$UsuariosFincaTableUpdateCompanionBuilder,
      (
        UsuarioFincaGuardado,
        BaseReferences<_$BaseLocal, $UsuariosFincaTable, UsuarioFincaGuardado>,
      ),
      UsuarioFincaGuardado,
      PrefetchHooks Function()
    >;
typedef $$InvitacionesTableCreateCompanionBuilder =
    InvitacionesCompanion Function({
      required String id,
      required String fincaId,
      required String correo,
      required String rol,
      required String creadoPor,
      required DateTime creadoEn,
      Value<DateTime?> aceptadaEn,
      Value<DateTime?> anuladaEn,
      Value<int?> seq,
      Value<int> rowid,
    });
typedef $$InvitacionesTableUpdateCompanionBuilder =
    InvitacionesCompanion Function({
      Value<String> id,
      Value<String> fincaId,
      Value<String> correo,
      Value<String> rol,
      Value<String> creadoPor,
      Value<DateTime> creadoEn,
      Value<DateTime?> aceptadaEn,
      Value<DateTime?> anuladaEn,
      Value<int?> seq,
      Value<int> rowid,
    });

class $$InvitacionesTableFilterComposer
    extends Composer<_$BaseLocal, $InvitacionesTable> {
  $$InvitacionesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fincaId => $composableBuilder(
    column: $table.fincaId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get correo => $composableBuilder(
    column: $table.correo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rol => $composableBuilder(
    column: $table.rol,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get creadoPor => $composableBuilder(
    column: $table.creadoPor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get aceptadaEn => $composableBuilder(
    column: $table.aceptadaEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get anuladaEn => $composableBuilder(
    column: $table.anuladaEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnFilters(column),
  );
}

class $$InvitacionesTableOrderingComposer
    extends Composer<_$BaseLocal, $InvitacionesTable> {
  $$InvitacionesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fincaId => $composableBuilder(
    column: $table.fincaId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get correo => $composableBuilder(
    column: $table.correo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rol => $composableBuilder(
    column: $table.rol,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get creadoPor => $composableBuilder(
    column: $table.creadoPor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get aceptadaEn => $composableBuilder(
    column: $table.aceptadaEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get anuladaEn => $composableBuilder(
    column: $table.anuladaEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$InvitacionesTableAnnotationComposer
    extends Composer<_$BaseLocal, $InvitacionesTable> {
  $$InvitacionesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get fincaId =>
      $composableBuilder(column: $table.fincaId, builder: (column) => column);

  GeneratedColumn<String> get correo =>
      $composableBuilder(column: $table.correo, builder: (column) => column);

  GeneratedColumn<String> get rol =>
      $composableBuilder(column: $table.rol, builder: (column) => column);

  GeneratedColumn<String> get creadoPor =>
      $composableBuilder(column: $table.creadoPor, builder: (column) => column);

  GeneratedColumn<DateTime> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => column);

  GeneratedColumn<DateTime> get aceptadaEn => $composableBuilder(
    column: $table.aceptadaEn,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get anuladaEn =>
      $composableBuilder(column: $table.anuladaEn, builder: (column) => column);

  GeneratedColumn<int> get seq =>
      $composableBuilder(column: $table.seq, builder: (column) => column);
}

class $$InvitacionesTableTableManager
    extends
        RootTableManager<
          _$BaseLocal,
          $InvitacionesTable,
          InvitacionGuardada,
          $$InvitacionesTableFilterComposer,
          $$InvitacionesTableOrderingComposer,
          $$InvitacionesTableAnnotationComposer,
          $$InvitacionesTableCreateCompanionBuilder,
          $$InvitacionesTableUpdateCompanionBuilder,
          (
            InvitacionGuardada,
            BaseReferences<_$BaseLocal, $InvitacionesTable, InvitacionGuardada>,
          ),
          InvitacionGuardada,
          PrefetchHooks Function()
        > {
  $$InvitacionesTableTableManager(_$BaseLocal db, $InvitacionesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$InvitacionesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$InvitacionesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$InvitacionesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> fincaId = const Value.absent(),
                Value<String> correo = const Value.absent(),
                Value<String> rol = const Value.absent(),
                Value<String> creadoPor = const Value.absent(),
                Value<DateTime> creadoEn = const Value.absent(),
                Value<DateTime?> aceptadaEn = const Value.absent(),
                Value<DateTime?> anuladaEn = const Value.absent(),
                Value<int?> seq = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => InvitacionesCompanion(
                id: id,
                fincaId: fincaId,
                correo: correo,
                rol: rol,
                creadoPor: creadoPor,
                creadoEn: creadoEn,
                aceptadaEn: aceptadaEn,
                anuladaEn: anuladaEn,
                seq: seq,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String fincaId,
                required String correo,
                required String rol,
                required String creadoPor,
                required DateTime creadoEn,
                Value<DateTime?> aceptadaEn = const Value.absent(),
                Value<DateTime?> anuladaEn = const Value.absent(),
                Value<int?> seq = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => InvitacionesCompanion.insert(
                id: id,
                fincaId: fincaId,
                correo: correo,
                rol: rol,
                creadoPor: creadoPor,
                creadoEn: creadoEn,
                aceptadaEn: aceptadaEn,
                anuladaEn: anuladaEn,
                seq: seq,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$InvitacionesTable, InvitacionGuardada>(table),
                  BaseReferences<
                    _$BaseLocal,
                    $InvitacionesTable,
                    InvitacionGuardada
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$InvitacionesTableProcessedTableManager =
    ProcessedTableManager<
      _$BaseLocal,
      $InvitacionesTable,
      InvitacionGuardada,
      $$InvitacionesTableFilterComposer,
      $$InvitacionesTableOrderingComposer,
      $$InvitacionesTableAnnotationComposer,
      $$InvitacionesTableCreateCompanionBuilder,
      $$InvitacionesTableUpdateCompanionBuilder,
      (
        InvitacionGuardada,
        BaseReferences<_$BaseLocal, $InvitacionesTable, InvitacionGuardada>,
      ),
      InvitacionGuardada,
      PrefetchHooks Function()
    >;
typedef $$MarcasTableCreateCompanionBuilder = MarcasCompanion Function({
  required DateTime creadoEn,
  required String creadoPor,
  required DateTime actualizadoEn,
  Value<int?> seq,
  required String id,
  required String fincaId,
  required String sigla,
  required String duenoNombre,
  Value<String?> duenoUsuarioId,
  Value<String?> fotoPath,
  Value<bool> conFierro,
  Value<int> rowid,
});
typedef $$MarcasTableUpdateCompanionBuilder = MarcasCompanion Function({
  Value<DateTime> creadoEn,
  Value<String> creadoPor,
  Value<DateTime> actualizadoEn,
  Value<int?> seq,
  Value<String> id,
  Value<String> fincaId,
  Value<String> sigla,
  Value<String> duenoNombre,
  Value<String?> duenoUsuarioId,
  Value<String?> fotoPath,
  Value<bool> conFierro,
  Value<int> rowid,
});

class $$MarcasTableFilterComposer extends Composer<_$BaseLocal, $MarcasTable> {
  $$MarcasTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<DateTime> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get creadoPor => $composableBuilder(
    column: $table.creadoPor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fincaId => $composableBuilder(
    column: $table.fincaId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sigla => $composableBuilder(
    column: $table.sigla,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get duenoNombre => $composableBuilder(
    column: $table.duenoNombre,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get duenoUsuarioId => $composableBuilder(
    column: $table.duenoUsuarioId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fotoPath => $composableBuilder(
    column: $table.fotoPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get conFierro => $composableBuilder(
    column: $table.conFierro,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MarcasTableOrderingComposer
    extends Composer<_$BaseLocal, $MarcasTable> {
  $$MarcasTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<DateTime> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get creadoPor => $composableBuilder(
    column: $table.creadoPor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fincaId => $composableBuilder(
    column: $table.fincaId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sigla => $composableBuilder(
    column: $table.sigla,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get duenoNombre => $composableBuilder(
    column: $table.duenoNombre,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get duenoUsuarioId => $composableBuilder(
    column: $table.duenoUsuarioId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fotoPath => $composableBuilder(
    column: $table.fotoPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get conFierro => $composableBuilder(
    column: $table.conFierro,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MarcasTableAnnotationComposer
    extends Composer<_$BaseLocal, $MarcasTable> {
  $$MarcasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<DateTime> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => column);

  GeneratedColumn<String> get creadoPor =>
      $composableBuilder(column: $table.creadoPor, builder: (column) => column);

  GeneratedColumn<DateTime> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => column,
  );

  GeneratedColumn<int> get seq =>
      $composableBuilder(column: $table.seq, builder: (column) => column);

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get fincaId =>
      $composableBuilder(column: $table.fincaId, builder: (column) => column);

  GeneratedColumn<String> get sigla =>
      $composableBuilder(column: $table.sigla, builder: (column) => column);

  GeneratedColumn<String> get duenoNombre => $composableBuilder(
    column: $table.duenoNombre,
    builder: (column) => column,
  );

  GeneratedColumn<String> get duenoUsuarioId => $composableBuilder(
    column: $table.duenoUsuarioId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get fotoPath =>
      $composableBuilder(column: $table.fotoPath, builder: (column) => column);

  GeneratedColumn<bool> get conFierro =>
      $composableBuilder(column: $table.conFierro, builder: (column) => column);
}

class $$MarcasTableTableManager
    extends
        RootTableManager<
          _$BaseLocal,
          $MarcasTable,
          MarcaGuardada,
          $$MarcasTableFilterComposer,
          $$MarcasTableOrderingComposer,
          $$MarcasTableAnnotationComposer,
          $$MarcasTableCreateCompanionBuilder,
          $$MarcasTableUpdateCompanionBuilder,
          (
            MarcaGuardada,
            BaseReferences<_$BaseLocal, $MarcasTable, MarcaGuardada>,
          ),
          MarcaGuardada,
          PrefetchHooks Function()
        > {
  $$MarcasTableTableManager(_$BaseLocal db, $MarcasTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MarcasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MarcasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MarcasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<DateTime> creadoEn = const Value.absent(),
                Value<String> creadoPor = const Value.absent(),
                Value<DateTime> actualizadoEn = const Value.absent(),
                Value<int?> seq = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> fincaId = const Value.absent(),
                Value<String> sigla = const Value.absent(),
                Value<String> duenoNombre = const Value.absent(),
                Value<String?> duenoUsuarioId = const Value.absent(),
                Value<String?> fotoPath = const Value.absent(),
                Value<bool> conFierro = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MarcasCompanion(
                creadoEn: creadoEn,
                creadoPor: creadoPor,
                actualizadoEn: actualizadoEn,
                seq: seq,
                id: id,
                fincaId: fincaId,
                sigla: sigla,
                duenoNombre: duenoNombre,
                duenoUsuarioId: duenoUsuarioId,
                fotoPath: fotoPath,
                conFierro: conFierro,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required DateTime creadoEn,
                required String creadoPor,
                required DateTime actualizadoEn,
                Value<int?> seq = const Value.absent(),
                required String id,
                required String fincaId,
                required String sigla,
                required String duenoNombre,
                Value<String?> duenoUsuarioId = const Value.absent(),
                Value<String?> fotoPath = const Value.absent(),
                Value<bool> conFierro = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MarcasCompanion.insert(
                creadoEn: creadoEn,
                creadoPor: creadoPor,
                actualizadoEn: actualizadoEn,
                seq: seq,
                id: id,
                fincaId: fincaId,
                sigla: sigla,
                duenoNombre: duenoNombre,
                duenoUsuarioId: duenoUsuarioId,
                fotoPath: fotoPath,
                conFierro: conFierro,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MarcasTable, MarcaGuardada>(table),
                  BaseReferences<_$BaseLocal, $MarcasTable, MarcaGuardada>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MarcasTableProcessedTableManager =
    ProcessedTableManager<
      _$BaseLocal,
      $MarcasTable,
      MarcaGuardada,
      $$MarcasTableFilterComposer,
      $$MarcasTableOrderingComposer,
      $$MarcasTableAnnotationComposer,
      $$MarcasTableCreateCompanionBuilder,
      $$MarcasTableUpdateCompanionBuilder,
      (MarcaGuardada, BaseReferences<_$BaseLocal, $MarcasTable, MarcaGuardada>),
      MarcaGuardada,
      PrefetchHooks Function()
    >;
typedef $$LotesTableCreateCompanionBuilder = LotesCompanion Function({
  required DateTime creadoEn,
  required String creadoPor,
  required DateTime actualizadoEn,
  Value<int?> seq,
  required String id,
  required String fincaId,
  required String nombre,
  Value<bool> activo,
  Value<String?> paraQue,
  Value<int> rowid,
});
typedef $$LotesTableUpdateCompanionBuilder = LotesCompanion Function({
  Value<DateTime> creadoEn,
  Value<String> creadoPor,
  Value<DateTime> actualizadoEn,
  Value<int?> seq,
  Value<String> id,
  Value<String> fincaId,
  Value<String> nombre,
  Value<bool> activo,
  Value<String?> paraQue,
  Value<int> rowid,
});

class $$LotesTableFilterComposer extends Composer<_$BaseLocal, $LotesTable> {
  $$LotesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<DateTime> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get creadoPor => $composableBuilder(
    column: $table.creadoPor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fincaId => $composableBuilder(
    column: $table.fincaId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get activo => $composableBuilder(
    column: $table.activo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get paraQue => $composableBuilder(
    column: $table.paraQue,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LotesTableOrderingComposer extends Composer<_$BaseLocal, $LotesTable> {
  $$LotesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<DateTime> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get creadoPor => $composableBuilder(
    column: $table.creadoPor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fincaId => $composableBuilder(
    column: $table.fincaId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get activo => $composableBuilder(
    column: $table.activo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get paraQue => $composableBuilder(
    column: $table.paraQue,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LotesTableAnnotationComposer
    extends Composer<_$BaseLocal, $LotesTable> {
  $$LotesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<DateTime> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => column);

  GeneratedColumn<String> get creadoPor =>
      $composableBuilder(column: $table.creadoPor, builder: (column) => column);

  GeneratedColumn<DateTime> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => column,
  );

  GeneratedColumn<int> get seq =>
      $composableBuilder(column: $table.seq, builder: (column) => column);

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get fincaId =>
      $composableBuilder(column: $table.fincaId, builder: (column) => column);

  GeneratedColumn<String> get nombre =>
      $composableBuilder(column: $table.nombre, builder: (column) => column);

  GeneratedColumn<bool> get activo =>
      $composableBuilder(column: $table.activo, builder: (column) => column);

  GeneratedColumn<String> get paraQue =>
      $composableBuilder(column: $table.paraQue, builder: (column) => column);
}

class $$LotesTableTableManager
    extends
        RootTableManager<
          _$BaseLocal,
          $LotesTable,
          LoteGuardado,
          $$LotesTableFilterComposer,
          $$LotesTableOrderingComposer,
          $$LotesTableAnnotationComposer,
          $$LotesTableCreateCompanionBuilder,
          $$LotesTableUpdateCompanionBuilder,
          (
            LoteGuardado,
            BaseReferences<_$BaseLocal, $LotesTable, LoteGuardado>,
          ),
          LoteGuardado,
          PrefetchHooks Function()
        > {
  $$LotesTableTableManager(_$BaseLocal db, $LotesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LotesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LotesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LotesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<DateTime> creadoEn = const Value.absent(),
                Value<String> creadoPor = const Value.absent(),
                Value<DateTime> actualizadoEn = const Value.absent(),
                Value<int?> seq = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> fincaId = const Value.absent(),
                Value<String> nombre = const Value.absent(),
                Value<bool> activo = const Value.absent(),
                Value<String?> paraQue = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LotesCompanion(
                creadoEn: creadoEn,
                creadoPor: creadoPor,
                actualizadoEn: actualizadoEn,
                seq: seq,
                id: id,
                fincaId: fincaId,
                nombre: nombre,
                activo: activo,
                paraQue: paraQue,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required DateTime creadoEn,
                required String creadoPor,
                required DateTime actualizadoEn,
                Value<int?> seq = const Value.absent(),
                required String id,
                required String fincaId,
                required String nombre,
                Value<bool> activo = const Value.absent(),
                Value<String?> paraQue = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LotesCompanion.insert(
                creadoEn: creadoEn,
                creadoPor: creadoPor,
                actualizadoEn: actualizadoEn,
                seq: seq,
                id: id,
                fincaId: fincaId,
                nombre: nombre,
                activo: activo,
                paraQue: paraQue,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LotesTable, LoteGuardado>(table),
                  BaseReferences<_$BaseLocal, $LotesTable, LoteGuardado>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LotesTableProcessedTableManager =
    ProcessedTableManager<
      _$BaseLocal,
      $LotesTable,
      LoteGuardado,
      $$LotesTableFilterComposer,
      $$LotesTableOrderingComposer,
      $$LotesTableAnnotationComposer,
      $$LotesTableCreateCompanionBuilder,
      $$LotesTableUpdateCompanionBuilder,
      (LoteGuardado, BaseReferences<_$BaseLocal, $LotesTable, LoteGuardado>),
      LoteGuardado,
      PrefetchHooks Function()
    >;
typedef $$AnimalesTableCreateCompanionBuilder = AnimalesCompanion Function({
  required DateTime creadoEn,
  required String creadoPor,
  required DateTime actualizadoEn,
  Value<int?> seq,
  required String id,
  required String fincaId,
  required String marcaId,
  Value<String?> numero,
  Value<String?> arete,
  Value<String?> nombre,
  required String sexo,
  Value<String?> raza,
  Value<String?> fechaNacimiento,
  Value<bool> nacimientoAproximado,
  required String categoriaAlRegistrar,
  required String fechaRegistro,
  Value<String?> madreId,
  Value<String?> padreId,
  Value<String?> padreTexto,
  Value<String?> loteInicialId,
  Value<bool?> tieneSena,
  Value<bool?> fierroPuesto,
  Value<String?> fotoPath,
  required String origen,
  Value<int> rowid,
});
typedef $$AnimalesTableUpdateCompanionBuilder = AnimalesCompanion Function({
  Value<DateTime> creadoEn,
  Value<String> creadoPor,
  Value<DateTime> actualizadoEn,
  Value<int?> seq,
  Value<String> id,
  Value<String> fincaId,
  Value<String> marcaId,
  Value<String?> numero,
  Value<String?> arete,
  Value<String?> nombre,
  Value<String> sexo,
  Value<String?> raza,
  Value<String?> fechaNacimiento,
  Value<bool> nacimientoAproximado,
  Value<String> categoriaAlRegistrar,
  Value<String> fechaRegistro,
  Value<String?> madreId,
  Value<String?> padreId,
  Value<String?> padreTexto,
  Value<String?> loteInicialId,
  Value<bool?> tieneSena,
  Value<bool?> fierroPuesto,
  Value<String?> fotoPath,
  Value<String> origen,
  Value<int> rowid,
});

class $$AnimalesTableFilterComposer
    extends Composer<_$BaseLocal, $AnimalesTable> {
  $$AnimalesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<DateTime> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get creadoPor => $composableBuilder(
    column: $table.creadoPor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fincaId => $composableBuilder(
    column: $table.fincaId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get marcaId => $composableBuilder(
    column: $table.marcaId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get numero => $composableBuilder(
    column: $table.numero,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get arete => $composableBuilder(
    column: $table.arete,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sexo => $composableBuilder(
    column: $table.sexo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get raza => $composableBuilder(
    column: $table.raza,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fechaNacimiento => $composableBuilder(
    column: $table.fechaNacimiento,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get nacimientoAproximado => $composableBuilder(
    column: $table.nacimientoAproximado,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get categoriaAlRegistrar => $composableBuilder(
    column: $table.categoriaAlRegistrar,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fechaRegistro => $composableBuilder(
    column: $table.fechaRegistro,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get madreId => $composableBuilder(
    column: $table.madreId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get padreId => $composableBuilder(
    column: $table.padreId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get padreTexto => $composableBuilder(
    column: $table.padreTexto,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get loteInicialId => $composableBuilder(
    column: $table.loteInicialId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get tieneSena => $composableBuilder(
    column: $table.tieneSena,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get fierroPuesto => $composableBuilder(
    column: $table.fierroPuesto,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fotoPath => $composableBuilder(
    column: $table.fotoPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get origen => $composableBuilder(
    column: $table.origen,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AnimalesTableOrderingComposer
    extends Composer<_$BaseLocal, $AnimalesTable> {
  $$AnimalesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<DateTime> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get creadoPor => $composableBuilder(
    column: $table.creadoPor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fincaId => $composableBuilder(
    column: $table.fincaId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get marcaId => $composableBuilder(
    column: $table.marcaId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get numero => $composableBuilder(
    column: $table.numero,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get arete => $composableBuilder(
    column: $table.arete,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sexo => $composableBuilder(
    column: $table.sexo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get raza => $composableBuilder(
    column: $table.raza,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fechaNacimiento => $composableBuilder(
    column: $table.fechaNacimiento,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get nacimientoAproximado => $composableBuilder(
    column: $table.nacimientoAproximado,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get categoriaAlRegistrar => $composableBuilder(
    column: $table.categoriaAlRegistrar,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fechaRegistro => $composableBuilder(
    column: $table.fechaRegistro,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get madreId => $composableBuilder(
    column: $table.madreId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get padreId => $composableBuilder(
    column: $table.padreId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get padreTexto => $composableBuilder(
    column: $table.padreTexto,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get loteInicialId => $composableBuilder(
    column: $table.loteInicialId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get tieneSena => $composableBuilder(
    column: $table.tieneSena,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get fierroPuesto => $composableBuilder(
    column: $table.fierroPuesto,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fotoPath => $composableBuilder(
    column: $table.fotoPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get origen => $composableBuilder(
    column: $table.origen,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AnimalesTableAnnotationComposer
    extends Composer<_$BaseLocal, $AnimalesTable> {
  $$AnimalesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<DateTime> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => column);

  GeneratedColumn<String> get creadoPor =>
      $composableBuilder(column: $table.creadoPor, builder: (column) => column);

  GeneratedColumn<DateTime> get actualizadoEn => $composableBuilder(
    column: $table.actualizadoEn,
    builder: (column) => column,
  );

  GeneratedColumn<int> get seq =>
      $composableBuilder(column: $table.seq, builder: (column) => column);

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get fincaId =>
      $composableBuilder(column: $table.fincaId, builder: (column) => column);

  GeneratedColumn<String> get marcaId =>
      $composableBuilder(column: $table.marcaId, builder: (column) => column);

  GeneratedColumn<String> get numero =>
      $composableBuilder(column: $table.numero, builder: (column) => column);

  GeneratedColumn<String> get arete =>
      $composableBuilder(column: $table.arete, builder: (column) => column);

  GeneratedColumn<String> get nombre =>
      $composableBuilder(column: $table.nombre, builder: (column) => column);

  GeneratedColumn<String> get sexo =>
      $composableBuilder(column: $table.sexo, builder: (column) => column);

  GeneratedColumn<String> get raza =>
      $composableBuilder(column: $table.raza, builder: (column) => column);

  GeneratedColumn<String> get fechaNacimiento => $composableBuilder(
    column: $table.fechaNacimiento,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get nacimientoAproximado => $composableBuilder(
    column: $table.nacimientoAproximado,
    builder: (column) => column,
  );

  GeneratedColumn<String> get categoriaAlRegistrar => $composableBuilder(
    column: $table.categoriaAlRegistrar,
    builder: (column) => column,
  );

  GeneratedColumn<String> get fechaRegistro => $composableBuilder(
    column: $table.fechaRegistro,
    builder: (column) => column,
  );

  GeneratedColumn<String> get madreId =>
      $composableBuilder(column: $table.madreId, builder: (column) => column);

  GeneratedColumn<String> get padreId =>
      $composableBuilder(column: $table.padreId, builder: (column) => column);

  GeneratedColumn<String> get padreTexto => $composableBuilder(
    column: $table.padreTexto,
    builder: (column) => column,
  );

  GeneratedColumn<String> get loteInicialId => $composableBuilder(
    column: $table.loteInicialId,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get tieneSena =>
      $composableBuilder(column: $table.tieneSena, builder: (column) => column);

  GeneratedColumn<bool> get fierroPuesto => $composableBuilder(
    column: $table.fierroPuesto,
    builder: (column) => column,
  );

  GeneratedColumn<String> get fotoPath =>
      $composableBuilder(column: $table.fotoPath, builder: (column) => column);

  GeneratedColumn<String> get origen =>
      $composableBuilder(column: $table.origen, builder: (column) => column);
}

class $$AnimalesTableTableManager
    extends
        RootTableManager<
          _$BaseLocal,
          $AnimalesTable,
          AnimalGuardado,
          $$AnimalesTableFilterComposer,
          $$AnimalesTableOrderingComposer,
          $$AnimalesTableAnnotationComposer,
          $$AnimalesTableCreateCompanionBuilder,
          $$AnimalesTableUpdateCompanionBuilder,
          (
            AnimalGuardado,
            BaseReferences<_$BaseLocal, $AnimalesTable, AnimalGuardado>,
          ),
          AnimalGuardado,
          PrefetchHooks Function()
        > {
  $$AnimalesTableTableManager(_$BaseLocal db, $AnimalesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AnimalesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AnimalesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AnimalesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<DateTime> creadoEn = const Value.absent(),
                Value<String> creadoPor = const Value.absent(),
                Value<DateTime> actualizadoEn = const Value.absent(),
                Value<int?> seq = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> fincaId = const Value.absent(),
                Value<String> marcaId = const Value.absent(),
                Value<String?> numero = const Value.absent(),
                Value<String?> arete = const Value.absent(),
                Value<String?> nombre = const Value.absent(),
                Value<String> sexo = const Value.absent(),
                Value<String?> raza = const Value.absent(),
                Value<String?> fechaNacimiento = const Value.absent(),
                Value<bool> nacimientoAproximado = const Value.absent(),
                Value<String> categoriaAlRegistrar = const Value.absent(),
                Value<String> fechaRegistro = const Value.absent(),
                Value<String?> madreId = const Value.absent(),
                Value<String?> padreId = const Value.absent(),
                Value<String?> padreTexto = const Value.absent(),
                Value<String?> loteInicialId = const Value.absent(),
                Value<bool?> tieneSena = const Value.absent(),
                Value<bool?> fierroPuesto = const Value.absent(),
                Value<String?> fotoPath = const Value.absent(),
                Value<String> origen = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AnimalesCompanion(
                creadoEn: creadoEn,
                creadoPor: creadoPor,
                actualizadoEn: actualizadoEn,
                seq: seq,
                id: id,
                fincaId: fincaId,
                marcaId: marcaId,
                numero: numero,
                arete: arete,
                nombre: nombre,
                sexo: sexo,
                raza: raza,
                fechaNacimiento: fechaNacimiento,
                nacimientoAproximado: nacimientoAproximado,
                categoriaAlRegistrar: categoriaAlRegistrar,
                fechaRegistro: fechaRegistro,
                madreId: madreId,
                padreId: padreId,
                padreTexto: padreTexto,
                loteInicialId: loteInicialId,
                tieneSena: tieneSena,
                fierroPuesto: fierroPuesto,
                fotoPath: fotoPath,
                origen: origen,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required DateTime creadoEn,
                required String creadoPor,
                required DateTime actualizadoEn,
                Value<int?> seq = const Value.absent(),
                required String id,
                required String fincaId,
                required String marcaId,
                Value<String?> numero = const Value.absent(),
                Value<String?> arete = const Value.absent(),
                Value<String?> nombre = const Value.absent(),
                required String sexo,
                Value<String?> raza = const Value.absent(),
                Value<String?> fechaNacimiento = const Value.absent(),
                Value<bool> nacimientoAproximado = const Value.absent(),
                required String categoriaAlRegistrar,
                required String fechaRegistro,
                Value<String?> madreId = const Value.absent(),
                Value<String?> padreId = const Value.absent(),
                Value<String?> padreTexto = const Value.absent(),
                Value<String?> loteInicialId = const Value.absent(),
                Value<bool?> tieneSena = const Value.absent(),
                Value<bool?> fierroPuesto = const Value.absent(),
                Value<String?> fotoPath = const Value.absent(),
                required String origen,
                Value<int> rowid = const Value.absent(),
              }) => AnimalesCompanion.insert(
                creadoEn: creadoEn,
                creadoPor: creadoPor,
                actualizadoEn: actualizadoEn,
                seq: seq,
                id: id,
                fincaId: fincaId,
                marcaId: marcaId,
                numero: numero,
                arete: arete,
                nombre: nombre,
                sexo: sexo,
                raza: raza,
                fechaNacimiento: fechaNacimiento,
                nacimientoAproximado: nacimientoAproximado,
                categoriaAlRegistrar: categoriaAlRegistrar,
                fechaRegistro: fechaRegistro,
                madreId: madreId,
                padreId: padreId,
                padreTexto: padreTexto,
                loteInicialId: loteInicialId,
                tieneSena: tieneSena,
                fierroPuesto: fierroPuesto,
                fotoPath: fotoPath,
                origen: origen,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AnimalesTable, AnimalGuardado>(table),
                  BaseReferences<_$BaseLocal, $AnimalesTable, AnimalGuardado>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AnimalesTableProcessedTableManager =
    ProcessedTableManager<
      _$BaseLocal,
      $AnimalesTable,
      AnimalGuardado,
      $$AnimalesTableFilterComposer,
      $$AnimalesTableOrderingComposer,
      $$AnimalesTableAnnotationComposer,
      $$AnimalesTableCreateCompanionBuilder,
      $$AnimalesTableUpdateCompanionBuilder,
      (
        AnimalGuardado,
        BaseReferences<_$BaseLocal, $AnimalesTable, AnimalGuardado>,
      ),
      AnimalGuardado,
      PrefetchHooks Function()
    >;
typedef $$EventosTableCreateCompanionBuilder = EventosCompanion Function({
  required String id,
  required String fincaId,
  required String tipo,
  required String fecha,
  Value<String?> animalId,
  Value<String?> loteId,
  Value<String?> grupoId,
  Value<String> datos,
  Value<String?> anulaId,
  required String creadoPor,
  Value<String?> dispositivoId,
  required DateTime creadoEn,
  Value<int?> seq,
  Value<int> rowid,
});
typedef $$EventosTableUpdateCompanionBuilder = EventosCompanion Function({
  Value<String> id,
  Value<String> fincaId,
  Value<String> tipo,
  Value<String> fecha,
  Value<String?> animalId,
  Value<String?> loteId,
  Value<String?> grupoId,
  Value<String> datos,
  Value<String?> anulaId,
  Value<String> creadoPor,
  Value<String?> dispositivoId,
  Value<DateTime> creadoEn,
  Value<int?> seq,
  Value<int> rowid,
});

class $$EventosTableFilterComposer
    extends Composer<_$BaseLocal, $EventosTable> {
  $$EventosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fincaId => $composableBuilder(
    column: $table.fincaId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tipo => $composableBuilder(
    column: $table.tipo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fecha => $composableBuilder(
    column: $table.fecha,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get animalId => $composableBuilder(
    column: $table.animalId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get loteId => $composableBuilder(
    column: $table.loteId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get grupoId => $composableBuilder(
    column: $table.grupoId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get datos => $composableBuilder(
    column: $table.datos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get anulaId => $composableBuilder(
    column: $table.anulaId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get creadoPor => $composableBuilder(
    column: $table.creadoPor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dispositivoId => $composableBuilder(
    column: $table.dispositivoId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnFilters(column),
  );
}

class $$EventosTableOrderingComposer
    extends Composer<_$BaseLocal, $EventosTable> {
  $$EventosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fincaId => $composableBuilder(
    column: $table.fincaId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tipo => $composableBuilder(
    column: $table.tipo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fecha => $composableBuilder(
    column: $table.fecha,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get animalId => $composableBuilder(
    column: $table.animalId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get loteId => $composableBuilder(
    column: $table.loteId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get grupoId => $composableBuilder(
    column: $table.grupoId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get datos => $composableBuilder(
    column: $table.datos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get anulaId => $composableBuilder(
    column: $table.anulaId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get creadoPor => $composableBuilder(
    column: $table.creadoPor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dispositivoId => $composableBuilder(
    column: $table.dispositivoId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$EventosTableAnnotationComposer
    extends Composer<_$BaseLocal, $EventosTable> {
  $$EventosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get fincaId =>
      $composableBuilder(column: $table.fincaId, builder: (column) => column);

  GeneratedColumn<String> get tipo =>
      $composableBuilder(column: $table.tipo, builder: (column) => column);

  GeneratedColumn<String> get fecha =>
      $composableBuilder(column: $table.fecha, builder: (column) => column);

  GeneratedColumn<String> get animalId =>
      $composableBuilder(column: $table.animalId, builder: (column) => column);

  GeneratedColumn<String> get loteId =>
      $composableBuilder(column: $table.loteId, builder: (column) => column);

  GeneratedColumn<String> get grupoId =>
      $composableBuilder(column: $table.grupoId, builder: (column) => column);

  GeneratedColumn<String> get datos =>
      $composableBuilder(column: $table.datos, builder: (column) => column);

  GeneratedColumn<String> get anulaId =>
      $composableBuilder(column: $table.anulaId, builder: (column) => column);

  GeneratedColumn<String> get creadoPor =>
      $composableBuilder(column: $table.creadoPor, builder: (column) => column);

  GeneratedColumn<String> get dispositivoId => $composableBuilder(
    column: $table.dispositivoId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => column);

  GeneratedColumn<int> get seq =>
      $composableBuilder(column: $table.seq, builder: (column) => column);
}

class $$EventosTableTableManager
    extends
        RootTableManager<
          _$BaseLocal,
          $EventosTable,
          EventoGuardado,
          $$EventosTableFilterComposer,
          $$EventosTableOrderingComposer,
          $$EventosTableAnnotationComposer,
          $$EventosTableCreateCompanionBuilder,
          $$EventosTableUpdateCompanionBuilder,
          (
            EventoGuardado,
            BaseReferences<_$BaseLocal, $EventosTable, EventoGuardado>,
          ),
          EventoGuardado,
          PrefetchHooks Function()
        > {
  $$EventosTableTableManager(_$BaseLocal db, $EventosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EventosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EventosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EventosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> fincaId = const Value.absent(),
                Value<String> tipo = const Value.absent(),
                Value<String> fecha = const Value.absent(),
                Value<String?> animalId = const Value.absent(),
                Value<String?> loteId = const Value.absent(),
                Value<String?> grupoId = const Value.absent(),
                Value<String> datos = const Value.absent(),
                Value<String?> anulaId = const Value.absent(),
                Value<String> creadoPor = const Value.absent(),
                Value<String?> dispositivoId = const Value.absent(),
                Value<DateTime> creadoEn = const Value.absent(),
                Value<int?> seq = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EventosCompanion(
                id: id,
                fincaId: fincaId,
                tipo: tipo,
                fecha: fecha,
                animalId: animalId,
                loteId: loteId,
                grupoId: grupoId,
                datos: datos,
                anulaId: anulaId,
                creadoPor: creadoPor,
                dispositivoId: dispositivoId,
                creadoEn: creadoEn,
                seq: seq,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String fincaId,
                required String tipo,
                required String fecha,
                Value<String?> animalId = const Value.absent(),
                Value<String?> loteId = const Value.absent(),
                Value<String?> grupoId = const Value.absent(),
                Value<String> datos = const Value.absent(),
                Value<String?> anulaId = const Value.absent(),
                required String creadoPor,
                Value<String?> dispositivoId = const Value.absent(),
                required DateTime creadoEn,
                Value<int?> seq = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EventosCompanion.insert(
                id: id,
                fincaId: fincaId,
                tipo: tipo,
                fecha: fecha,
                animalId: animalId,
                loteId: loteId,
                grupoId: grupoId,
                datos: datos,
                anulaId: anulaId,
                creadoPor: creadoPor,
                dispositivoId: dispositivoId,
                creadoEn: creadoEn,
                seq: seq,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$EventosTable, EventoGuardado>(table),
                  BaseReferences<_$BaseLocal, $EventosTable, EventoGuardado>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$EventosTableProcessedTableManager =
    ProcessedTableManager<
      _$BaseLocal,
      $EventosTable,
      EventoGuardado,
      $$EventosTableFilterComposer,
      $$EventosTableOrderingComposer,
      $$EventosTableAnnotationComposer,
      $$EventosTableCreateCompanionBuilder,
      $$EventosTableUpdateCompanionBuilder,
      (
        EventoGuardado,
        BaseReferences<_$BaseLocal, $EventosTable, EventoGuardado>,
      ),
      EventoGuardado,
      PrefetchHooks Function()
    >;
typedef $$EventosPlataTableCreateCompanionBuilder =
    EventosPlataCompanion Function({
      required String eventoId,
      required String fincaId,
      required int montoCentavos,
      Value<String> moneda,
      Value<String?> detalle,
      required String creadoPor,
      required DateTime creadoEn,
      Value<int?> seq,
      Value<int> rowid,
    });
typedef $$EventosPlataTableUpdateCompanionBuilder =
    EventosPlataCompanion Function({
      Value<String> eventoId,
      Value<String> fincaId,
      Value<int> montoCentavos,
      Value<String> moneda,
      Value<String?> detalle,
      Value<String> creadoPor,
      Value<DateTime> creadoEn,
      Value<int?> seq,
      Value<int> rowid,
    });

class $$EventosPlataTableFilterComposer
    extends Composer<_$BaseLocal, $EventosPlataTable> {
  $$EventosPlataTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get eventoId => $composableBuilder(
    column: $table.eventoId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fincaId => $composableBuilder(
    column: $table.fincaId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get montoCentavos => $composableBuilder(
    column: $table.montoCentavos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get moneda => $composableBuilder(
    column: $table.moneda,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get detalle => $composableBuilder(
    column: $table.detalle,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get creadoPor => $composableBuilder(
    column: $table.creadoPor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnFilters(column),
  );
}

class $$EventosPlataTableOrderingComposer
    extends Composer<_$BaseLocal, $EventosPlataTable> {
  $$EventosPlataTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get eventoId => $composableBuilder(
    column: $table.eventoId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fincaId => $composableBuilder(
    column: $table.fincaId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get montoCentavos => $composableBuilder(
    column: $table.montoCentavos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get moneda => $composableBuilder(
    column: $table.moneda,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get detalle => $composableBuilder(
    column: $table.detalle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get creadoPor => $composableBuilder(
    column: $table.creadoPor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$EventosPlataTableAnnotationComposer
    extends Composer<_$BaseLocal, $EventosPlataTable> {
  $$EventosPlataTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get eventoId =>
      $composableBuilder(column: $table.eventoId, builder: (column) => column);

  GeneratedColumn<String> get fincaId =>
      $composableBuilder(column: $table.fincaId, builder: (column) => column);

  GeneratedColumn<int> get montoCentavos => $composableBuilder(
    column: $table.montoCentavos,
    builder: (column) => column,
  );

  GeneratedColumn<String> get moneda =>
      $composableBuilder(column: $table.moneda, builder: (column) => column);

  GeneratedColumn<String> get detalle =>
      $composableBuilder(column: $table.detalle, builder: (column) => column);

  GeneratedColumn<String> get creadoPor =>
      $composableBuilder(column: $table.creadoPor, builder: (column) => column);

  GeneratedColumn<DateTime> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => column);

  GeneratedColumn<int> get seq =>
      $composableBuilder(column: $table.seq, builder: (column) => column);
}

class $$EventosPlataTableTableManager
    extends
        RootTableManager<
          _$BaseLocal,
          $EventosPlataTable,
          PlataGuardada,
          $$EventosPlataTableFilterComposer,
          $$EventosPlataTableOrderingComposer,
          $$EventosPlataTableAnnotationComposer,
          $$EventosPlataTableCreateCompanionBuilder,
          $$EventosPlataTableUpdateCompanionBuilder,
          (
            PlataGuardada,
            BaseReferences<_$BaseLocal, $EventosPlataTable, PlataGuardada>,
          ),
          PlataGuardada,
          PrefetchHooks Function()
        > {
  $$EventosPlataTableTableManager(_$BaseLocal db, $EventosPlataTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EventosPlataTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EventosPlataTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EventosPlataTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> eventoId = const Value.absent(),
                Value<String> fincaId = const Value.absent(),
                Value<int> montoCentavos = const Value.absent(),
                Value<String> moneda = const Value.absent(),
                Value<String?> detalle = const Value.absent(),
                Value<String> creadoPor = const Value.absent(),
                Value<DateTime> creadoEn = const Value.absent(),
                Value<int?> seq = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EventosPlataCompanion(
                eventoId: eventoId,
                fincaId: fincaId,
                montoCentavos: montoCentavos,
                moneda: moneda,
                detalle: detalle,
                creadoPor: creadoPor,
                creadoEn: creadoEn,
                seq: seq,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String eventoId,
                required String fincaId,
                required int montoCentavos,
                Value<String> moneda = const Value.absent(),
                Value<String?> detalle = const Value.absent(),
                required String creadoPor,
                required DateTime creadoEn,
                Value<int?> seq = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EventosPlataCompanion.insert(
                eventoId: eventoId,
                fincaId: fincaId,
                montoCentavos: montoCentavos,
                moneda: moneda,
                detalle: detalle,
                creadoPor: creadoPor,
                creadoEn: creadoEn,
                seq: seq,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$EventosPlataTable, PlataGuardada>(table),
                  BaseReferences<
                    _$BaseLocal,
                    $EventosPlataTable,
                    PlataGuardada
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$EventosPlataTableProcessedTableManager =
    ProcessedTableManager<
      _$BaseLocal,
      $EventosPlataTable,
      PlataGuardada,
      $$EventosPlataTableFilterComposer,
      $$EventosPlataTableOrderingComposer,
      $$EventosPlataTableAnnotationComposer,
      $$EventosPlataTableCreateCompanionBuilder,
      $$EventosPlataTableUpdateCompanionBuilder,
      (
        PlataGuardada,
        BaseReferences<_$BaseLocal, $EventosPlataTable, PlataGuardada>,
      ),
      PlataGuardada,
      PrefetchHooks Function()
    >;
typedef $$CambiosTableCreateCompanionBuilder = CambiosCompanion Function({
  required String id,
  required String fincaId,
  required String tabla,
  required String filaId,
  required String campo,
  Value<String?> antes,
  Value<String?> despues,
  required String creadoPor,
  required DateTime creadoEn,
  Value<int?> seq,
  Value<int> rowid,
});
typedef $$CambiosTableUpdateCompanionBuilder = CambiosCompanion Function({
  Value<String> id,
  Value<String> fincaId,
  Value<String> tabla,
  Value<String> filaId,
  Value<String> campo,
  Value<String?> antes,
  Value<String?> despues,
  Value<String> creadoPor,
  Value<DateTime> creadoEn,
  Value<int?> seq,
  Value<int> rowid,
});

class $$CambiosTableFilterComposer
    extends Composer<_$BaseLocal, $CambiosTable> {
  $$CambiosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fincaId => $composableBuilder(
    column: $table.fincaId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tabla => $composableBuilder(
    column: $table.tabla,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get filaId => $composableBuilder(
    column: $table.filaId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get campo => $composableBuilder(
    column: $table.campo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get antes => $composableBuilder(
    column: $table.antes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get despues => $composableBuilder(
    column: $table.despues,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get creadoPor => $composableBuilder(
    column: $table.creadoPor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CambiosTableOrderingComposer
    extends Composer<_$BaseLocal, $CambiosTable> {
  $$CambiosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fincaId => $composableBuilder(
    column: $table.fincaId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tabla => $composableBuilder(
    column: $table.tabla,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get filaId => $composableBuilder(
    column: $table.filaId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get campo => $composableBuilder(
    column: $table.campo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get antes => $composableBuilder(
    column: $table.antes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get despues => $composableBuilder(
    column: $table.despues,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get creadoPor => $composableBuilder(
    column: $table.creadoPor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CambiosTableAnnotationComposer
    extends Composer<_$BaseLocal, $CambiosTable> {
  $$CambiosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get fincaId =>
      $composableBuilder(column: $table.fincaId, builder: (column) => column);

  GeneratedColumn<String> get tabla =>
      $composableBuilder(column: $table.tabla, builder: (column) => column);

  GeneratedColumn<String> get filaId =>
      $composableBuilder(column: $table.filaId, builder: (column) => column);

  GeneratedColumn<String> get campo =>
      $composableBuilder(column: $table.campo, builder: (column) => column);

  GeneratedColumn<String> get antes =>
      $composableBuilder(column: $table.antes, builder: (column) => column);

  GeneratedColumn<String> get despues =>
      $composableBuilder(column: $table.despues, builder: (column) => column);

  GeneratedColumn<String> get creadoPor =>
      $composableBuilder(column: $table.creadoPor, builder: (column) => column);

  GeneratedColumn<DateTime> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => column);

  GeneratedColumn<int> get seq =>
      $composableBuilder(column: $table.seq, builder: (column) => column);
}

class $$CambiosTableTableManager
    extends
        RootTableManager<
          _$BaseLocal,
          $CambiosTable,
          CambioGuardado,
          $$CambiosTableFilterComposer,
          $$CambiosTableOrderingComposer,
          $$CambiosTableAnnotationComposer,
          $$CambiosTableCreateCompanionBuilder,
          $$CambiosTableUpdateCompanionBuilder,
          (
            CambioGuardado,
            BaseReferences<_$BaseLocal, $CambiosTable, CambioGuardado>,
          ),
          CambioGuardado,
          PrefetchHooks Function()
        > {
  $$CambiosTableTableManager(_$BaseLocal db, $CambiosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CambiosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CambiosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CambiosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> fincaId = const Value.absent(),
                Value<String> tabla = const Value.absent(),
                Value<String> filaId = const Value.absent(),
                Value<String> campo = const Value.absent(),
                Value<String?> antes = const Value.absent(),
                Value<String?> despues = const Value.absent(),
                Value<String> creadoPor = const Value.absent(),
                Value<DateTime> creadoEn = const Value.absent(),
                Value<int?> seq = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CambiosCompanion(
                id: id,
                fincaId: fincaId,
                tabla: tabla,
                filaId: filaId,
                campo: campo,
                antes: antes,
                despues: despues,
                creadoPor: creadoPor,
                creadoEn: creadoEn,
                seq: seq,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String fincaId,
                required String tabla,
                required String filaId,
                required String campo,
                Value<String?> antes = const Value.absent(),
                Value<String?> despues = const Value.absent(),
                required String creadoPor,
                required DateTime creadoEn,
                Value<int?> seq = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CambiosCompanion.insert(
                id: id,
                fincaId: fincaId,
                tabla: tabla,
                filaId: filaId,
                campo: campo,
                antes: antes,
                despues: despues,
                creadoPor: creadoPor,
                creadoEn: creadoEn,
                seq: seq,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CambiosTable, CambioGuardado>(table),
                  BaseReferences<_$BaseLocal, $CambiosTable, CambioGuardado>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CambiosTableProcessedTableManager =
    ProcessedTableManager<
      _$BaseLocal,
      $CambiosTable,
      CambioGuardado,
      $$CambiosTableFilterComposer,
      $$CambiosTableOrderingComposer,
      $$CambiosTableAnnotationComposer,
      $$CambiosTableCreateCompanionBuilder,
      $$CambiosTableUpdateCompanionBuilder,
      (
        CambioGuardado,
        BaseReferences<_$BaseLocal, $CambiosTable, CambioGuardado>,
      ),
      CambioGuardado,
      PrefetchHooks Function()
    >;
typedef $$ColaPorSubirTableCreateCompanionBuilder =
    ColaPorSubirCompanion Function({
      Value<int> id,
      required String tabla,
      required String filaId,
      required String operacion,
      required String payload,
      Value<int> intentos,
      Value<String?> ultimoError,
      required DateTime creadoEn,
    });
typedef $$ColaPorSubirTableUpdateCompanionBuilder =
    ColaPorSubirCompanion Function({
      Value<int> id,
      Value<String> tabla,
      Value<String> filaId,
      Value<String> operacion,
      Value<String> payload,
      Value<int> intentos,
      Value<String?> ultimoError,
      Value<DateTime> creadoEn,
    });

class $$ColaPorSubirTableFilterComposer
    extends Composer<_$BaseLocal, $ColaPorSubirTable> {
  $$ColaPorSubirTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tabla => $composableBuilder(
    column: $table.tabla,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get filaId => $composableBuilder(
    column: $table.filaId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get operacion => $composableBuilder(
    column: $table.operacion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get intentos => $composableBuilder(
    column: $table.intentos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ultimoError => $composableBuilder(
    column: $table.ultimoError,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ColaPorSubirTableOrderingComposer
    extends Composer<_$BaseLocal, $ColaPorSubirTable> {
  $$ColaPorSubirTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tabla => $composableBuilder(
    column: $table.tabla,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get filaId => $composableBuilder(
    column: $table.filaId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get operacion => $composableBuilder(
    column: $table.operacion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get intentos => $composableBuilder(
    column: $table.intentos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ultimoError => $composableBuilder(
    column: $table.ultimoError,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ColaPorSubirTableAnnotationComposer
    extends Composer<_$BaseLocal, $ColaPorSubirTable> {
  $$ColaPorSubirTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get tabla =>
      $composableBuilder(column: $table.tabla, builder: (column) => column);

  GeneratedColumn<String> get filaId =>
      $composableBuilder(column: $table.filaId, builder: (column) => column);

  GeneratedColumn<String> get operacion =>
      $composableBuilder(column: $table.operacion, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumn<int> get intentos =>
      $composableBuilder(column: $table.intentos, builder: (column) => column);

  GeneratedColumn<String> get ultimoError => $composableBuilder(
    column: $table.ultimoError,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => column);
}

class $$ColaPorSubirTableTableManager
    extends
        RootTableManager<
          _$BaseLocal,
          $ColaPorSubirTable,
          EntradaCola,
          $$ColaPorSubirTableFilterComposer,
          $$ColaPorSubirTableOrderingComposer,
          $$ColaPorSubirTableAnnotationComposer,
          $$ColaPorSubirTableCreateCompanionBuilder,
          $$ColaPorSubirTableUpdateCompanionBuilder,
          (
            EntradaCola,
            BaseReferences<_$BaseLocal, $ColaPorSubirTable, EntradaCola>,
          ),
          EntradaCola,
          PrefetchHooks Function()
        > {
  $$ColaPorSubirTableTableManager(_$BaseLocal db, $ColaPorSubirTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ColaPorSubirTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ColaPorSubirTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ColaPorSubirTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> tabla = const Value.absent(),
                Value<String> filaId = const Value.absent(),
                Value<String> operacion = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<int> intentos = const Value.absent(),
                Value<String?> ultimoError = const Value.absent(),
                Value<DateTime> creadoEn = const Value.absent(),
              }) => ColaPorSubirCompanion(
                id: id,
                tabla: tabla,
                filaId: filaId,
                operacion: operacion,
                payload: payload,
                intentos: intentos,
                ultimoError: ultimoError,
                creadoEn: creadoEn,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String tabla,
                required String filaId,
                required String operacion,
                required String payload,
                Value<int> intentos = const Value.absent(),
                Value<String?> ultimoError = const Value.absent(),
                required DateTime creadoEn,
              }) => ColaPorSubirCompanion.insert(
                id: id,
                tabla: tabla,
                filaId: filaId,
                operacion: operacion,
                payload: payload,
                intentos: intentos,
                ultimoError: ultimoError,
                creadoEn: creadoEn,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ColaPorSubirTable, EntradaCola>(table),
                  BaseReferences<_$BaseLocal, $ColaPorSubirTable, EntradaCola>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ColaPorSubirTableProcessedTableManager =
    ProcessedTableManager<
      _$BaseLocal,
      $ColaPorSubirTable,
      EntradaCola,
      $$ColaPorSubirTableFilterComposer,
      $$ColaPorSubirTableOrderingComposer,
      $$ColaPorSubirTableAnnotationComposer,
      $$ColaPorSubirTableCreateCompanionBuilder,
      $$ColaPorSubirTableUpdateCompanionBuilder,
      (
        EntradaCola,
        BaseReferences<_$BaseLocal, $ColaPorSubirTable, EntradaCola>,
      ),
      EntradaCola,
      PrefetchHooks Function()
    >;
typedef $$FotosPorSubirTableCreateCompanionBuilder =
    FotosPorSubirCompanion Function({
      Value<int> id,
      required String rutaLocal,
      required String rutaServidor,
      Value<int> intentos,
      Value<String?> ultimoError,
      required DateTime creadoEn,
    });
typedef $$FotosPorSubirTableUpdateCompanionBuilder =
    FotosPorSubirCompanion Function({
      Value<int> id,
      Value<String> rutaLocal,
      Value<String> rutaServidor,
      Value<int> intentos,
      Value<String?> ultimoError,
      Value<DateTime> creadoEn,
    });

class $$FotosPorSubirTableFilterComposer
    extends Composer<_$BaseLocal, $FotosPorSubirTable> {
  $$FotosPorSubirTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rutaLocal => $composableBuilder(
    column: $table.rutaLocal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rutaServidor => $composableBuilder(
    column: $table.rutaServidor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get intentos => $composableBuilder(
    column: $table.intentos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ultimoError => $composableBuilder(
    column: $table.ultimoError,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnFilters(column),
  );
}

class $$FotosPorSubirTableOrderingComposer
    extends Composer<_$BaseLocal, $FotosPorSubirTable> {
  $$FotosPorSubirTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rutaLocal => $composableBuilder(
    column: $table.rutaLocal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rutaServidor => $composableBuilder(
    column: $table.rutaServidor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get intentos => $composableBuilder(
    column: $table.intentos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ultimoError => $composableBuilder(
    column: $table.ultimoError,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FotosPorSubirTableAnnotationComposer
    extends Composer<_$BaseLocal, $FotosPorSubirTable> {
  $$FotosPorSubirTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get rutaLocal =>
      $composableBuilder(column: $table.rutaLocal, builder: (column) => column);

  GeneratedColumn<String> get rutaServidor => $composableBuilder(
    column: $table.rutaServidor,
    builder: (column) => column,
  );

  GeneratedColumn<int> get intentos =>
      $composableBuilder(column: $table.intentos, builder: (column) => column);

  GeneratedColumn<String> get ultimoError => $composableBuilder(
    column: $table.ultimoError,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => column);
}

class $$FotosPorSubirTableTableManager
    extends
        RootTableManager<
          _$BaseLocal,
          $FotosPorSubirTable,
          FotoPorSubir,
          $$FotosPorSubirTableFilterComposer,
          $$FotosPorSubirTableOrderingComposer,
          $$FotosPorSubirTableAnnotationComposer,
          $$FotosPorSubirTableCreateCompanionBuilder,
          $$FotosPorSubirTableUpdateCompanionBuilder,
          (
            FotoPorSubir,
            BaseReferences<_$BaseLocal, $FotosPorSubirTable, FotoPorSubir>,
          ),
          FotoPorSubir,
          PrefetchHooks Function()
        > {
  $$FotosPorSubirTableTableManager(_$BaseLocal db, $FotosPorSubirTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FotosPorSubirTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FotosPorSubirTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FotosPorSubirTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> rutaLocal = const Value.absent(),
                Value<String> rutaServidor = const Value.absent(),
                Value<int> intentos = const Value.absent(),
                Value<String?> ultimoError = const Value.absent(),
                Value<DateTime> creadoEn = const Value.absent(),
              }) => FotosPorSubirCompanion(
                id: id,
                rutaLocal: rutaLocal,
                rutaServidor: rutaServidor,
                intentos: intentos,
                ultimoError: ultimoError,
                creadoEn: creadoEn,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String rutaLocal,
                required String rutaServidor,
                Value<int> intentos = const Value.absent(),
                Value<String?> ultimoError = const Value.absent(),
                required DateTime creadoEn,
              }) => FotosPorSubirCompanion.insert(
                id: id,
                rutaLocal: rutaLocal,
                rutaServidor: rutaServidor,
                intentos: intentos,
                ultimoError: ultimoError,
                creadoEn: creadoEn,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FotosPorSubirTable, FotoPorSubir>(table),
                  BaseReferences<
                    _$BaseLocal,
                    $FotosPorSubirTable,
                    FotoPorSubir
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$FotosPorSubirTableProcessedTableManager =
    ProcessedTableManager<
      _$BaseLocal,
      $FotosPorSubirTable,
      FotoPorSubir,
      $$FotosPorSubirTableFilterComposer,
      $$FotosPorSubirTableOrderingComposer,
      $$FotosPorSubirTableAnnotationComposer,
      $$FotosPorSubirTableCreateCompanionBuilder,
      $$FotosPorSubirTableUpdateCompanionBuilder,
      (
        FotoPorSubir,
        BaseReferences<_$BaseLocal, $FotosPorSubirTable, FotoPorSubir>,
      ),
      FotoPorSubir,
      PrefetchHooks Function()
    >;
typedef $$FotosLocalesTableCreateCompanionBuilder =
    FotosLocalesCompanion Function({
      required String ruta,
      required Uint8List bytes,
      required Uint8List miniatura,
      required DateTime creadoEn,
      Value<int> rowid,
    });
typedef $$FotosLocalesTableUpdateCompanionBuilder =
    FotosLocalesCompanion Function({
      Value<String> ruta,
      Value<Uint8List> bytes,
      Value<Uint8List> miniatura,
      Value<DateTime> creadoEn,
      Value<int> rowid,
    });

class $$FotosLocalesTableFilterComposer
    extends Composer<_$BaseLocal, $FotosLocalesTable> {
  $$FotosLocalesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get ruta => $composableBuilder(
    column: $table.ruta,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<Uint8List> get bytes => $composableBuilder(
    column: $table.bytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<Uint8List> get miniatura => $composableBuilder(
    column: $table.miniatura,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnFilters(column),
  );
}

class $$FotosLocalesTableOrderingComposer
    extends Composer<_$BaseLocal, $FotosLocalesTable> {
  $$FotosLocalesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get ruta => $composableBuilder(
    column: $table.ruta,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get bytes => $composableBuilder(
    column: $table.bytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get miniatura => $composableBuilder(
    column: $table.miniatura,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FotosLocalesTableAnnotationComposer
    extends Composer<_$BaseLocal, $FotosLocalesTable> {
  $$FotosLocalesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get ruta =>
      $composableBuilder(column: $table.ruta, builder: (column) => column);

  GeneratedColumn<Uint8List> get bytes =>
      $composableBuilder(column: $table.bytes, builder: (column) => column);

  GeneratedColumn<Uint8List> get miniatura =>
      $composableBuilder(column: $table.miniatura, builder: (column) => column);

  GeneratedColumn<DateTime> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => column);
}

class $$FotosLocalesTableTableManager
    extends
        RootTableManager<
          _$BaseLocal,
          $FotosLocalesTable,
          FotoLocal,
          $$FotosLocalesTableFilterComposer,
          $$FotosLocalesTableOrderingComposer,
          $$FotosLocalesTableAnnotationComposer,
          $$FotosLocalesTableCreateCompanionBuilder,
          $$FotosLocalesTableUpdateCompanionBuilder,
          (
            FotoLocal,
            BaseReferences<_$BaseLocal, $FotosLocalesTable, FotoLocal>,
          ),
          FotoLocal,
          PrefetchHooks Function()
        > {
  $$FotosLocalesTableTableManager(_$BaseLocal db, $FotosLocalesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FotosLocalesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FotosLocalesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FotosLocalesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> ruta = const Value.absent(),
                Value<Uint8List> bytes = const Value.absent(),
                Value<Uint8List> miniatura = const Value.absent(),
                Value<DateTime> creadoEn = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FotosLocalesCompanion(
                ruta: ruta,
                bytes: bytes,
                miniatura: miniatura,
                creadoEn: creadoEn,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String ruta,
                required Uint8List bytes,
                required Uint8List miniatura,
                required DateTime creadoEn,
                Value<int> rowid = const Value.absent(),
              }) => FotosLocalesCompanion.insert(
                ruta: ruta,
                bytes: bytes,
                miniatura: miniatura,
                creadoEn: creadoEn,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FotosLocalesTable, FotoLocal>(table),
                  BaseReferences<_$BaseLocal, $FotosLocalesTable, FotoLocal>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$FotosLocalesTableProcessedTableManager =
    ProcessedTableManager<
      _$BaseLocal,
      $FotosLocalesTable,
      FotoLocal,
      $$FotosLocalesTableFilterComposer,
      $$FotosLocalesTableOrderingComposer,
      $$FotosLocalesTableAnnotationComposer,
      $$FotosLocalesTableCreateCompanionBuilder,
      $$FotosLocalesTableUpdateCompanionBuilder,
      (FotoLocal, BaseReferences<_$BaseLocal, $FotosLocalesTable, FotoLocal>),
      FotoLocal,
      PrefetchHooks Function()
    >;
typedef $$FotosAnimalTableCreateCompanionBuilder =
    FotosAnimalCompanion Function({
      required String id,
      required String fincaId,
      required String animalId,
      required String ruta,
      required String fecha,
      required String creadoPor,
      required DateTime creadoEn,
      Value<int?> seq,
      Value<int> rowid,
    });
typedef $$FotosAnimalTableUpdateCompanionBuilder =
    FotosAnimalCompanion Function({
      Value<String> id,
      Value<String> fincaId,
      Value<String> animalId,
      Value<String> ruta,
      Value<String> fecha,
      Value<String> creadoPor,
      Value<DateTime> creadoEn,
      Value<int?> seq,
      Value<int> rowid,
    });

class $$FotosAnimalTableFilterComposer
    extends Composer<_$BaseLocal, $FotosAnimalTable> {
  $$FotosAnimalTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fincaId => $composableBuilder(
    column: $table.fincaId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get animalId => $composableBuilder(
    column: $table.animalId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ruta => $composableBuilder(
    column: $table.ruta,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fecha => $composableBuilder(
    column: $table.fecha,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get creadoPor => $composableBuilder(
    column: $table.creadoPor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnFilters(column),
  );
}

class $$FotosAnimalTableOrderingComposer
    extends Composer<_$BaseLocal, $FotosAnimalTable> {
  $$FotosAnimalTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fincaId => $composableBuilder(
    column: $table.fincaId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get animalId => $composableBuilder(
    column: $table.animalId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ruta => $composableBuilder(
    column: $table.ruta,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fecha => $composableBuilder(
    column: $table.fecha,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get creadoPor => $composableBuilder(
    column: $table.creadoPor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get creadoEn => $composableBuilder(
    column: $table.creadoEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get seq => $composableBuilder(
    column: $table.seq,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FotosAnimalTableAnnotationComposer
    extends Composer<_$BaseLocal, $FotosAnimalTable> {
  $$FotosAnimalTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get fincaId =>
      $composableBuilder(column: $table.fincaId, builder: (column) => column);

  GeneratedColumn<String> get animalId =>
      $composableBuilder(column: $table.animalId, builder: (column) => column);

  GeneratedColumn<String> get ruta =>
      $composableBuilder(column: $table.ruta, builder: (column) => column);

  GeneratedColumn<String> get fecha =>
      $composableBuilder(column: $table.fecha, builder: (column) => column);

  GeneratedColumn<String> get creadoPor =>
      $composableBuilder(column: $table.creadoPor, builder: (column) => column);

  GeneratedColumn<DateTime> get creadoEn =>
      $composableBuilder(column: $table.creadoEn, builder: (column) => column);

  GeneratedColumn<int> get seq =>
      $composableBuilder(column: $table.seq, builder: (column) => column);
}

class $$FotosAnimalTableTableManager
    extends
        RootTableManager<
          _$BaseLocal,
          $FotosAnimalTable,
          FotoAnimalGuardada,
          $$FotosAnimalTableFilterComposer,
          $$FotosAnimalTableOrderingComposer,
          $$FotosAnimalTableAnnotationComposer,
          $$FotosAnimalTableCreateCompanionBuilder,
          $$FotosAnimalTableUpdateCompanionBuilder,
          (
            FotoAnimalGuardada,
            BaseReferences<_$BaseLocal, $FotosAnimalTable, FotoAnimalGuardada>,
          ),
          FotoAnimalGuardada,
          PrefetchHooks Function()
        > {
  $$FotosAnimalTableTableManager(_$BaseLocal db, $FotosAnimalTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FotosAnimalTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FotosAnimalTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FotosAnimalTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> fincaId = const Value.absent(),
                Value<String> animalId = const Value.absent(),
                Value<String> ruta = const Value.absent(),
                Value<String> fecha = const Value.absent(),
                Value<String> creadoPor = const Value.absent(),
                Value<DateTime> creadoEn = const Value.absent(),
                Value<int?> seq = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FotosAnimalCompanion(
                id: id,
                fincaId: fincaId,
                animalId: animalId,
                ruta: ruta,
                fecha: fecha,
                creadoPor: creadoPor,
                creadoEn: creadoEn,
                seq: seq,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String fincaId,
                required String animalId,
                required String ruta,
                required String fecha,
                required String creadoPor,
                required DateTime creadoEn,
                Value<int?> seq = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FotosAnimalCompanion.insert(
                id: id,
                fincaId: fincaId,
                animalId: animalId,
                ruta: ruta,
                fecha: fecha,
                creadoPor: creadoPor,
                creadoEn: creadoEn,
                seq: seq,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FotosAnimalTable, FotoAnimalGuardada>(table),
                  BaseReferences<
                    _$BaseLocal,
                    $FotosAnimalTable,
                    FotoAnimalGuardada
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$FotosAnimalTableProcessedTableManager =
    ProcessedTableManager<
      _$BaseLocal,
      $FotosAnimalTable,
      FotoAnimalGuardada,
      $$FotosAnimalTableFilterComposer,
      $$FotosAnimalTableOrderingComposer,
      $$FotosAnimalTableAnnotationComposer,
      $$FotosAnimalTableCreateCompanionBuilder,
      $$FotosAnimalTableUpdateCompanionBuilder,
      (
        FotoAnimalGuardada,
        BaseReferences<_$BaseLocal, $FotosAnimalTable, FotoAnimalGuardada>,
      ),
      FotoAnimalGuardada,
      PrefetchHooks Function()
    >;
typedef $$SyncEstadoTableCreateCompanionBuilder = SyncEstadoCompanion Function({
  required String tabla,
  Value<int> ultimoSeq,
  Value<int> rowid,
});
typedef $$SyncEstadoTableUpdateCompanionBuilder = SyncEstadoCompanion Function({
  Value<String> tabla,
  Value<int> ultimoSeq,
  Value<int> rowid,
});

class $$SyncEstadoTableFilterComposer
    extends Composer<_$BaseLocal, $SyncEstadoTable> {
  $$SyncEstadoTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get tabla => $composableBuilder(
    column: $table.tabla,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ultimoSeq => $composableBuilder(
    column: $table.ultimoSeq,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncEstadoTableOrderingComposer
    extends Composer<_$BaseLocal, $SyncEstadoTable> {
  $$SyncEstadoTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get tabla => $composableBuilder(
    column: $table.tabla,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ultimoSeq => $composableBuilder(
    column: $table.ultimoSeq,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncEstadoTableAnnotationComposer
    extends Composer<_$BaseLocal, $SyncEstadoTable> {
  $$SyncEstadoTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get tabla =>
      $composableBuilder(column: $table.tabla, builder: (column) => column);

  GeneratedColumn<int> get ultimoSeq =>
      $composableBuilder(column: $table.ultimoSeq, builder: (column) => column);
}

class $$SyncEstadoTableTableManager
    extends
        RootTableManager<
          _$BaseLocal,
          $SyncEstadoTable,
          EstadoSync,
          $$SyncEstadoTableFilterComposer,
          $$SyncEstadoTableOrderingComposer,
          $$SyncEstadoTableAnnotationComposer,
          $$SyncEstadoTableCreateCompanionBuilder,
          $$SyncEstadoTableUpdateCompanionBuilder,
          (
            EstadoSync,
            BaseReferences<_$BaseLocal, $SyncEstadoTable, EstadoSync>,
          ),
          EstadoSync,
          PrefetchHooks Function()
        > {
  $$SyncEstadoTableTableManager(_$BaseLocal db, $SyncEstadoTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncEstadoTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncEstadoTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncEstadoTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> tabla = const Value.absent(),
                Value<int> ultimoSeq = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncEstadoCompanion(
                tabla: tabla,
                ultimoSeq: ultimoSeq,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String tabla,
                Value<int> ultimoSeq = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncEstadoCompanion.insert(
                tabla: tabla,
                ultimoSeq: ultimoSeq,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SyncEstadoTable, EstadoSync>(table),
                  BaseReferences<_$BaseLocal, $SyncEstadoTable, EstadoSync>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncEstadoTableProcessedTableManager =
    ProcessedTableManager<
      _$BaseLocal,
      $SyncEstadoTable,
      EstadoSync,
      $$SyncEstadoTableFilterComposer,
      $$SyncEstadoTableOrderingComposer,
      $$SyncEstadoTableAnnotationComposer,
      $$SyncEstadoTableCreateCompanionBuilder,
      $$SyncEstadoTableUpdateCompanionBuilder,
      (EstadoSync, BaseReferences<_$BaseLocal, $SyncEstadoTable, EstadoSync>),
      EstadoSync,
      PrefetchHooks Function()
    >;
typedef $$YoTableCreateCompanionBuilder = YoCompanion Function({
  Value<int> id,
  Value<String?> usuarioId,
  Value<String?> fincaActivaId,
  Value<String?> datosDe,
  required String dispositivoId,
  Value<bool> letraGrande,
  Value<bool> soloWifiFotos,
});
typedef $$YoTableUpdateCompanionBuilder = YoCompanion Function({
  Value<int> id,
  Value<String?> usuarioId,
  Value<String?> fincaActivaId,
  Value<String?> datosDe,
  Value<String> dispositivoId,
  Value<bool> letraGrande,
  Value<bool> soloWifiFotos,
});

class $$YoTableFilterComposer extends Composer<_$BaseLocal, $YoTable> {
  $$YoTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get usuarioId => $composableBuilder(
    column: $table.usuarioId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fincaActivaId => $composableBuilder(
    column: $table.fincaActivaId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get datosDe => $composableBuilder(
    column: $table.datosDe,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dispositivoId => $composableBuilder(
    column: $table.dispositivoId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get letraGrande => $composableBuilder(
    column: $table.letraGrande,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get soloWifiFotos => $composableBuilder(
    column: $table.soloWifiFotos,
    builder: (column) => ColumnFilters(column),
  );
}

class $$YoTableOrderingComposer extends Composer<_$BaseLocal, $YoTable> {
  $$YoTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get usuarioId => $composableBuilder(
    column: $table.usuarioId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fincaActivaId => $composableBuilder(
    column: $table.fincaActivaId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get datosDe => $composableBuilder(
    column: $table.datosDe,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dispositivoId => $composableBuilder(
    column: $table.dispositivoId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get letraGrande => $composableBuilder(
    column: $table.letraGrande,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get soloWifiFotos => $composableBuilder(
    column: $table.soloWifiFotos,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$YoTableAnnotationComposer extends Composer<_$BaseLocal, $YoTable> {
  $$YoTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get usuarioId =>
      $composableBuilder(column: $table.usuarioId, builder: (column) => column);

  GeneratedColumn<String> get fincaActivaId => $composableBuilder(
    column: $table.fincaActivaId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get datosDe =>
      $composableBuilder(column: $table.datosDe, builder: (column) => column);

  GeneratedColumn<String> get dispositivoId => $composableBuilder(
    column: $table.dispositivoId,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get letraGrande => $composableBuilder(
    column: $table.letraGrande,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get soloWifiFotos => $composableBuilder(
    column: $table.soloWifiFotos,
    builder: (column) => column,
  );
}

class $$YoTableTableManager
    extends
        RootTableManager<
          _$BaseLocal,
          $YoTable,
          YoGuardado,
          $$YoTableFilterComposer,
          $$YoTableOrderingComposer,
          $$YoTableAnnotationComposer,
          $$YoTableCreateCompanionBuilder,
          $$YoTableUpdateCompanionBuilder,
          (YoGuardado, BaseReferences<_$BaseLocal, $YoTable, YoGuardado>),
          YoGuardado,
          PrefetchHooks Function()
        > {
  $$YoTableTableManager(_$BaseLocal db, $YoTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$YoTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$YoTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$YoTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> usuarioId = const Value.absent(),
                Value<String?> fincaActivaId = const Value.absent(),
                Value<String?> datosDe = const Value.absent(),
                Value<String> dispositivoId = const Value.absent(),
                Value<bool> letraGrande = const Value.absent(),
                Value<bool> soloWifiFotos = const Value.absent(),
              }) => YoCompanion(
                id: id,
                usuarioId: usuarioId,
                fincaActivaId: fincaActivaId,
                datosDe: datosDe,
                dispositivoId: dispositivoId,
                letraGrande: letraGrande,
                soloWifiFotos: soloWifiFotos,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String?> usuarioId = const Value.absent(),
                Value<String?> fincaActivaId = const Value.absent(),
                Value<String?> datosDe = const Value.absent(),
                required String dispositivoId,
                Value<bool> letraGrande = const Value.absent(),
                Value<bool> soloWifiFotos = const Value.absent(),
              }) => YoCompanion.insert(
                id: id,
                usuarioId: usuarioId,
                fincaActivaId: fincaActivaId,
                datosDe: datosDe,
                dispositivoId: dispositivoId,
                letraGrande: letraGrande,
                soloWifiFotos: soloWifiFotos,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$YoTable, YoGuardado>(table),
                  BaseReferences<_$BaseLocal, $YoTable, YoGuardado>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$YoTableProcessedTableManager =
    ProcessedTableManager<
      _$BaseLocal,
      $YoTable,
      YoGuardado,
      $$YoTableFilterComposer,
      $$YoTableOrderingComposer,
      $$YoTableAnnotationComposer,
      $$YoTableCreateCompanionBuilder,
      $$YoTableUpdateCompanionBuilder,
      (YoGuardado, BaseReferences<_$BaseLocal, $YoTable, YoGuardado>),
      YoGuardado,
      PrefetchHooks Function()
    >;

class $BaseLocalManager {
  final _$BaseLocal _db;
  $BaseLocalManager(this._db);
  $$PerfilesTableTableManager get perfiles =>
      $$PerfilesTableTableManager(_db, _db.perfiles);
  $$FincasTableTableManager get fincas =>
      $$FincasTableTableManager(_db, _db.fincas);
  $$UsuariosFincaTableTableManager get usuariosFinca =>
      $$UsuariosFincaTableTableManager(_db, _db.usuariosFinca);
  $$InvitacionesTableTableManager get invitaciones =>
      $$InvitacionesTableTableManager(_db, _db.invitaciones);
  $$MarcasTableTableManager get marcas =>
      $$MarcasTableTableManager(_db, _db.marcas);
  $$LotesTableTableManager get lotes =>
      $$LotesTableTableManager(_db, _db.lotes);
  $$AnimalesTableTableManager get animales =>
      $$AnimalesTableTableManager(_db, _db.animales);
  $$EventosTableTableManager get eventos =>
      $$EventosTableTableManager(_db, _db.eventos);
  $$EventosPlataTableTableManager get eventosPlata =>
      $$EventosPlataTableTableManager(_db, _db.eventosPlata);
  $$CambiosTableTableManager get cambios =>
      $$CambiosTableTableManager(_db, _db.cambios);
  $$ColaPorSubirTableTableManager get colaPorSubir =>
      $$ColaPorSubirTableTableManager(_db, _db.colaPorSubir);
  $$FotosPorSubirTableTableManager get fotosPorSubir =>
      $$FotosPorSubirTableTableManager(_db, _db.fotosPorSubir);
  $$FotosLocalesTableTableManager get fotosLocales =>
      $$FotosLocalesTableTableManager(_db, _db.fotosLocales);
  $$FotosAnimalTableTableManager get fotosAnimal =>
      $$FotosAnimalTableTableManager(_db, _db.fotosAnimal);
  $$SyncEstadoTableTableManager get syncEstado =>
      $$SyncEstadoTableTableManager(_db, _db.syncEstado);
  $$YoTableTableManager get yo => $$YoTableTableManager(_db, _db.yo);
}
