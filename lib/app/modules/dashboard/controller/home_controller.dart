import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:redescomunicacionais/app/modules/dtn/security/signing_key_service.dart';
import 'package:redescomunicacionais/app/modules/news/controller/news_controller.dart';
import 'package:redescomunicacionais/app/modules/user/controller/user_controller.dart';
import 'package:redescomunicacionais/app/modules/user/data/repository/user_repository.dart';
import 'package:redescomunicacionais/app/modules/user/data/model/user_model.dart';
import 'package:redescomunicacionais/app/modules/utils/news/news_list_mode.dart';
import 'package:redescomunicacionais/app/modules/utils/news/test_cities_access.dart';
import 'package:redescomunicacionais/app/modules/utils/user/userRoles.dart';
import 'package:redescomunicacionais/app/routes/app_routes.dart';
import 'package:redescomunicacionais/app/modules/connections/controller/connections_controller.dart';
import 'package:redescomunicacionais/app/modules/utils/popups/app_popups.dart';
import 'package:redescomunicacionais/app/modules/utils/translations/locale_keys.dart';

class HomeController extends GetxController {
  NewsController? _newsController;
  NewsController get newsController =>
      _newsController ??= Get.find<NewsController>();

  late ConnectionsController connectionsController;

  final UserRepository _userRepository = UserRepository();

  UserModel user = UserModel.empty();

  final RxString appVersion = LocaleKeys.loading.tr.obs;
  final RxString connectionTypeLabel = 'Sem conexão'.obs;
  final RxnString selectedCity = RxnString(null);


  // Filtro da Home editorial (aberta pela central da matéria).
  // A Home do feed público usa sempre NewsListMode.published.
  final Rx<NewsListMode> editorialMode = NewsListMode.revision.obs;

  bool isAnonymousUser = true;

  /// chave usada para forçar recriação de widgets
  final RxInt _recreateKey = 0.obs;
  int get recreateKey => _recreateKey.value;
  void forceRecreate() => _recreateKey.value++;

  @override
  Future<void> onInit() async {
    connectionsController = Get.find<ConnectionsController>();
    user = await _userRepository.getCurrentUserFromHive();
    if (user.role == UserRoles.guest) {
      isAnonymousUser = true;
    } else {
      isAnonymousUser = false;
    }
    // O menu fixo (aparelho deitado) já foi desenhado como convidado antes de
    // o Hive responder: avisa para mostrar os dados de quem entrou
    if (!isClosed) update();
    _loadPackageInfo();
    unawaited(_loadCityAndTestAccess());

    // Quando a internet volta: baixa o perfil (cargo, nome...) da nuvem para o
    // Hive e, se a chave de assinatura ainda não foi ativada, tenta de novo
    ever<bool>(connectionsController.isInternetConnected, (connected) {
      if (!connected) return;
      _refreshUserFromCloud();
      if (!isAnonymousUser) {
        unawaited(SigningKeyService().ensureKeyForCurrentUser());
      }
    });
    super.onInit();
  }

  Worker? _testAccessWorker;

  @override
  void onClose() {
    _testAccessWorker?.dispose();
    super.onClose();
  }

  // Carrega a cidade salva e verifica, uma vez por abertura do app, se a conta
  // pode ver as cidades de teste (não repete quando a internet volta)
  Future<void> _loadCityAndTestAccess() async {
    await _checkSavedCity();
    if (isClosed) return;

    // As matérias das cidades de teste entram ou saem das listas na hora
    _testAccessWorker = ever<bool>(TestCitiesAccess.allowed, (_) {
      if (Get.isRegistered<NewsController>()) newsController.refreshFromHive();
    });

    await TestCitiesAccess.check(
      isAnonymousUser ? null : user.email,
      _userRepository.hasTestCityAccess,
    );
    if (isClosed) return;

    // Perdeu o acesso à cidade que estava escolhida: escolhe outra
    if (!TestCitiesAccess.canSeeCity(selectedCity.value)) {
      await updateSelectedCity(null);
    }
  }

  Future<void> _refreshUserFromCloud() async {
    if (isAnonymousUser) return;

    final UserModel? updated =
        await _userRepository.refreshCurrentUserFromCloud();
    if (updated == null) return;

    final bool changed = updated.role != user.role ||
        updated.name != user.name ||
        updated.urlImage != user.urlImage;

    user = updated;
    if (Get.isRegistered<NewsController>()) newsController.user = updated;
    if (Get.isRegistered<UserController>()) {
      Get.find<UserController>().currentUser.value = updated;
    }

    if (changed) {
      update();
      forceRecreate();
    }
  }

  Future<void> _loadPackageInfo() async {
    try {
      final packageInfo = await PackageInfo.fromPlatform();
      appVersion.value = packageInfo.version;
    } catch (e) {
      appVersion.value = '--';
    }
  }

  void filterNewsByName(String name) {
    newsController.publishedNewsList.value = newsController.publishedNewsList
        .where((news) => news.title.toLowerCase().contains(name.toLowerCase()))
        .toList();
  }

  // Pede o nome e filtra as notícias (usado pela AppBar e pelo menu lateral)
  Future<void> openNewsFilter() async {
    final name = await AppPopups.input(
      title: LocaleKeys.filterNews.tr,
      hint: LocaleKeys.enterNewsName.tr,
      icon: Icons.search_rounded,
      confirmText: LocaleKeys.filter.tr,
    );
    if (name != null) filterNewsByName(name);
  }

  Future<void> refreshDashboardData() async {
    try {
      // Usa a mesma fila do NewsController (uma sincronização por vez)
      await newsController.requestSync();
      forceRecreate();
    } catch (e) {
      debugPrint('Erro ao atualizar os dados da Home: $e');
      AppPopups.error(LocaleKeys.refreshDataError.tr);
    }
  }

  void goUserGuide() {
    Get.toNamed(Routes.WEB_VIEW, arguments: {
      'url': 'https://redescomunicacionaislocais.uff.br/guia-do-usuario/',
      'title': LocaleKeys.userGuide.tr,
    });
  }

  void goFAQ() {
    Get.toNamed(Routes.WEB_VIEW, arguments: {
      'url':
          'https://github.com/Redes-Comunicacionais-Locais/redescomunicacionais/wiki/Perguntas-Frequentes',
      'title': LocaleKeys.faq.tr,
    });
  }

  void goAboutUs() {
    Get.toNamed(Routes.WEB_VIEW, arguments: {
      'url': 'https://redescomunicacionaislocais.uff.br/',
      'title': LocaleKeys.aboutUs.tr,
    });
  }

   // Busca no Hive se o usuário já escolheu a cidade anteriormente
  Future<void> _checkSavedCity() async {
    UserModel currentUser = await _userRepository.getCurrentUserFromHive();
    
    if (currentUser.selectedAppCity != null && currentUser.selectedAppCity!.isNotEmpty) {
      selectedCity.value = currentUser.selectedAppCity;
      debugPrint("Cidade carregada automaticamente do Hive: ${selectedCity.value}");
    }
  }

  // Função para ser chamada pelos botões da interface (HomePage)
  Future<void> updateSelectedCity(String? cityName) async {
    selectedCity.value = cityName;
    
    if (cityName != null) {
      // Salva a nova cidade no Hive
      await _userRepository.saveLocalSelectedCity(cityName);
    } else {
      // Se passou null (clicou em voltar/alterar), limpa a cidade do Hive
      await _userRepository.clearLocalSelectedCity();
    }
  }

}
