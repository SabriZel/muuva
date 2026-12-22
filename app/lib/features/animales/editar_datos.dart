import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/marca/muuva_colores.dart';
import '../../core/marca/muuva_medidas.dart';
import '../../core/marca/muuva_texto.dart';
import '../../core/widgets/widgets.dart';
import '../../data/proveedores.dart';
import '../../data/repositorios/repositorio.dart';
import '../../domain/domain.dart';

abstract final class TextosEditar {
  static const titulo = 'Editar datos';
  static const numero = 'Número de la identificación';
  static const pistaNumero = 'Ej. 245';
  static const ayudaNumero = 'Ponle el número cuando lo marquen.';
  static const nombre = 'Nombre';
  static const pistaNombre = 'Ej. Pinta';
  static const arete = 'Arete';
  static const pistaArete = 'Ej. 0457';
  static const raza = 'Raza';
  static const pistaRaza = 'Ej. Nelore';
  static const sena = '¿Tiene seña en la oreja?';
  static const fierro = '¿Ya tiene puesto el fierro?';
  static const si = 'Sí';
  static const no = 'No';
  static const noSe = 'No sé';
  static const guardar = 'Guardar';
  static const cancelar = 'Cancelar';
  static const ayuda = 'Cada cambio queda anotado en el historial.';
  static const listo = 'Se guardaron los cambios.';
}

/// Abre "Editar datos" (nombre, arete, raza y seña) de [animal]. Cada cambio
/// queda en `cambios`. Devuelve `true` si guardó.
Future<bool> editarDatos(BuildContext context, Animal animal) async {
  final ancho = MediaQuery.sizeOf(context).width;
  final avisos = ScaffoldMessenger.of(context);
  final guardo = MuuvaMedidas.esComputadora(ancho)
      ? await showDialog<bool>(
          context: context,
          builder: (context) => Dialog(
            backgroundColor: MuuvaColores.fondo,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(22),
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: FormularioEditar(animal: animal),
              ),
            ),
          ),
        )
      : await showModalBottomSheet<bool>(
          context: context,
          backgroundColor: MuuvaColores.fondo,
          isScrollControlled: true,
          showDragHandle: true,
          builder: (context) => Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.viewInsetsOf(context).bottom,
            ),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                child: FormularioEditar(animal: animal),
              ),
            ),
          ),
        );
  if (guardo ?? false) {
    avisos.showSnackBar(const SnackBar(content: Text(TextosEditar.listo)));
  }
  return guardo ?? false;
}

/// El formulario de "Editar datos". Se cierra con `true` al guardar.
class FormularioEditar extends ConsumerStatefulWidget {
  const FormularioEditar({required this.animal, super.key});

  final Animal animal;

  @override
  ConsumerState<FormularioEditar> createState() => _FormularioEditarState();
}

class _FormularioEditarState extends ConsumerState<FormularioEditar> {
  late final _numero = TextEditingController(text: widget.animal.numero);
  late final _nombre = TextEditingController(text: widget.animal.nombre);
  late final _arete = TextEditingController(text: widget.animal.arete);
  late final _raza = TextEditingController(text: widget.animal.raza);
  late bool? _sena = widget.animal.tieneSena;
  late bool? _fierro = widget.animal.fierroPuesto;
  var _guardando = false;
  String? _error;
  String? _errorNumero;

  @override
  void dispose() {
    _numero.dispose();
    _nombre.dispose();
    _arete.dispose();
    _raza.dispose();
    super.dispose();
  }

  /// El aviso del número: repetido en la finca, o vacío en un animal que
  /// no es cría (solo un ternero puede ir sin número).
  String? _revisarNumero() {
    final a = widget.animal;
    final numero = limpiarNumero(_numero.text);
    if (numero.isEmpty) {
      return a.numero != null && !a.categoriaAlRegistrar.esCria
          ? MensajesNuevo.faltaNumero
          : null;
    }
    final otros = [
      for (final c
          in ref.read(animalesProvider).value ?? const <AnimalCalculado>[])
        if (c.id != a.id) c.animal,
    ];
    if (animalRepetido(numero, a.marcaId, otros) == null) return null;
    final sigla =
        (ref.read(marcasProvider).value ?? const <Marca>[])
            .where((m) => m.id == a.marcaId)
            .map((m) => m.sigla)
            .firstOrNull ??
        '';
    return MensajesNuevo.repetido(sigla, numero);
  }

