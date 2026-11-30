import 'package:hive/hive.dart';
import 'package:redescomunicacionais/app/modules/utils/components/date_parser.dart';

part 'public_key_package.g.dart';

@HiveType(typeId: 3)
class PublicKeyPackage extends HiveObject {
 
  @HiveField(4, defaultValue: <String, List<String>>{})
  final Map<String, List<String>> publicKeys;

  @HiveField(1)
  final String sender;

  @HiveField(2)
  final DateTime timestamp;

  @HiveField(3)
  final String signature;

  PublicKeyPackage({
    required this.publicKeys,
    required this.sender,
    required this.timestamp,
    required this.signature,
  });

  factory PublicKeyPackage.fromJson(Map<String, dynamic> json) {
    return PublicKeyPackage(
      publicKeys: _parsePublicKeys(json['publicKeys']),
      sender: json['sender'] as String? ?? '',
      timestamp: DateParser.parse(json['timestamp']) ?? DateTime.now(),
      signature: json['signature'] as String? ?? '',
    );
  }

  /// Chaves de um e-mail, da atual [0] para as mais antigas. Vazia se não houver.
  /// Procura o e-mail exato e, se não achar, ignora maiúsculas/minúsculas e
  /// espaços (o mesmo e-mail pode chegar com caixa diferente).
  List<String> keysByEmail(String email) {
    final List<String>? exact = publicKeys[email];
    if (exact != null) return exact;

    final String normalized = email.trim().toLowerCase();
    for (final entry in publicKeys.entries) {
      if (entry.key.trim().toLowerCase() == normalized) return entry.value;
    }
    return const [];
  }

  // ==========================================
  // SERIALIZAÇÃO PARA A DTN (String ISO-8601 em UTC, igual ao texto assinado:
  // o Hive devolve a data em horário local, e sem o "Z" um aparelho em outro
  // fuso entenderia outra hora)
  // ==========================================
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {
      'publicKeys': publicKeys,
      'sender': sender,
      'timestamp': DateParser.toJsIso(timestamp),
      'signature': signature,
    };

    data.removeWhere((key, value) => value == null);

    return data;
  }

  // ==========================================
  // SERIALIZAÇÃO PARA O FIREBASE (Preserva DateTime nativo)
  // ==========================================
  Map<String, dynamic> toFirebase() {
    final Map<String, dynamic> data = {
      'publicKeys': publicKeys,
      'sender': sender,
      'timestamp': timestamp,
      'signature': signature,
    };

    data.removeWhere((key, value) => value == null);

    return data;
  }

  // Alias para retrocompatibilidade
  Map<String, dynamic> toMap() => toFirebase();

  static Map<String, List<String>> _parsePublicKeys(dynamic value) {
    if (value is! Map) return {};
    return value.map(
      (email, keys) => MapEntry(
        email as String,
        keys is List ? keys.map((k) => k.toString()).toList() : <String>[],
      ),
    );
  }
}
