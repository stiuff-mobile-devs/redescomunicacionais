import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_quill/flutter_quill.dart';

import 'package:redescomunicacionais/app/services/youtube_service.dart';
import 'package:redescomunicacionais/app/modules/utils/responsive_utils.dart';
import 'package:redescomunicacionais/app/modules/news/controller/news_controller.dart';
import 'package:redescomunicacionais/app/modules/news/data/model/news_model.dart';
import 'package:redescomunicacionais/app/modules/utils/news/collaborator.dart';
import 'package:redescomunicacionais/app/modules/utils/news/news_labels.dart';
import 'package:redescomunicacionais/app/modules/utils/popups/app_popups.dart';
import 'package:redescomunicacionais/app/modules/utils/theme/theme_controller.dart';
import 'package:redescomunicacionais/app/modules/utils/translations/app_translations.dart';
import 'package:redescomunicacionais/app/modules/utils/translations/locale_keys.dart';
import 'package:redescomunicacionais/app/modules/utils/app_bar/app_bars.dart';
import 'package:redescomunicacionais/app/modules/utils/widgets/adaptive_grid.dart';
import 'package:redescomunicacionais/app/modules/utils/widgets/adaptive_two_pane.dart';

class NewsPage extends GetView<NewsController> {
  const NewsPage({super.key});

