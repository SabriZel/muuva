import 'dart:ui' show ImageFilter;

import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../marca/muuva_colores.dart';
import '../marca/muuva_medidas.dart';
import '../marca/muuva_texto.dart';
import '../rutas/rutas.dart';
import 'estado_guardado.dart';
import 'logo.dart';
import 'presionable.dart';

/// Destinos de la navegación principal.
///
/// [enCelular]: aparece en la barra de abajo. [disponible]: existe en la
/// fase 1; si no, en computadora se ve con "Pronto" y no se toca.
enum Destino {
  inicio(
    'Inicio',
    LucideIcons.house,
    Rutas.inicio,
    Color(0xFFE6F4EA),
    Color(0xFF226B40),
  ),
  animales(
    'Mis animales',
    LucideIcons.list,
    Rutas.animales,
    Color(0xFFE4EEFA),
    Color(0xFF1F6FB2),
    corto: 'Animales',
  ),
  anotar(
    'Anotar',
    LucideIcons.circlePlus,
    Rutas.anotar,
    Color(0xFFFFF0DC),
    Color(0xFFC26A00),
  ),
  sanidad(
    'Sanidad',
    LucideIcons.syringe,
    null,
    Color(0xFFE0F3F7),
    Color(0xFF16788F),
  ),
  insumos(
    'Insumos',
    LucideIcons.package,
    null,
    Color(0xFFF3EDE4),
    Color(0xFF8A5A2B),
  ),
  potreros(
    'Potreros',
    LucideIcons.map,
    null,
    Color(0xFFE9F3DC),
    Color(0xFF4E7A1F),
  ),
  reproduccion(
    'Reproducción',
    LucideIcons.heart,
    null,
    Color(0xFFFCE7EF),
    Color(0xFFB83267),
  ),
  plata(
    'Plata',
    LucideIcons.dollarSign,
    null,
    Color(0xFFFFF6D6),
    Color(0xFF9A6B00),
  ),
  resumen(
    'Resumen',
    LucideIcons.chartNoAxesColumn,
    Rutas.resumen,
    Color(0xFFEFE9FB),
    Color(0xFF7048C2),
  );

  const Destino(
    this.nombre,
    this.icono,
    this.ruta,
    this.fondoIcono,
    this.tintaIcono, {
    this.corto,
  });

  final String nombre;

  /// Nombre más corto para la barra de abajo, si hace falta.
  final String? corto;
  final IconData icono;

  /// `null` mientras el módulo no exista.
  final String? ruta;
  final Color fondoIcono;
  final Color tintaIcono;

  /// Nombre en la barra de abajo.
  String get nombreCorto => corto ?? nombre;
  bool get disponible => ruta != null;

  static const List<Destino> enCelular = [inicio, animales, anotar, resumen];
}

typedef AlElegirDestino = void Function(Destino destino);

void _irA(BuildContext context, Destino d) {
  if (d.ruta != null) context.go(d.ruta!);
}

/// Barra de abajo del celular: Inicio, Animales, Anotar y Resumen.
/// Blanca translúcida, con el contenido pasando por detrás.
class BarraAbajo extends StatelessWidget {
  const BarraAbajo({required this.actual, this.alElegir, super.key});

  final Destino actual;
  final AlElegirDestino? alElegir;

