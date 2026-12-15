import 'package:get/get.dart';
import 'package:redescomunicacionais/app/modules/utils/translations/locale_keys.dart';

class UserRoles {
  static const String admin = 'admin';
  static const String editor = 'editor';
  static const String user = 'user';
  static const String guest = 'guest';

  // Só editor e admin têm chave de assinatura (o backend confere de novo)
  static bool canSign(String? role) => role == admin || role == editor;

  // Nome do papel no idioma atual
  static String label(String? role) {
    switch (role) {
      case admin:
        return LocaleKeys.roleAdmin.tr;
      case editor:
        return LocaleKeys.roleEditor.tr;
      default:
        return LocaleKeys.roleUser.tr;
    }
  }
}
