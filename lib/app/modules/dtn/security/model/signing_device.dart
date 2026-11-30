import 'package:redescomunicacionais/app/modules/utils/components/date_parser.dart';

// Aparelho que assina matérias por uma conta (vem da API; não vai para o
// Hive). Cada aparelho tem a própria chave; a privada nunca sai dele.
class SigningDevice {
  // Chave antiga, de versões anteriores do app, ainda sem aparelho
  static const String legacyId = 'legacy';

  final String deviceId;
  final String deviceName;
  final DateTime? createdAt;

  const SigningDevice({
    required this.deviceId,
    required this.deviceName,
    this.createdAt,
  });

  bool get isLegacy => deviceId == legacyId;

  // Leitura tolerante: item inválido vira null (quem chama descarta)
  static SigningDevice? fromMap(dynamic value) {
    if (value is! Map) return null;
    final dynamic id = value['deviceId'];
    if (id is! String || id.isEmpty) return null;
    final dynamic name = value['deviceName'];
    return SigningDevice(
      deviceId: id,
      deviceName: name is String ? name : '',
      createdAt: DateParser.parse(value['createdAt']),
    );
  }

  static List<SigningDevice> listFrom(dynamic value) {
    if (value is! List) return const [];
    return value.map(fromMap).whereType<SigningDevice>().toList();
  }
}

// Resposta do getSigningKeyStatus: cargo, aparelhos da conta e a situação
// deste aparelho
class SigningAccountStatus {
  final String role;
  final int maxDevices;
  final List<SigningDevice> devices;
  // Chave pública registrada para este aparelho (null se não tem)
  final String? deviceKey;
  // Este aparelho foi removido pelo dono ou por um admin
  final bool deviceRemoved;
  // Chave antiga sem aparelho, que este aparelho pode assumir se for a dele
  final String? legacyPublicKey;

  const SigningAccountStatus({
    required this.role,
    required this.maxDevices,
    required this.devices,
    this.deviceKey,
    this.deviceRemoved = false,
    this.legacyPublicKey,
  });

  bool get limitReached => devices.length >= maxDevices;

  factory SigningAccountStatus.fromMap(Map<dynamic, dynamic> data, String fallbackRole) {
    String? text(dynamic v) => v is String && v.isNotEmpty ? v : null;
    final dynamic max = data['maxDevices'];
    return SigningAccountStatus(
      role: text(data['role']) ?? fallbackRole,
      maxDevices: max is int && max > 0 ? max : 3,
      devices: SigningDevice.listFrom(data['devices']),
      deviceKey: text(data['deviceKey']),
      deviceRemoved: data['deviceRemoved'] == true,
      legacyPublicKey: text(data['legacyPublicKey']),
    );
  }
}
