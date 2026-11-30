import 'package:redescomunicacionais/app/modules/user/data/model/user_model.dart';
import 'package:redescomunicacionais/app/modules/user/data/provider/user_provider.dart';
import 'package:redescomunicacionais/app/modules/dtn/security/model/public_key_model.dart';
import 'package:redescomunicacionais/app/modules/dtn/security/model/signing_device.dart';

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
  Future<void> createPublicKey(PublicKeyModel publicKeyModel,
      {required String deviceId, required String deviceName}) async {
    return _userProvider.savePublicKey(publicKeyModel,
        deviceId: deviceId, deviceName: deviceName);
  }

  // Cargo, aparelhos da conta e situação deste aparelho; lança erro sem internet
  Future<SigningAccountStatus> getSigningKeyStatus(String deviceId) {
    return _userProvider.getSigningKeyStatus(deviceId);
  }

  // Aparelhos que assinam por uma conta (dono ou admin)
  Future<List<SigningDevice>> listSigningDevices(String email) {
    return _userProvider.listSigningDevices(email);
  }

  // Remove um aparelho da conta (dono ou admin)
  Future<void> removeSigningDevice(String email, String deviceId) {
    return _userProvider.removeSigningDevice(email, deviceId);
  }

   Future<void> saveLocalSelectedCity(String cityName) async {
    return _userProvider.saveLocalSelectedCity(cityName);}

     Future<void> clearLocalSelectedCity() async {
    return _userProvider.clearLocalSelectedCity();
  }
}
