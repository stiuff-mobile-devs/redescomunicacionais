import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_storage/get_storage.dart';
import 'package:redescomunicacionais/app/modules/utils/news/cities_codes.dart';
import 'package:redescomunicacionais/app/modules/utils/news/test_cities_access.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const ana = 'ana@exemplo.com';
  const bia = 'bia@exemplo.com';

  Future<bool> yes(String _) async => true;
  Future<bool> no(String _) async => false;
  Future<bool> offline(String _) async => throw Exception('sem internet');

  setUpAll(() async {
    // O GetStorage grava numa pasta temporária
    final dir = Directory.systemTemp.createTempSync('test_cities');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (_) async => dir.path,
    );
    await GetStorage.init();
  });

  setUp(() async {
    await GetStorage().erase();
    TestCitiesAccess.allowed.value = false;
  });

  group('lista de e-mails', () {
    test('ignora maiúsculas e espaços', () {
      final data = {
        'emails': [' Ana@Exemplo.com ', 10, null]
      };
      expect(TestCitiesAccess.containsEmail(data, ana), isTrue);
      expect(TestCitiesAccess.containsEmail(data, bia), isFalse);
    });

    test('documento ou campo com problema não libera', () {
      expect(TestCitiesAccess.containsEmail(null, ana), isFalse);
      expect(TestCitiesAccess.containsEmail({}, ana), isFalse);
      expect(TestCitiesAccess.containsEmail({'emails': ana}, ana), isFalse);
      expect(
          TestCitiesAccess.containsEmail({
            'emails': ['']
          }, ''),
          isFalse);
    });
  });

  test('sem acesso: cidades e matérias de teste ficam escondidas', () {
    expect(CitiesCodes().visibleCities.values, isNot(contains('Asgard')));
    expect(TestCitiesAccess.canSeeCity('Atlântida'), isFalse);
    expect(TestCitiesAccess.canSeeCity('Macuco'), isTrue);
    expect(TestCitiesAccess.canSeeCity('Todas'), isTrue);
    expect(TestCitiesAccess.canSeeCity(null), isTrue);
    expect(TestCitiesAccess.canSeeNewsOf(['Macuco']), isTrue);
    expect(TestCitiesAccess.canSeeNewsOf([]), isTrue);
    expect(TestCitiesAccess.canSeeNewsOf(['Macuco', 'Asgard']), isFalse);
  });

  test('com acesso: mostra as duas cidades e as matérias', () {
    TestCitiesAccess.allowed.value = true;
    expect(CitiesCodes().visibleCities.values,
        containsAll(['Macuco', 'Asgard', 'Atlântida']));
    expect(TestCitiesAccess.canSeeNewsOf(['Asgard']), isTrue);
  });

  group('verificação', () {
    test('offline vale o último resultado, só para a mesma conta', () async {
      await TestCitiesAccess.check(ana, yes);
      expect(TestCitiesAccess.allowed.value, isTrue);

      await TestCitiesAccess.check(ana, offline);
      expect(TestCitiesAccess.allowed.value, isTrue);

      await TestCitiesAccess.check(bia, offline);
      expect(TestCitiesAccess.allowed.value, isFalse);
    });

    test('quem sai da lista perde o acesso, inclusive offline', () async {
      await TestCitiesAccess.check(ana, yes);
      await TestCitiesAccess.check(ana, no);
      expect(TestCitiesAccess.allowed.value, isFalse);

      await TestCitiesAccess.check(ana, offline);
      expect(TestCitiesAccess.allowed.value, isFalse);
    });

    test('convidado não consulta nem tem acesso', () async {
      TestCitiesAccess.allowed.value = true;
      await TestCitiesAccess.check(
          null, (_) async => fail('não deveria consultar'));
      expect(TestCitiesAccess.allowed.value, isFalse);
    });

    test('resposta atrasada da conta anterior é ignorada', () async {
      final late = Completer<bool>();
      final first = TestCitiesAccess.check(ana, (_) => late.future);
      await TestCitiesAccess.check(bia, no);

      late.complete(true);
      await first;
      expect(TestCitiesAccess.allowed.value, isFalse);
    });
  });
}