  Future<void> _guardar() async {
    if (_guardando) return;
    final errorNumero = _revisarNumero();
    if (errorNumero != null) {
      setState(() => _errorNumero = errorNumero);
      return;
    }
    setState(() {
      _guardando = true;
      _error = null;
    });
    final navegador = Navigator.of(context);
    try {
      await ref
          .read(animalesRepositorioProvider)
          .editar(
            widget.animal.conDatos(
              numero: _numero.text,
              nombre: _nombre.text,
              arete: _arete.text,
              raza: _raza.text,
              tieneSena: _sena,
              fierroPuesto: _fierro,
            ),
          );
      navegador.pop(true);
    } on NoSePuedeGuardar catch (e) {
      if (mounted) {
        setState(() {
          _guardando = false;
          _error = e.mensaje;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(TextosEditar.titulo, style: MuuvaTexto.subtitulo),
          const SizedBox(height: 4),
          Text(
            TextosEditar.ayuda,
            style: MuuvaTexto.detalle.copyWith(
              color: MuuvaColores.textoSecundario,
            ),
          ),
          const SizedBox(height: 16),
          Campo(
            etiqueta: TextosEditar.numero,
            pista: TextosEditar.pistaNumero,
            controller: _numero,
            onChanged: (_) => setState(() => _errorNumero = _revisarNumero()),
            error: _errorNumero,
            ayuda: widget.animal.numero == null
                ? TextosEditar.ayudaNumero
                : null,
            teclado: TextInputType.visiblePassword,
            formateadores: [
              FilteringTextInputFormatter.allow(RegExp('[0-9A-Za-zÑñ ]')),
              LengthLimitingTextInputFormatter(10),
            ],
            accionTeclado: TextInputAction.next,
          ),
          const SizedBox(height: 14),
          Campo(
            etiqueta: TextosEditar.nombre,
            pista: TextosEditar.pistaNombre,
            controller: _nombre,
            accionTeclado: TextInputAction.next,
          ),
          const SizedBox(height: 14),
          Campo(
            etiqueta: TextosEditar.arete,
            pista: TextosEditar.pistaArete,
            controller: _arete,
            accionTeclado: TextInputAction.next,
          ),
          const SizedBox(height: 14),
          Campo(
            etiqueta: TextosEditar.raza,
            pista: TextosEditar.pistaRaza,
            controller: _raza,
            accionTeclado: TextInputAction.done,
          ),
          const SizedBox(height: 14),
          const Text(TextosEditar.sena, style: MuuvaTexto.etiqueta),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              for (final (valor, texto) in const [
                (true, TextosEditar.si),
                (false, TextosEditar.no),
                (null, TextosEditar.noSe),
              ])
                ChipMuuva(
                  texto: texto,
                  activo: _sena == valor,
                  onTap: () => setState(() => _sena = valor),
                ),
            ],
          ),
          const SizedBox(height: 14),
          const Text(TextosEditar.fierro, style: MuuvaTexto.etiqueta),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              for (final (valor, texto) in const [
                (true, TextosEditar.si),
                (false, TextosEditar.no),
                (null, TextosEditar.noSe),
              ])
                ChipMuuva(
                  texto: texto,
                  activo: _fierro == valor,
                  onTap: () => setState(() => _fierro = valor),
                ),
            ],
          ),
          if (_error case final error?) ...[
            const SizedBox(height: 14),
            Text(
              error,
              style: MuuvaTexto.etiqueta.copyWith(color: Estado.problema.tinta),
            ),
          ],
          const SizedBox(height: 20),
          BotonPrincipal(
            texto: TextosEditar.guardar,
            cargando: _guardando,
            onPressed: _guardar,
          ),
          const SizedBox(height: 8),
          Center(
            child: BotonTexto(
              texto: TextosEditar.cancelar,
              onPressed: () => Navigator.of(context).pop(false),
            ),
          ),
        ],
      ),
    );
  }
}
