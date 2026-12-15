import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:redescomunicacionais/app/modules/utils/news/test_cities_access.dart';
import 'package:redescomunicacionais/app/modules/utils/widgets/adaptive_grid.dart';
import 'package:redescomunicacionais/app/modules/utils/widgets/adaptive_two_pane.dart';
import 'package:redescomunicacionais/app/modules/utils/widgets/city_selector_widget.dart';
import 'package:redescomunicacionais/app/modules/utils/widgets/max_width_box.dart';

// Confere os componentes do layout horizontal nos tamanhos de tela do app.
// Um overflow já faz o teste falhar sozinho.
void main() {
  const phone = Size(411, 891);
  const phoneLandscape = Size(891, 411);
  const tablet = Size(1280, 800);

  Future<void> pump(WidgetTester tester, Size size, Widget body) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: body)));
  }

  Rect rect(WidgetTester tester, String key) =>
      tester.getRect(find.byKey(ValueKey(key)));

  group('AdaptiveTwoPane', () {
    Widget panes({required bool independentScroll}) => AdaptiveTwoPane(
          independentScroll: independentScroll,
          start: const SizedBox(key: ValueKey('start'), height: 300),
          end: const SizedBox(key: ValueKey('end'), height: 300),
        );

    for (final independent in [true, false]) {
      testWidgets('empilha em pé (independentScroll: $independent)',
          (tester) async {
        await pump(tester, phone, panes(independentScroll: independent));
        expect(rect(tester, 'end').top,
            greaterThanOrEqualTo(rect(tester, 'start').bottom));
        expect(rect(tester, 'start').width, phone.width);
      });

      for (final size in [phoneLandscape, tablet]) {
        testWidgets('lado a lado em $size (independentScroll: $independent)',
            (tester) async {
          await pump(tester, size, panes(independentScroll: independent));
          expect(rect(tester, 'end').left,
              greaterThan(rect(tester, 'start').right));
          expect(rect(tester, 'end').top, rect(tester, 'start').top);
        });
      }
    }

    testWidgets('teclado aberto não muda o layout', (tester) async {
      await pump(tester, phone, panes(independentScroll: true));
      tester.view.viewInsets = const FakeViewPadding(bottom: 600);
      await tester.pump();
      expect(rect(tester, 'start').width, phone.width);
    });
  });

  group('AdaptiveGrid', () {
    Future<int> columns(WidgetTester tester, double width,
        {required double min, int minColumns = 1}) async {
      await pump(
        tester,
        tablet,
        Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: width,
            child: AdaptiveGrid(
              minItemWidth: min,
              minColumns: minColumns,
              children: [
                for (int i = 0; i < 7; i++)
                  SizedBox(key: ValueKey('$i'), height: 40),
              ],
            ),
          ),
        ),
      );
      final top = rect(tester, '0').top;
      return [for (int i = 0; i < 7; i++) rect(tester, '$i')]
          .where((r) => r.top == top)
          .length;
    }

    testWidgets('notícias: 1 coluna em pé, mais deitado', (tester) async {
      expect(await columns(tester, 411 - 32, min: 260), 1);
      expect(await columns(tester, 891 - 250 - 32, min: 260), 2);
      expect(await columns(tester, 1280 - 280 - 32, min: 260), 3);
    });

    testWidgets('central: 2 colunas em pé, 5 no tablet', (tester) async {
      expect(await columns(tester, 411 - 32, min: 220, minColumns: 2), 2);
      expect(await columns(tester, 1280 - 32, min: 220, minColumns: 2), 5);
    });

    testWidgets('última linha incompleta mantém a largura', (tester) async {
      await columns(tester, 968, min: 260);
      expect(rect(tester, '6').width, rect(tester, '0').width);
    });

    testWidgets('lista vazia não quebra', (tester) async {
      await pump(tester, phone,
          const AdaptiveGrid(minItemWidth: 260, children: []));
    });
  });

  testWidgets('MaxWidthBox limita e centraliza', (tester) async {
    await pump(
      tester,
      tablet,
      const MaxWidthBox(
        child: SizedBox(key: ValueKey('box'), width: 5000, height: 10),
      ),
    );
    expect(rect(tester, 'box').width, 720);
    expect(rect(tester, 'box').center.dx, tablet.width / 2);
  });

  for (final size in [phone, phoneLandscape, tablet]) {
    testWidgets('seletor de cidade sem overflow em $size', (tester) async {
      await pump(
        tester,
        size,
        CitySelectorWidget(
          title: 'Cidade',
          onAllCitiesSelected: () {},
          onCitySelected: (_) {},
        ),
      );
      expect(tester.takeException(), isNull);
      expect(find.text('Asgard', skipOffstage: false), findsNothing);

      // Acesso confirmado com a tela aberta: as cidades de teste aparecem
      addTearDown(() => TestCitiesAccess.allowed.value = false);
      TestCitiesAccess.allowed.value = true;
      await tester.pump();
      expect(tester.takeException(), isNull);
      expect(find.text('Asgard', skipOffstage: false), findsOneWidget);
      expect(find.text('Atlântida', skipOffstage: false), findsOneWidget);
    });
  }
}
