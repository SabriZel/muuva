import 'dart:math' as math;

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/marca/muuva_colores.dart';
import '../../core/marca/muuva_medidas.dart';
import '../../core/marca/muuva_texto.dart';
import '../../core/rutas/rutas.dart';
import '../../core/widgets/widgets.dart';
import '../../data/exportar/excel_animales.dart';
import '../../data/proveedores.dart';
import '../../domain/domain.dart';
import 'comun.dart';
import 'panel_animal.dart';

/// Mis animales: lista en el celular, tabla con panel en la computadora.
class AnimalesPantalla extends ConsumerStatefulWidget {
  const AnimalesPantalla({this.filtro, this.aviso, this.loteId, super.key});

  /// Abre con este lote elegido (desde Ajustes → Lotes).
  final String? loteId;

  /// El filtro con que abre (desde un aviso de Inicio: "Por parir").
  final FiltroAnimales? filtro;

  /// Abre solo con los animales de este aviso de Inicio.
  final TipoAviso? aviso;

  @override
  ConsumerState<AnimalesPantalla> createState() => _AnimalesPantallaState();
}

class _AnimalesPantallaState extends ConsumerState<AnimalesPantalla> {
  final _buscador = TextEditingController();
  var _filtros = const FiltrosLista();

  /// Título del aviso con que se abrió, mientras se ven solo sus animales.
  String? _deAviso;
  bool _empezado = false;

  /// `null` fuera del modo de elegir varios.
  Set<String>? _elegidos;

  /// La fila abierta en el panel de la computadora.
  String? _abierta;

  // Se recalcula solo cuando cambian las filas o los filtros, no al
  // desplazar.
  List<FilaAnimalLista>? _filasDe;
  FiltrosLista? _filtrosDe;
  List<FilaAnimalLista> _visibles = const [];

  @override
  void dispose() {
    _buscador.dispose();
    super.dispose();
  }

  List<FilaAnimalLista> _filtrar(List<FilaAnimalLista> filas) {
    if (!identical(filas, _filasDe) || !identical(_filtros, _filtrosDe)) {
      _filasDe = filas;
      _filtrosDe = _filtros;
      _visibles = filtrarFilas(filas, _filtros);
    }
    return _visibles;
  }

  void _cambiar(FiltrosLista f) => setState(() => _filtros = f);

  void _limpiar() {
    _buscador.clear();
    _cambiar(const FiltrosLista());
  }

  /// Al abrir desde un aviso de Inicio: su filtro o sus animales.
  void _empezar() {
    if (_empezado) return;
    final lote = widget.loteId;
    if (lote != null) {
      _filtros = FiltrosLista(loteId: lote);
      _empezado = true;
      return;
    }
    final filtro = widget.filtro;
    if (filtro != null) {
      _filtros = FiltrosLista(filtro: filtro);
      _empezado = true;
      return;
    }
    final tipo = widget.aviso;
    if (tipo == null) {
      _empezado = true;
      return;
    }
    final avisos = ref.read(avisosProvider).value;
    if (avisos == null) return;
    _empezado = true;
    final aviso = avisos.where((a) => a.tipo == tipo).firstOrNull;
    _filtros = FiltrosLista(ids: {...?aviso?.animalIds});
    _deAviso = aviso == null
        ? null
        : textoDeAviso(
            aviso,
            ref.read(hoyProvider),
            ref.read(reglasProvider),
          ).titulo;
  }

  void _alternar(String id) {
    final elegidos = {...?_elegidos};
    if (!elegidos.remove(id)) elegidos.add(id);
    setState(() => _elegidos = elegidos);
  }

  void _empezarAElegir(String id) => setState(() => _elegidos = {id});

  void _dejarDeElegir() => setState(() => _elegidos = null);

  void _elegirTodos(Iterable<FilaAnimalLista> filas) =>
      setState(() => _elegidos = {for (final f in filas) f.id});

  void _abrir(String id) => setState(() => _abierta = id);

