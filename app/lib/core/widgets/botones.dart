import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../marca/muuva_colores.dart';
import '../marca/muuva_medidas.dart';
import '../marca/muuva_texto.dart';
import 'presionable.dart';

/// Tamaños de botón del boceto.
enum TamanoBoton {
  /// 50 px: barra de arriba en computadora, acciones dentro de tarjetas.
  compacto(50, 14, 17),

  /// 56 px: el botón principal de cada pantalla.
  normal(MuuvaMedidas.altoBotonPrincipal, MuuvaMedidas.radioBoton, 18),

  /// 64 px: "Anotar algo" en Inicio.
  grande(MuuvaMedidas.altoBotonGrande, 20, 21);

  const TamanoBoton(this.alto, this.radio, this.letra);

  final double alto;
  final double radio;
  final double letra;
}

/// Botón verde lleno. Ancho completo salvo que [expandido] sea `false`.
class BotonPrincipal extends StatefulWidget {
  const BotonPrincipal({
    required this.texto,
    required this.onPressed,
    this.icono,
    this.tamano = TamanoBoton.normal,
    this.expandido = true,
    this.cargando = false,
    super.key,
  });

  final String texto;
  final VoidCallback? onPressed;
  final IconData? icono;
  final TamanoBoton tamano;
  final bool expandido;

  /// Muestra una ruedita y no deja volver a tocar.
  final bool cargando;

  @override
  State<BotonPrincipal> createState() => _BotonPrincipalState();
}

class _BotonPrincipalState extends State<BotonPrincipal> {
  bool _abajo = false;

  @override
  Widget build(BuildContext context) {
    final activo = widget.onPressed != null && !widget.cargando;
    final fondo = !activo && !widget.cargando
        ? MuuvaColores.deshabilitado
        : _abajo
        ? MuuvaColores.primarioPresionado
        : MuuvaColores.primario;
    final tinta = !activo && !widget.cargando
        ? MuuvaColores.textoSecundario
        : MuuvaColores.superficie;
    final peso = widget.tamano == TamanoBoton.normal
        ? FontWeight.w700
        : FontWeight.w800;

    return Listener(
      onPointerDown: (_) => setState(() => _abajo = true),
      onPointerUp: (_) => setState(() => _abajo = false),
      onPointerCancel: (_) => setState(() => _abajo = false),
      child: Presionable(
        onTap: activo ? widget.onPressed : null,
        etiqueta: widget.cargando ? '${widget.texto}, guardando' : null,
        child: _Caja(
          alto: widget.tamano.alto,
          radio: widget.tamano.radio,
          fondo: fondo,
          expandido: widget.expandido,
          relleno: widget.expandido
              ? 12
              : widget.tamano == TamanoBoton.compacto
              ? 22
              : 24,
          child: widget.cargando
              ? SizedBox.square(
                  dimension: 24,
                  child: CircularProgressIndicator(
                    strokeWidth: 3,
                    color: tinta,
                  ),
                )
              : _TextoConIcono(
                  texto: widget.texto,
                  icono: widget.icono,
                  estilo: MuuvaTexto.boton.copyWith(
                    fontSize: widget.tamano.letra,
                    fontWeight: peso,
                    color: tinta,
                  ),
                ),
        ),
      ),
    );
  }
}

/// Botón blanco con borde.
class BotonSecundario extends StatelessWidget {
  const BotonSecundario({
    required this.texto,
    required this.onPressed,
    this.icono,
    this.tamano = TamanoBoton.normal,
    this.expandido = true,
    super.key,
  });

  final String texto;
  final VoidCallback? onPressed;
  final IconData? icono;
  final TamanoBoton tamano;
  final bool expandido;

  @override
  Widget build(BuildContext context) {
    final activo = onPressed != null;
    return Presionable(
      onTap: onPressed,
      child: _Caja(
        alto: tamano.alto,
        radio: tamano.radio,
        fondo: MuuvaColores.superficie,
        borde: MuuvaColores.borde,
        expandido: expandido,
        relleno: expandido ? 12 : 18,
        child: _TextoConIcono(
          texto: texto,
          icono: icono,
          estilo: MuuvaTexto.boton.copyWith(
            fontSize: tamano.letra - 1,
            fontWeight: FontWeight.w800,
            color: activo ? MuuvaColores.texto : MuuvaColores.textoTerciario,
          ),
        ),
      ),
    );
  }
}

/// Texto verde tocable, sin fondo ("Ver todos los animales →").
class BotonTexto extends StatelessWidget {
  const BotonTexto({
    required this.texto,
    required this.onPressed,
    this.iconoAntes,
    this.iconoDespues,
    super.key,
  });

  final String texto;
  final VoidCallback? onPressed;
  final IconData? iconoAntes;
  final IconData? iconoDespues;

  @override
  Widget build(BuildContext context) {
    final color = onPressed != null
        ? MuuvaColores.primario
        : MuuvaColores.textoTerciario;
    return Presionable(
      onTap: onPressed,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: MuuvaMedidas.altoMinimo),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (iconoAntes != null) ...[
              Icon(iconoAntes, size: 22, color: color),
              const SizedBox(width: 6),
            ],
            Flexible(
              child: Text(
                texto,
                style: MuuvaTexto.cuerpo.copyWith(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: color,
                ),
              ),
            ),
            if (iconoDespues != null) ...[
              const SizedBox(width: 6),
              Icon(iconoDespues, size: 20, color: color),
            ],
          ],
        ),
      ),
    );
  }
}

/// "‹ Mis animales": vuelve a la pantalla anterior, con su nombre.
class BotonVolver extends StatelessWidget {
  const BotonVolver({
    required this.anterior,
    required this.onPressed,
    super.key,
  });

  final String anterior;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Volver a $anterior',
      excludeSemantics: true,
      child: BotonTexto(
        texto: anterior,
        iconoAntes: LucideIcons.chevronLeft,
        onPressed: onPressed,
      ),
    );
  }
}

class _Caja extends StatelessWidget {
  const _Caja({
    required this.alto,
    required this.radio,
    required this.fondo,
    required this.expandido,
    required this.relleno,
    required this.child,
    this.borde,
  });

  final double alto;
  final double radio;
  final Color fondo;
  final Color? borde;
  final bool expandido;
  final double relleno;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: MuuvaMedidas.duracionPresionado,
      constraints: BoxConstraints(
        minHeight: alto,
        minWidth: expandido ? double.infinity : 0,
      ),
      padding: EdgeInsets.symmetric(horizontal: relleno, vertical: 8),
      decoration: BoxDecoration(
        color: fondo,
        borderRadius: BorderRadius.circular(radio),
        border: borde == null
            ? null
            : Border.all(color: borde!, width: MuuvaMedidas.borde),
      ),
      child: Center(widthFactor: 1, child: child),
    );
  }
}

class _TextoConIcono extends StatelessWidget {
  const _TextoConIcono({required this.texto, required this.estilo, this.icono});

  final String texto;
  final TextStyle estilo;
  final IconData? icono;

  @override
  Widget build(BuildContext context) {
    // El texto de un botón nunca se parte ni se corta: si no entra en una
    // línea (botón angosto, Letra grande), se achica lo justo.
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icono != null) ...[
            Icon(icono, size: estilo.fontSize! + 4, color: estilo.color),
            const SizedBox(width: 10),
          ],
          Text(
            texto,
            style: estilo,
            maxLines: 1,
            softWrap: false,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
