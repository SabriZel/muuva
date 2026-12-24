import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/marca/muuva_colores.dart';
import '../../core/marca/muuva_medidas.dart';
import '../../core/marca/muuva_texto.dart';
import '../../core/rutas/rutas.dart';
import '../../core/widgets/widgets.dart';
import '../../data/local/base_local.dart' show EntradaCola;
import '../../data/proveedores.dart';
import '../../data/sync/sincronizacion.dart';
import '../../domain/domain.dart';
import '../ajustes/comun_ajustes.dart' show guardarConAviso;
import 'comun_guardado.dart';

/// "Lo guardado": el estado de guardado en grande, "Subir ahora", la opción
/// de fotos solo con wifi y lo que el servidor no aceptó.
class GuardadoPantalla extends ConsumerWidget {
  const GuardadoPantalla({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final finca = ref.watch(fincaActivaProvider).value;
    final hayServidor = ref.watch(servidorSyncProvider) != null;
    final estado = guardadoDeLaApp(ref.watch(estadoDeGuardadoProvider));
    final sync = ref.watch(sincronizacionProvider);
    final cola = ref.watch(colaProvider).value ?? (porSubir: 0, conError: 0);
    final fotos = ref.watch(fotosPorSubirProvider).value ?? 0;
    final soloWifi = ref.watch(soloWifiFotosProvider).value ?? false;
    final rechazadas = ref.watch(rechazadasProvider).value ?? const [];
    final hoy = ref.watch(hoyProvider);
    final computadora = MuuvaMedidas.esComputadora(
      MediaQuery.sizeOf(context).width,
    );
    final margen = computadora
        ? MuuvaMedidas.margenComputadora
        : MuuvaMedidas.margenCelular;

    final pendientes = [
      if (cola.porSubir > 0) TextosGuardado.porSubir(cola.porSubir),
      if (fotos > 0) TextosGuardado.fotosPorSubir(fotos),
    ];
    final ultimaVez = sync.ultimaVez;

    return ArmazonMuuva(
      actual: Destino.inicio,
      nombreFinca: finca?.nombre ?? 'Mi finca',
      conFranja: false,
      child: SafeArea(
        bottom: false,
        child: Align(
          alignment: Alignment.topLeft,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: ListView(
              padding: EdgeInsets.fromLTRB(
                margen,
                computadora ? 20 : 12,
                margen,
                120,
              ),
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: Transform.translate(
                    offset: const Offset(-8, 0),
                    child: BotonVolver(
                      anterior: TextosGuardado.volver,
                      onPressed: () => context.canPop()
                          ? context.pop()
                          : context.go(Rutas.ajustes),
                    ),
                  ),
                ),
                const SizedBox(height: MuuvaMedidas.e8),
                const Text(TextosGuardado.titulo, style: MuuvaTexto.titulo),
                const SizedBox(height: MuuvaMedidas.e16),
                EstadoGuardado(estado: estado, caja: true, conVer: false),
                const SizedBox(height: MuuvaMedidas.e12),
                if (!hayServidor)
                  Text(
                    TextosGuardado.sinServidor,
                    style: MuuvaTexto.cuerpo.copyWith(
                      color: MuuvaColores.textoSecundario,
                    ),
                  )
                else ...[
                  Text(
                    pendientes.isEmpty
                        ? TextosGuardado.nadaPorSubir
                        : pendientes.join(' · '),
                    style: MuuvaTexto.cuerpo,
                  ),
                  if (ultimaVez != null) ...[
                    const SizedBox(height: MuuvaMedidas.e4),
                    Text(
                      TextosGuardado.ultimaVez(_cuando(ultimaVez, hoy)),
                      style: MuuvaTexto.detalle.copyWith(
                        color: MuuvaColores.textoSecundario,
                      ),
                    ),
                  ],
                  const SizedBox(height: MuuvaMedidas.e16),
                  BotonPrincipal(
                    texto: TextosGuardado.subirAhora,
                    cargando: sync.trabajando,
                    onPressed: ref
                        .read(sincronizacionProvider.notifier)
                        .subirAhora,
                  ),
                ],
                const SizedBox(height: MuuvaMedidas.e24),
                _SoloWifi(valor: soloWifi),
                if (rechazadas.isNotEmpty) ...[
                  const SizedBox(height: MuuvaMedidas.e24),
                  const Text(
                    TextosGuardado.noSeSubieron,
                    style: MuuvaTexto.subtitulo,
                  ),
                  const SizedBox(height: MuuvaMedidas.e4),
                  Text(
                    TextosGuardado.noSeSubieronDetalle,
                    style: MuuvaTexto.detalle.copyWith(
                      color: MuuvaColores.textoSecundario,
                    ),
                  ),
                  const SizedBox(height: MuuvaMedidas.e12),
                  for (final r in rechazadas)
                    Padding(
                      padding: const EdgeInsets.only(bottom: MuuvaMedidas.e8),
                      child: _Rechazada(entrada: r, hoy: hoy),
                    ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  static String _cuando(DateTime momento, DateTime hoy) {
    final local = momento.toLocal();
    final hora = '${local.hour}:${local.minute.toString().padLeft(2, '0')}';
    return soloDia(local) == hoy
        ? 'hoy a las $hora'
        : '${fechaCorta(local, hoy: hoy)}, $hora';
  }
}

class _SoloWifi extends ConsumerWidget {
  const _SoloWifi({required this.valor});

  final bool valor;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
      decoration: BoxDecoration(
        color: MuuvaColores.superficie,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  TextosGuardado.soloWifi,
                  style: MuuvaTexto.tarjetaTitulo,
                ),
                const SizedBox(height: 2),
                Text(
                  TextosGuardado.soloWifiDetalle,
                  style: MuuvaTexto.detalle.copyWith(
                    color: MuuvaColores.textoSecundario,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: valor,
            activeThumbColor: Colors.white,
            activeTrackColor: MuuvaColores.primario,
            inactiveThumbColor: Colors.white,
            inactiveTrackColor: MuuvaColores.deshabilitado,
            trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
            onChanged: ref.read(sincronizadorProvider).cambiarSoloWifiFotos,
          ),
        ],
      ),
    );
  }
}

class _Rechazada extends ConsumerWidget {
  const _Rechazada({required this.entrada, required this.hoy});

  final EntradaCola entrada;
  final DateTime hoy;

  Future<void> _esElMismo(BuildContext context, WidgetRef ref) async {
    final ok = await guardarConAviso(
      context,
      () => ref.read(sincronizadorProvider).esElMismo(entrada.id),
      listo: TextosGuardado.unidos,
    );
    if (ok) await ref.read(sincronizacionProvider.notifier).subirAhora();
  }

  Future<void> _esOtro(BuildContext context, WidgetRef ref) async {
    final numero = await showDialog<String>(
      context: context,
      builder: (context) => const _NumeroNuevo(),
    );
    if (numero == null || !context.mounted) return;
    final ok = await guardarConAviso(
      context,
      () => ref.read(sincronizadorProvider).esOtro(entrada.id, numero),
      listo: TextosGuardado.cambiado,
    );
    if (ok) await ref.read(sincronizacionProvider.notifier).subirAhora();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repetido = esAnimalRepetido(
      tabla: entrada.tabla,
      operacion: entrada.operacion,
      error: entrada.ultimoError,
    );
    Map<String, Object?> fila;
    try {
      fila = (jsonDecode(entrada.payload) as Map).cast<String, Object?>();
    } on Object {
      fila = const {};
    }
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Estado.problema.fondo,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${queEsLaFila(entrada.tabla, fila)} · '
            '${fechaCorta(soloDia(entrada.creadoEn.toLocal()), hoy: hoy)}',
            style: MuuvaTexto.tarjetaTitulo.copyWith(
              color: Estado.problema.tintaFuerte,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            entrada.ultimoError ?? '',
            style: MuuvaTexto.detalle.copyWith(color: Estado.problema.tinta),
          ),
          if (repetido) ...[
            const SizedBox(height: MuuvaMedidas.e12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                BotonSecundario(
                  texto: TextosGuardado.esElMismo,
                  expandido: false,
                  onPressed: () => _esElMismo(context, ref),
                ),
                BotonSecundario(
                  texto: TextosGuardado.esOtro,
                  expandido: false,
                  onPressed: () => _esOtro(context, ref),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// "Es otro": pide la identificación nueva para el animal que se cargó.
class _NumeroNuevo extends StatefulWidget {
  const _NumeroNuevo();

  @override
  State<_NumeroNuevo> createState() => _NumeroNuevoState();
}

class _NumeroNuevoState extends State<_NumeroNuevo> {
  final _numero = TextEditingController();

  @override
  void dispose() {
    _numero.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text(TextosGuardado.esOtro),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(TextosGuardado.esOtroDetalle),
          const SizedBox(height: MuuvaMedidas.e12),
          Campo(
            etiqueta: TextosGuardado.numeroNuevo,
            controller: _numero,
            autofocus: true,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text(TextosGuardado.cancelar),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, _numero.text),
          child: const Text(TextosGuardado.cambiar),
        ),
      ],
    );
  }
}
