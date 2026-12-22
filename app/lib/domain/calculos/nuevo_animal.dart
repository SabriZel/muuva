/// Agregar animal (sección 5 de `02-pantallas.md`): lo que se escribió en el
/// formulario, cómo se revisa y el `Animal` que sale.
library;

import '../eventos/evento.dart';
import '../modelos/animal.dart';
import '../modelos/fecha.dart';
import '../modelos/marca_lote.dart';

/// "¿Qué es?" en el formulario. Ternero lleva además macho o hembra.
enum TipoNuevo {
  vaca('Vaca'),
  vaquilla('Vaquilla'),
  ternero('Ternero'),
  toro('Toro'),
  torete('Torete');

  const TipoNuevo(this.texto);

  final String texto;

  bool get esCria => this == ternero;

  /// El sexo: fijo, salvo el ternero (lo dice [sexoCria]).
  Sexo? sexo(Sexo? sexoCria) => switch (this) {
    vaca || vaquilla => Sexo.hembra,
    toro || torete => Sexo.macho,
    ternero => sexoCria,
  };

  /// La categoría al registrar; `null` si es ternero sin sexo elegido.
  Categoria? categoria(Sexo? sexoCria) => switch (this) {
    vaca => Categoria.vaca,
    vaquilla => Categoria.vaquilla,
    toro => Categoria.toro,
    torete => Categoria.torete,
    ternero => switch (sexoCria) {
      Sexo.hembra => Categoria.ternera,
      Sexo.macho => Categoria.ternero,
      null => null,
    },
  };
}

/// Cómo se dijo la edad aproximada.
enum UnidadEdad {
  meses('meses'),
  anios('años');

  const UnidadEdad(this.texto);
  final String texto;
}

/// Los campos que pueden tener un error.
enum CampoNuevo { numero, marca, tipo, sexo, nacimiento, edad, peso }

/// Lo que se escribió en el formulario, tal cual.
class BorradorAnimal {
  const BorradorAnimal({
    this.numero = '',
    this.marcaId,
    this.tipo,
    this.sexoCria,
    this.arete = '',
    this.nombre = '',
    this.madre,
    this.tieneSena,
    this.raza = '',
    this.fechaTexto = '',
    this.edadTexto = '',
    this.unidadEdad = UnidadEdad.anios,
    this.pesoTexto = '',
    this.loteId,
    this.padre,
    this.padreTexto = '',
  });

  final String numero;
  final String? marcaId;
  final TipoNuevo? tipo;
  final Sexo? sexoCria;
  final String arete;
  final String nombre;
  final Animal? madre;
  final bool? tieneSena;
  final String raza;

  /// "12/03/2024". Si hay fecha, manda sobre la edad aproximada.
  final String fechaTexto;

  /// "3" (con [unidadEdad]).
  final String edadTexto;
  final UnidadEdad unidadEdad;
  final String pesoTexto;
  final String? loteId;

  /// El toro de la finca, si se eligió.
  final Animal? padre;

  /// "pajuela Angus" si el padre no está en la finca.
  final String padreTexto;
}

/// El resultado de revisar un [BorradorAnimal].
class RevisionNuevo {
  const RevisionNuevo({
    required this.errores,
    this.animal,
    this.pesoKg,
    this.repetido,
  });

  /// Campo → mensaje en palabras simples.
  final Map<CampoNuevo, String> errores;

  /// Listo para guardar (sin id: lo pone el repositorio). `null` si hay
  /// errores.
  final Animal? animal;
  final double? pesoKg;

  /// El animal que ya tiene esa marca y número.
  final Animal? repetido;

  bool get vale => animal != null;

  /// Si se anota también el parto de la madre: un ternero con madre y
  /// fecha de nacimiento cierta. Así la madre queda "con cría al pie" y el
  /// ternero en su historia.
  bool get conParto {
    final a = animal;
    return a != null &&
        a.madreId != null &&
        a.categoriaAlRegistrar.esCria &&
        a.fechaNacimiento != null &&
        !a.nacimientoAproximado;
  }
}

