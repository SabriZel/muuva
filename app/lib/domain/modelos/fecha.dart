/// Fechas del campo: importa el día, no la hora.
///
/// Todas las fechas de `domain/` son días en UTC a medianoche
/// (`DateTime.utc(anio, mes, dia)`), así no hay saltos por horario de verano
/// ni por la zona del teléfono.
library;

import 'dart:math' as math;

/// Un día del campo.
DateTime dia(int anio, int mes, int d) => DateTime.utc(anio, mes, d);

/// Quita la hora de [fecha] y deja solo el día (anio, mes, día tal cual).
DateTime soloDia(DateTime fecha) =>
    DateTime.utc(fecha.year, fecha.month, fecha.day);

/// Días desde [desde] hasta [hasta] (negativo si [hasta] es antes).
int diasEntre(DateTime desde, DateTime hasta) =>
    soloDia(hasta).difference(soloDia(desde)).inDays;

/// [fecha] más [dias] días.
DateTime sumarDias(DateTime fecha, int dias) =>
    soloDia(fecha).add(Duration(days: dias));

/// [fecha] más [meses] meses. Si el día no existe en el mes de llegada, se
/// usa el último día de ese mes (31 ene + 1 mes = 28 feb).
DateTime sumarMeses(DateTime fecha, int meses) {
  final total = fecha.year * 12 + (fecha.month - 1) + meses;
  final anio = total ~/ 12;
  final mes = total % 12 + 1;
  final ultimoDia = DateTime.utc(anio, mes + 1, 0).day;
  return DateTime.utc(anio, mes, math.min(fecha.day, ultimoDia));
}

/// Meses cumplidos entre [desde] y [hasta]: el mayor `n` tal que
/// `sumarMeses(desde, n)` no pasa de [hasta]. Negativo si [hasta] es antes.
int mesesCumplidos(DateTime desde, DateTime hasta) {
  final d = soloDia(desde);
  final h = soloDia(hasta);
  var meses = (h.year - d.year) * 12 + h.month - d.month;
  while (sumarMeses(d, meses).isAfter(h)) {
    meses--;
  }
  while (!sumarMeses(d, meses + 1).isAfter(h)) {
    meses++;
  }
  return meses;
}

/// `true` si [a] es antes que [b] o el mismo día.
bool noDespues(DateTime a, DateTime b) => !soloDia(a).isAfter(soloDia(b));

/// Lee un día guardado como `2026-12-19` (o con hora: se queda con el día).
DateTime leerDia(String texto) {
  final f = DateTime.parse(texto.trim());
  return DateTime.utc(f.year, f.month, f.day);
}

/// Escribe un día como `2026-12-19`.
String escribirDia(DateTime fecha) {
  String dos(int n) => n.toString().padLeft(2, '0');
  return '${fecha.year.toString().padLeft(4, '0')}-'
      '${dos(fecha.month)}-${dos(fecha.day)}';
}

const _meses = [
  'ene',
  'feb',
  'mar',
  'abr',
  'may',
  'jun',
  'jul',
  'ago',
  'sep',
  'oct',
  'nov',
  'dic',
];

/// Un día corto, como en el boceto: "02 dic". Si se pasa [hoy] y el año es
/// otro, se agrega: "10 jun 2025".
String fechaCorta(DateTime fecha, {DateTime? hoy}) {
  final texto =
      '${fecha.day.toString().padLeft(2, '0')} ${_meses[fecha.month - 1]}';
  if (hoy != null && hoy.year != fecha.year) return '$texto ${fecha.year}';
  return texto;
}

/// Kilos sin decimales de más: "420 kg", "182,5 kg".
String textoKilos(double kg) {
  final redondo = (kg * 10).round() / 10;
  final texto = redondo == redondo.roundToDouble()
      ? redondo.toStringAsFixed(0)
      : redondo.toStringAsFixed(1).replaceAll('.', ',');
  return '$texto kg';
}
