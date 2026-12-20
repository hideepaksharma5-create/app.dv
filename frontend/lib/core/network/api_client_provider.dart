import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:students_own_ai/core/network/api_client.dart';

/// Shared HTTP API client provider disposed automatically with Riverpod scope.
final apiClientProvider = Provider<ApiClient>((ref) {
  final client = ApiClient();
  ref.onDispose(client.dispose);
  return client;
});