abstract final class MensajesNuevo {
  static const faltaNumero =
      'Escribe el número de la identificación. Solo un ternero puede ir sin '
      'número.';
  static const numeroRaro = 'Usa solo números y letras, por ejemplo 245.';
  static const faltaMarca = 'Elige de quién es.';
  static const faltaTipo = 'Elige qué es.';
  static const faltaSexo = '¿Es macho o hembra?';
  static const fechaRara = 'Escribe la fecha como 12/03/2024.';
  static const fechaFutura = 'La fecha no puede ser después de hoy.';
  static const edadRara = 'Escribe cuántos años o meses tiene, más o menos.';
  static const pesoRaro = 'Escribe el peso en kilos, por ejemplo 180.';

  static String repetido(String sigla, String numero) =>
      'Ya hay un animal con la identificación $sigla $numero. ¿Es el mismo?';
}

/// El número de marca limpio: sin espacios y en mayúsculas ("157", "A12").
String limpiarNumero(String texto) =>
    texto.replaceAll(RegExp(r'\s'), '').toUpperCase();

/// El animal de [marcaId] con [numero] entre [existentes], si hay.
Animal? animalRepetido(
  String numero,
  String? marcaId,
  Iterable<Animal> existentes,
) {
  final n = limpiarNumero(numero);
  if (n.isEmpty || marcaId == null) return null;
  for (final a in existentes) {
    if (a.marcaId == marcaId &&
        a.numero != null &&
        limpiarNumero(a.numero!) == n) {
      return a;
    }
  }
  return null;
}

/// La marca (dueño) que hereda una cría: la de su madre.
String? marcaHeredada(BorradorAnimal b) =>
    b.tipo == TipoNuevo.ternero ? b.madre?.marcaId : null;

/// Lee "12/03/2024", "12-3-24" o "2024-03-12". `null` si no se entiende.
DateTime? leerFechaEscrita(String texto) {
  final t = texto.trim();
  if (t.isEmpty) return null;
  final iso = RegExp(r'^(\d{4})-(\d{1,2})-(\d{1,2})$').firstMatch(t);
  final local = RegExp(r'^(\d{1,2})[/.\-](\d{1,2})[/.\-](\d{2}|\d{4})$')
      .firstMatch(t);
  int? anio, mes, d;
  if (iso != null) {
    anio = int.parse(iso[1]!);
    mes = int.parse(iso[2]!);
    d = int.parse(iso[3]!);
  } else if (local != null) {
    d = int.parse(local[1]!);
    mes = int.parse(local[2]!);
    anio = int.parse(local[3]!);
    if (anio < 100) anio += 2000;
  } else {
    return null;
  }
  if (mes < 1 || mes > 12 || d < 1) return null;
  final fecha = dia(anio, mes, d);
  // 31/02 no existe: DateTime lo pasaría a marzo.
  if (fecha.month != mes) return null;
  return fecha;
}

/// Kilos escritos con coma o punto: "182,5" → 182.5.
double? leerKilos(String texto) =>
    double.tryParse(texto.trim().replaceAll(',', '.'));

