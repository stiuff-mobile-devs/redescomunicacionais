import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:redescomunicacionais/app/modules/admin/controller/admin_controller.dart';
import 'package:redescomunicacionais/app/modules/admin/ui/admin_page.dart';
import 'package:redescomunicacionais/app/modules/central_de_comunicacao/controller/cdc_controller.dart';
import 'package:redescomunicacionais/app/modules/central_de_comunicacao/ui/cdc_page.dart';
import 'package:redescomunicacionais/app/modules/connections/controller/connections_controller.dart';
import 'package:redescomunicacionais/app/modules/dashboard/controller/home_controller.dart';
import 'package:redescomunicacionais/app/modules/dashboard/ui/home_page.dart';
import 'package:redescomunicacionais/app/modules/news/controller/news_controller.dart';
import 'package:redescomunicacionais/app/modules/news/controller/news_form_controller.dart';
import 'package:redescomunicacionais/app/modules/news/data/model/news_model.dart';
import 'package:redescomunicacionais/app/modules/news/ui/news_form_page.dart';
import 'package:redescomunicacionais/app/modules/news/ui/news_page.dart';
import 'package:redescomunicacionais/app/modules/news_center/controller/news_center_controller.dart';
import 'package:redescomunicacionais/app/modules/news_center/ui/news_center_page.dart';
import 'package:redescomunicacionais/app/modules/user/controller/user_controller.dart';
import 'package:redescomunicacionais/app/modules/user/data/model/user_model.dart';
import 'package:redescomunicacionais/app/modules/user/ui/user_page.dart';
import 'package:redescomunicacionais/app/modules/utils/dashboard/menu_drawer.dart';
import 'package:redescomunicacionais/app/modules/utils/news/collaborator.dart';
import 'package:redescomunicacionais/app/modules/utils/news/news_list_mode.dart';
import 'package:redescomunicacionais/app/modules/utils/news/news_states.dart';
import 'package:redescomunicacionais/app/modules/utils/theme/app_theme.dart';
import 'package:redescomunicacionais/app/modules/utils/theme/theme_controller.dart';
import 'package:redescomunicacionais/app/modules/utils/translations/app_translations.dart';
import 'package:redescomunicacionais/app/modules/utils/translations/locale_keys.dart';
import 'package:redescomunicacionais/app/modules/utils/user/userRoles.dart';
import 'package:redescomunicacionais/app/services/image_base64_service.dart';

// Abre as telas em pé e deitado, com controllers falsos (sem Firebase/Hive).
// Overflow ou erro de layout fazem o teste falhar.

