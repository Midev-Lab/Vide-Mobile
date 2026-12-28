import 'package:vide/models/chat_quota_model.dart';

abstract interface class ChatQuotaService {
  Future<ChatQuotaModel> fetch();

  Stream<ChatQuotaModel> watch();
}

class UnknownChatQuotaService implements ChatQuotaService {
  const UnknownChatQuotaService();

  static const _unknownQuota = ChatQuotaModel(remaining: null);

  @override
  Future<ChatQuotaModel> fetch() async => _unknownQuota;

  @override
  Stream<ChatQuotaModel> watch() => Stream<ChatQuotaModel>.value(_unknownQuota);
}

class DebugChatQuotaService implements ChatQuotaService {
  const DebugChatQuotaService(this.quota);

  final ChatQuotaModel quota;

  factory DebugChatQuotaService.fromOverride(String value) {
    final remaining = switch (value) {
      'unknown' => null,
      '0' => 0,
      '1' => 1,
      '5' => 5,
      _ => throw FormatException(
        'VIDE_DEBUG_CHAT_QUOTA must be unknown, 0, 1, or 5.',
        value,
      ),
    };
    return DebugChatQuotaService(ChatQuotaModel(remaining: remaining));
  }

  @override
  Future<ChatQuotaModel> fetch() async => quota;

  @override
  Stream<ChatQuotaModel> watch() => Stream<ChatQuotaModel>.value(quota);
}
