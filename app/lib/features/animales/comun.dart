/// Lo que comparten Mis animales y la ficha: textos, colores, la línea de
/// "Su historia" y la hoja para elegir lote.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/marca/muuva_colores.dart';
import '../../core/marca/muuva_medidas.dart';
import '../../core/marca/muuva_texto.dart';
import '../../core/widgets/widgets.dart';
import '../../data/proveedores.dart';
import '../../data/repositorios/repositorio.dart';
import '../../domain/domain.dart';

abstract final class TextosAnimales {
  static const titulo = 'Mis animales';
  static const agregar = '+ Agregar';
  static const agregarAnimal = 'Agregar animal';
  static const buscar = 'Buscar por identificación, arete o nombre';
  static const mas = 'Más';
  static const todos = 'Todos';
  static const todosLosLotes = 'Todos los lotes';
  static const dueno = 'Dueño:';
  static const lote = 'Lote:';
  static const loteCorto = 'Lote';
  static const descargarExcel = 'Descargar Excel';
  static const moverDeLote = 'Mover a otro lote';
  static const cancelar = 'Cancelar';
  static const elegirTodos = 'Elegir todos';
  static const verFicha = 'Ver ficha completa';
  static const suHistoria = 'Su historia';
  static const ultimoPeso = 'Último peso';
  static const sinHistoria = 'Todavía no hay nada anotado.';
  static const sinAnimales = 'Todavía no hay animales. Agrega el primero.';
  static const nadieConFiltro = 'Ningún animal con ese filtro.';
  static const quitarFiltros = 'Quitar filtros';
  static const aQueLote = '¿A qué lote?';
  static const yaEstanAhi = 'Ya estaban todos en ese lote.';
  static const mantenerParaElegir =
      'Mantén apretado un animal para elegir varios.';
  static const sinLotes = 'La finca todavía no tiene lotes.';

  static String enTotal(int n) => n == 1 ? '1 en total' : '$n en total';
  static const verTodos = 'Ver todos';
  static String delAviso(String aviso) => 'Del aviso: $aviso';
  static String animales(int n) => n == 1 ? '1 animal' : '$n animales';
  static String elegidos(int n) => n == 1 ? '1 elegido' : '$n elegidos';
  static String pasaron(int n, String lote) =>
      n == 1 ? '1 animal pasó al $lote.' : '$n animales pasaron al $lote.';
  static String duenos(int animales, int duenos) =>
      '${TextosAnimales.animales(animales)} · $duenos dueños';
  static String deMarca(Marca m, int n) =>
      'Identificación ${m.sigla} · ${m.duenoNombre} · ${animales(n)}';
  static String excelListo(String archivo) => 'Se guardó "$archivo".';
  static const excelError = 'No se pudo guardar el Excel. Prueba de nuevo.';
}

/// El color de una píldora del dominio.
Estado estadoDeTono(TonoEstado t) => switch (t) {
  TonoEstado.verde => Estado.bien,
  TonoEstado.ambar => Estado.atencion,
  TonoEstado.rojo => Estado.problema,
  TonoEstado.gris => Estado.neutro,
};

/// El tono del cuadro de la marca: vacas azul, terneros ámbar, toros lila.
TonoMarca tonoMarcaDe(Categoria c) => switch (c) {
  Categoria.vaca || Categoria.vaquilla => TonoMarca.azul,
  Categoria.ternera || Categoria.ternero => TonoMarca.ambar,
  Categoria.torete || Categoria.toro || Categoria.novillo => TonoMarca.lila,
};

/// Color del punto de cada tipo en "Su historia".
Color colorDeTipo(TipoEvento t) => switch (t) {
  TipoEvento.parto => TipoEventoVisual.parto.tinta,
  TipoEvento.destete => const Color(0xFF1F9BB8),
  TipoEvento.servicio => TipoEventoVisual.prenez.tinta,
  TipoEvento.prenez => MuuvaColores.puntoBien,
  TipoEvento.vacuna => MuuvaColores.puntoAtencion,
  TipoEvento.tratamiento => TipoEventoVisual.tratamiento.tinta,
  TipoEvento.pesaje => MuuvaColores.numeroVacas,
  TipoEvento.movimiento => TipoEventoVisual.pesaje.tinta,
  TipoEvento.compra => TipoEventoVisual.compra.tinta,
  TipoEvento.venta => TipoEventoVisual.venta.tinta,
  TipoEvento.baja => TipoEventoVisual.baja.tinta,
  _ => MuuvaColores.textoTerciario,
};

/// Nombres para la historia: los lotes y los animales de la finca.
NombresHistoria nombresDe(List<FilaAnimalLista> filas, List<Lote> lotes) =>
    NombresHistoria(
      lotes: {for (final l in lotes) l.id: l.nombre},
      animales: {for (final f in filas) f.id: nombreCorto(f.animal)},
    );

/// Las crías de [madreId] entre [filas].
List<Animal> criasDe(List<FilaAnimalLista> filas, String madreId) => [
  for (final f in filas)
    if (f.animal.madreId == madreId) f.animal,
];

/// Una línea de "Su historia": punto de color, título (tachado si se anuló),
/// detalle y fecha.
class LineaDeHistoria extends StatelessWidget {
  const LineaDeHistoria({
    required this.linea,
    required this.hoy,
    this.punto = 14,
    this.conBorde = false,
    super.key,
  });

  final LineaHistoria linea;
  final DateTime hoy;
  final double punto;
  final bool conBorde;