mixin _Fake {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeTheme extends GetxController with _Fake implements ThemeController {
  @override
  final Rx<ThemeMode> themeMode = ThemeMode.dark.obs;
  @override
  bool get isLight => themeMode.value == ThemeMode.light;
}

class _FakeConnections extends GetxController
    with _Fake
    implements ConnectionsController {
  @override
  final RxBool isInternetConnected = true.obs;
}

class _FakeHome extends GetxController with _Fake implements HomeController {
  @override
  Future<void> onInit() async => super.onInit();
  @override
  ConnectionsController connectionsController = _FakeConnections();
  @override
  UserModel user = _user;
  @override
  bool isAnonymousUser = false;
  @override
  final RxString appVersion = '3.0.0'.obs;
  @override
  final RxnString selectedCity = RxnString('Todas');
  @override
  final Rx<NewsListMode> editorialMode = NewsListMode.revision.obs;
  @override
  int get recreateKey => 0;
}

class _FakeNews extends GetxController with _Fake implements NewsController {
  @override
  Future<void> onInit() async => super.onInit();
  @override
  RxBool isLoading = false.obs;
  @override
  RxBool initialLoadDone = true.obs;
  @override
  RxnInt selectedCardIndex = RxnInt();
  @override
  NewsModel selectedNews = _news(0);
  @override
  QuillController quillController = QuillController.basic();
  @override
  void startQuillController() {
    quillController = QuillController.basic();
    quillController.document.insert(0, 'Texto da matéria. ' * 80);
  }

  @override
  bool isAllListsEmpty() => false;
  @override
  bool isSelected(int index) => selectedCardIndex.value == index;
  @override
  void toggleSelected(int index) => selectedCardIndex.value = index;
  @override
  bool canEdit(NewsModel news) => true;
  @override
  bool canDelete(NewsModel news) => true;
  @override
  bool canReReview(NewsModel news) => true;
  bool collaborating = false;
  @override
  bool isCollaborator(NewsModel news) => collaborating;
  @override
  bool canApprove(NewsModel news) => !collaborating;
  @override
  String getCityImageAsset(String? city) =>
      'assets/images/cidades/default_city.jpg';
  @override
  List<NewsModel> getNewsForMode(NewsListMode mode) =>
      List.generate(5, (i) => _news(i)..status = NewsStates.emAnalise);
}

class _FakeCenter extends GetxController
    with _Fake
    implements NewsCenterController {
  @override
  bool get showSignatureNotice => _notice.value;
  final RxBool _notice = false.obs;
  final RxInt _count = 3.obs;
  @override
  int countFor(NewsListMode mode) => _count.value;
}

class _FakeUser extends GetxController with _Fake implements UserController {
  @override
  Future<void> onInit() async => super.onInit();
  @override
  RxBool isDataLoading = false.obs;
  @override
  RxBool isSavingData = false.obs;
  @override
  RxBool isDeletingAccount = false.obs;
  @override
  final Rx<UserModel> currentUser = _user.obs;
}

class _FakeAdmin extends GetxController with _Fake implements AdminController {
  @override
  List<UserModel> users = List.generate(5, (_) => _user);
  @override
  UserModel user = _user;
  @override
  final RxnString selectedCity = RxnString('Todas');
  @override
  RxBool isLoading = false.obs;
  @override
  RxString selectedRoleFilter = 'todos'.obs;
}

class _FakeForm extends GetxController with _Fake implements NewsFormController {
  @override
  Future<void> onInit() async => super.onInit();
  @override
  final titleController = TextEditingController();
  @override
  final subtitleController = TextEditingController();
  @override
  final videoUrlController = TextEditingController();
  @override
  final bodyController = QuillController.basic();
  @override
  final imageController = ImageBase64Service();
  @override
  final formKey = GlobalKey<FormState>();
  @override
  final RxList<String> selectedCategories = <String>['Cultura'].obs;
  @override
  final RxList<String> selectedCities = <String>['Macuco'].obs;
  @override
  final RxList<Collaborator> selectedCollaborators = <Collaborator>[].obs;
  @override
  List<Collaborator> get availableEditors => selectedCities.contains('Macuco')
      ? const [Collaborator(name: 'Ana', email: 'ana@exemplo.com')]
      : const [];
  @override
  bool isCollaboratorSelected(Collaborator person) =>
      selectedCollaborators.any(person.isSamePerson);
  final RxnString _type = RxnString();
  final RxBool _error = true.obs;
  @override
  String? get type => _type.value;
  @override
  bool get showCategoryError => _error.value;
  @override
  bool get showCityError => _error.value;
  @override
  bool get showTypeError => _error.value;
  @override
  bool get isEditingSubmitted => true;
  @override
  final RxBool isSaving = false.obs;
  @override
  final RxBool isEditing = false.obs;
  @override
  final RxBool isLoadingNews = false.obs;
}

final _user = UserModel(
  id: '1',
  name: 'Pessoa de Teste',
  email: 'pessoa.com.nome.comprido@exemplo.com',
  role: UserRoles.admin,
  createdAt: DateTime(2026),
  operationsCities: {'1': 'Macuco', '2': 'Rio das Flores'},
);

NewsModel _news(int i) => NewsModel(
      id: '$i',
      title: i.isEven ? 'Festa da cidade reúne moradores na praça' : 'Feira',
      subtitle: 'Programação vai até domingo, com música e comidas típicas',
      body: '',
      cities: ['Macuco'],
      categories: ['Cultura', 'Esporte', 'Educação'],
      urlImages: [],
      type: 'Notícia',
      status: NewsStates.publicado,
      lastUpdated: DateTime(2026),
      author: 'Pessoa de Teste',
      createdBy: 'outra@exemplo.com',
      createdAt: DateTime(2026),
      validatedByName: 'Pessoa Revisora',
      collaborators: ['Ana', 'Bia', 'Caio'],
    );

const _phone = Size(411, 891);
const _phoneLandscape = Size(891, 411);
const _tablet = Size(1280, 800);

// Para conferir o visual: LAYOUT_SHOTS=<pasta> salva um PNG de cada tela
final String? _shotsDir = Platform.environment['LAYOUT_SHOTS'];

void main() {
  setUpAll(() async {
    // Fontes reais: a fonte padrão dos testes é larga demais
    final root = Platform.environment['FLUTTER_ROOT'];
    final dir = '$root/bin/cache/artifacts/material_fonts';
    Future<void> load(String family, List<String> files) async {
      final loader = FontLoader(family);
      for (final file in files) {
        final bytes = File('$dir/$file').readAsBytesSync();
        loader.addFont(Future.value(ByteData.view(bytes.buffer)));
      }
      await loader.load();
    }

    await load('Roboto',
        ['roboto-regular.ttf', 'roboto-medium.ttf', 'roboto-bold.ttf']);
    await load('MaterialIcons', ['materialicons-regular.otf']);
  });

  setUp(() {
    Get.testMode = true;
    Get.put<ThemeController>(_FakeTheme());
    Get.put<HomeController>(_FakeHome());
    Get.put<NewsController>(_FakeNews());
    Get.put<NewsCenterController>(_FakeCenter());
    Get.put<UserController>(_FakeUser());
    Get.put<AdminController>(_FakeAdmin());
    Get.put<NewsFormController>(_FakeForm());
    Get.put(CentralDeComunicacaoController());
  });

  tearDown(Get.reset);

  Future<void> open(WidgetTester tester, Widget page, Size size) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(RepaintBoundary(
      key: const ValueKey('shot'),
      child: GetMaterialApp(
        debugShowCheckedModeBanner: false,
        theme: appThemeDataClassic,
        translations: AppTranslation(),
        locale: const Locale('pt', 'BR'),
        supportedLocales: AppTranslation.supportedLocales,
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
          FlutterQuillLocalizations.delegate,
        ],
        home: page,
      ),
    ));
    await tester.pump(const Duration(seconds: 1));
  }

  Future<void> shot(WidgetTester tester, String name) async {
    if (_shotsDir == null) return;
    await tester.runAsync(() async {
      for (final element in find.byType(Image).evaluate()) {
        await precacheImage((element.widget as Image).image, element);
      }
    });
    await tester.pump();
    await tester.runAsync(() async {
      final boundary = tester.renderObject<RenderRepaintBoundary>(
          find.byKey(const ValueKey('shot')));
      final image = await boundary.toImage();
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      File('$_shotsDir/$name.png').writeAsBytesSync(data!.buffer.asUint8List());
    });
  }

  final pages = <String, Widget Function()>{
    'home': () => const HomePage(),
    'materia': () => const NewsPage(),
    'formulario': () => const NewsFormPage(),
    'perfil': () => const UserPage(),
    'central': () => const NewsCenterPage(),
    'admin': () => const AdminPage(),
    'comunicacao': () => const CentralDeComunicacaoPage(),
  };

  for (final MapEntry(key: name, value: build) in pages.entries) {
    for (final (label, size) in [
      ('celular', _phone),
      ('celular_deitado', _phoneLandscape),
      ('tablet', _tablet),
    ]) {
      testWidgets('$name em $label sem erro de layout', (tester) async {
        await open(tester, build(), size);
        await shot(tester, '${name}_$label');
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('menu: gaveta em pé, fixo deitado, com os mesmos itens',
      (tester) async {
    List<String?> titles() => tester
        .widgetList<ListTile>(find.descendant(
            of: find.byType(MenuPage), matching: find.byType(ListTile)))
        .map((tile) => (tile.title as Text).data)
        .toList();

    await open(tester, const HomePage(), _phone);
    expect(find.byType(MenuPage), findsNothing);
    await tester.tap(find.byTooltip('Abrir menu de navegação'));
    await tester.pumpAndSettle();
    final drawer = titles();

    await open(tester, const SizedBox(), _tablet);
    await open(tester, const HomePage(), _tablet);
    expect(find.byType(Drawer), findsNothing);
    expect(titles(), drawer);
    expect(drawer.length, 9);
  });

  testWidgets('menu fixo mostra os dados do login carregados depois da tela',
      (tester) async {
    final home = Get.find<HomeController>()
      ..user = UserModel.empty()
      ..isAnonymousUser = true;
    await open(tester, const HomePage(), _tablet);
    expect(find.text('Pessoa de Teste'), findsNothing);

    home
      ..user = _user
      ..isAnonymousUser = false
      ..update();
    await tester.pump();

    expect(find.text('Pessoa de Teste'), findsOneWidget);
    expect(find.text(_user.email!), findsOneWidget);
    expect(find.text('Sair'), findsOneWidget);
  });

  testWidgets('girar a tela mantém o texto digitado no formulário',
      (tester) async {
    await open(tester, const NewsFormPage(), _tablet);
    await tester.enterText(find.byType(TextFormField).first, 'Título novo');
    tester.view.physicalSize = _phone;
    await tester.pump();
    // Timer interno da barra do editor de texto
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Título novo'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('toque longo abre as ações do card da segunda coluna',
      (tester) async {
    await open(tester, const HomePage(), _tablet);
    await tester.longPress(find.text('Feira').first);
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Editar'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final collaborating in [false, true]) {
    testWidgets(
        'revisão: ${collaborating ? 'colaborador só recusa' : 'editor aceita ou recusa'}',
        (tester) async {
      (Get.find<NewsController>() as _FakeNews).collaborating = collaborating;
      await open(tester, const HomePage(), _tablet);
      await tester.longPress(find.text('Feira').first);
      await tester.pump(const Duration(milliseconds: 300));
      // Só o ícone é clicável; o texto embaixo dele não
      await tester.tap(find.descendant(
          of: find.byKey(const ValueKey('banner-actions')),
          matching: find.byIcon(Icons.rate_review_outlined)));
      await tester.pumpAndSettle();

      expect(find.text('Recusar'), findsOneWidget);
      expect(find.text('Aceitar'), collaborating ? findsNothing : findsOneWidget);
      expect(find.text(LocaleKeys.collaboratorCannotApprove),
          collaborating ? findsOneWidget : findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('colaboradores: lista os editores da cidade ou pede a cidade',
      (tester) async {
    await open(tester, const NewsFormPage(), _tablet);
    await tester.tap(find.text(LocaleKeys.tapToAddCollaborators));
    await tester.pumpAndSettle();
    expect(find.text('Ana'), findsOneWidget);

    Get.find<NewsFormController>().selectedCities.clear();
    await tester.pump();
    expect(find.text('Ana'), findsNothing);
    expect(find.text(LocaleKeys.chooseCityToSeeEditors), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