  @override
  Widget build(BuildContext context) {
    final abajo = MediaQuery.paddingOf(context).bottom;
    final sinTransparencia = MediaQuery.highContrastOf(context);
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          decoration: BoxDecoration(
            color: sinTransparencia
                ? MuuvaColores.superficie
                : MuuvaColores.barraAbajo,
            border: const Border(
              top: BorderSide(color: MuuvaColores.lineaBarra),
            ),
          ),
          padding: EdgeInsets.fromLTRB(4, 8, 4, 18 + abajo),
          child: Row(
            children: [
              for (final d in Destino.enCelular)
                Expanded(
                  child: _BotonBarraAbajo(
                    destino: d,
                    activo: d == actual,
                    onTap: () => (alElegir ?? (x) => _irA(context, x))(d),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BotonBarraAbajo extends StatelessWidget {
  const _BotonBarraAbajo({
    required this.destino,
    required this.activo,
    required this.onTap,
  });

  final Destino destino;
  final bool activo;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = activo ? MuuvaColores.primario : MuuvaColores.textoSecundario;
    return Presionable(
      onTap: onTap,
      seleccionado: activo,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 52),
        child: Column(
          // Sin esto la columna toma todo el alto y la barra cubre la
          // pantalla entera (y la difumina).
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(destino.icono, size: 26, color: color),
            const SizedBox(height: 3),
            Text(
              destino.nombreCorto,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: MuuvaTexto.minimo.copyWith(
                color: color,
                fontWeight: activo ? FontWeight.w800 : FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Ancho de la barra lateral: 220 px, y crece con la letra (hasta ×1,3)
/// para que "Reproducción" no se parta con Letra grande.
double anchoBarraLateral(BuildContext context) {
  final escala = MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 1.3);
  return MuuvaMedidas.anchoBarraLateral * escala;
}

/// Menú lateral de computadora (220 px): logo, finca, módulos y el
/// estado de guardado abajo.
class BarraLateral extends StatelessWidget {
  const BarraLateral({
    required this.actual,
    required this.nombreFinca,
    required this.guardado,
    this.alElegir,
    this.alTocarFinca,
    this.alTocarGuardado,
    super.key,
  });

  final Destino actual;
  final String nombreFinca;
  final Guardado guardado;
  final AlElegirDestino? alElegir;
  final VoidCallback? alTocarFinca;
  final VoidCallback? alTocarGuardado;

  @override
  Widget build(BuildContext context) {
    final sinTransparencia = MediaQuery.highContrastOf(context);
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          width: anchoBarraLateral(context),
          decoration: BoxDecoration(
            color: sinTransparencia
                ? MuuvaColores.superficie
                : MuuvaColores.barraLateral,
            border: const Border(right: BorderSide(color: MuuvaColores.borde)),
          ),
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                // Poco relleno a los lados para que el nombre de la finca
                // entre en una línea de 13 px, como en el boceto.
                padding: const EdgeInsets.fromLTRB(4, 4, 0, 12),
                child: Row(
                  children: [
                    const CuadroSimbolo(),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const LogoMuuva(alto: 20),
                          const SizedBox(height: 3),
                          Presionable(
                            onTap: alTocarFinca,
                            etiqueta: '$nombreFinca. Cambiar de finca',
                            child: Row(
                              children: [
                                // Una sola línea; un nombre muy largo se
                                // acorta con "…" y la flecha queda a la vista.
                                Flexible(
                                  child: Text(
                                    nombreFinca,
                                    maxLines: 1,
                                    softWrap: false,
                                    overflow: TextOverflow.ellipsis,
                                    style: MuuvaTexto.minimo.copyWith(
                                      color: MuuvaColores.primario,
                                    ),
                                  ),
                                ),
                                Text(
                                  ' ▾',
                                  style: MuuvaTexto.minimo.copyWith(
                                    color: MuuvaColores.primario,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              // En pantallas bajas el menú se desplaza (con barra visible)
              // y el estado de guardado queda fijo abajo, sin taparlo.
              Expanded(
                child: _MenuDesplazable(
                  children: [
                    for (final d in Destino.values)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: _BotonBarraLateral(
                          destino: d,
                          activo: d == actual,
                          onTap: d.disponible
                              ? () => (alElegir ?? (x) => _irA(context, x))(d)
                              : null,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: MuuvaMedidas.e12),
              EstadoGuardado(
                estado: guardado,
                caja: true,
                alTocar: alTocarGuardado,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MenuDesplazable extends StatefulWidget {
  const _MenuDesplazable({required this.children});

  final List<Widget> children;

  @override
  State<_MenuDesplazable> createState() => _MenuDesplazableState();
}

class _MenuDesplazableState extends State<_MenuDesplazable> {
  final _desplazar = ScrollController();

  @override
  void dispose() {
    _desplazar.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scrollbar(
      controller: _desplazar,
      thumbVisibility: true,
      child: ListView(
        controller: _desplazar,
        padding: const EdgeInsets.only(right: 6),
        children: widget.children,
      ),
    );
  }
}

class _BotonBarraLateral extends StatelessWidget {
  const _BotonBarraLateral({
    required this.destino,
    required this.activo,
    required this.onTap,
  });

  final Destino destino;
  final bool activo;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final pronto = !destino.disponible;
    return Presionable(
      onTap: onTap,
      seleccionado: activo,
      etiqueta: pronto ? '${destino.nombre}. Pronto' : null,
      child: Container(
        constraints: const BoxConstraints(minHeight: MuuvaMedidas.altoMinimo),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: activo ? MuuvaColores.seleccionFondo : null,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Opacity(
          opacity: pronto ? 0.6 : 1,
          child: Row(
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: destino.fondoIcono,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(destino.icono, size: 18, color: destino.tintaIcono),
              ),
              const SizedBox(width: MuuvaMedidas.e12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      destino.nombre,
                      style: MuuvaTexto.cuerpo.copyWith(
                        fontWeight: FontWeight.w800,
                        height: 1.2,
                        color: activo
                            ? MuuvaColores.primario
                            : MuuvaColores.texto,
                      ),
                    ),
                    // Lo que no es de la fase 1: "Pronto" chico debajo,
                    // igual en todos, para que el menú se lea parejo.
                    if (pronto)
                      Text(
                        'Pronto',
                        style: MuuvaTexto.minimo.copyWith(
                          color: MuuvaColores.textoSecundario,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Armazón de las pantallas principales: barra lateral desde 900 px y
/// barra de abajo en celular. El estado de guardado sale de
/// [GuardadoDeLaApp] si no se pasa [guardado]: en computadora va abajo de la
/// barra lateral; en celular, arriba, solo cuando hay algo que contar.
class ArmazonMuuva extends StatelessWidget {
  const ArmazonMuuva({
    required this.actual,
    required this.child,
    this.nombreFinca = 'Mi finca',
    this.guardado,
    this.alElegir,
    this.conFranja = true,
    super.key,
  });

  final Destino actual;
  final Widget child;
  final String nombreFinca;
  final Guardado? guardado;

  /// `false` en la pantalla que ya muestra el estado en grande.
  final bool conFranja;
  final AlElegirDestino? alElegir;

  @override
  Widget build(BuildContext context) {
    final ancho = MediaQuery.sizeOf(context).width;
    final deLaApp = GuardadoDeLaApp.of(context);
    final guardado = this.guardado ?? deLaApp?.guardado ?? const TodoGuardado();
    final alTocarGuardado = deLaApp?.alTocar;
    if (MuuvaMedidas.esComputadora(ancho)) {
      return Scaffold(
        body: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            BarraLateral(
              actual: actual,
              nombreFinca: nombreFinca,
              guardado: guardado,
              alElegir: alElegir,
              alTocarGuardado: alTocarGuardado,
            ),
            Expanded(child: child),
          ],
        ),
      );
    }
    // En celular, "Todo guardado" no ocupa lugar (así queda como el boceto).
    final franja = switch (guardado) {
      TodoGuardado() || SoloEnElCelular() => false,
      _ => conFranja,
    };
    return Scaffold(
      extendBody: true,
      body: franja
          ? Column(
              children: [
                EstadoGuardado(
                  estado: guardado,
                  franja: true,
                  alTocar: alTocarGuardado,
                ),
                Expanded(
                  child: MediaQuery.removePadding(
                    context: context,
                    removeTop: true,
                    child: child,
                  ),
                ),
              ],
            )
          : child,
      bottomNavigationBar: BarraAbajo(actual: actual, alElegir: alElegir),
    );
  }
}
