import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../marca/muuva_colores.dart';

/// Rutas de los archivos de la marca.
abstract final class ArchivosMarca {
  static const String logo = 'assets/marca/muuva-logo.svg';
  static const String simbolo = 'assets/marca/muuva-simbolo.svg';
}

/// El logotipo "muuva" en sus dos verdes. Nunca se redibuja con una
/// fuente: siempre el SVG.
class LogoMuuva extends StatelessWidget {
  const LogoMuuva({this.alto = 30, super.key});

  final double alto;

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      ArchivosMarca.logo,
      height: alto,
      semanticsLabel: 'Muuva',
    );
  }
}

/// La cabeza de vaca de Muuva, de un solo color.
class SimboloMuuva extends StatelessWidget {
  const SimboloMuuva({
    this.tamano = 30,
    this.color = MuuvaColores.primario,
    super.key,
  });

  final double tamano;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      ArchivosMarca.simbolo,
      width: tamano,
      height: tamano,
      colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
      excludeFromSemantics: true,
    );
  }
}

/// Símbolo blanco sobre un cuadro verde bosque de 40 px y radio 11
/// (barra lateral de computadora).
class CuadroSimbolo extends StatelessWidget {
  const CuadroSimbolo({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: MuuvaColores.primario,
        borderRadius: BorderRadius.circular(11),
      ),
      alignment: Alignment.center,
      child: const SimboloMuuva(color: MuuvaColores.superficie),
    );
  }
}