/// Revisa [b] y arma el animal. [existentes] son los de la finca (para la
/// marca repetida); si la finca tiene una sola marca, va esa. Con
/// [compradoEl], el animal entra comprado ese día (Anotar → Compra).
RevisionNuevo revisarNuevo(
  BorradorAnimal b, {
  required String fincaId,
  required DateTime hoy,
  required List<Marca> marcas,
  required Iterable<Animal> existentes,
  DateTime? compradoEl,
}) {
  final errores = <CampoNuevo, String>{};
  final tipo = b.tipo;
  final numero = limpiarNumero(b.numero);
  final marcaId = b.marcaId ?? (marcas.length == 1 ? marcas.single.id : null);

  if (tipo == null) errores[CampoNuevo.tipo] = MensajesNuevo.faltaTipo;
  if (numero.isEmpty) {
    if (tipo != null && !tipo.esCria) {
      errores[CampoNuevo.numero] = MensajesNuevo.faltaNumero;
    }
  } else if (!RegExp(r'^[0-9A-ZÑ]{1,10}$').hasMatch(numero)) {
    errores[CampoNuevo.numero] = MensajesNuevo.numeroRaro;
  }
  if (marcaId == null) errores[CampoNuevo.marca] = MensajesNuevo.faltaMarca;
  if (tipo == TipoNuevo.ternero && b.sexoCria == null) {
    errores[CampoNuevo.sexo] = MensajesNuevo.faltaSexo;
  }

  DateTime? nacimiento;
  var aproximado = false;
  if (b.fechaTexto.trim().isNotEmpty) {
    nacimiento = leerFechaEscrita(b.fechaTexto);
    if (nacimiento == null) {
      errores[CampoNuevo.nacimiento] = MensajesNuevo.fechaRara;
    } else if (nacimiento.isAfter(soloDia(hoy))) {
      errores[CampoNuevo.nacimiento] = MensajesNuevo.fechaFutura;
    }
  } else if (b.edadTexto.trim().isNotEmpty) {
    final n = int.tryParse(b.edadTexto.trim());
    final maximo = b.unidadEdad == UnidadEdad.anios ? 30 : 360;
    if (n == null || n < 0 || n > maximo) {
      errores[CampoNuevo.edad] = MensajesNuevo.edadRara;
    } else {
      nacimiento = sumarMeses(
        soloDia(hoy),
        -(b.unidadEdad == UnidadEdad.anios ? n * 12 : n),
      );
      aproximado = true;
    }
  }

  double? peso;
  if (b.pesoTexto.trim().isNotEmpty) {
    peso = leerKilos(b.pesoTexto);
    if (peso == null || peso <= 0 || peso > 2000) {
      errores[CampoNuevo.peso] = MensajesNuevo.pesoRaro;
    }
  }

  final repetido = animalRepetido(numero, marcaId, existentes);
  if (repetido != null) {
    final sigla =
        marcas.where((m) => m.id == marcaId).map((m) => m.sigla).firstOrNull ??
        '';
    errores[CampoNuevo.numero] = MensajesNuevo.repetido(sigla, numero);
  }

  if (errores.isNotEmpty) {
    return RevisionNuevo(errores: errores, repetido: repetido);
  }

  String? texto(String t) => t.trim().isEmpty ? null : t.trim();
  final madre = b.madre;
  final esCria = tipo!.esCria;
  final categoria = tipo.categoria(b.sexoCria)!;
  return RevisionNuevo(
    errores: const {},
    pesoKg: peso,
    animal: Animal(
      id: '',
      fincaId: fincaId,
      marcaId: marcaId!,
      numero: numero.isEmpty ? null : numero,
      arete: texto(b.arete),
      nombre: texto(b.nombre),
      sexo: tipo.sexo(b.sexoCria)!,
      raza: texto(b.raza) ?? (esCria ? madre?.raza : null),
      fechaNacimiento: nacimiento,
      nacimientoAproximado: aproximado,
      categoriaAlRegistrar: categoria,
      fechaRegistro: soloDia(compradoEl ?? hoy),
      madreId: madre?.id,
      padreId: b.padre?.id,
      padreTexto: b.padre == null ? texto(b.padreTexto) : null,
      loteInicialId: b.loteId,
      tieneSena: b.tieneSena,
      // A los terneros no se los marca con fierro: solo llevan arete.
      fierroPuesto: esCria ? false : null,
      origen: compradoEl != null
          ? OrigenAnimal.comprado
          : esCria && madre != null
          ? OrigenAnimal.nacido
          : OrigenAnimal.cargado,
    ),
  );
}

/// Días de diferencia para tomar un parto ya anotado como el de la cría.
const diasPartoCercano = 15;

/// El parto vigente de la madre a [diasPartoCercano] días o menos de
/// [nacimiento] (el más cercano), para no anotar otro parto al agregar la
/// cría: se le une a ese. [vigentes] son los eventos vigentes de la madre.
Evento? partoCercano(Iterable<Evento> vigentes, DateTime nacimiento) {
  Evento? mejor;
  int? menor;
  for (final e in vigentes) {
    if (e.tipo != TipoEvento.parto) continue;
    final d = soloDia(e.fecha).difference(soloDia(nacimiento)).inDays.abs();
    if (d <= diasPartoCercano && (menor == null || d < menor)) {
      mejor = e;
      menor = d;
    }
  }
  return mejor;
}
