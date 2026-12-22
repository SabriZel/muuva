/// Sexo del animal.
enum Sexo {
  hembra('H'),
  macho('M');

  const Sexo(this.codigo);

  /// 'H' o 'M', como se guarda.
  final String codigo;

  /// El sexo de [codigo] ('H' o 'M', también en minúscula).
  static Sexo desdeCodigo(String codigo) => switch (codigo.trim()) {
    'H' || 'h' => hembra,
    'M' || 'm' => macho,
    _ => throw FormatException('Sexo desconocido: $codigo'),
  };
}

/// Categoría del animal. Se calcula (ver `calculos/categoria.dart`); solo
/// `categoriaAlRegistrar` se guarda.
enum Categoria {
  ternera('ternera', 'Ternera', Sexo.hembra, 0),
  vaquilla('vaquilla', 'Vaquilla', Sexo.hembra, 1),
  vaca('vaca', 'Vaca', Sexo.hembra, 2),
  ternero('ternero', 'Ternero', Sexo.macho, 0),
  torete('torete', 'Torete', Sexo.macho, 1),
  toro('toro', 'Toro', Sexo.macho, 2),
  novillo('novillo', 'Novillo', Sexo.macho, 2);

  const Categoria(this.codigo, this.nombre, this.sexo, this.nivel);

  /// Valor guardado en la base.
  final String codigo;

  /// Como se muestra.
  final String nombre;

  /// Sexo que corresponde a la categoría.
  final Sexo sexo;

  /// 0 = cría, 1 = destetado, 2 = adulto. La categoría nunca baja de nivel.
  final int nivel;

  /// Ternero o ternera: en la pantalla se agrupan como "Terneros".
  bool get esCria => nivel == 0;

  /// La categoría de [codigo].
  static Categoria desdeCodigo(String codigo) {
    final limpio = codigo.trim().toLowerCase();
    for (final c in values) {
      if (c.codigo == limpio) return c;
    }
    throw FormatException('Categoría desconocida: $codigo');
  }
}

/// Cómo llegó el animal a Muuva.
enum OrigenAnimal {
  nacido,
  comprado,
  cargado;

  /// Valor guardado en la base.
  String get codigo => name;

  /// El origen de [codigo].
  static OrigenAnimal desdeCodigo(String codigo) => values.firstWhere(
    (o) => o.codigo == codigo,
    orElse: () => throw FormatException('Origen desconocido: $codigo'),
  );
}

/// Un animal tal como se registró. Lo que cambia con el tiempo (categoría,
/// estado, lote, peso) se calcula desde sus eventos.
class Animal {
  const Animal({
    required this.id,
    required this.fincaId,
    required this.marcaId,
    required this.sexo,
    required this.categoriaAlRegistrar,
    required this.fechaRegistro,
    required this.origen,
    this.numero,
    this.arete,
    this.nombre,
    this.raza,
    this.fechaNacimiento,
    this.nacimientoAproximado = false,
    this.madreId,
    this.padreId,
    this.padreTexto,
    this.loteInicialId,
    this.tieneSena,
    this.fierroPuesto,
    this.fotoPath,
  });

  final String id;
  final String fincaId;

  /// Define el dueño.
  final String marcaId;

  /// '157'. Solo puede faltar en terneros y terneras sin marcar.
  final String? numero;
  final String? arete;
  final String? nombre;
  final Sexo sexo;
  final String? raza;
  final DateTime? fechaNacimiento;

  /// `true` si se cargó como "unos 3 años".
  final bool nacimientoAproximado;

  /// Lo que se dijo al cargarlo.
  final Categoria categoriaAlRegistrar;
  final DateTime fechaRegistro;
  final String? madreId;
  final String? padreId;

  /// 'Toro Bravo' o 'pajuela Angus' si el padre no está en la finca.
  final String? padreTexto;
  final String? loteInicialId;
  final bool? tieneSena;

  /// Si ya tiene puesto el fierro de su dueño (`null` = no se sabe). Los
  /// terneros no se marcan: entran con `false`.
  final bool? fierroPuesto;
  final String? fotoPath;
  final OrigenAnimal origen;

  /// Una copia con los datos de "Editar datos" (vacío o `null` = se borra).
  Animal conDatos({
    required String? numero,
    required String? nombre,
    required String? arete,
    required String? raza,
    required bool? tieneSena,
    required bool? fierroPuesto,
  }) {
    String? limpio(String? t) =>
        t == null || t.trim().isEmpty ? null : t.trim();
    final n = numero?.replaceAll(RegExp(r'\s'), '').toUpperCase();
    return Animal(
      id: id,
      fincaId: fincaId,
      marcaId: marcaId,
      numero: n == null || n.isEmpty ? null : n,
      arete: limpio(arete),
      nombre: limpio(nombre),
      sexo: sexo,
      raza: limpio(raza),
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
    );
  }

  /// Una copia con otro [id] (y otra foto, si se pasa).
  Animal conId(String id, {String? fotoPath}) => Animal(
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
    fotoPath: fotoPath ?? this.fotoPath,
    origen: origen,
  );
}
