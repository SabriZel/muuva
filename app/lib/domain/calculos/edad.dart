/// Sección 2 de `04-reglas.md` (y la nota de la sección 1 sobre animales
/// cargados sin fecha de nacimiento).
library;

import '../modelos/animal.dart';
import '../modelos/fecha.dart';
import '../modelos/finca.dart';

/// Qué tan segura es la edad.
enum PrecisionEdad {
  /// Hay fecha de nacimiento.
  exacta,

  /// Se cargó como "unos 3 años".
  aproximada,

  /// No hay fecha: se estimó por la categoría al registrar ("edad aprox.").
  estimada,

  /// Adulto sin fecha: no se sabe.
  desconocida,
}

/// Edad que vale para los cálculos y cómo mostrarla.
class Edad {
  const Edad._(this.nacimiento, this.precision, this.meses, this.dias);

  /// Fecha de nacimiento usada (real, aproximada o estimada). `null` si es
  /// [PrecisionEdad.desconocida].
  final DateTime? nacimiento;
  final PrecisionEdad precision;

  /// Meses cumplidos (0 si es desconocida).
  final int meses;

  /// Días de vida (0 si es desconocida).
  final int dias;

  bool get seSabe => precision != PrecisionEdad.desconocida;

  /// Como se muestra: "5 meses", "1 año y 3 meses", "6 años", "unos 3 años",
  /// "adulta".
  String texto(Sexo sexo) {
    switch (precision) {
      case PrecisionEdad.desconocida:
        return sexo == Sexo.hembra ? 'adulta' : 'adulto';
      case PrecisionEdad.aproximada:
      case PrecisionEdad.estimada:
        if (meses < 1) return 'menos de un mes';
        if (meses < 24) return 'unos ${_meses(meses)}';
        return 'unos ${meses ~/ 12} años';
      case PrecisionEdad.exacta:
        if (meses < 1) {
          if (dias == 0) {
            return sexo == Sexo.hembra ? 'recién nacida' : 'recién nacido';
          }
          return dias == 1 ? '1 día' : '$dias días';
        }
        if (meses < 12) return _meses(meses);
        if (meses < 24) {
          final resto = meses - 12;
          return resto == 0 ? '1 año' : '1 año y ${_meses(resto)}';
        }
        return '${meses ~/ 12} años';
    }
  }

  static String _meses(int n) => n == 1 ? '1 mes' : '$n meses';
}

/// Fecha de nacimiento para calcular: la real, o la estimada si se cargó sin
/// fecha (ternero/a: la mitad de la edad de destete al registrarse;
/// vaquilla/torete: 15 meses al registrarse; adultos: `null`).
DateTime? nacimientoParaCalcular(Animal animal, ReglasFinca reglas) {
  final real = animal.fechaNacimiento;
  if (real != null) return soloDia(real);
  return switch (animal.categoriaAlRegistrar.nivel) {
    0 => sumarDias(
      animal.fechaRegistro,
      -(reglas.edadDesteteMeses * ReglasFinca.diasPorMes / 2).round(),
    ),
    1 => sumarMeses(animal.fechaRegistro, -15),
    _ => null,
  };
}

/// Edad de [animal] en [hoy].
Edad edadDe(Animal animal, DateTime hoy, ReglasFinca reglas) {
  final nacimiento = nacimientoParaCalcular(animal, reglas);
  if (nacimiento == null) {
    return const Edad._(null, PrecisionEdad.desconocida, 0, 0);
  }
  final precision = animal.fechaNacimiento == null
      ? PrecisionEdad.estimada
      : animal.nacimientoAproximado
      ? PrecisionEdad.aproximada
      : PrecisionEdad.exacta;
  final dias = diasEntre(nacimiento, hoy);
  return Edad._(
    nacimiento,
    precision,
    dias < 0 ? 0 : mesesCumplidos(nacimiento, hoy),
    dias < 0 ? 0 : dias,
  );
}

/// `true` si [animal] ya cumplió [meses] en [hoy]. Sin fecha (adultos), `false`.
bool cumplioMeses(Animal animal, int meses, DateTime hoy, ReglasFinca reglas) {
  final nacimiento = nacimientoParaCalcular(animal, reglas);
  return nacimiento != null && !sumarMeses(nacimiento, meses).isAfter(hoy);
}
