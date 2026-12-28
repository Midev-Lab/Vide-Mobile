import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:vide/models/chat_quota_model.dart';
import 'package:vide/services/chat_quota_service.dart';

final chatQuotaServiceProvider = Provider<ChatQuotaService>((ref) {
  if (kDebugMode) {
    const override = String.fromEnvironment(
      'VIDE_DEBUG_CHAT_QUOTA',
      defaultValue: 'unknown',
    );
    return DebugChatQuotaService.fromOverride(override);
  }
  return const UnknownChatQuotaService();
});

final chatQuotaProvider = StreamProvider<ChatQuotaModel>((ref) {
  return ref.watch(chatQuotaServiceProvider).watch();
});