  NewsModel get _news => controller.selectedNews;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // O GetBuilder fica acima do layout: girar a tela não recria o conteúdo
    return GetBuilder<NewsController>(
      init: controller,
      initState: (_) {
        _disposeQuill();
        controller.startQuillController();
      },
      dispose: (_) => _disposeQuill(),
      builder: (_) => Scaffold(
        backgroundColor: theme.scaffoldBackgroundColor,
        appBar: AppBars.build(title: NewsLabels.type(_news.type)),
        body: SafeArea(
          top: false,
          child: AdaptiveTwoPane(
            independentScroll: true,
            startFlex: 2,
            endFlex: 3,
            spacing: 20,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
            start: _buildSummary(context),
            end: _buildBody(context),
          ),
        ),
      ),
    );
  }

  void _disposeQuill() {
    try {
      controller.quillController.dispose();
    } catch (_) {}
  }

  // ===== Resumo: imagem, título, subtítulo e informações =====

  Widget _buildSummary(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildNewsImage(),
        const SizedBox(height: 20),
        Text(
          _news.title,
          style: TextStyle(
            color: scheme.onSurface,
            fontWeight: FontWeight.bold,
            fontSize: 28,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 10),
        Text(
          _news.subtitle ?? '',
          style: TextStyle(
            color: scheme.onSurfaceVariant,
            fontWeight: FontWeight.w500,
            fontSize: 18,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 20),
        _buildInfoCard(context),
      ],
    );
  }

  Widget _buildNewsImage() {
    final String image = _news.urlImages.isNotEmpty ? _news.urlImages.first : '';

    Widget content;
    if (image.isEmpty) {
      content = _buildFallbackImage();
    } else {
      try {
        content = Image.memory(
          base64Decode(image),
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _buildFallbackImage(),
        );
      } catch (_) {
        content = _buildFallbackImage();
      }
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: AspectRatio(aspectRatio: 1.9, child: content),
    );
  }

  // Sem imagem (ou imagem inválida): foto da cidade
  Widget _buildFallbackImage() {
    final String city = _news.cities.isNotEmpty && _news.cities.first.isNotEmpty
        ? _news.cities.first
        : 'default';

    return Image.asset(
      controller.getCityImageAsset(city),
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => Container(
        color: Colors.grey.shade300,
        alignment: Alignment.center,
        child: const Icon(
          Icons.image_not_supported_outlined,
          size: 50,
          color: Colors.grey,
        ),
      ),
    );
  }

  Widget _buildInfoCard(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final String reviewer = _news.validatedByName ?? '';
    // Só o nome: o e-mail do colaborador não aparece na tela
    final List<String> collaborators = (_news.collaborators ?? [])
        .map((item) => Collaborator.parse(item).name)
        .toList();

    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: scheme.outlineVariant),
        borderRadius: BorderRadius.circular(10),
        color: scheme.surfaceContainerHighest,
      ),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Icons.info_outline,
                  color: scheme.onSurfaceVariant, size: 18),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  LocaleKeys.infoOf
                      .trParams({'type': NewsLabels.type(_news.type)}),
                  style: TextStyle(
                    color: scheme.onSurfaceVariant,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            height: 1,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.transparent,
                  scheme.outlineVariant,
                  Colors.transparent,
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          AdaptiveGrid(
            minItemWidth: 180,
            minColumns: 2,
            spacing: 8,
            children: [
              _buildInfoItem(
                context,
                icon: Icons.person_outline,
                label: LocaleKeys.author.tr,
                value: _news.author,
              ),
              _buildInfoItem(
                context,
                icon: Icons.schedule,
                label: LocaleKeys.date.tr,
                value: AppTranslation.formatDate(_news.createdAt),
              ),
              _buildInfoItem(
                context,
                icon: Icons.location_city,
                label: LocaleKeys.city.tr,
                value: _news.cities.isNotEmpty ? _news.cities.first : '',
              ),
              _buildInfoItem(
                context,
                icon: Icons.category,
                label: LocaleKeys.type.tr,
                value: NewsLabels.type(_news.type),
              ),
            ],
          ),
          const SizedBox(height: 8),
          _buildTagsItem(
            context,
            label: _news.categories.length > 1
                ? LocaleKeys.categories.tr
                : LocaleKeys.category.tr,
            values: _news.categories
                .map((e) => NewsLabels.category(e.toString()))
                .toList(),
            allTitle: LocaleKeys.allCategories.tr,
            allIcon: Icons.label_outline,
          ),
          if (collaborators.isNotEmpty) ...[
            const SizedBox(height: 8),
            _buildTagsItem(
              context,
              label: LocaleKeys.collaborators.tr,
              values: collaborators,
              allTitle: LocaleKeys.collaborators.tr,
              allIcon: Icons.people_alt_outlined,
            ),
          ],
          // Só depois da revisão
          if (reviewer.isNotEmpty) ...[
            const SizedBox(height: 8),
            _buildInfoItem(
              context,
              icon: Icons.supervisor_account,
              label: LocaleKeys.reviewer.tr,
              value: reviewer,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInfoItem(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
  }) {
    return _buildInfoBox(
      context,
      icon: icon,
      label: label,
      child: Text(
        value,
        style: TextStyle(
          color: Theme.of(context).colorScheme.onSurface,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }

  // Etiquetas (categorias e colaboradores): mostra duas e "+N" para ver todas
  Widget _buildTagsItem(
    BuildContext context, {
    required String label,
    required List<String> values,
    required String allTitle,
    required IconData allIcon,
  }) {
    const int maxVisible = 2;
    final int hiddenCount = values.length - maxVisible;

    return _buildInfoBox(
      context,
      icon: Icons.label_outline,
      label: label,
      child: Wrap(
        spacing: 6,
        runSpacing: 4,
        children: [
          for (final value in values.take(maxVisible))
            _buildTag(
              color: Colors.blue,
              child: Text(
                value,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurface,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          if (hiddenCount > 0)
            GestureDetector(
              onTap: () => AppPopups.alert(
                title: allTitle,
                message: values.join(', '),
                icon: allIcon,
                confirmText: LocaleKeys.close.tr,
              ),
              child: _buildTag(
                color: Colors.orange,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '+$hiddenCount',
                      style: const TextStyle(
                        color: Colors.orange,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 2),
                    const Icon(Icons.more_horiz,
                        color: Colors.orange, size: 12),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTag({required Color color, required Widget child}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: color.withValues(alpha: 0.6), width: 0.5),
      ),
      child: child,
    );
  }

  // Moldura comum dos itens de informação: ícone + rótulo e o conteúdo
  Widget _buildInfoBox(
    BuildContext context, {
    required IconData icon,
    required String label,
    required Widget child,
  }) {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: scheme.outlineVariant, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: scheme.onSurfaceVariant, size: 14),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    color: scheme.onSurfaceVariant,
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          child,
        ],
      ),
    );
  }

  // ===== Corpo: vídeo e texto =====

  Widget _buildBody(BuildContext context) {
    final String videoUrl = _news.videoUrl ?? '';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (videoUrl.isNotEmpty) ...[
          LayoutBuilder(
            builder: (context, constraints) => YouTubeMiniPlayer(
              videoUrl: videoUrl,
              width: constraints.maxWidth,
              height: (constraints.maxWidth / 2).clamp(180.0, 320.0),
              autoPlay: false,
              mute: false,
              enableCaption: true,
              captionLanguage: AppTranslation.currentLocale.languageCode,
            ),
          ),
          const SizedBox(height: 20),
        ],
        _buildQuillContent(context),
      ],
    );
  }

  Widget _buildQuillContent(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final bool isLight = Get.find<ThemeController>().isLight;

    final TextStyle textStyle = TextStyle(
      color: isLight ? Colors.black87 : Colors.white,
      fontSize: ResponsiveUtils.readingTextSize(context),
    );

    return Container(
      decoration: BoxDecoration(
        color: isLight ? Colors.white : const Color(0xFF1E1E1E),
        border: Border.all(
          color: isLight ? Colors.grey.shade300 : const Color(0xFF333333),
        ),
        borderRadius: BorderRadius.circular(6),
      ),
      child: AbsorbPointer(
        child: QuillEditor.basic(
          // Sem FocusNode/ScrollController criados aqui: eram recriados a cada
          // build e nunca descartados (o editor cria e descarta os próprios)
          controller: controller.quillController,
          config: QuillEditorConfig(
            padding: const EdgeInsets.all(16),
            autoFocus: false,
            expands: false,
            enableInteractiveSelection: false,
            customStyles: DefaultStyles(
              paragraph: DefaultTextBlockStyle(
                textStyle,
                HorizontalSpacing.zero,
                const VerticalSpacing(6, 0),
                const VerticalSpacing(0, 0),
                null,
              ),
              bold: textStyle.copyWith(fontWeight: FontWeight.bold),
              italic: textStyle.copyWith(fontStyle: FontStyle.italic),
              underline: textStyle.copyWith(
                decoration: TextDecoration.underline,
                decorationColor: textStyle.color,
              ),
              quote: DefaultTextBlockStyle(
                textStyle.copyWith(color: scheme.onSurfaceVariant),
                HorizontalSpacing.zero,
                const VerticalSpacing(6, 6),
                const VerticalSpacing(0, 0),
                BoxDecoration(
                  border: Border(
                    left: BorderSide(color: scheme.primary, width: 4),
                  ),
                ),
              ),
              lists: DefaultListBlockStyle(
                textStyle,
                HorizontalSpacing.zero,
                const VerticalSpacing(6, 0),
                const VerticalSpacing(0, 0),
                const BoxDecoration(color: Colors.transparent),
                null,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
