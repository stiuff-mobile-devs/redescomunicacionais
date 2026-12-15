import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:redescomunicacionais/app/modules/utils/news/cities_codes.dart';

// Acesso às cidades de teste (Asgard e Atlântida). Só quem tem o e-mail na
// lista do Firestore (test_city_access/testers) vê as cidades e as matérias
// delas. É um filtro de tela: o aparelho continua guardando e repassando essas
// matérias pela DTN.
class TestCitiesAccess {
  TestCitiesAccess._();

  static final RxBool allowed = false.obs;

  // E-mail da última conta liberada neste aparelho (vale quando está offline)
  static const String _cacheKey = 'test_city_access_email';
  static const Duration _timeout = Duration(seconds: 10);

  // Conta da verificação mais recente: a resposta atrasada de uma conta que já
  // saiu não pode valer para a que entrou depois
  static String? _currentEmail;

  // Verifica o acesso uma vez por abertura do app (HomeController.onInit).
  // `lookup` consulta a nuvem: true/false é resposta definitiva; erro (offline,
  // tempo esgotado) mantém o último resultado desta conta.
  static Future<void> check(
      String? email, Future<bool> Function(String email) lookup) async {
    final String account = _normalize(email);
    _currentEmail = account;

    // Convidado nunca tem acesso
    if (account.isEmpty) {
      allowed.value = false;
      return;
    }

    final storage = GetStorage();
    allowed.value = storage.read(_cacheKey) == account;

    try {
      final bool result = await lookup(account).timeout(_timeout);
      if (_currentEmail != account) return;

      allowed.value = result;
      if (result) {
        await storage.write(_cacheKey, account);
      } else {
        await storage.remove(_cacheKey);
      }
    } catch (e) {
      debugPrint('Cidades de teste: acesso não verificado, usando o cache: $e');
    }
  }

  // O e-mail está na lista do campo `email` do documento? Campo ausente ou com tipo
  // errado conta como lista vazia.
  static bool containsEmail(Map<String, dynamic>? data, String email) {
    final dynamic emails = data?['email'];
    final String account = _normalize(email);
    if (emails is! List || account.isEmpty) return false;
    return emails.whereType<String>().any((e) => _normalize(e) == account);
  }

  static bool canSeeCity(String? city) =>
      allowed.value || !CitiesCodes.testCities.containsValue(city);

  // Cidades de uma matéria: basta uma ser de teste para escondê-la
  static bool canSeeNewsOf(List<String> cities) => cities.every(canSeeCity);

  static String _normalize(String? email) => (email ?? '').trim().toLowerCase();
}
