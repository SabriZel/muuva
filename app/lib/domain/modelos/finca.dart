import 'animal.dart';

/// Tamaño aproximado que se elige en la Bienvenida.
enum TamanoFinca {
  hasta100('hasta_100'),
  de100a200('100_200'),
  masDe200('mas_200');

  const TamanoFinca(this.codigo);

  /// Valor guardado en la base.
  final String codigo;

  /// El tamaño de [codigo], o `null` si no se conoce.
  static TamanoFinca? desdeCodigo(String? codigo) {
    for (final t in values) {
      if (t.codigo == codigo) return t;
    }
    return null;
  }
}

/// Una finca: todo lo demás vive dentro de una.
class Finca {
  const Finca({
    required this.id,
    required this.nombre,
    this.ubicacion,
    this.tamanoAprox,
    this.edadDesteteMeses = 8,
    this.edadAdultoMeses = 24,
    this.nombresCategorias = const {},
  });

  final String id;
  final String nombre;
  final String? ubicacion;
  final TamanoFinca? tamanoAprox;

  /// ⚙ A qué edad se desteta (ternero → torete, ternera → vaquilla).
  final int edadDesteteMeses;

  /// ⚙ Edad adulta: vaquilla para revisar, torete para decidir.
  final int edadAdultoMeses;

  /// Cómo llama esta finca a algunas categorías ("Vaquillona"). Solo
  /// cambia lo que se ve: los códigos y las reglas son los de Muuva.
  final Map<Categoria, String> nombresCategorias;

  /// Una copia con los cambios de Ajustes.
  Finca con({
    String? nombre,
    int? edadDesteteMeses,
    int? edadAdultoMeses,
    Map<Categoria, String>? nombresCategorias,
  }) => Finca(
    id: id,
    nombre: nombre ?? this.nombre,
    ubicacion: ubicacion,
    tamanoAprox: tamanoAprox,
    edadDesteteMeses: edadDesteteMeses ?? this.edadDesteteMeses,
    edadAdultoMeses: edadAdultoMeses ?? this.edadAdultoMeses,
    nombresCategorias: nombresCategorias ?? this.nombresCategorias,
  );
}

/// Los números de las reglas que puede cambiar cada finca (⚙ en
/// `04-reglas.md`). Los que no están en la tabla `fincas` todavía usan el
/// valor de partida hasta confirmarlos con la finca.
class ReglasFinca {
  const ReglasFinca({
    this.edadDesteteMeses = 8,
    this.edadAdultoMeses = 24,
    this.mesesVaciaTrasParto = 4,
    this.diasRecienParida = 60,
    this.diasPorParir = 30,
    this.diasNoAparece = 30,
    this.mesesParaRevisar = 14,
    this.metaPrenez = 0.85,
    this.metaDestete = 0.75,
    this.metaKilosPorVaca = 140,
  });

  /// Las reglas de [finca], con los valores de partida para lo demás.
  factory ReglasFinca.de(Finca finca) => ReglasFinca(
    edadDesteteMeses: finca.edadDesteteMeses,
    edadAdultoMeses: finca.edadAdultoMeses,
  );

  final int edadDesteteMeses;
  final int edadAdultoMeses;

  /// Vaca con último parto hace más de estos meses y sin preñez: vacía.
  final int mesesVaciaTrasParto;

  /// Parto hace menos de estos días: recién parida ("Con cría al pie").
  final int diasRecienParida;

  /// Preñada con fecha probable dentro de estos días: "Por parir".
  final int diasPorParir;

  /// Días que un animal que no aparece se cuenta aparte; después, perdido.
  final int diasNoAparece;

  /// Vaca sin parir hace más de estos meses: para revisar.
  final int mesesParaRevisar;

  final double metaPrenez;
  final double metaDestete;
  final double metaKilosPorVaca;

  /// Días de gestación de una vaca.
  static const diasGestacion = 283;

  /// Días que vale un mes al convertir "4 meses de preñez" a días.
  static const diasPorMes = 30.4;

  /// Kilos de una unidad animal.
  static const kgPorUA = 450;
}
