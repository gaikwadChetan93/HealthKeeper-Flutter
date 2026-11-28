import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../api/api_config.dart';
import '../auth/auth_controller.dart';
import '../models/privacy_notice.dart';

/// The privacy notice; the same for everyone, so it's read without signing in.
final privacyNoticeProvider =
    FutureProvider.autoDispose<PrivacyNotice>((ref) async {
  final data =
      await ref.read(apiClientProvider).get('/v1/public/privacy-notice');
  return PrivacyNotice.fromJson(data as Map<String, dynamic>);
});

/// What this person has agreed to: purpose -> granted.
final consentsProvider =
    FutureProvider.autoDispose<Map<String, bool>>((ref) async {
  final data = await ref.read(authProvider.notifier).consents();
  return {
    for (final c in data['consents'] as List)
      (c as Map)['purpose'] as String: c['granted'] as bool,
  };
});

/// Consent purposes, as the API names them.
abstract final class ConsentPurpose {
  static const healthData = 'health_data_processing';
  static const terms = 'terms_of_service';
  static const privacy = 'privacy_policy';
  static const analytics = 'product_analytics';
}

/// Opens a policy page ("privacy", "terms", "health-data") in the browser.
Future<void> openPolicy(
    BuildContext context, PrivacyNotice notice, String key) async {
  final link = notice.links[key];
  if (link == null) return;
  final url =
      Uri.parse(link.startsWith('http') ? link : '${ApiConfig.baseUrl}$link');
  final ok = await launchUrl(url, mode: LaunchMode.externalApplication);
  if (!ok && context.mounted) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('Couldn’t open $url')));
  }
}

/// A question, complaint or request about your data, and its status.
class PrivacyRequest {
  final String id;
  final String topic;
  final String message;

  /// open | answered | closed
  final String status;
  final String? response;
  final DateTime createdAt;
  final DateTime dueAt;

  const PrivacyRequest({
    required this.id,
    required this.topic,
    required this.message,
    required this.status,
    required this.response,
    required this.createdAt,
    required this.dueAt,
  });

  factory PrivacyRequest.fromJson(Map<String, dynamic> j) => PrivacyRequest(
        id: j['id'] as String,
        topic: j['topic'] as String,
        message: j['message'] as String,
        status: j['status'] as String,
        response: j['response'] as String?,
        createdAt: DateTime.parse(j['created_at'] as String).toLocal(),
        dueAt: DateTime.parse(j['due_at'] as String).toLocal(),
      );
}

final privacyRequestsProvider =
    FutureProvider.autoDispose<List<PrivacyRequest>>((ref) async {
  final data = await ref.read(apiClientProvider).get('/v1/me/privacy-requests')
      as Map<String, dynamic>;
  return [
    for (final r in data['items'] as List)
      PrivacyRequest.fromJson(r as Map<String, dynamic>)
  ];
});

/// The person named to exercise your rights if you die or can't act yourself.
typedef Nominee = ({
  String name,
  String relation,
  String? email,
  String? phone
});

final nomineeProvider = FutureProvider.autoDispose<Nominee?>((ref) async {
  final data = await ref.read(apiClientProvider).get('/v1/me/nominee')
      as Map<String, dynamic>;
  final n = data['nominee'] as Map<String, dynamic>?;
  if (n == null) return null;
  return (
    name: n['name'] as String,
    relation: n['relation'] as String,
    email: n['email'] as String?,
    phone: n['phone'] as String?,
  );
});

final privacyActionsProvider = Provider((ref) => PrivacyActions(ref));

class PrivacyActions {
  final Ref _ref;
  const PrivacyActions(this._ref);

  Future<void> sendRequest(String topic, String message) async {
    await _ref.read(apiClientProvider).post('/v1/me/privacy-requests',
        body: {'topic': topic, 'message': message.trim()});
    _ref.invalidate(privacyRequestsProvider);
  }

  Future<void> saveNominee(Nominee n) async {
    await _ref.read(apiClientProvider).put('/v1/me/nominee', body: {
      'name': n.name.trim(),
      'relation': n.relation.trim(),
      if (n.email?.trim().isNotEmpty ?? false) 'email': n.email!.trim(),
      if (n.phone?.trim().isNotEmpty ?? false) 'phone': n.phone!.trim(),
    });
    _ref.invalidate(nomineeProvider);
  }

  Future<void> removeNominee() async {
    await _ref.read(apiClientProvider).delete('/v1/me/nominee');
    _ref.invalidate(nomineeProvider);
  }
}
