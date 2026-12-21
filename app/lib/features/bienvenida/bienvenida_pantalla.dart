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
import '../entrar/marco_entrada.dart';

/// Textos de la Bienvenida (boceto `Bienvenida.dc.html`).
abstract final class TextosBienvenida {
  static const titulo = 'Tu ganado, en orden y en tu bolsillo';
  static const subtitulo =
      'Tres preguntas y empiezas. Funciona aunque no tengas señal.';
  static const nombre = '¿Cómo se llama tu finca?';
  static const pistaNombre = 'Ej. Estancia San José';
  static const faltaNombre = 'Escribe el nombre de tu finca.';
  static const cuantos = '¿Cuántos animales tienes más o menos?';
  static const como = '¿Cómo quieres cargar tus animales?';
  static const manga = 'Pasando por la manga';
  static const mangaDetalle = 'Escaneas los aretes uno tras otro';
  static const excel = 'Desde un Excel';
  static const excelDetalle = 'Si ya tienes una planilla';
  static const mano = 'Uno por uno';
  static const manoDetalle = 'De a poco, cuando tengas tiempo';
  static const empezar = 'Empezar';
  static const noSeGuardo =
      'No se pudo guardar la finca en el celular. Vuelve a intentar.';

  static String rango(TamanoFinca t) => switch (t) {
    TamanoFinca.hasta100 => 'Hasta 100',
    TamanoFinca.de100a200 => '100 a 200',
    TamanoFinca.masDe200 => 'Más de 200',
  };
}

/// Cómo quiere cargar sus animales.
enum ModoCarga {
  excel(Rutas.importar),
  mano(Rutas.agregar);

  const ModoCarga(this.ruta);

  /// A dónde va después de Empezar.
  final String ruta;
}

/// La Bienvenida: tres preguntas y Empezar. Crea la finca en el celular
/// (con la marca de quien entró y el "Lote 1") y va al camino elegido.
class BienvenidaPantalla extends ConsumerStatefulWidget {
  const BienvenidaPantalla({super.key});

  @override
  ConsumerState<BienvenidaPantalla> createState() => _BienvenidaPantallaState();
}

class _BienvenidaPantallaState extends ConsumerState<BienvenidaPantalla> {
  final _nombre = TextEditingController();
  TamanoFinca? _tamano;

  /// En la fase 1 viene elegida "Desde un Excel" (02-pantallas).
  ModoCarga _modo = ModoCarga.excel;
  String? _errorNombre;
  String? _error;
  bool _guardando = false;

  @override
  void dispose() {
    _nombre.dispose();
    super.dispose();
  }

  Future<void> _empezar() async {
    // Dos toques seguidos no crean dos fincas.
    if (_guardando) return;
    final nombre = _nombre.text.trim();
    if (nombre.isEmpty) {
      setState(() => _errorNombre = TextosBienvenida.faltaNombre);
      return;
    }
    setState(() {
      _guardando = true;
      _error = null;
    });
    try {
      await ref
          .read(entradaRepositorioProvider)
          .empezar(nombreFinca: nombre, tamano: _tamano);
      if (mounted) context.go(_modo.ruta);
    } on Object catch (e) {
      debugPrint('Bienvenida: $e');
      if (mounted) {
        setState(() {
          _guardando = false;
          _error = TextosBienvenida.noSeGuardo;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return MarcoEntrada(
      titulo: TextosBienvenida.titulo,
      subtitulo: TextosBienvenida.subtitulo,
      abajo: BotonPrincipal(
        texto: TextosBienvenida.empezar,
        cargando: _guardando,
        onPressed: _guardando ? null : _empezar,
      ),
      children: [
        Campo(
          etiqueta: TextosBienvenida.nombre,
          obligatorio: true,
          pista: TextosBienvenida.pistaNombre,
          controller: _nombre,
          error: _errorNombre,
          accionTeclado: TextInputAction.done,
          onChanged: (_) {
            if (_errorNombre != null) setState(() => _errorNombre = null);
          },
        ),
        const SizedBox(height: MuuvaMedidas.e16),
        const _Pregunta(TextosBienvenida.cuantos),
        const SizedBox(height: MuuvaMedidas.e8),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final t in TamanoFinca.values) ...[
                if (t != TamanoFinca.values.first)
                  const SizedBox(width: MuuvaMedidas.e8),
                Expanded(
                  child: _Rango(
                    texto: TextosBienvenida.rango(t),
                    elegido: _tamano == t,
                    // Tocar el elegido lo quita: la pregunta no es obligatoria.
                    onTap: () =>
                        setState(() => _tamano = _tamano == t ? null : t),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: MuuvaMedidas.e16),
        const _Pregunta(TextosBienvenida.como),
        const SizedBox(height: MuuvaMedidas.e8),
        const OpcionGrande(
          titulo: TextosBienvenida.manga,
          subtitulo: TextosBienvenida.mangaDetalle,
          icono: LucideIcons.scanLine,
          colorFondoIcono: Color(0xFFE6F4EA),
          colorIcono: Color(0xFF226B40),
          onTap: null,
          pronto: true,
        ),
        const SizedBox(height: MuuvaMedidas.e8),
        OpcionGrande(
          titulo: TextosBienvenida.excel,
          subtitulo: TextosBienvenida.excelDetalle,
          icono: LucideIcons.fileSpreadsheet,
          colorFondoIcono: Estado.informacion.fondo,
          colorIcono: Estado.informacion.tinta,
          elegida: _modo == ModoCarga.excel,
          onTap: () => setState(() => _modo = ModoCarga.excel),
        ),
        const SizedBox(height: MuuvaMedidas.e8),
        OpcionGrande(
          titulo: TextosBienvenida.mano,
          subtitulo: TextosBienvenida.manoDetalle,
          icono: LucideIcons.pencilLine,
          colorFondoIcono: const Color(0xFFFFF0DC),
          colorIcono: MuuvaColores.numeroTerneros,
          elegida: _modo == ModoCarga.mano,
          onTap: () => setState(() => _modo = ModoCarga.mano),
        ),
        if (_error != null) ...[
          const SizedBox(height: MuuvaMedidas.e16),
          AvisoError(_error!),
        ],
      ],
    );
  }
}

class _Pregunta extends StatelessWidget {
  const _Pregunta(this.texto);

  final String texto;

  @override
  Widget build(BuildContext context) => Text(texto, style: MuuvaTexto.etiqueta);
}

/// Un botón de "¿Cuántos animales?": los tres del mismo ancho.
class _Rango extends StatelessWidget {
  const _Rango({
    required this.texto,
    required this.elegido,
    required this.onTap,
  });

  final String texto;
  final bool elegido;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Presionable(
      onTap: onTap,
      seleccionado: elegido,
      child: Container(
        constraints: const BoxConstraints(minHeight: 46),
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: elegido
              ? MuuvaColores.seleccionFondo
              : MuuvaColores.superficie,
          borderRadius: BorderRadius.circular(MuuvaMedidas.radioCampo),
          border: Border.all(
            color: elegido ? MuuvaColores.primario : MuuvaColores.borde,
            width: MuuvaMedidas.borde,
          ),
        ),
        child: Text(
          texto,
          textAlign: TextAlign.center,
          style: MuuvaTexto.etiqueta.copyWith(
            color: elegido ? MuuvaColores.primario : MuuvaColores.texto,
          ),
        ),
      ),
    );
  }
}
