/// Marca de fierro: define el dueño de cada animal.
class Marca {
  const Marca({
    required this.id,
    required this.fincaId,
    required this.sigla,
    required this.duenoNombre,
    this.duenoUsuarioId,
    this.fotoPath,
    this.conFierro = true,
  });

  final String id;
  final String fincaId;

  /// 'EZ'
  final String sigla;

  /// 'Ernesto'
  final String duenoNombre;

  /// Si el dueño usa la app.
  final String? duenoUsuarioId;

  /// Foto del registro de marca.
  final String? fotoPath;

  /// `false` si es un dueño sin fierro propio: la sigla solo sirve para
  /// mostrar (ver `08-finca.md`).
  final bool conFierro;

  /// Una copia con los cambios de Ajustes.
  Marca con({String? sigla, String? duenoNombre, bool? conFierro}) => Marca(
    id: id,
    fincaId: fincaId,
    sigla: sigla ?? this.sigla,
    duenoNombre: duenoNombre ?? this.duenoNombre,
    duenoUsuarioId: duenoUsuarioId,
    fotoPath: fotoPath,
    conFierro: conFierro ?? this.conFierro,
  );
}

/// Para qué es un lote (opcional).
enum ParaQueLote {
  cria('cria', 'Cría'),
  recria('recria', 'Recría'),
  engorde('engorde', 'Engorde'),
  toros('toros', 'Toros'),
  vacasSecas('vacas_secas', 'Vacas secas');

  const ParaQueLote(this.codigo, this.nombre);

  /// Valor guardado en la base.
  final String codigo;
  final String nombre;

  static ParaQueLote? desdeCodigo(String? codigo) {
    for (final p in values) {
      if (p.codigo == codigo) return p;
    }
    return null;
  }
}

/// Un lote de animales ('Lote 2', 'Vacas de cría').
class Lote {
  const Lote({
    required this.id,
    required this.fincaId,
    required this.nombre,
    this.activo = true,
    this.paraQue,
  });

  final String id;
  final String fincaId;
  final String nombre;

  /// `false`: archivado (no aparece en las listas; la historia lo nombra).
  final bool activo;
  final ParaQueLote? paraQue;

  /// Una copia con los cambios de Ajustes.
  Lote con({String? nombre, bool? activo, ParaQueLote? Function()? paraQue}) =>
      Lote(
        id: id,
        fincaId: fincaId,
        nombre: nombre ?? this.nombre,
        activo: activo ?? this.activo,
        paraQue: paraQue == null ? this.paraQue : paraQue(),
      );
}