  @override
  Widget build(BuildContext context) {
    final tachado = linea.anulado
        ? const TextStyle(
            decoration: TextDecoration.lineThrough,
            color: MuuvaColores.textoTerciario,
          )
        : const TextStyle();
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 9),
      decoration: conBorde
          ? const BoxDecoration(
              border: Border(top: BorderSide(color: MuuvaColores.separador)),
            )
          : null,
      child: Row(
        children: [
          Container(
            width: punto,
            height: punto,
            decoration: BoxDecoration(
              color: linea.anulado
                  ? MuuvaColores.deshabilitado
                  : colorDeTipo(linea.tipo),
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  linea.titulo,
                  style: MuuvaTexto.tarjetaTitulo
                      .copyWith(fontSize: 17)
                      .merge(tachado),
                ),
                if (linea.detalle.isNotEmpty || linea.anulado)
                  Text(
                    linea.anulado
                        ? [
                            'Anulado',
                            if (linea.detalle.isNotEmpty) linea.detalle,
                          ].join(' · ')
                        : linea.detalle,
                    style: MuuvaTexto.detalle
                        .copyWith(color: MuuvaColores.textoSecundario)
                        .merge(linea.anulado ? tachado : null),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            fechaCorta(linea.fecha, hoy: hoy),
            style: MuuvaTexto.detalle.copyWith(
              fontWeight: FontWeight.w700,
              color: MuuvaColores.textoSecundario,
            ),
          ),
        ],
      ),
    );
  }
}

/// Muestra la lista de lotes para elegir uno. [actual] aparece marcado.
Future<Lote?> elegirLote(
  BuildContext context, {
  required List<Lote> lotes,
  String? actual,
}) async {
  if (lotes.isEmpty) {
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text(TextosAnimales.sinLotes)));
    return null;
  }
  final id = await elegirOpcion<String>(
    context,
    titulo: TextosAnimales.aQueLote,
    opciones: [for (final l in lotes) (l.id, l.nombre)],
    actual: actual,
  );
  return id == null ? null : lotes.firstWhere((l) => l.id == id);
}

/// Muestra opciones de texto en una hoja (celular) o diálogo (computadora)
/// y devuelve la elegida.
Future<T?> elegirOpcion<T>(
  BuildContext context, {
  required String titulo,
  required List<(T, String)> opciones,
  T? actual,
}) {
  final ancho = MediaQuery.sizeOf(context).width;
  Widget lista(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(titulo, style: MuuvaTexto.subtitulo),
      const SizedBox(height: 12),
      Flexible(
        child: SingleChildScrollView(
          child: Column(
            children: [
              for (final (valor, texto) in opciones)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: _OpcionLista(
                    texto: texto,
                    elegida: valor == actual,
                    onTap: () => Navigator.of(context).pop(valor),
                  ),
                ),
            ],
          ),
        ),
      ),
    ],
  );
  if (MuuvaMedidas.esComputadora(ancho)) {
    return showDialog<T>(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: MuuvaColores.fondo,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420, maxHeight: 560),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: lista(context),
          ),
        ),
      ),
    );
  }
  return showModalBottomSheet<T>(
    context: context,
    backgroundColor: MuuvaColores.fondo,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: lista(context),
      ),
    ),
  );
}

class _OpcionLista extends StatelessWidget {
  const _OpcionLista({
    required this.texto,
    required this.elegida,
    required this.onTap,
  });

  final String texto;
  final bool elegida;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Presionable(
      onTap: onTap,
      seleccionado: elegida,
      child: Container(
        constraints: const BoxConstraints(minHeight: 56),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: elegida
              ? MuuvaColores.seleccionFondo
              : MuuvaColores.superficie,
          borderRadius: BorderRadius.circular(MuuvaMedidas.radioFila),
          border: Border.all(
            color: elegida ? MuuvaColores.primario : MuuvaColores.borde,
            width: MuuvaMedidas.borde,
          ),
        ),
        child: Row(
          children: [
            Expanded(child: Text(texto, style: MuuvaTexto.tarjetaTitulo)),
            if (elegida)
              const Icon(LucideIcons.check, color: MuuvaColores.primario),
          ],
        ),
      ),
    );
  }
}

/// Pide el lote y mueve [ids] (los que no estén ya ahí). Avisa cómo salió.
/// Devuelve `true` si movió alguno.
Future<bool> moverALote(
  BuildContext context,
  WidgetRef ref, {
  required List<FilaAnimalLista> filas,
  required Set<String> ids,
  String? actual,
}) async {
  final lotes = ref.read(lotesProvider).value ?? const <Lote>[];
  final finca = ref.read(fincaActivaProvider).value;
  final lote = await elegirLote(context, lotes: lotes, actual: actual);
  if (lote == null || finca == null || !context.mounted) return false;
  final mover = paraMover(filas, ids, lote.id);
  final avisos = ScaffoldMessenger.of(context);
  if (mover.isEmpty) {
    avisos.showSnackBar(
      const SnackBar(content: Text(TextosAnimales.yaEstanAhi)),
    );
    return false;
  }
  try {
    await ref
        .read(eventosRepositorioProvider)
        .moverALote(
          fincaId: finca.id,
          animalIds: mover,
          loteNuevoId: lote.id,
          fecha: ref.read(hoyProvider),
        );
  } on NoSePuedeGuardar catch (e) {
    avisos.showSnackBar(SnackBar(content: Text(e.mensaje)));
    return false;
  }
  avisos.showSnackBar(
    SnackBar(content: Text(TextosAnimales.pasaron(mover.length, lote.nombre))),
  );
  return true;
}
