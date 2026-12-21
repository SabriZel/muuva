import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../marca/muuva_colores.dart';
import '../marca/muuva_medidas.dart';
import '../marca/muuva_texto.dart';

/// Campo de texto de 50 px con la etiqueta arriba (15/700), `*` si es
/// obligatorio y una ayuda o un error abajo.
class Campo extends StatelessWidget {
  const Campo({
    this.etiqueta,
    this.obligatorio = false,
    this.ayuda,
    this.error,
    this.pista,
    this.controller,
    this.onChanged,
    this.teclado,
    this.formateadores,
    this.icono,
    this.alFinal,
    this.autofocus = false,
    this.autocompletar,
    this.accionTeclado,
    this.alEnviar,
    super.key,
  });

  /// Buscador: sin etiqueta, con lupa y borde de 54 px.
  const Campo.buscador({
    required String this.pista,
    this.controller,
    this.onChanged,
    this.alFinal,
    super.key,
  }) : etiqueta = null,
       obligatorio = false,
       ayuda = null,
       error = null,
       teclado = TextInputType.text,
       formateadores = null,
       icono = LucideIcons.search,
       autofocus = false,
       autocompletar = null,
       accionTeclado = TextInputAction.search,
       alEnviar = null;

  final String? etiqueta;
  final bool obligatorio;
  final String? ayuda;

  /// Si hay error, se muestra en rojo en lugar de la ayuda.
  final String? error;
  final String? pista;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final TextInputType? teclado;
  final List<TextInputFormatter>? formateadores;
  final IconData? icono;

  /// Algo tocable al final del campo (por ejemplo, leer el arete).
  final Widget? alFinal;
  final bool autofocus;

  /// Pistas para que el teléfono ofrezca el dato (`AutofillHints.email`).
  final Iterable<String>? autocompletar;

  /// El botón de "listo" del teclado.
  final TextInputAction? accionTeclado;

  /// Al tocar "listo" en el teclado.
  final ValueChanged<String>? alEnviar;

  @override
  Widget build(BuildContext context) {
    final campo = TextField(
      controller: controller,
      onChanged: onChanged,
      keyboardType: teclado,
      inputFormatters: formateadores,
      autofocus: autofocus,
      autofillHints: autocompletar,
      textInputAction: accionTeclado,
      onSubmitted: alEnviar,
      style: MuuvaTexto.cuerpo.copyWith(
        fontSize: 17,
        fontWeight: FontWeight.w600,
      ),
      decoration: InputDecoration(
        hintText: pista,
        errorText: error,
        errorStyle: MuuvaTexto.detalle.copyWith(color: Estado.problema.tinta),
        errorMaxLines: 3,
        helperText: error == null ? ayuda : null,
        helperStyle: MuuvaTexto.detalle,
        helperMaxLines: 3,
        prefixIcon: icono == null
            ? null
            : Icon(icono, size: 22, color: MuuvaColores.textoSecundario),
        suffixIcon: alFinal,
        constraints: const BoxConstraints(minHeight: MuuvaMedidas.altoCampo),
      ),
    );

    if (etiqueta == null) return campo;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text.rich(
          TextSpan(
            text: etiqueta,
            children: [
              if (obligatorio)
                TextSpan(
                  text: ' *',
                  style: TextStyle(color: Estado.problema.tinta),
                  semanticsLabel: ', obligatorio',
                ),
            ],
          ),
          style: MuuvaTexto.etiqueta,
        ),
        const SizedBox(height: 6),
        campo,
      ],
    );
  }
}
