import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:redescomunicacionais/app/modules/dashboard/controller/home_controller.dart';
import 'package:redescomunicacionais/app/modules/login/controller/login_controller.dart';
import 'package:redescomunicacionais/app/modules/dtn/transport/ui/dtn_intro.dart';
import 'package:redescomunicacionais/app/modules/utils/popups/app_popups.dart';
import 'package:redescomunicacionais/app/modules/utils/responsive_utils.dart';
import 'package:redescomunicacionais/app/modules/utils/user/userRoles.dart';
import 'package:redescomunicacionais/app/routes/app_routes.dart';
import 'package:redescomunicacionais/app/modules/utils/theme/color_pallete.dart';
import 'package:redescomunicacionais/app/modules/utils/theme/theme_controller.dart';
import 'package:redescomunicacionais/app/modules/utils/translations/app_translations.dart';
import 'package:redescomunicacionais/app/modules/utils/translations/locale_keys.dart';
import 'package:redescomunicacionais/app/modules/utils/widgets/user_avatar.dart';

// Menu da Home. Os itens são os mesmos nos dois formatos; só muda a moldura:
// - gaveta (aparelho em pé): abre pelo ícone da AppBar e fecha ao navegar
// - fixo (aparelho deitado): painel sempre visível ao lado das notícias
class MenuPage extends GetView<HomeController> {
  final bool isFixed;

  const MenuPage({super.key, this.isFixed = false});

  // Nome do idioma no idioma atual (ex.: "Inglês (EUA)")
  String _localeLabel(Locale locale) =>
      (AppTranslation.localeLabelKeys[locale.toString()] ?? '').tr;

  @override
  Widget build(BuildContext context) {
    return GetBuilder<HomeController>(
      builder: (_) => isFixed ? _buildPanel(context) : _buildDrawer(context),
    );
  }

  // ===== Molduras =====

