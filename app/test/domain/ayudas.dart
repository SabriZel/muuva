import 'package:muuva/domain/domain.dart';

/// Reglas de partida (destete 8 meses, adulto 24).
const reglas = ReglasFinca();

/// Fecha fija de las pruebas.
final hoy = dia(2026, 12, 20);

var _contador = 0;

/// Un animal de prueba.
Animal animal({
  String id = 'a1',
  Sexo sexo = Sexo.hembra,
  Categoria registro = Categoria.vaca,
  DateTime? nace,
  bool aprox = false,
  DateTime? registrado,
  String marca = 'm1',
  String? lote,
  String? madre,
  OrigenAnimal origen = OrigenAnimal.cargado,
  bool? fierro,
}) => Animal(
  id: id,
  fincaId: 'f1',
  marcaId: marca,
  sexo: sexo,
  categoriaAlRegistrar: registro,
  fechaRegistro: registrado ?? dia(2024, 1, 1),
  origen: origen,
  fechaNacimiento: nace,
  nacimientoAproximado: aprox,
  loteInicialId: lote,
  madreId: madre,
  fierroPuesto: fierro,
);

/// Un evento de prueba. Cada uno se anota un segundo después del anterior.
Evento ev(
  DatosEvento datos,
  DateTime fecha, {
  String animal = 'a1',
  String? id,
  String? anula,
}) {
  _contador++;
  return Evento(
    id: id ?? 'e${_contador.toString().padLeft(6, '0')}',
    fincaId: 'f1',
    fecha: fecha,
    datos: datos,
    creadoPor: 'u1',
    creadoEn: DateTime.utc(2020).add(Duration(seconds: _contador)),
    animalId: animal,
    anulaId: anula,
  );
}

/// Una anulación de [e].
Evento anular(Evento e, DateTime fecha) =>
    ev(const DatosAnulacion(), fecha, animal: e.animalId!, anula: e.id);

/// Tacto preñada.
DatosPrenez prenada({double? meses}) =>
    DatosPrenez(resultado: ResultadoPrenez.prenada, meses: meses);

/// Tacto vacía.
const vacia = DatosPrenez(resultado: ResultadoPrenez.vacia);

/// Eventos vigentes hasta [hoy].
List<Evento> v(List<Evento> eventos) =>
    hastaElDia(eventosVigentes(eventos), hoy);
