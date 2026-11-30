import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:redescomunicacionais/app/modules/utils/popups/app_popups.dart';
import 'package:redescomunicacionais/app/modules/utils/translations/locale_keys.dart';
import 'package:redescomunicacionais/app/routes/app_routes.dart';

// Explicação em linguagem simples da troca entre aparelhos (DTN).
// - open(): aviso antes de abrir o painel (menu lateral);
// - showHowItWorks(): a mesma explicação, aberta pelo painel ("Como funciona").
class DtnConsoleIntro {
  DtnConsoleIntro._();

  static Widget _topics() => Column(
        children: [
          _Topic(
            icon: Icons.share_rounded,
            color: Colors.lightBlue,
            text: LocaleKeys.dtnConsoleIntroShare.tr,
          ),
          const SizedBox(height: 12),
          _Topic(
            icon: Icons.radar_rounded,
            color: Colors.green,
            text: LocaleKeys.dtnConsoleIntroRadar.tr,
          ),
          const SizedBox(height: 12),
          _Topic(
            icon: Icons.science_outlined,
            color: Colors.amber.shade700,
            text: LocaleKeys.dtnConsoleIntroSafe.tr,
          ),
        ],
      );

  static Future<void> open() async {
    final bool? openPanel = await AppPopups.sheet<bool>(
      title: LocaleKeys.dtnConsoleIntroTitle.tr,
      message: LocaleKeys.dtnConsoleIntroMessage.tr,
      icon: Icons.hub_rounded,
      child: _topics(),
      actions: (ctx) => [
        AppSheetButton.primary(
          label: LocaleKeys.openConsole.tr,
          onPressed: () => Navigator.of(ctx).pop(true),
        ),
        AppSheetButton.secondary(
          label: LocaleKeys.notNow.tr,
          onPressed: () => Navigator.of(ctx).pop(false),
        ),
      ],
    );

    if (openPanel == true) {
      Get.toNamed(Routes.DTN_PANEL);
    }
  }

  static Future<void> showHowItWorks() async {
    await AppPopups.sheet<void>(
      title: LocaleKeys.dtnConsoleIntroTitle.tr,
      message: LocaleKeys.dtnConsoleIntroMessage.tr,
      icon: Icons.hub_rounded,
      child: _topics(),
      actions: (ctx) => [
        AppSheetButton.primary(
          label: LocaleKeys.gotIt.tr,
          onPressed: () => Navigator.of(ctx).pop(),
        ),
      ],
    );
  }
}

// Um tópico do aviso: ícone colorido num círculo + texto
class _Topic extends StatelessWidget {
  const _Topic({required this.icon, required this.color, required this.text});

  final IconData icon;
  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.16),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: scheme.onSurface,
                fontSize: 14,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
