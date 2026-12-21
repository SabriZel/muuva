import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/marca/muuva_colores.dart';
import '../../core/marca/muuva_medidas.dart';
import '../../domain/domain.dart';

/// Seis casillas grandes para el código del correo. Por dentro es un solo
/// campo: se puede pegar el código entero y el teléfono lo ofrece solo
/// cuando llega el correo.
class CasillasCodigo extends StatefulWidget {
  const CasillasCodigo({
    required this.controller,
    required this.alCompletar,
    this.habilitado = true,
    this.conError = false,
    super.key,
  });

  final TextEditingController controller;

  /// Se llama cuando hay 6 dígitos.
  final ValueChanged<String> alCompletar;
  final bool habilitado;
  final bool conError;

  static const int largo = 6;

  @override
  State<CasillasCodigo> createState() => _CasillasCodigoState();
}

class _CasillasCodigoState extends State<CasillasCodigo> {
  final _foco = FocusNode();

  @override
  void initState() {
    super.initState();
    _foco.addListener(_redibujar);
    widget.controller.addListener(_redibujar);
  }

  @override
  void didUpdateWidget(CasillasCodigo anterior) {
    super.didUpdateWidget(anterior);
    if (anterior.controller != widget.controller) {
      anterior.controller.removeListener(_redibujar);
      widget.controller.addListener(_redibujar);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_redibujar);
    _foco.dispose();
    super.dispose();
  }

  void _redibujar() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final codigo = widget.controller.text;
    final activa = _foco.hasFocus
        ? codigo.length.clamp(0, CasillasCodigo.largo - 1)
        : -1;
    return Semantics(
      label: 'Código de 6 números',
      textField: true,
      child: Stack(
        children: [
          Row(
            children: [
              for (var i = 0; i < CasillasCodigo.largo; i++) ...[
                if (i > 0) const SizedBox(width: MuuvaMedidas.e8),
                Expanded(
                  child: _Casilla(
                    digito: i < codigo.length ? codigo[i] : '',
                    activa: i == activa,
                    conError: widget.conError,
                  ),
                ),
              ],
            ],
          ),
          // El campo de verdad, invisible encima de las casillas.
          Positioned.fill(
            child: Opacity(
              opacity: 0,
              child: TextField(
                controller: widget.controller,
                focusNode: _foco,
                enabled: widget.habilitado,
                autofocus: true,
                keyboardType: TextInputType.number,
                autofillHints: const [AutofillHints.oneTimeCode],
                showCursor: false,
                enableInteractiveSelection: false,
                inputFormatters: [
                  TextInputFormatter.withFunction((viejo, nuevo) {
                    final digitos = soloDigitos(nuevo.text);
                    final corto = digitos.length > CasillasCodigo.largo
                        ? digitos.substring(0, CasillasCodigo.largo)
                        : digitos;
                    return TextEditingValue(
                      text: corto,
                      selection: TextSelection.collapsed(offset: corto.length),
                    );
                  }),
                ],
                onChanged: (texto) {
                  if (codigoCompleto(texto)) widget.alCompletar(texto);
                },
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  counterText: '',
                  filled: false,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Casilla extends StatelessWidget {
  const _Casilla({
    required this.digito,
    required this.activa,
    required this.conError,
  });

  final String digito;
  final bool activa;
  final bool conError;

  @override
  Widget build(BuildContext context) {
    final borde = conError
        ? Estado.problema.tinta
        : activa
        ? MuuvaColores.primario
        : MuuvaColores.borde;
    return Container(
      height: 60,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: MuuvaColores.superficie,
        borderRadius: BorderRadius.circular(MuuvaMedidas.radioCampo),
        border: Border.all(color: borde, width: MuuvaMedidas.borde),
      ),
      child: Text(
        digito,
        style: const TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.w800,
          color: MuuvaColores.texto,
        ),
      ),
    );
  }
}