  Future<void> _mover(List<FilaAnimalLista> filas) async {
    final ids = _elegidos;
    if (ids == null || ids.isEmpty) return;
    final movio = await moverALote(context, ref, filas: filas, ids: ids);
    if (movio && mounted) _dejarDeElegir();
  }

  Future<void> _descargar(List<FilaAnimalLista> visibles) async {
    final finca = ref.read(fincaActivaProvider).value;
    final nombre = nombreArchivoAnimales(
      finca?.nombre ?? 'Muuva',
      ref.read(hoyProvider),
    );
    final avisos = ScaffoldMessenger.of(context);
    try {
      final lugar = await FilePicker.saveFile(
        fileName: nombre,
        bytes: excelDe(planillaAnimales(visibles)),
        mimeType:
            'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
      );
      if (lugar != null) {
        avisos.showSnackBar(
          SnackBar(content: Text(TextosAnimales.excelListo(nombre))),
        );
      }
    } on Exception catch (e) {
      debugPrint('Excel: $e');
      avisos.showSnackBar(
        const SnackBar(content: Text(TextosAnimales.excelError)),
      );
    }
  }

  Future<void> _elegirMas() async {
    final f = await elegirOpcion<FiltroAnimales>(
      context,
      titulo: TextosAnimales.mas,
      opciones: [
        for (final f in FiltroAnimales.values)
          if (!f.principal) (f, f.texto),
      ],
      actual: _filtros.filtro,
    );
    if (f != null) _cambiar(_filtros.con(filtro: f));
  }

  Future<void> _elegirLoteFiltro(List<Lote> lotes) async {
    final id = await elegirOpcion<String>(
      context,
      titulo: TextosAnimales.lote.replaceAll(':', ''),
      opciones: [
        ('', TextosAnimales.todosLosLotes),
        for (final l in lotes) (l.id, l.nombre),
      ],
      actual: _filtros.loteId ?? '',
    );
    if (id != null) {
      _cambiar(_filtros.con(loteId: () => id.isEmpty ? null : id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final filas = ref.watch(filasAnimalesProvider);
    if (widget.aviso != null) ref.watch(avisosProvider);
    _empezar();
    if (_filtros.ids == null) _deAviso = null;
    final finca = ref.watch(fincaActivaProvider).value;
    final marcas = ref.watch(marcasProvider).value ?? const <Marca>[];
    final lotes = ref.watch(lotesProvider).value ?? const <Lote>[];
    final computadora = MuuvaMedidas.esComputadora(
      MediaQuery.sizeOf(context).width,
    );

    final cuerpo = switch (filas) {
      AsyncData(:final value) => _Contenido(
        estado: this,
        filas: value,
        visibles: _filtrar(value),
        marcas: marcas,
        lotes: lotes,
        computadora: computadora,
      ),
      AsyncError(:final error) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text('$error', style: MuuvaTexto.cuerpo),
        ),
      ),
      _ => const Center(child: CircularProgressIndicator()),
    };

    return ArmazonMuuva(
      actual: Destino.animales,
      nombreFinca: finca?.nombre ?? 'Mi finca',
      child: cuerpo,
    );
  }
}

/// Lo que se ve, ya con los datos.
class _Contenido extends StatelessWidget {
  const _Contenido({
    required this.estado,
    required this.filas,
    required this.visibles,
    required this.marcas,
    required this.lotes,
    required this.computadora,
  });

  final _AnimalesPantallaState estado;
  final List<FilaAnimalLista> filas;
  final List<FilaAnimalLista> visibles;
  final List<Marca> marcas;
  final List<Lote> lotes;
  final bool computadora;

