import 'package:material_ui/material_ui.dart';

import '../marca/muuva_medidas.dart';

/// Hace tocable cualquier cosa: se achica a 0,97 en 120 ms al apoyar el
/// dedo (no al soltarlo). Si el teléfono pide menos movimiento, no se
/// achica. Con [onTap] nulo queda deshabilitado.
class Presionable extends StatefulWidget {
  const Presionable({
    required this.child,
    this.onTap,
    this.onLongPress,
    this.etiqueta,
    this.seleccionado,
    super.key,
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  /// Texto para lectores de pantalla, si el contenido no lo dice solo.
  final String? etiqueta;

  /// Para opciones elegibles: lo anuncia el lector de pantalla.
  final bool? seleccionado;

  @override
  State<Presionable> createState() => _PresionableState();
}

class _PresionableState extends State<Presionable> {
  bool _abajo = false;

  bool get _activo => widget.onTap != null || widget.onLongPress != null;

  void _poner(bool abajo) {
    if (_abajo != abajo && mounted) setState(() => _abajo = abajo);
  }

  @override
  Widget build(BuildContext context) {
    final sinMovimiento = MediaQuery.disableAnimationsOf(context);
    final escala = _abajo && !sinMovimiento
        ? MuuvaMedidas.escalaPresionado
        : 1.0;
    return Semantics(
      button: true,
      enabled: _activo,
      selected: widget.seleccionado,
      label: widget.etiqueta,
      child: MouseRegion(
        cursor: _activo ? SystemMouseCursors.click : MouseCursor.defer,
        child: Listener(
          onPointerDown: _activo ? (_) => _poner(true) : null,
          onPointerUp: (_) => _poner(false),
          onPointerCancel: (_) => _poner(false),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: widget.onTap,
            onLongPress: widget.onLongPress,
            child: AnimatedScale(
              scale: escala,
              duration: sinMovimiento
                  ? Duration.zero
                  : MuuvaMedidas.duracionPresionado,
              curve: Curves.easeOut,
              child: widget.child,
            ),
          ),
        ),
      ),
    );
  }
}
