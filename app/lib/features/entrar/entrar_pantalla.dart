import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/marca/muuva_colores.dart';
import '../../core/marca/muuva_medidas.dart';
import '../../core/marca/muuva_texto.dart';
import '../../core/widgets/widgets.dart';
import '../../data/proveedores.dart';
import '../../data/remoto/autenticacion.dart';
import '../../domain/domain.dart';
import 'casillas_codigo.dart';
import 'marco_entrada.dart';

/// Textos de Entrar.
abstract final class TextosEntrar {
  static const titulo = 'Entra a tu finca';
  static const subtitulo = 'Entra con tu correo. Te mandamos un código.';
  static const correo = 'Tu correo';
  static const pistaCorreo = 'Ej. ernesto@gmail.com';
  static const mandarCodigo = 'Mandar código';
  static const o = 'o';
  static const google = 'Entrar con Google';
  static const tituloCodigo = 'Revisa tu correo';
  static String subtituloCodigo(String correo) =>
      'Te mandamos un código de 6 números a $correo.';
  static const escribeCodigo = 'Escribe el código';
  static const entrar = 'Entrar';
  static const noLlega =
      '¿No llega? Mira en "Spam" o "Promociones". Puede tardar un minuto.';
  static const otroCodigo = 'Mandar otro código';
  static String otroCodigoEn(int segundos) =>
      'Mandar otro código en $segundos s';
  static const otroCorreo = 'Usar otro correo';
  static String sinAcceso(String finca) =>
      'Ya no tienes acceso a $finca. Si es un error, habla con el dueño de la '
      'finca.';
  static const codigoReenviado = 'Te mandamos otro código.';
  static const faltaCorreo = 'Escribe tu correo.';
  static const correoMalo =
      'Ese correo no está completo. Revisa que tenga @ '
      'y el final (por ejemplo, @gmail.com).';

  static String error(MotivoError motivo) => switch (motivo) {
    MotivoError.sinSenal =>
      'No hay señal. Para entrar la primera vez necesitas internet; '
          'después funciona sin señal.',
    MotivoError.servidorLento =>
      'El servidor tardó en responder. Vuelve a intentar en un momento.',
    MotivoError.codigoMalo =>
      'Ese código no sirve: está mal escrito o ya venció. Revísalo o pide '
          'otro.',
    MotivoError.muchosIntentos =>
      'Pediste muchos códigos seguidos. Espera unos minutos y vuelve a '
          'intentar.',
    MotivoError.correoMalo => correoMalo,
    MotivoError.sinServidor =>
      'Esta versión de Muuva todavía no está conectada al servidor. '
          'Avísale a quien te la pasó.',
    MotivoError.otro => 'No pudimos entrar. Vuelve a intentar en un rato.',
  };
}

/// Entrar: correo y código de 6 números, o Google. Al entrar, las rutas
/// llevan solas a la Bienvenida o a la finca.
class EntrarPantalla extends ConsumerStatefulWidget {
  const EntrarPantalla({super.key});

  @override
  ConsumerState<EntrarPantalla> createState() => _EntrarPantallaState();
}

class _EntrarPantallaState extends ConsumerState<EntrarPantalla> {
  final _correo = TextEditingController();
  final _codigo = TextEditingController();

  /// El correo al que se mandó el código (`null`: todavía se pide).
  String? _enviadoA;
  bool _ocupado = false;
  String? _error;
  String? _aviso;

  /// Segundos hasta poder pedir otro código.
  int _espera = 0;
  Timer? _reloj;

  static const _esperaReenvio = 30;

  @override
  void dispose() {
    _reloj?.cancel();
    _correo.dispose();
    _codigo.dispose();
    super.dispose();
  }

  Autenticacion get _auth => ref.read(autenticacionProvider);

  Future<void> _hacer(Future<void> Function() accion) async {
    if (_ocupado) return;
    setState(() {
      _ocupado = true;
      _error = null;
      _aviso = null;
    });
    try {
      await accion();
    } on ErrorDeEntrada catch (e) {
      debugPrint('Entrar: $e');
      if (mounted) setState(() => _error = TextosEntrar.error(e.motivo));
    } finally {
      if (mounted) setState(() => _ocupado = false);
    }
  }

  Future<void> _mandarCodigo({bool otraVez = false}) async {
    final correo = limpiarCorreo(_enviadoA ?? _correo.text);
    if (correo.isEmpty) {
      setState(() => _error = TextosEntrar.faltaCorreo);
      return;
    }
    if (!correoValido(correo)) {
      setState(() => _error = TextosEntrar.correoMalo);
      return;
    }
    await _hacer(() async {
      await _auth.mandarCodigo(correo);
      if (!mounted) return;
      _codigo.clear();
      ref.read(fincaQuitadaProvider.notifier).olvidar();
      setState(() {
        _enviadoA = correo;
        if (otraVez) _aviso = TextosEntrar.codigoReenviado;
      });
      _empezarEspera();
    });
  }