  @override
  Widget build(BuildContext context) {
    final cuenta = contarPorMarca(filas);
    final total = cuenta.values.fold(0, (a, b) => a + b);
    // La marca con más animales primero (la del dueño de la finca).
    final marcas = [...this.marcas]
      ..sort((a, b) => (cuenta[b.id] ?? 0).compareTo(cuenta[a.id] ?? 0));
    return computadora
        ? _Computadora(
            estado: estado,
            filas: filas,
            visibles: visibles,
            marcas: marcas,
            lotes: lotes,
            cuenta: cuenta,
            total: total,
          )
        : _Celular(
            estado: estado,
            filas: filas,
            visibles: visibles,
            marcas: marcas,
            lotes: lotes,
            cuenta: cuenta,
            total: total,
          );
  }
}

// ---------------------------------------------------------------- celular

class _Celular extends StatelessWidget {
  const _Celular({
    required this.estado,
    required this.filas,
    required this.visibles,
    required this.marcas,
    required this.lotes,
    required this.cuenta,
    required this.total,
  });

  final _AnimalesPantallaState estado;
  final List<FilaAnimalLista> filas;
  final List<FilaAnimalLista> visibles;
  final List<Marca> marcas;
  final List<Lote> lotes;
  final Map<String, int> cuenta;
  final int total;

  @override
  Widget build(BuildContext context) {
    final elegidos = estado._elegidos;
    final filtros = estado._filtros;
    final abajo = MediaQuery.paddingOf(context).bottom;
    const margen = MuuvaMedidas.margenCelular;

    return Stack(
      children: [
        CustomScrollView(
          slivers: [
            SliverSafeArea(
              bottom: false,
              sliver: SliverPadding(
                padding: const EdgeInsets.fromLTRB(margen, 28, margen, 0),
                sliver: SliverList.list(
                  children: [
                    if (elegidos == null)
                      _Encabezado(total: total)
                    else
                      _EncabezadoEligiendo(
                        cuantos: elegidos.length,
                        onCancelar: estado._dejarDeElegir,
                        onTodos: () => estado._elegirTodos(visibles),
                      ),
                    const SizedBox(height: 14),
                    Campo.buscador(
                      pista: TextosAnimales.buscar,
                      controller: estado._buscador,
                      onChanged: (t) =>
                          estado._cambiar(filtros.con(buscado: t)),
                    ),
                    if (marcas.length > 1) ...[
                      const SizedBox(height: 14),
                      _DuenosSegmentado(
                        marcas: marcas,
                        elegida: filtros.marcaId,
                        cuenta: cuenta,
                        total: total,
                        alElegir: (id) =>
                            estado._cambiar(filtros.con(marcaId: () => id)),
                      ),
                    ],
                    const SizedBox(height: 14),
                    _Chips(estado: estado, lotes: lotes),
                    const SizedBox(height: 14),
                    _Resultado(
                      visibles: visibles.length,
                      filtros: filtros,
                      onLimpiar: estado._limpiar,
                      deAviso: estado._deAviso,
                    ),
                  ],
                ),
              ),
            ),
            if (visibles.isEmpty)
              SliverPadding(
                padding: const EdgeInsets.all(margen),
                sliver: SliverToBoxAdapter(
                  child:
                      total == 0 && filtros.filtro != FiltroAnimales.yaNoEstan
                      ? Vacio(
                          frase: TextosAnimales.sinAnimales,
                          boton: TextosAnimales.agregarAnimal,
                          onBoton: () => context.go(Rutas.agregar),
                        )
                      : Vacio(
                          frase: TextosAnimales.nadieConFiltro,
                          boton: TextosAnimales.quitarFiltros,
                          onBoton: estado._limpiar,
                        ),
                ),
              )
            else
              SliverPadding(
                padding: EdgeInsets.fromLTRB(margen, 0, margen, abajo + 110),
                sliver: SliverList.separated(
                  itemCount: visibles.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, i) {
                    final f = visibles[i];
                    return _Fila(
                      fila: f,
                      elegida: elegidos?.contains(f.id),
                      onTap: elegidos == null
                          ? () => context.push(Rutas.fichaDe(f.id))
                          : () => estado._alternar(f.id),
                      onLongPress: elegidos == null
                          ? () => estado._empezarAElegir(f.id)
                          : null,
                    );
                  },
                ),
              ),
          ],
        ),
        if (elegidos != null)
          Positioned(
            left: margen,
            right: margen,
            // `abajo` ya cuenta la barra de abajo (extendBody).
            bottom: abajo + 12,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(MuuvaMedidas.radioBoton),
                boxShadow: MuuvaMedidas.sombraFlotante,
              ),
              child: BotonPrincipal(
                texto: TextosAnimales.moverDeLote,
                icono: LucideIcons.arrowRightLeft,
                onPressed: elegidos.isEmpty ? null : () => estado._mover(filas),
              ),
            ),
          ),
      ],
    );
  }
}

