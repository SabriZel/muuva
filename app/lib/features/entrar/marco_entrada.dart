import 'package:material_ui/material_ui.dart';

import '../../core/marca/muuva_colores.dart';
import '../../core/marca/muuva_medidas.dart';
import '../../core/marca/muuva_texto.dart';
import '../../core/widgets/widgets.dart';

/// Lo que comparten Entrar y la Bienvenida (boceto `Bienvenida.dc.html`):
/// logotipo, título grande, una línea gris, el contenido y el botón
/// principal abajo. En computadora queda en una columna de 440 px al
/// centro.
class MarcoEntrada extends StatelessWidget {
  const MarcoEntrada({
    required this.titulo,
    required this.subtitulo,
    required this.children,
    this.abajo,
    super.key,
  });

  final String titulo;
  final String subtitulo;
  final List<Widget> children;

  /// El botón principal, fijo abajo; lo de arriba se desplaza.
  final Widget? abajo;

  static const double anchoMaximo = 440;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MuuvaColores.fondo,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: _Centrado(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      MuuvaMedidas.e24,
                      52,
                      MuuvaMedidas.e24,
                      MuuvaMedidas.e24,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Align(
                          alignment: Alignment.centerLeft,
                          child: LogoMuuva(),
                        ),
                        const SizedBox(height: 32),
                        Semantics(
                          header: true,
                          child: Text(
                            titulo,
                            style: MuuvaTexto.titulo.copyWith(height: 1.12),
                          ),
                        ),
                        const SizedBox(height: MuuvaMedidas.e12),
                        Text(
                          subtitulo,
                          style: MuuvaTexto.cuerpo.copyWith(
                            color: MuuvaColores.textoSecundario,
                          ),
                        ),
                        const SizedBox(height: 18),
                        ...children,
                      ],
                    ),
                  ),
                ),
              ),
            ),
            if (abajo != null)
              _Centrado(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    MuuvaMedidas.e24,
                    MuuvaMedidas.e8,
                    MuuvaMedidas.e24,
                    MuuvaMedidas.e24,
                  ),
                  child: abajo,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Una columna de [MarcoEntrada.anchoMaximo] al centro (en celular, todo
/// el ancho).
class _Centrado extends StatelessWidget {
  const _Centrado({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: MarcoEntrada.anchoMaximo),
        child: child,
      ),
    );
  }
}

/// Un mensaje de error bajo el formulario, en rojo y con ícono.
class AvisoError extends StatelessWidget {
  const AvisoError(this.texto, {super.key});

  final String texto;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(MuuvaMedidas.e12),
        decoration: BoxDecoration(
          color: Estado.problema.fondo,
          borderRadius: BorderRadius.circular(MuuvaMedidas.radioCampo),
        ),
        child: Text(
          texto,
          style: MuuvaTexto.cuerpo.copyWith(
            color: Estado.problema.tintaFuerte,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
