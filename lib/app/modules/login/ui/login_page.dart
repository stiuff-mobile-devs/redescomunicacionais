import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import 'package:redescomunicacionais/app/modules/login/controller/login_controller.dart';
import 'package:redescomunicacionais/app/modules/utils/responsive_utils.dart';
import 'package:redescomunicacionais/app/modules/utils/theme/color_pallete.dart';
import 'package:redescomunicacionais/app/modules/utils/translations/locale_keys.dart';
import 'package:redescomunicacionais/app/modules/utils/widgets/adaptive_grid.dart';
import 'package:redescomunicacionais/app/modules/utils/widgets/adaptive_two_pane.dart';
import 'package:redescomunicacionais/app/modules/utils/widgets/max_width_box.dart';

class LoginPage extends GetView<LoginController> {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration:
            BoxDecoration(gradient: AppColors.darkBlueToBlackGradient()),
        child: SafeArea(
          child: LayoutBuilder(
            // Ocupa a altura toda e só rola se não couber (celular deitado)
            builder: (context, constraints) => SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const SizedBox.shrink(),
                    AdaptiveTwoPane(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 24, vertical: 16),
                      spacing: 48,
                      sideAlignment: CrossAxisAlignment.center,
                      start: _buildBrand(context),
                      end: _buildLoginButtons(),
                    ),
                    _buildVersion(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Nome do app e logo
  Widget _buildBrand(BuildContext context) {
    final double logoSize =
        (MediaQuery.sizeOf(context).shortestSide * 0.4).clamp(120.0, 220.0);

    return Column(
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            // Lado a lado sobra menos largura: nome em duas linhas
            ResponsiveUtils.isLandscape(context)
                ? LocaleKeys.appNameMultiline.tr
                : LocaleKeys.appNameFull.tr,
            style: const TextStyle(
              fontSize: 32,
              color: Colors.white,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
              height: 1.2,
            ),
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: 32),
        SvgPicture.asset(
          'assets/RCLLogo.svg',
          width: logoSize,
          height: logoSize,
          colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
        ),
      ],
    );
  }

  Widget _buildVersion() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Obx(
        () => Text(
          LocaleKeys.versionLabel
              .trParams({'version': controller.appVersion.value}),
          style: TextStyle(
            fontSize: 12,
            color: Colors.white.withValues(alpha: 0.8),
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  // Botões de login em grade 2x2
  Widget _buildLoginButtons() {
    return MaxWidthBox(
      maxWidth: 420,
      child: AdaptiveGrid(
        minItemWidth: 200,
        minColumns: 2,
        spacing: 10,
        itemHeight: (_) => 120,
        children: [
          _buildLoginCardButton(
            label: LocaleKeys.loginWithGoogle.tr,
            iconData: FontAwesomeIcons.google,
            iconColor: const Color(0xFFEA4335),
            onPressed: controller.loginGoogle,
          ),
          _buildLoginCardButton(
            label: LocaleKeys.loginWithMicrosoft.tr,
            iconData: FontAwesomeIcons.microsoft,
            iconColor: const Color(0xFF00A4EF),
            onPressed: controller.loginMicrosoft,
          ),
          _buildLoginCardButton(
            label: LocaleKeys.loginWithApple.tr,
            iconData: FontAwesomeIcons.apple,
            iconColor: Colors.black,
            onPressed: controller.loginApple,
          ),
          _buildLoginCardButton(
            label: LocaleKeys.loginAnonymously.tr,
            iconData: FontAwesomeIcons.userSecret,
            iconColor: Colors.black,
            onPressed: controller.loginAnonymous,
          ),
        ],
      ),
    );
  }

  Widget _buildLoginCardButton({
    required String label,
    required FaIconData iconData,
    required Color iconColor,
    required VoidCallback onPressed,
  }) {
    return Material(
      color: Colors.white.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(20.0),
      child: InkWell(
        borderRadius: BorderRadius.circular(20.0),
        onTap: onPressed,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20.0),
            border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
          ),
          padding: const EdgeInsets.all(10),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: FaIcon(iconData, size: 16, color: iconColor),
              ),
              const SizedBox(height: 8),
              // Flexible: fonte grande do aparelho não estoura o botão
              Flexible(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 12.5,
                    height: 1.2,
                    letterSpacing: 0.1,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