class _Encabezado extends StatelessWidget {
  const _Encabezado({required this.total});

  final int total;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(TextosAnimales.titulo, style: MuuvaTexto.titulo),
              Text(
                TextosAnimales.enTotal(total),
                style: MuuvaTexto.etiqueta.copyWith(
                  color: MuuvaColores.textoSecundario,
                ),
              ),
            ],
          ),
        ),
        BotonPrincipal(
          texto: TextosAnimales.agregar,
          tamano: TamanoBoton.compacto,
          expandido: false,
          onPressed: () => context.go(Rutas.agregar),
        ),
      ],
    );
  }
}

class _EncabezadoEligiendo extends StatelessWidget {
  const _EncabezadoEligiendo({
    required this.cuantos,
    required this.onCancelar,
    required this.onTodos,
  });

  final int cuantos;
  final VoidCallback onCancelar;
  final VoidCallback onTodos;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 16,
      runSpacing: 4,
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          TextosAnimales.elegidos(cuantos),
          style: MuuvaTexto.titulo.copyWith(fontSize: 26),
        ),
        Wrap(
          spacing: 16,
          children: [
            BotonTexto(texto: TextosAnimales.elegirTodos, onPressed: onTodos),
            BotonTexto(texto: TextosAnimales.cancelar, onPressed: onCancelar),
          ],
        ),
      ],
    );
  }
}

/// Dueño en el celular: control segmentado "Todos · EZ · CZ · LZ" y debajo
/// cuántos son.
class _DuenosSegmentado extends StatelessWidget {
  const _DuenosSegmentado({
    required this.marcas,
    required this.elegida,
    required this.cuenta,
    required this.total,
    required this.alElegir,
  });

  final List<Marca> marcas;
  final String? elegida;
  final Map<String, int> cuenta;
  final int total;
  final ValueChanged<String?> alElegir;

  @override
  Widget build(BuildContext context) {
    final marca = marcas.where((m) => m.id == elegida).firstOrNull;
    Widget segmento(String texto, String? id) {
      final activo = id == elegida;
      return Expanded(
        child: Presionable(
          onTap: () => alElegir(id),
          seleccionado: activo,
          child: Container(
            constraints: const BoxConstraints(minHeight: 40),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: activo ? MuuvaColores.superficie : null,
              borderRadius: BorderRadius.circular(10),
              boxShadow: activo
                  ? const [
                      BoxShadow(
                        color: Color(0x1F000000),
                        blurRadius: 3,
                        offset: Offset(0, 1),
                      ),
                    ]
                  : null,
            ),
            child: Text(
              texto,
              style: MuuvaTexto.etiqueta.copyWith(
                fontWeight: FontWeight.w800,
                color: activo ? MuuvaColores.texto : MuuvaColores.etiqueta,
              ),
            ),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: MuuvaColores.borde,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              segmento(TextosAnimales.todos, null),
              for (final m in marcas) segmento(m.sigla, m.id),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Padding(
          padding: const EdgeInsets.only(left: 4),
          child: Text(
            marca == null
                ? TextosAnimales.duenos(total, marcas.length)
                : TextosAnimales.deMarca(marca, cuenta[marca.id] ?? 0),
            style: MuuvaTexto.minimo.copyWith(
              color: MuuvaColores.textoSecundario,
            ),
          ),
        ),
      ],
    );
  }
}

/// Chips de filtro: los cinco principales, "Más ▾" y el lote.
class _Chips extends StatelessWidget {
  const _Chips({required this.estado, required this.lotes, this.todos = false});

