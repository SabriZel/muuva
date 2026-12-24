import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/marca/muuva_colores.dart';
import '../../core/marca/muuva_medidas.dart';
import '../../core/marca/muuva_texto.dart';
import '../../core/rutas/rutas.dart';
import '../../core/widgets/widgets.dart';
import '../../data/proveedores.dart';
import '../../domain/domain.dart';
import '../animales/comun.dart';
import 'comun_inicio.dart';

/// Inicio (`02-pantallas.md`, sección 2): saludo, contadores, "Hoy tienes
/// que hacer" y Anotar algo. En la computadora suma "Por parir pronto" y
/// los nacimientos por mes.
class InicioPantalla extends ConsumerWidget {
  const InicioPantalla({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final finca = ref.watch(fincaActivaProvider).value;
    final animales = ref.watch(animalesProvider);
    final avisos = ref.watch(avisosProvider);
    final computadora = MuuvaMedidas.esComputadora(
      MediaQuery.sizeOf(context).width,
    );

    final Widget cuerpo;
    if (animales case AsyncData(value: final rebano) when avisos.hasValue) {
      final datos = _Datos(
        nombreFinca: finca?.nombre ?? 'Mi finca',
        rebano: rebano,
        avisos: avisos.value!,
        hoy: ref.watch(hoyProvider),
        ahora: ref.watch(ahoraProvider),
        reglas: ref.watch(reglasProvider),
        filas: ref.watch(filasAnimalesProvider).value ?? const [],
        nombres: ref.watch(nombresCategoriasProvider),
      );
      cuerpo = computadora
          ? _Computadora(datos: datos)
          : _Celular(datos: datos);
    } else if (animales case AsyncError(:final error)) {
      cuerpo = Center(child: Text('$error', style: MuuvaTexto.cuerpo));
    } else {
      cuerpo = const Center(child: CircularProgressIndicator());
    }

    return ArmazonMuuva(
      actual: Destino.inicio,
      nombreFinca: finca?.nombre ?? 'Mi finca',
      child: cuerpo,
    );
  }
}

class _Datos {
  _Datos({
    required this.nombreFinca,
    required this.rebano,
    required this.avisos,
    required this.hoy,
    required this.ahora,
    required this.reglas,
    required this.filas,
    required this.nombres,
  });

  final String nombreFinca;
  final List<AnimalCalculado> rebano;
  final List<Aviso> avisos;
  final DateTime hoy;
  final DateTime ahora;
  final ReglasFinca reglas;
  final List<FilaAnimalLista> filas;
  final NombresCategorias nombres;

  late final contadores = ContadoresInicio.de(rebano);
}

// ---------------------------------------------------------------- celular

class _Celular extends StatelessWidget {
  const _Celular({required this.datos});

  final _Datos datos;

  @override
  Widget build(BuildContext context) {
    final abajo = MediaQuery.paddingOf(context).bottom;
    const margen = MuuvaMedidas.margenCelular;
    return SafeArea(
      bottom: false,
      child: ListView(
        padding: EdgeInsets.fromLTRB(margen, 24, margen, abajo + 110),
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  datos.nombreFinca,
                  style: MuuvaTexto.etiqueta.copyWith(
                    fontSize: 17,
                    color: MuuvaColores.primario,
                  ),
                ),
              ),
              IconButton(
                tooltip: TextosInicio.ajustes,
                onPressed: () => context.go(Rutas.ajustes),
                icon: const Icon(
                  LucideIcons.settings,
                  color: MuuvaColores.textoSecundario,
                ),
              ),
            ],
          ),
          Text(
            saludo(datos.ahora),
            style: MuuvaTexto.titulo.copyWith(fontSize: 34),
          ),
          const SizedBox(height: 18),
          _Contadores(contadores: datos.contadores, nombres: datos.nombres),
          const SizedBox(height: 26),
          const Text(
            TextosInicio.hoyTienesQueHacer,
            style: MuuvaTexto.subtitulo,
          ),
          const SizedBox(height: 14),
          _Avisos(datos: datos),
          const SizedBox(height: 24),
          BotonPrincipal(
            texto: TextosInicio.anotarAlgo,
            icono: LucideIcons.plus,
            tamano: TamanoBoton.grande,
            onPressed: () => context.go(Rutas.anotar),
          ),
        ],
      ),
    );
  }
}

