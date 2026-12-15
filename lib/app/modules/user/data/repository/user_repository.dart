import 'package:redescomunicacionais/app/modules/user/data/model/user_model.dart';
import 'package:redescomunicacionais/app/modules/user/data/provider/user_provider.dart';
import 'package:redescomunicacionais/app/modules/dtn/security/model/public_key_model.dart';

class UserRepository {
  UserRepository();
  final UserProvider _userProvider = UserProvider();

  Future<void> createUserDoc(
      String email, String name, String uid, String urlImage) {
    return _userProvider.createUserDoc(email, name, uid, urlImage);
  }

  Future<void> updateUserRole(String userId, String role, String adminEmail, Map<String, String> operationsCities) {
    return _userProvider.updateUserRole(userId, role, adminEmail, operationsCities);
  }

  Future<List<UserModel>> getAllUsersFromFirebase() {
    return _userProvider.getAllUsersFromFirebase();
  }

  Future<UserModel> getCurrentUserFromHive() {
    return _userProvider.getCurrentUserFromHive();
  }

  Future<UserModel?> refreshCurrentUserFromCloud() {
    return _userProvider.refreshCurrentUserFromCloud();
  }

  // Pode ver as cidades de teste? Lança erro se não conseguir verificar
  Future<bool> hasTestCityAccess(String email) {
    return _userProvider.hasTestCityAccess(email);
  }

  Future<void> deleteCurrentUserFromHive() {
    return _userProvider.deleteCurrentUserFromHive();
  }

  Future<void> deleteCurrentUserDocFromFirebase() {
    return _userProvider.deleteCurrentUserDocFromFirebase();
  }

  Future<void> updateUserNameToFirebase(String userId, String name) {
    return _userProvider.updateUserNameToFirebase(userId, name);
  }

  // Registra a chave pública deste aparelho na API; lança erro se não conseguir
  Future<void> createPublicKey(PublicKeyModel publicKeyModel) async {
    return _userProvider.savePublicKey(publicKeyModel);
  }

   Future<void> saveLocalSelectedCity(String cityName) async {
    return _userProvider.saveLocalSelectedCity(cityName);}

     Future<void> clearLocalSelectedCity() async {
    return _userProvider.clearLocalSelectedCity();
  }
}