  final _AnimalesPantallaState estado;
  final List<Lote> lotes;

  /// En la computadora el lote va en su propia fila.
  final bool todos;

  @override
  Widget build(BuildContext context) {
    final filtros = estado._filtros;
    final elegido = filtros.filtro;
    final lote = lotes.where((l) => l.id == filtros.loteId).firstOrNull;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final f in FiltroAnimales.values)
          if (f.principal)
            ChipMuuva(
              texto: f.texto,
              activo: f == elegido && filtros.ids == null,
              onTap: () => estado._cambiar(filtros.con(filtro: f)),
            ),
        ChipMuuva(
          texto: elegido.principal ? TextosAnimales.mas : elegido.texto,
          activo: !elegido.principal,
          desplegable: true,
          onTap: estado._elegirMas,
        ),
        if (!todos && lotes.isNotEmpty)
          ChipMuuva(
            texto: lote?.nombre ?? TextosAnimales.loteCorto,
            activo: lote != null,
            desplegable: true,
            onTap: () => estado._elegirLoteFiltro(lotes),
          ),
      ],
    );
  }
}

/// "52 animales" cuando hay algo filtrado, o la ayuda para elegir varios.
class _Resultado extends StatelessWidget {
  const _Resultado({
    required this.visibles,
    required this.filtros,
    required this.onLimpiar,
    this.deAviso,
  });

  final int visibles;
  final FiltrosLista filtros;
  final VoidCallback onLimpiar;

  /// Título del aviso de Inicio con que se abrió la lista.
  final String? deAviso;

  @override
  Widget build(BuildContext context) {
    if (deAviso case final titulo?) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Row(
          children: [
            Expanded(
              child: Text(
                TextosAnimales.delAviso(titulo),
                style: MuuvaTexto.etiqueta.copyWith(
                  color: MuuvaColores.textoSecundario,
                ),
              ),
            ),
            BotonTexto(texto: TextosAnimales.verTodos, onPressed: onLimpiar),
          ],
        ),
      );
    }
    final filtrado =
        filtros.filtro != FiltroAnimales.todas ||
        filtros.buscado.trim().isNotEmpty ||
        filtros.marcaId != null ||
        filtros.loteId != null;
    if (!filtrado || visibles == 0) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        TextosAnimales.animales(visibles),
        style: MuuvaTexto.etiqueta.copyWith(
          color: MuuvaColores.textoSecundario,
        ),
      ),
    );
  }
}

class _Fila extends StatelessWidget {
  const _Fila({
    required this.fila,
    required this.onTap,
    this.elegida,
    this.onLongPress,
  });

  final FilaAnimalLista fila;
  final bool? elegida;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final p = fila.pildora;
    return FilaAnimal(
      sigla: fila.sigla,
      numero: fila.animal.numero,
      nombre: fila.nombre,
      detalle: fila.detalle,
      tono: tonoMarcaDe(fila.calculado.categoria),
      estado: p?.texto,
      colorEstado: p == null ? Estado.neutro : estadoDeTono(p.tono),
      onTap: onTap,
      onLongPress: onLongPress,
      elegida: elegida,
    );
  }
}

// ------------------------------------------------------------ computadora

class _Computadora extends StatelessWidget {
  const _Computadora({
    required this.estado,
    required this.filas,
    required this.visibles,
    required this.marcas,
    required this.lotes,
    required this.cuenta,
    required this.total,
  });

  final _AnimalesPantallaState estado;
  final List<FilaAnimalLista> filas;
  final List<FilaAnimalLista> visibles;
  final List<Marca> marcas;
  final List<Lote> lotes;
  final Map<String, int> cuenta;
  final int total;