  Widget _buildDrawer(BuildContext context) {
    final bool isLight = Get.find<ThemeController>().isLight;

    return Drawer(
      child: Container(
        decoration: isLight
            ? BoxDecoration(color: Theme.of(context).scaffoldBackgroundColor)
            : BoxDecoration(gradient: AppColors.darkBlueToBlackGradient()),
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(child: _buildProfile(context, avatarRadius: 30)),
            ..._buildItems(context),
          ],
        ),
      ),
    );
  }

  Widget _buildPanel(BuildContext context) {
    final theme = Theme.of(context);
    final bool isLight = Get.find<ThemeController>().isLight;
    final Color divider =
        isLight ? Colors.grey.shade300 : Colors.white.withValues(alpha: 0.2);

    return Container(
      width: ResponsiveUtils.menuWidth(context),
      decoration: BoxDecoration(
        color: isLight
            ? theme.scaffoldBackgroundColor
            : Colors.black.withValues(alpha: 0.3),
        border: Border(right: BorderSide(color: divider)),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: ListView(
          primary: false,
          padding: const EdgeInsets.only(bottom: 16),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 12, 12),
              child: _buildProfile(context, avatarRadius: 24),
            ),
            Divider(height: 1, color: divider),
            const SizedBox(height: 8),
            ..._buildItems(context),
          ],
        ),
      ),
    );
  }

  // ===== Conteúdo (igual nos dois formatos) =====

  // Foto, nome e e-mail. Abre o perfil (convidado não tem perfil)
  Widget _buildProfile(BuildContext context, {required double avatarRadius}) {
    final scheme = Theme.of(context).colorScheme;

    return InkWell(
      onTap: controller.isAnonymousUser
          ? null
          : _closing(() => Get.toNamed(Routes.USER)),
      borderRadius: BorderRadius.circular(12),
      child: Row(
        children: [
          UserAvatar(url: _profileImageUrl, radius: avatarRadius),
          SizedBox(width: isFixed ? 12 : 16),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _profileName,
                  style: TextStyle(
                    fontSize: 13.0,
                    color: scheme.onSurface,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Montserrat',
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  _profileEmail,
                  style: TextStyle(
                    fontSize: 10.0,
                    color: scheme.onSurfaceVariant,
                    fontStyle: FontStyle.italic,
                    fontFamily: 'Montserrat',
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          if (!controller.isAnonymousUser)
            Icon(Icons.chevron_right, color: scheme.onSurfaceVariant),
        ],
      ),
    );
  }

  // Lista única de itens: um item novo aparece nos dois formatos
  List<Widget> _buildItems(BuildContext context) {
    final String? role = controller.user.role;
    final bool isAdmin = role == UserRoles.admin;
    final bool isGuest = controller.isAnonymousUser;

    return [
      // Admin só com internet (a tela lista e altera usuários na nuvem)
      if (isAdmin)
        _onlineOnly(() => _buildTile(
              context,
              icon: Icons.person_outline,
              title: LocaleKeys.admin.tr,
              onTap: _closing(() => Get.toNamed(Routes.ADMIN)),
            )),

      if (isAdmin || role == UserRoles.editor)
        _buildTile(
          context,
          icon: Icons.newspaper,
          title: LocaleKeys.newsCenter.tr,
          onTap: _closing(() => Get.toNamed(Routes.NEWSCENTER)),
        ),

      // Central de comunicação só com internet
      if (!isGuest)
        _onlineOnly(() => _buildTile(
              context,
              icon: Icons.chat_bubble_outline,
              title: LocaleKeys.communicationCenter.tr,
              onTap: _closing(
                  () => Get.toNamed(Routes.CENTRAL_DE_COMUNICACAO)),
            )),

      // Tema e idioma não fecham a gaveta: o resultado aparece na hora
      _buildTile(
        context,
        icon: Icons.palette_outlined,
        title: LocaleKeys.theme.tr,
        onTap: _showThemeSelector,
      ),

      _buildTile(
        context,
        icon: Icons.wifi,
        title: LocaleKeys.connections.tr,
        onTap: _closing(() => Get.toNamed(Routes.CONNECTIONS)),
      ),

      // Troca entre aparelhos (ferramenta de testes; explica antes de abrir)
      _buildTile(
        context,
        icon: Icons.hub_outlined,
        title: LocaleKeys.dtnConsoleMenu.tr,
        onTap: _closing(DtnConsoleIntro.open),
      ),

      _buildTile(
        context,
        icon: Icons.info_outline,
        title: LocaleKeys.about.tr,
        onTap: _closing(_showAboutDialog),
      ),

      _buildTile(
        context,
        icon: Icons.language,
        title: LocaleKeys.language.tr,
        subtitle: _localeLabel(AppTranslation.currentLocale),
        onTap: _showLanguageDialog,
      ),

      _buildTile(
        context,
        icon: isGuest ? Icons.login : Icons.exit_to_app,
        title: isGuest ? LocaleKeys.login.tr : LocaleKeys.logout.tr,
        onTap: _closing(() => isGuest
            ? Get.toNamed(Routes.LOGIN)
            : LoginController().logout()),
      ),
    ];
  }

  Widget _buildTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    String? subtitle,
  }) {
    final scheme = Theme.of(context).colorScheme;

    return ListTile(
      leading: Icon(icon, color: scheme.onSurface),
      title: Text(title, style: TextStyle(color: scheme.onSurface)),
      subtitle: subtitle == null
          ? null
          : Text(subtitle, style: TextStyle(color: scheme.onSurfaceVariant)),
      onTap: onTap,
    );
  }

  // Fecha a gaveta antes da ação (o menu fixo não tem o que fechar)
  VoidCallback _closing(void Function() action) => () {
        if (!isFixed) Get.back();
        action();
      };

  // Itens que dependem da nuvem: somem do menu sem internet e voltam sozinhos
  Widget _onlineOnly(Widget Function() builder) {
    return Obx(() => controller.connectionsController.isInternetConnected.value
        ? builder()
        : const SizedBox.shrink());
  }

  // ===== Folhas de opções =====

  Future<void> _showThemeSelector() async {
    final themeController = Get.find<ThemeController>();

    final bool? isLight = await AppPopups.choose<bool>(
      title: LocaleKeys.chooseTheme.tr,
      icon: Icons.palette_outlined,
      selected: themeController.isLight,
      options: [
        PopupOption(
          value: false,
          label: LocaleKeys.themeClassic.tr,
          description: LocaleKeys.themeClassicDescription.tr,
          icon: Icons.dark_mode_outlined,
        ),
        PopupOption(
          value: true,
          label: LocaleKeys.themeLight.tr,
          description: LocaleKeys.themeLightDescription.tr,
          icon: Icons.light_mode_outlined,
        ),
      ],
    );

    if (isLight == null) return;
    isLight ? themeController.setWhiteTheme() : themeController.setClassicTheme();
  }

  Future<void> _showAboutDialog() async {
    final String? choice = await AppPopups.choose<String>(
      title: LocaleKeys.about.tr,
      message: LocaleKeys.versionLabel
          .trParams({'version': controller.appVersion.value}),
      icon: Icons.info_outline_rounded,
      options: [
        PopupOption(
          value: 'about',
          label: LocaleKeys.whoWeAre.tr,
          icon: Icons.groups_outlined,
        ),
        PopupOption(
          value: 'guide',
          label: LocaleKeys.userGuide.tr,
          icon: Icons.menu_book_outlined,
        ),
        PopupOption(
          value: 'faq',
          label: LocaleKeys.faq.tr,
          icon: Icons.help_outline_rounded,
        ),
      ],
    );

    switch (choice) {
      case 'about':
        controller.goAboutUs();
      case 'guide':
        controller.goUserGuide();
      case 'faq':
        controller.goFAQ();
    }
  }

  Future<void> _showLanguageDialog() async {
    final Locale? locale = await AppPopups.choose<Locale>(
      title: LocaleKeys.language.tr,
      icon: Icons.language_rounded,
      selected: AppTranslation.currentLocale,
      options: AppTranslation.supportedLocales
          .map((locale) => PopupOption(
                value: locale,
                label: _localeLabel(locale),
              ))
          .toList(),
    );

    if (locale != null) AppTranslation.changeLocale(locale);
  }

  // ===== Dados do perfil =====

  String get _profileName {
    // O convidado tem nome fixo gravado no modelo; mostra o texto traduzido
    if (controller.isAnonymousUser) {
      return LocaleKeys.rclUser.tr;
    }

    final name = controller.user.name?.trim();
    if (name != null && name.isNotEmpty) {
      return name;
    }

    return controller.user.email!;
  }

  String get _profileEmail {
    if (controller.isAnonymousUser) {
      return LocaleKeys.guest.tr;
    }

    return controller.user.email!;
  }

  // Sem foto: o UserAvatar mostra um ícone (antes usava uma imagem da internet,
  // que não carregava offline)
  String? get _profileImageUrl => controller.user.urlImage;
}