  void _empezarEspera() {
    _reloj?.cancel();
    setState(() => _espera = _esperaReenvio);
    _reloj = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return t.cancel();
      setState(() => _espera--);
      if (_espera <= 0) t.cancel();
    });
  }

  Future<void> _verificar() async {
    final correo = _enviadoA;
    final codigo = _codigo.text;
    if (correo == null || !codigoCompleto(codigo)) return;
    await _hacer(() async {
      final usuario = await _auth.verificarCodigo(correo, codigo);
      TextInput.finishAutofillContext();
      // Las rutas cambian de pantalla solas cuando termina.
      await ref.read(entradaRepositorioProvider).alEntrar(usuario);
    });
  }

  void _otroCorreo() {
    _reloj?.cancel();
    setState(() {
      _enviadoA = null;
      _error = null;
      _aviso = null;
      _espera = 0;
      _codigo.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return _enviadoA == null ? _pedirCorreo() : _pedirCodigo(_enviadoA!);
  }

  Widget _pedirCorreo() {
    return MarcoEntrada(
      titulo: TextosEntrar.titulo,
      subtitulo: TextosEntrar.subtitulo,
      children: [
        AutofillGroup(
          child: Campo(
            etiqueta: TextosEntrar.correo,
            pista: TextosEntrar.pistaCorreo,
            controller: _correo,
            teclado: TextInputType.emailAddress,
            autocompletar: const [AutofillHints.email],
            accionTeclado: TextInputAction.send,
            alEnviar: (_) => _mandarCodigo(),
            icono: LucideIcons.mail,
          ),
        ),
        const SizedBox(height: MuuvaMedidas.e16),
        if (_error != null) ...[
          AvisoError(_error!),
          const SizedBox(height: MuuvaMedidas.e16),
        ],
        if (ref.watch(fincaQuitadaProvider) case final finca?) ...[
          AvisoError(TextosEntrar.sinAcceso(finca)),
          const SizedBox(height: MuuvaMedidas.e16),
        ],
        BotonPrincipal(
          texto: TextosEntrar.mandarCodigo,
          cargando: _ocupado,
          onPressed: _ocupado ? null : _mandarCodigo,
        ),
        const SizedBox(height: MuuvaMedidas.e20),
        const _Separador(),
        const SizedBox(height: MuuvaMedidas.e20),
        BotonSecundario(
          texto: TextosEntrar.google,
          onPressed: _ocupado ? null : () => _hacer(_auth.entrarConGoogle),
        ),
      ],
    );
  }

  Widget _pedirCodigo(String correo) {
    return MarcoEntrada(
      titulo: TextosEntrar.tituloCodigo,
      subtitulo: TextosEntrar.subtituloCodigo(correo),
      abajo: BotonPrincipal(
        texto: TextosEntrar.entrar,
        cargando: _ocupado,
        onPressed: _ocupado || !codigoCompleto(_codigo.text)
            ? null
            : _verificar,
      ),
      children: [
        const Text(TextosEntrar.escribeCodigo, style: MuuvaTexto.etiqueta),
        const SizedBox(height: MuuvaMedidas.e8),
        ListenableBuilder(
          listenable: _codigo,
          builder: (context, _) => CasillasCodigo(
            controller: _codigo,
            habilitado: !_ocupado,
            conError: _error != null,
            alCompletar: (_) => _verificar(),
          ),
        ),
        const SizedBox(height: MuuvaMedidas.e12),
        const Text(TextosEntrar.noLlega, style: MuuvaTexto.detalle),
        const SizedBox(height: MuuvaMedidas.e16),
        if (_error != null) ...[
          AvisoError(_error!),
          const SizedBox(height: MuuvaMedidas.e12),
        ],
        if (_aviso != null) ...[
          Text(
            _aviso!,
            style: MuuvaTexto.cuerpo.copyWith(
              color: Estado.bien.tinta,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: MuuvaMedidas.e8),
        ],
        Wrap(
          spacing: MuuvaMedidas.e8,
          runSpacing: MuuvaMedidas.e4,
          children: [
            BotonTexto(
              texto: _espera > 0
                  ? TextosEntrar.otroCodigoEn(_espera)
                  : TextosEntrar.otroCodigo,
              onPressed: _espera > 0 || _ocupado
                  ? null
                  : () => _mandarCodigo(otraVez: true),
            ),
            BotonTexto(
              texto: TextosEntrar.otroCorreo,
              onPressed: _ocupado ? null : _otroCorreo,
            ),
          ],
        ),
      ],
    );
  }
}

class _Separador extends StatelessWidget {
  const _Separador();

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        Expanded(child: Divider(color: MuuvaColores.borde)),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: MuuvaMedidas.e12),
          child: Text(TextosEntrar.o, style: MuuvaTexto.detalle),
        ),
        Expanded(child: Divider(color: MuuvaColores.borde)),
      ],
    );
  }
}
