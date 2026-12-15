import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:redescomunicacionais/app/modules/dashboard/controller/home_controller.dart';
import 'package:redescomunicacionais/app/routes/app_routes.dart';
import 'package:redescomunicacionais/app/modules/news/ui/news_widgets.dart';
import 'package:redescomunicacionais/app/modules/utils/responsive_utils.dart';
import 'package:redescomunicacionais/app/modules/utils/app_bar/app_bars.dart';
import 'package:redescomunicacionais/app/modules/utils/news/news_list_mode.dart';
import 'package:redescomunicacionais/app/modules/utils/theme/color_pallete.dart';
import 'package:redescomunicacionais/app/modules/utils/dashboard/menu_drawer.dart';
import 'package:redescomunicacionais/app/modules/utils/theme/theme_controller.dart';
import 'package:redescomunicacionais/app/modules/utils/translations/locale_keys.dart';
import 'package:redescomunicacionais/app/modules/utils/widgets/city_selector_widget.dart';

class HomePage extends GetView<HomeController> {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    // A Home editorial (aberta pela central da matéria) recebe
    // {'editorial': true}. Lido da própria rota: com duas Homes na pilha,
    // cada uma mantém o seu modo.
    final routeArgs = ModalRoute.of(context)?.settings.arguments;
    final bool isEditorial = routeArgs is Map && routeArgs['editorial'] == true;

    // Aparelho deitado: menu fixo ao lado das notícias, no lugar da gaveta.
    // O modo editorial não tem menu (volta para a central pela seta).
    final bool showFixedMenu =
        !isEditorial && ResponsiveUtils.isLandscape(context);

