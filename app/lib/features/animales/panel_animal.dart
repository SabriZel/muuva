import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/marca/muuva_colores.dart';
import '../../core/marca/muuva_texto.dart';
import '../../core/rutas/rutas.dart';
import '../../core/widgets/widgets.dart';
import '../../data/proveedores.dart';
import '../../domain/domain.dart';
import 'comun.dart';

/// El panel a la derecha de la tabla (computadora): resumen, "Su historia"
/// y "Ver ficha completa".
class PanelAnimal extends ConsumerWidget {
  const PanelAnimal({required this.fila, super.key});

  final FilaAnimalLista fila;

  /// Cuántas líneas de la historia se ven en el panel.
  static const lineas = 5;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final a = fila.calculado;
    final animal = fila.animal;
    final historia = ref.watch(historiaProvider(fila.id)).value;
    final lotes = ref.watch(lotesProvider).value ?? const <Lote>[];
    final filas = ref.watch(filasAnimalesProvider).value ?? const [];
    final estado = estadoGrande(a, madre: fila.madre);
    final tono = tonoMarcaDe(a.categoria);
    final peso = a.ultimoPeso;

    final lineasHistoria = historia == null
        ? const <LineaHistoria>[]
        : historiaDe(
            animal,
            [for (final h in historia) h.evento],
            anulados: {
              for (final h in historia)
                if (h.anulado) h.evento.id,
            },
            nombres: nombresDe(filas, lotes),
            crias: criasDe(filas, fila.id),
            madre: fila.madre,
          );

    final titulo = tituloFicha(animal, madre: fila.madre);
    final datos = [
      if (titulo != 'Identificación ${animal.numero}')
        'Identificación ${fila.numeroTexto}',
      if (animal.arete case final arete? when arete.isNotEmpty) 'Arete $arete',
      if (fila.sena.isNotEmpty) 'Seña: ${fila.sena}',
      if (fila.marca case final m?) 'Dueño: ${m.duenoNombre}',
    ].join(' · ');

    return Container(
      decoration: BoxDecoration(
        color: MuuvaColores.superficie,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CuadroMarca(
                        sigla: fila.sigla,
                        numero: animal.numero,
                        tono: tono,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              titulo,
                              style: MuuvaTexto.subtitulo.copyWith(
                                fontSize: 24,
                              ),
                            ),
                            Text(
                              datos,
                              style: MuuvaTexto.etiqueta.copyWith(
                                color: MuuvaColores.textoSecundario,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (estado != null) ...[
                    const SizedBox(height: 14),
                    Pildora(
                      texto: estado.texto,
                      estado: estadoDeTono(estado.tono),
                    ),
                  ],
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: _Dato(
                          titulo: TextosAnimales.ultimoPeso,
                          valor: peso == null ? '—' : textoKilos(peso.kg),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _Dato(
                          titulo: TextosAnimales.lote.replaceAll(':', ''),
                          valor: fila.lote?.nombre ?? '—',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    TextosAnimales.suHistoria,
                    style: MuuvaTexto.tarjetaTitulo,
                  ),
                  const SizedBox(height: 4),
                  if (lineasHistoria.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Text(
                        TextosAnimales.sinHistoria,
                        style: MuuvaTexto.cuerpo.copyWith(
                          color: MuuvaColores.textoSecundario,
                        ),
                      ),
                    )
                  else
                    for (final l in lineasHistoria.take(lineas))
                      LineaDeHistoria(
                        linea: l,
                        hoy: a.hoy,
                        punto: 10,
                        conBorde: true,
                      ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: BotonPrincipal(
              texto: TextosAnimales.verFicha,
              tamano: TamanoBoton.compacto,
              onPressed: () => context.push(Rutas.fichaDe(fila.id)),
            ),
          ),
        ],
      ),
    );
  }
}

class _Dato extends StatelessWidget {
  const _Dato({required this.titulo, required this.valor});

  final String titulo;
  final String valor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: MuuvaColores.fondo,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            titulo,
            style: MuuvaTexto.minimo.copyWith(
              fontWeight: FontWeight.w800,
              color: MuuvaColores.textoSecundario,
            ),
          ),
          Text(valor, style: MuuvaTexto.subtitulo.copyWith(fontSize: 20)),
        ],
      ),
    );
  }
}