  @override
  Widget build(BuildContext context) {
    final filtros = estado._filtros;
    final elegidos = estado._elegidos ?? const <String>{};
    final abierta =
        visibles.where((f) => f.id == estado._abierta).firstOrNull ??
        visibles.firstOrNull;
    final marca = marcas.where((m) => m.id == filtros.marcaId).firstOrNull;

    Widget chipsDe<T>(
      String etiqueta,
      List<(T?, String)> opciones,
      T? actual,
      ValueChanged<T?> alElegir, {
      String? despues,
    }) => Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Padding(
          padding: const EdgeInsets.only(right: 4),
          child: Text(
            etiqueta,
            style: MuuvaTexto.etiqueta.copyWith(
              fontWeight: FontWeight.w800,
              color: MuuvaColores.etiqueta,
            ),
          ),
        ),
        for (final (valor, texto) in opciones)
          ChipMuuva(
            texto: texto,
            activo: valor == actual,
            onTap: () => alElegir(valor),
          ),
        if (despues != null)
          Padding(
            padding: const EdgeInsets.only(left: 6),
            child: Text(
              despues,
              style: MuuvaTexto.etiqueta.copyWith(
                color: MuuvaColores.textoSecundario,
              ),
            ),
          ),
      ],
    );

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(32, 28, 32, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              spacing: 16,
              runSpacing: 12,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Wrap(
                  spacing: 14,
                  crossAxisAlignment: WrapCrossAlignment.end,
                  children: [
                    Text(
                      TextosAnimales.titulo,
                      style: MuuvaTexto.titulo.copyWith(fontSize: 34),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Text(
                        TextosAnimales.enTotal(total),
                        style: MuuvaTexto.etiqueta.copyWith(
                          fontSize: 17,
                          color: MuuvaColores.textoSecundario,
                        ),
                      ),
                    ),
                  ],
                ),
                Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  children: [
                    BotonSecundario(
                      texto: TextosAnimales.descargarExcel,
                      icono: LucideIcons.download,
                      tamano: TamanoBoton.compacto,
                      expandido: false,
                      onPressed: visibles.isEmpty
                          ? null
                          : () => estado._descargar(visibles),
                    ),
                    BotonPrincipal(
                      texto: TextosAnimales.agregarAnimal,
                      icono: LucideIcons.plus,
                      tamano: TamanoBoton.compacto,
                      expandido: false,
                      onPressed: () => context.go(Rutas.agregar),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 18),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                SizedBox(
                  width: 340,
                  child: Campo.buscador(
                    pista: TextosAnimales.buscar,
                    controller: estado._buscador,
                    onChanged: (t) => estado._cambiar(filtros.con(buscado: t)),
                  ),
                ),
                _Chips(estado: estado, lotes: lotes, todos: true),
              ],
            ),
            if (marcas.length > 1) ...[
              const SizedBox(height: 12),
              chipsDe<String>(
                TextosAnimales.dueno,
                [
                  (null, TextosAnimales.todos),
                  for (final m in marcas)
                    (m.id, '${m.sigla} · ${m.duenoNombre}'),
                ],
                filtros.marcaId,
                (id) => estado._cambiar(filtros.con(marcaId: () => id)),
                despues: marca == null
                    ? TextosAnimales.duenos(total, marcas.length)
                    : TextosAnimales.deMarca(marca, cuenta[marca.id] ?? 0),
              ),
            ],
            if (lotes.isNotEmpty) ...[
              const SizedBox(height: 12),
              chipsDe<String>(
                TextosAnimales.lote,
                [
                  (null, TextosAnimales.todos),
                  for (final l in lotes) (l.id, l.nombre),
                ],
                filtros.loteId,
                (id) => estado._cambiar(filtros.con(loteId: () => id)),
              ),
            ],
            const SizedBox(height: 18),
            if (estado._deAviso != null)
              _Resultado(
                visibles: visibles.length,
                filtros: filtros,
                onLimpiar: estado._limpiar,
                deAviso: estado._deAviso,
              ),
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _Tabla(
                      estado: estado,
                      filas: filas,
                      visibles: visibles,
                      elegidos: elegidos,
                      abierta: abierta?.id,
                      variasMarcas: marcas.length > 1,
                    ),
                  ),
                  if (abierta != null) ...[
                    const SizedBox(width: 18),
                    SizedBox(
                      width: 320,
                      child: PanelAnimal(
                        key: ValueKey(abierta.id),
                        fila: abierta,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Las columnas de la tabla: título y ancho.
const _columnas = <(String, int)>[
  ('Identificación', 101),
  ('Dueño', 80),
  ('Arete', 48),
  ('Nombre', 103),
  ('Tipo', 58),
  ('Edad', 133),
  ('Peso', 61),
  ('Lote', 58),
  ('Seña', 43),
  ('Estado', 125),
];

/// Desde este ancho de tabla se muestra la columna Dueño.
const double _anchoConDueno = 980;

const double _anchoCasilla = 48;

class _Tabla extends StatelessWidget {
  const _Tabla({
    required this.estado,
    required this.filas,
    required this.visibles,
    required this.elegidos,
    required this.abierta,
    required this.variasMarcas,
  });

  final _AnimalesPantallaState estado;
  final List<FilaAnimalLista> filas;
  final List<FilaAnimalLista> visibles;
  final Set<String> elegidos;
  final String? abierta;
  final bool variasMarcas;

  /// La columna Dueño va solo si hay varias marcas y la tabla es ancha; si
  /// no, alcanza la sigla junto al número (como en el boceto).
  List<(String, int)> _cols(double ancho) => [
    for (final c in _columnas)
      if (c.$1 != 'Dueño' || (variasMarcas && ancho >= _anchoConDueno)) c,
  ];

  @override
  Widget build(BuildContext context) {
    final todos =
        visibles.isNotEmpty && visibles.every((f) => elegidos.contains(f.id));

    return Container(
      decoration: BoxDecoration(
        color: MuuvaColores.superficie,
        borderRadius: BorderRadius.circular(20),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (elegidos.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 4, 8, 8),
              child: Wrap(
                spacing: 12,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    TextosAnimales.elegidos(elegidos.length),
                    style: MuuvaTexto.tarjetaTitulo,
                  ),
                  BotonPrincipal(
                    texto: TextosAnimales.moverDeLote,
                    icono: LucideIcons.arrowRightLeft,
                    tamano: TamanoBoton.compacto,
                    expandido: false,
                    onPressed: () => estado._mover(filas),
                  ),
                  BotonTexto(
                    texto: TextosAnimales.cancelar,
                    onPressed: estado._dejarDeElegir,
                  ),
                ],
              ),
            ),
          Expanded(
            child: LayoutBuilder(
              builder: (context, c) {
                final cols = _cols(c.maxWidth);
                final minimo =
                    _anchoCasilla +
                    MediaQuery.textScalerOf(context)
                        .scale(cols.fold(0, (a, c) => a + c.$2));
                final ancho = math.max(c.maxWidth, minimo);
                final tabla = SizedBox(
                  width: ancho,
                  child: Column(
                    children: [
                      _FilaTabla.encabezado(
                        cols: cols,
                        elegida: todos,
                        alElegir: visibles.isEmpty
                            ? null
                            : todos
                            ? estado._dejarDeElegir
                            : () => estado._elegirTodos(visibles),
                      ),
                      Expanded(
                        child: visibles.isEmpty
                            ? const Center(
                                child: Text(
                                  TextosAnimales.nadieConFiltro,
                                  style: MuuvaTexto.cuerpo,
                                ),
                              )
                            : ListView.builder(
                                itemCount: visibles.length,
                                itemExtent: 52,
                                itemBuilder: (context, i) {
                                  final f = visibles[i];
                                  return _FilaTabla(
                                    fila: f,
                                    cols: cols,
                                    abierta: f.id == abierta,
                                    elegida: elegidos.contains(f.id),
                                    onTap: () => estado._abrir(f.id),
                                    onDobleTap: () =>
                                        context.push(Rutas.fichaDe(f.id)),
                                    alElegir: () => estado._alternar(f.id),
                                  );
                                },
                              ),
                      ),
                    ],
                  ),
                );
                if (ancho <= c.maxWidth) return tabla;
                return SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: tabla,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _FilaTabla extends StatelessWidget {
  const _FilaTabla({
    required FilaAnimalLista this.fila,
    required this.cols,
    required this.abierta,
    required this.elegida,
    required VoidCallback this.onTap,
    required this.onDobleTap,
    required this.alElegir,
  });

  const _FilaTabla.encabezado({
    required this.cols,
    required this.elegida,
    required this.alElegir,
  }) : fila = null,
       abierta = false,
       onTap = null,
       onDobleTap = null;

  final FilaAnimalLista? fila;
  final List<(String, int)> cols;
  final bool abierta;
  final bool elegida;
  final VoidCallback? onTap;
  final VoidCallback? onDobleTap;
  final VoidCallback? alElegir;

  @override
  Widget build(BuildContext context) {
    final f = fila;
    final casilla = SizedBox(
      width: _anchoCasilla,
      child: Checkbox(
        value: elegida,
        onChanged: alElegir == null ? null : (_) => alElegir!(),
        activeColor: MuuvaColores.primario,
      ),
    );
    if (f == null) {
      return SizedBox(
        height: 46,
        child: Row(
          children: [
            casilla,
            for (final (titulo, partes) in cols)
              _Celda(
                partes: partes,
                child: Text(
                  titulo,
                  style: MuuvaTexto.detalle.copyWith(
                    fontWeight: FontWeight.w800,
                    color: MuuvaColores.textoSecundario,
                  ),
                ),
              ),
          ],
        ),
      );
    }

    final a = f.calculado;
    final p = f.pildora;
    const normal = TextStyle(fontSize: 16, color: MuuvaColores.texto);
    Widget texto(String t, {TextStyle estilo = normal}) =>
        Text(t, style: estilo, maxLines: 1, overflow: TextOverflow.ellipsis);

    final celdas = <String, Widget>{
      'Identificación': Row(
        children: [
          Flexible(
            child: Text(
              f.numeroTexto,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: normal.copyWith(fontSize: 17, fontWeight: FontWeight.w800),
            ),
          ),
          const SizedBox(width: 6),
          if (f.sigla.isNotEmpty)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: tonoMarcaDe(a.categoria).fondo,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                f.sigla,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: tonoMarcaDe(a.categoria).tinta,
                ),
              ),
            ),
        ],
      ),
      'Dueño': texto(f.marca?.duenoNombre ?? ''),
      'Arete': texto(
        f.animal.arete ?? '',
        estilo: normal.copyWith(color: MuuvaColores.textoSecundario),
      ),
      'Nombre': texto(
        f.nombre,
        estilo: normal.copyWith(fontWeight: FontWeight.w800),
      ),
      'Tipo': texto(f.tipo),
      'Edad': texto(a.edad.texto(f.animal.sexo)),
      'Peso': texto(f.peso),
      'Lote': texto(f.lote?.nombre ?? ''),
      'Seña': texto(f.sena),
      'Estado': p == null
          ? const SizedBox.shrink()
          : Align(
              alignment: Alignment.centerLeft,
              child: Pildora(texto: p.texto, estado: estadoDeTono(p.tono)),
            ),
    };

    return Material(
      color: abierta ? MuuvaColores.seleccionFondo : Colors.transparent,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        onDoubleTap: onDobleTap,
        child: Container(
          decoration: const BoxDecoration(
            border: Border(top: BorderSide(color: MuuvaColores.separador)),
          ),
          child: Row(
            children: [
              casilla,
              for (final (titulo, partes) in cols)
                _Celda(partes: partes, child: celdas[titulo]!),
            ],
          ),
        ),
      ),
    );
  }
}

class _Celda extends StatelessWidget {
  const _Celda({required this.partes, required this.child});

  final int partes;
  final Widget child;

  @override
  Widget build(BuildContext context) => Expanded(
    flex: partes,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 5),
      child: Align(alignment: Alignment.centerLeft, child: child),
    ),
  );
}