    return Scaffold(
      appBar: isEditorial
          ? _buildEditorialAppBar()
          : AppBars.build(
              title: LocaleKeys.appShortName.tr,
              centerTitle: false,
              actions: [
                _buildConnectionAction(),
                IconButton(
                  tooltip: LocaleKeys.filterNews.tr,
                  icon: const Icon(Icons.search),
                  onPressed: controller.openNewsFilter,
                ),
                IconButton(
                  tooltip: LocaleKeys.userGuide.tr,
                  icon: const Icon(Icons.help_outline),
                  onPressed: controller.goUserGuide,
                ),
              ],
            ),
      drawer: !isEditorial && !showFixedMenu ? const MenuPage() : null,
      body: Container(
        decoration: Get.find<ThemeController>().isLight
            ? BoxDecoration(color: Theme.of(context).scaffoldBackgroundColor)
            : BoxDecoration(gradient: AppColors.darkBlueToBlackGradient()),
        // Só as laterais: recorte da câmera com o celular deitado
        child: SafeArea(
          top: false,
          bottom: false,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (showFixedMenu) const MenuPage(isFixed: true),
              // A chave mantém a lista (e a posição dela) ao girar a tela.
              // O refresh fica só aqui: rolar o menu não atualiza as notícias
              Expanded(
                key: const ValueKey('home-content'),
                child: RefreshIndicator(
                  onRefresh: () async {
                    await controller.refreshDashboardData();
                  },
                  child: Obx(() => _buildContent(context, isEditorial)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Conteúdo da Home (igual em pé e deitado): escolha de cidade ou notícias
  Widget _buildContent(BuildContext context, bool isEditorial) {
    if (!isEditorial && controller.selectedCity.value == null) {
      return CitySelectorWidget(
        title: LocaleKeys.chooseYourCity.tr,
        subtitle: LocaleKeys.chooseYourCitySubtitle.tr,
        // 'Todas' é o valor interno de "sem filtro"
        onAllCitiesSelected: () => controller.updateSelectedCity('Todas'),
        onCitySelected: (String cityName) {
          debugPrint('Cidade selecionada na Home: $cityName');
          controller.updateSelectedCity(cityName);
        },
      );
    }

    final mode =
        isEditorial ? controller.editorialMode.value : NewsListMode.published;

    return Column(
      children: [
        // Cidade só no feed: as listas da central mostram todas as cidades
        if (!isEditorial) _buildCityIndicatorHeader(context),
        Expanded(
          // Troca suave da lista ao mudar o filtro editorial
          child: AnimatedSwitcher(
            duration: AppBars.toneAnimation,
            // Listas da central sem filtro de cidade (o filtro é só do feed
            // público); rascunhos sem cidade sumiam e o contador não batia
            child: NewsWidgets(
              key: ValueKey('${controller.recreateKey}-${mode.name}'),
              selectedCity: isEditorial ? null : controller.selectedCity.value,
              mode: mode,
            ),
          ),
        ),
      ],
    );
  }

  // AppBar da Home editorial: seta para voltar à central, cor do modo e
  // filtros para trocar de lista sem sair da tela
  PreferredSizeWidget _buildEditorialAppBar() {
    PreferredSizeWidget build(NewsListMode mode) => AppBars.build(
          title: mode.title,
          tone: mode.tone,
          leading: IconButton(
            tooltip: LocaleKeys.backToNewsCenter.tr,
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: () => Get.back(),
          ),
          actions: [_buildConnectionAction()],
          bottom: _EditorialModeFilter(controller: controller),
        );

    return PreferredSize(
      preferredSize: build(controller.editorialMode.value).preferredSize,
      child: Obx(() => build(controller.editorialMode.value)),
    );
  }

  Widget _buildConnectionAction() {
    return Obx(() {
      final conn = controller.connectionsController;
      return IconButton(
        tooltip: LocaleKeys.connections.tr,
        onPressed: () => Get.toNamed(Routes.CONNECTIONS),
        icon: Icon(
          Icons.wifi,
          color: conn.isInternetConnected.value
              ? Colors.greenAccent
              : Colors.redAccent,
        ),
      );
    });
  }

  Widget _buildCityIndicatorHeader(BuildContext context) {
    final isLight = Get.find<ThemeController>().isLight;
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      color: isLight ? Colors.grey.shade200 : Colors.black.withOpacity(0.3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              const Icon(Icons.location_on, color: Colors.blueAccent, size: 18),
              const SizedBox(width: 6),
              Text(
                LocaleKeys.cityLabel.trParams({
                  // 'Todas' é o valor interno de "sem filtro"
                  'city': controller.selectedCity.value == 'Todas'
                      ? LocaleKeys.allCities.tr
                      : controller.selectedCity.value ?? '',
                }),
                style: TextStyle(
                  color: isLight ? Colors.black87 : Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          TextButton.icon(
            onPressed: () {
              controller.updateSelectedCity(null); 
            },
            icon: Icon(
              Icons.swap_horiz, 
              color: isLight ? Colors.black54 : Colors.white70, 
              size: 16
            ),
            label: Text(
              LocaleKeys.change.tr,
              style: TextStyle(
                color: isLight ? Colors.black54 : Colors.white70, 
                fontSize: 13
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Filtros da Home editorial (Em revisão · Rascunhos · Rejeitadas · Excluídas)
class _EditorialModeFilter extends StatelessWidget
    implements PreferredSizeWidget {
  const _EditorialModeFilter({required this.controller});

  final HomeController controller;

  @override
  Size get preferredSize => const Size.fromHeight(52);

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;

    return SizedBox(
      height: preferredSize.height,
      child: Obx(() {
        final current = controller.editorialMode.value;
        final foreground = AppBars.foregroundColor(current.tone, brightness);

        return ListView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
          children: NewsListMode.editorialModes.map((mode) {
            final bool selected = mode == current;
            final Color contentColor =
                selected ? mode.tone.color : foreground;

            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                selected: selected,
                showCheckmark: false,
                onSelected: (_) => controller.editorialMode.value = mode,
                avatar: Icon(mode.icon, size: 18, color: contentColor),
                label: Text(mode.shortLabel),
                labelStyle: TextStyle(
                  color: contentColor,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
                backgroundColor: foreground.withValues(alpha: 0.12),
                selectedColor: Colors.white,
                side: BorderSide(color: foreground.withValues(alpha: 0.25)),
                shape: const StadiumBorder(),
                visualDensity: VisualDensity.compact,
              ),
            );
          }).toList(),
        );
      }),
    );
  }
}