class _Contadores extends StatelessWidget {
  const _Contadores({required this.contadores, required this.nombres});

  final ContadoresInicio contadores;

  /// Si la finca les cambió el nombre a las vacas o a los toros.
  final NombresCategorias nombres;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Contador(
            numero: contadores.vacas,
            palabra: nombres.propios.containsKey(Categoria.vaca)
                ? nombres.plural(Categoria.vaca)
                : TextosInicio.vacas,
            color: MuuvaColores.numeroVacas,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Contador(
            numero: contadores.terneros,
            palabra: TextosInicio.terneros,
            color: MuuvaColores.numeroTerneros,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Contador(
            numero: contadores.toros,
            palabra: nombres.propios.containsKey(Categoria.toro)
                ? nombres.plural(Categoria.toro)
                : TextosInicio.toros,
            color: MuuvaColores.numeroToros,
          ),
        ),
      ],
    );
  }
}

/// Las tarjetas de los avisos, o "Todo al día".
class _Avisos extends StatelessWidget {
  const _Avisos({required this.datos});

  final _Datos datos;

  @override
  Widget build(BuildContext context) {
    if (datos.rebano.isEmpty) {
      return Vacio(
        frase: TextosAnimales.sinAnimales,
        boton: TextosAnimales.agregarAnimal,
        onBoton: () => context.go(Rutas.agregar),
      );
    }
    if (datos.avisos.isEmpty) {
      return const Vacio(frase: TextosInicio.todoAlDia);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, a) in datos.avisos.indexed) ...[
          if (i > 0) const SizedBox(height: 10),
          _TarjetaDeAviso(aviso: a, datos: datos),
        ],
      ],
    );
  }
}

class _TarjetaDeAviso extends StatelessWidget {
  const _TarjetaDeAviso({required this.aviso, required this.datos});

  final Aviso aviso;
  final _Datos datos;

  @override
  Widget build(BuildContext context) {
    final texto = textoDeAviso(aviso, datos.hoy, datos.reglas);
    final visual = visualDeAviso(aviso);
    return TarjetaAviso(
      key: ValueKey('aviso-${aviso.tipo.name}-${aviso.producto ?? ''}'),
      estado: visual.estado,
      icono: visual.icono,
      titulo: texto.titulo,
      detalle: texto.detalle,
      accion: aviso.tipo.abreAnotar ? TextosInicio.anotar : TextosInicio.ver,
      onTap: () => context.push(destinoDeAviso(aviso)),
    );
  }
}

// ------------------------------------------------------------ computadora

class _Computadora extends StatelessWidget {
  const _Computadora({required this.datos});

  final _Datos datos;

