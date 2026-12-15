import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:redescomunicacionais/app/modules/dtn/transport/controller/dtn_panel_controller.dart';
import 'package:redescomunicacionais/app/modules/dtn/transport/dtn_activity.dart';
import 'package:redescomunicacionais/app/modules/dtn/transport/ui/dtn_intro.dart';
import 'package:redescomunicacionais/app/modules/utils/app_bar/app_bars.dart';
import 'package:redescomunicacionais/app/modules/utils/app_bar/app_tones.dart';
import 'package:redescomunicacionais/app/modules/utils/translations/app_translations.dart';
import 'package:redescomunicacionais/app/modules/utils/translations/locale_keys.dart';
import 'package:redescomunicacionais/app/modules/utils/widgets/adaptive_grid.dart';
import 'package:redescomunicacionais/app/modules/utils/widgets/adaptive_two_pane.dart';

// Painel da troca entre aparelhos (DTN) para o usuário comum: situação,
// números do dia, transferências em andamento e linha do tempo em linguagem
// simples. O log bruto fica em "Detalhes técnicos".
class DtnPanelPage extends GetView<DtnPanelController> {
  const DtnPanelPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBars.build(
        title: LocaleKeys.dtnPanelTitle.tr,
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline_rounded),
            tooltip: LocaleKeys.dtnHowItWorks.tr,
            onPressed: DtnConsoleIntro.showHowItWorks,
          ),
          IconButton(
            icon: const Icon(Icons.terminal_rounded),
            tooltip: LocaleKeys.dtnTechnicalDetails.tr,
            onPressed: controller.openTechnicalDetails,
          ),
        ],
      ),
      body: SafeArea(
        child: AdaptiveTwoPane(
          independentScroll: true,
          padding: const EdgeInsets.all(16),
          spacing: 20,
          start: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const _StatusCard(),
              const SizedBox(height: 16),
              _SectionTitle(LocaleKeys.dtnToday.tr),
              const SizedBox(height: 8),
              const _TodayStats(),
              const _Transfers(),
            ],
          ),
          end: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _SectionTitle(LocaleKeys.dtnActivityTitle.tr),
              const SizedBox(height: 8),
              _buildTimeline(theme),
            ],
          ),
        ),
      ),
    );
  }

  // Linha do tempo dos acontecimentos
  Widget _buildTimeline(ThemeData theme) {
    return Obx(() {
      final events = controller.activity.events;
      if (events.isEmpty) {
        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHighest
                .withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Text(
            LocaleKeys.dtnActivityEmpty.tr,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: theme.colorScheme.onSurfaceVariant,
              height: 1.4,
            ),
          ),
        );
      }
      return Column(
        children: events.map((e) => _EventTile(event: e)).toList(),
      );
    });
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text(
      text,
      style: TextStyle(
        color: theme.colorScheme.onSurface,
        fontSize: 17,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}

// Situação da troca: radar animado, frase simples e botão ligar/desligar
class _StatusCard extends GetView<DtnPanelController> {
  const _StatusCard();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Obx(() {
      final bool supported = controller.supported;
      final bool running = controller.activity.running.value;
      final int connected = controller.nearby.connectedEndpoints.length;
      final bool busy = controller.toggling.value;

      final String title;
      final String hint;
      final AppTone tone;
      if (!supported) {
        title = LocaleKeys.dtnNotSupported.tr;
        hint = '';
        tone = AppTone.warning;
      } else if (!running) {
        title = LocaleKeys.dtnStatusOff.tr;
        hint = LocaleKeys.dtnStatusOffHint.tr;
        tone = AppTone.deleted;
      } else if (connected == 0) {
        title = LocaleKeys.dtnStatusSearching.tr;
        hint = LocaleKeys.dtnStatusOnHint.tr;
        tone = AppTone.info;
      } else {
        title = LocaleKeys.dtnStatusConnected.trParams({'count': '$connected'});
        hint = LocaleKeys.dtnStatusOnHint.tr;
        tone = AppTone.success;
      }

      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: tone.color.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: tone.color.withValues(alpha: 0.40)),
        ),
        child: Column(
          children: [
            _Radar(active: supported && running, color: tone.color),
            const SizedBox(height: 14),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: theme.colorScheme.onSurface,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            if (hint.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                hint,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: theme.colorScheme.onSurfaceVariant,
                  height: 1.35,
                ),
              ),
            ],
            if (supported) ...[
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: busy ? null : controller.toggle,
                  style: FilledButton.styleFrom(
                    backgroundColor:
                        running ? AppTone.deleted.color : AppTone.success.color,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  icon: busy
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Icon(running
                          ? Icons.stop_circle_outlined
                          : Icons.play_circle_outline_rounded),
                  label: Text(running
                      ? LocaleKeys.dtnTurnOff.tr
                      : LocaleKeys.dtnTurnOn.tr),
                ),
              ),
            ],
          ],
        ),
      );
    });
  }
}

