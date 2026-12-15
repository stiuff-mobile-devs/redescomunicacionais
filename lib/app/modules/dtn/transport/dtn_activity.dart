import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

// Atividade da troca entre aparelhos (DTN) em eventos estruturados, para o
// painel do usuário. O log técnico (debugPrint) continua à parte.

enum DtnEventType {
  started,
  stopped,
  notSupported,
  permissionDenied,
  deviceFound,
  connected,
  disconnected,
  // Notícia com assinatura válida, gravada neste aparelho
  newsReceived,
  // Notícia ainda não confirmada: não é exibida, só repassada
  newsRelayed,
  newsSent,
  keysUpdated,
  error,
}

class DtnEvent {
  final DtnEventType type;
  final DateTime time;
  // Número anônimo do aparelho na sessão ("Aparelho próximo N")
  final int? deviceNumber;
  final String? newsId;
  // Só para notícias verificadas (as não confirmadas não mostram título)
  final String? newsTitle;

  const DtnEvent({
    required this.type,
    required this.time,
    this.deviceNumber,
    this.newsId,
    this.newsTitle,
  });

  bool get opensNews =>
      newsId != null &&
      (type == DtnEventType.newsReceived || type == DtnEventType.newsSent);
}

// Arquivo (notícia) em transferência, para a barra de progresso
class DtnTransfer {
  final int payloadId;
  final bool incoming;
  final String? newsTitle;
  final int bytes;
  final int total;

  const DtnTransfer({
    required this.payloadId,
    required this.incoming,
    this.newsTitle,
    this.bytes = 0,
    this.total = 0,
  });

  double? get progress => total > 0 ? (bytes / total).clamp(0.0, 1.0) : null;

  DtnTransfer withBytes(int bytes, int total) => DtnTransfer(
        payloadId: payloadId,
        incoming: incoming,
        newsTitle: newsTitle,
        bytes: bytes,
        total: total,
      );
}

class DtnActivity {
  static const int _maxEvents = 100;
  static const String _statsKey = 'dtn_daily_stats';

  final RxList<DtnEvent> events = <DtnEvent>[].obs;
  final RxMap<int, DtnTransfer> transfers = <int, DtnTransfer>{}.obs;
  final RxBool running = false.obs;

  // Contadores do dia (zeram quando muda o dia; guardados no GetStorage)
  final RxInt received = 0.obs;
  final RxInt sent = 0.obs;
  final RxInt devicesFound = 0.obs;
  final RxInt relayed = 0.obs;
  String _statsDay = '';

  // endpointId → número anônimo, enquanto o app está aberto
  final Map<String, int> _deviceNumbers = {};

  DtnActivity() {
    _loadStats();
  }

  // Número anônimo do aparelho; o primeiro encontro conta no dia
  int deviceNumber(String endpointId) {
    final int? existing = _deviceNumbers[endpointId];
    if (existing != null) return existing;
    final int number = _deviceNumbers.length + 1;
    _deviceNumbers[endpointId] = number;
    _rollDay();
    devicesFound.value++;
    _saveStats();
    return number;
  }

  bool isKnownDevice(String endpointId) => _deviceNumbers.containsKey(endpointId);

  void log(DtnEventType type,
      {String? endpointId, String? newsId, String? newsTitle}) {
    _rollDay();
    final int? number = endpointId == null ? null : deviceNumber(endpointId);
    events.insert(
      0,
      DtnEvent(
        type: type,
        time: DateTime.now(),
        deviceNumber: number,
        newsId: newsId,
        newsTitle: newsTitle,
      ),
    );
    if (events.length > _maxEvents) {
      events.removeRange(_maxEvents, events.length);
    }

    switch (type) {
      case DtnEventType.newsReceived:
        received.value++;
      case DtnEventType.newsSent:
        sent.value++;
      case DtnEventType.newsRelayed:
        relayed.value++;
      default:
        return;
    }
    _saveStats();
  }

  void startTransfer(int payloadId, {required bool incoming, String? newsTitle}) {
    transfers[payloadId] = DtnTransfer(
        payloadId: payloadId, incoming: incoming, newsTitle: newsTitle);
  }

  // Só atualiza arquivos registrados (mensagens pequenas não têm barra)
  void updateTransfer(int payloadId, int bytes, int total) {
    final DtnTransfer? current = transfers[payloadId];
    if (current == null) return;
    transfers[payloadId] = current.withBytes(bytes, total);
  }

  void endTransfer(int payloadId) => transfers.remove(payloadId);

  void clearTransfers() => transfers.clear();

  // ---------------------------------------------------------------------------
  // Contadores do dia
  // ---------------------------------------------------------------------------
  static String _today() {
    final now = DateTime.now();
    return '${now.year}-${now.month}-${now.day}';
  }

  void _rollDay() {
    final String today = _today();
    if (_statsDay == today) return;
    _statsDay = today;
    received.value = 0;
    sent.value = 0;
    devicesFound.value = 0;
    relayed.value = 0;
    _saveStats();
  }

  void _loadStats() {
    try {
      final dynamic data = GetStorage().read(_statsKey);
      if (data is Map && data['day'] == _today()) {
        _statsDay = _today();
        int read(String key) => data[key] is int ? data[key] as int : 0;
        received.value = read('received');
        sent.value = read('sent');
        devicesFound.value = read('devices');
        relayed.value = read('relayed');
        return;
      }
    } catch (e) {
      debugPrint('DtnActivity: contadores não carregados: $e');
    }
    _rollDay();
  }

  void _saveStats() {
    try {
      GetStorage().write(_statsKey, {
        'day': _statsDay,
        'received': received.value,
        'sent': sent.value,
        'devices': devicesFound.value,
        'relayed': relayed.value,
      });
    } catch (e) {
      debugPrint('DtnActivity: contadores não salvos: $e');
    }
  }
}
