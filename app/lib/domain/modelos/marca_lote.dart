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
}

/// Un lote de animales ('Lote 2', 'Vacas de cría').
class Lote {
  const Lote({
    required this.id,
    required this.fincaId,
    required this.nombre,
    this.activo = true,
  });

  final String id;
  final String fincaId;
  final String nombre;
  final bool activo;
}