// Ícone com ondas que se espalham enquanto a troca está ligada
class _Radar extends StatefulWidget {
  const _Radar({required this.active, required this.color});

  final bool active;
  final Color color;

  @override
  State<_Radar> createState() => _RadarState();
}

class _RadarState extends State<_Radar> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 2),
  );

  @override
  void initState() {
    super.initState();
    _sync();
  }

  @override
  void didUpdateWidget(covariant _Radar oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  void _sync() {
    if (widget.active && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!widget.active && _controller.isAnimating) {
      _controller.stop();
      _controller.value = 0;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const double size = 96;

    return SizedBox(
      width: size,
      height: size,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return Stack(
            alignment: Alignment.center,
            children: [
              if (widget.active)
                for (final double offset in const [0.0, 0.5])
                  _wave(((_controller.value + offset) % 1.0), size),
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: widget.color.withValues(alpha: 0.18),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  widget.active
                      ? Icons.wifi_tethering_rounded
                      : Icons.portable_wifi_off_rounded,
                  color: widget.color,
                  size: 28,
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _wave(double t, double size) {
    final double diameter = 52 + (size - 52) * t;
    return Container(
      width: diameter,
      height: diameter,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: widget.color.withValues(alpha: (1 - t) * 0.6),
          width: 2,
        ),
      ),
    );
  }
}

// Números do dia
class _TodayStats extends GetView<DtnPanelController> {
  const _TodayStats();

  @override
  Widget build(BuildContext context) {
    final activity = controller.activity;

    return Obx(() => AdaptiveGrid(
          minItemWidth: 260,
          minColumns: 2,
          spacing: 10,
          itemHeight: (_) => 76,
          children: [
            _StatTile(
              icon: Icons.download_rounded,
              label: LocaleKeys.dtnStatReceived.tr,
              value: activity.received.value,
              tone: AppTone.success,
            ),
            _StatTile(
              icon: Icons.upload_rounded,
              label: LocaleKeys.dtnStatSent.tr,
              value: activity.sent.value,
              tone: AppTone.info,
            ),
            _StatTile(
              icon: Icons.smartphone_rounded,
              label: LocaleKeys.dtnStatDevices.tr,
              value: activity.devicesFound.value,
              tone: AppTone.brand,
            ),
            _StatTile(
              icon: Icons.hourglass_bottom_rounded,
              label: LocaleKeys.dtnStatRelayed.tr,
              value: activity.relayed.value,
              tone: AppTone.warning,
            ),
          ],
        ));
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.tone,
  });

  final IconData icon;
  final String label;
  final int value;
  final AppTone tone;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: tone.color.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          Icon(icon, color: tone.color),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$value',
                  style: TextStyle(
                    color: theme.colorScheme.onSurface,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Notícias chegando ou saindo agora, com barra de progresso
class _Transfers extends GetView<DtnPanelController> {
  const _Transfers();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Obx(() {
      final transfers = controller.activity.transfers.values.toList();
      if (transfers.isEmpty) return const SizedBox.shrink();

      return Padding(
        padding: const EdgeInsets.only(top: 12),
        child: Column(
          children: transfers.map((t) {
            final double? progress = t.progress;
            final String percent =
                progress == null ? '…' : '${(progress * 100).round()}';
            final String? title = t.newsTitle;
            final String text = t.incoming
                ? LocaleKeys.dtnTransferIncoming.trParams({'percent': percent})
                : (title != null && title.isNotEmpty)
                    ? LocaleKeys.dtnTransferOutgoing
                        .trParams({'title': title, 'percent': percent})
                    : LocaleKeys.dtnTransferOutgoingUntitled
                        .trParams({'percent': percent});
            final Color color =
                t.incoming ? AppTone.success.color : AppTone.info.color;

            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    text,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: theme.colorScheme.onSurface),
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 6,
                      color: color,
                      backgroundColor: color.withValues(alpha: 0.15),
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      );
    });
  }
}

// Um acontecimento da linha do tempo
class _EventTile extends GetView<DtnPanelController> {
  const _EventTile({required this.event});

  final DtnEvent event;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final Color color = controller.toneFor(event).color;
    final bool tappable = event.opensNews;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: tappable ? () => controller.openNews(event) : null,
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: color.withValues(alpha: 0.30)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(controller.iconFor(event), color: color, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        controller.describe(event),
                        style: TextStyle(
                          color: theme.colorScheme.onSurface,
                          height: 1.35,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        AppTranslation.formatTime(event.time),
                        style: TextStyle(
                          color: theme.colorScheme.onSurfaceVariant,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                if (tappable)
                  Icon(Icons.chevron_right_rounded,
                      color: theme.colorScheme.onSurfaceVariant),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