  @override
  Widget build(BuildContext context) {
    const margen = MuuvaMedidas.margenComputadora;
    final porMes = nacimientosPorMes(datos.rebano, datos.hoy.year);
    final total = porMes.fold(0, (a, b) => a + b);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(margen, 28, margen, margen),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      fechaLarga(datos.hoy),
                      style: MuuvaTexto.etiqueta.copyWith(
                        color: MuuvaColores.textoSecundario,
                      ),
                    ),
                    Text(
                      saludo(datos.ahora),
                      style: MuuvaTexto.titulo.copyWith(fontSize: 34),
                    ),
                  ],
                ),
              ),
              BotonPrincipal(
                texto: TextosInicio.anotarAlgo,
                icono: LucideIcons.plus,
                tamano: TamanoBoton.compacto,
                expandido: false,
                onPressed: () => context.go(Rutas.anotar),
              ),
            ],
          ),
          const SizedBox(height: 22),
          Align(
            alignment: Alignment.centerLeft,
            child: SizedBox(
              width: 560,
              child: _Contadores(
                contadores: datos.contadores,
                nombres: datos.nombres,
              ),
            ),
          ),
          const SizedBox(height: 22),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 11,
                child: TarjetaBlanca(
                  titulo: TextosInicio.hoyTienesQueHacer,
                  child: _Avisos(datos: datos),
                ),
              ),
              const SizedBox(width: 18),
              Expanded(
                flex: 10,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TarjetaBlanca(
                      titulo: TextosInicio.nacimientosPorMes,
                      derecha: Text(
                        TextosInicio.anioYTotal(datos.hoy.year, total),
                        style: MuuvaTexto.detalle.copyWith(
                          color: MuuvaColores.textoSecundario,
                        ),
                      ),
                      child: total == 0
                          ? const Vacio(frase: TextosInicio.sinNacimientos)
                          : GraficoNacimientos(porMes: porMes),
                    ),
                    const SizedBox(height: 18),
                    _TablaPorParir(datos: datos),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Las primeras de "Por parir pronto"; el resto, en Mis animales.
const _filasPorParir = 5;

class _TablaPorParir extends StatelessWidget {
  const _TablaPorParir({required this.datos});

  final _Datos datos;

  @override
  Widget build(BuildContext context) {
    final todas = porParirPronto(datos.rebano, datos.hoy, datos.reglas);
    final porId = {for (final f in datos.filas) f.id: f};
    final cabecera = MuuvaTexto.detalle.copyWith(
      color: MuuvaColores.textoSecundario,
    );
    const anchos = [3, 3, 2, 3, 2];

    Widget fila(List<Widget> celdas, {VoidCallback? onTap}) {
      final contenido = Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
        child: Row(
          children: [
            for (final (i, c) in celdas.indexed)
              Expanded(
                flex: anchos[i],
                child: Align(alignment: Alignment.centerLeft, child: c),
              ),
          ],
        ),
      );
      return onTap == null
          ? contenido
          : Presionable(onTap: onTap, child: contenido);
    }

    return TarjetaBlanca(
      titulo: TextosInicio.porParirPronto,
      derecha: todas.isEmpty
          ? null
          : BotonTexto(
              texto: TextosInicio.verTodas,
              iconoDespues: LucideIcons.arrowRight,
              onPressed: () =>
                  context.push(Rutas.animalesCon(FiltroAnimales.porParir)),
            ),
      child: todas.isEmpty
          ? Text(
              TextosInicio.sinPorParir,
              style: MuuvaTexto.cuerpo.copyWith(
                color: MuuvaColores.textoSecundario,
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                fila([
                  for (final c in TextosInicio.columnas)
                    Text(c, style: cabecera),
                ]),
                for (final p in todas.take(_filasPorParir)) ...[
                  Container(height: 1, color: MuuvaColores.separador),
                  fila([
                    Text(
                      porId[p.animal.id]?.numeroTexto ?? '—',
                      style: MuuvaTexto.etiqueta,
                    ),
                    Text(
                      p.animal.animal.nombre ?? '',
                      style: MuuvaTexto.cuerpo,
                    ),
                    Text(
                      porId[p.animal.id]?.lote?.nombre ?? '',
                      style: MuuvaTexto.cuerpo,
                    ),
                    Text(
                      fechaCorta(p.fecha, hoy: datos.hoy),
                      style: MuuvaTexto.cuerpo,
                    ),
                    Pildora(
                      texto: textoFalta(p.falta),
                      estado: p.falta < 0
                          ? Estado.problema
                          : p.falta <= diasAvisoAdelante
                          ? Estado.atencion
                          : Estado.neutro,
                    ),
                  ], onTap: () => context.push(Rutas.fichaDe(p.animal.id))),
                ],
              ],
            ),
    );
  }
}
