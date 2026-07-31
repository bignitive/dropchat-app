import 'package:url_launcher/url_launcher.dart';

import '../ads/ad_policy.dart';
import '../ads/ad_service.dart';
import '../config/app_preferences.dart';
import '../data/app_database.dart';
import '../data/models/send_record.dart';
import '../data/repositories/message_repository.dart';
import '../data/repositories/number_repository.dart';
import '../data/repositories/send_repository.dart';
import 'phone_normalizer.dart';

enum SendOutcome { launched, whatsappMissing, invalidNumber, emptyBody, failed }

class SendResult {
  const SendResult(this.outcome, {this.messageId, this.numberId, this.body});

  final SendOutcome outcome;
  final int? messageId;
  final int? numberId;

  /// The body as sent, so the caller can offer "copy message" on failure.
  final String? body;

  bool get isSuccess => outcome == SendOutcome.launched;
}

final sendService = SendService();

/// Saves a message and hands it to WhatsApp.
///
/// Persistence happens *before* the handoff so nothing is ever lost, even if
/// WhatsApp is missing or the user never comes back.
class SendService {
  Future<SendResult> send({
    required String title,
    required String body,
    required String countryCode,
    required String rawNational,
    int? existingMessageId,
  }) async {
    final trimmedBody = body.trim();
    if (trimmedBody.isEmpty) {
      return const SendResult(SendOutcome.emptyBody);
    }

    final waDigits = _whatsAppDigits(countryCode, rawNational);
    if (waDigits == null) {
      return const SendResult(SendOutcome.invalidNumber);
    }

    // Step 1 — persist everything in one transaction. A partial write here
    // would leave a message with no history or a number with no message.
    final db = await AppDatabase.instance();
    late final int messageId;
    late final int numberId;
    late final int sendId;

    await db.transaction((txn) async {
      final number = await numberRepo.upsert(
        countryCode: countryCode,
        rawNational: rawNational,
        txn: txn,
      );
      numberId = number.id!;

      if (existingMessageId != null) {
        messageId = existingMessageId;
        await messageRepo.update(
          messageId,
          title: title,
          body: body,
          txn: txn,
        );
      } else {
        messageId = await messageRepo.create(
          title: title,
          body: body,
          txn: txn,
        );
      }

      sendId = await sendRepo.record(
        messageId: messageId,
        numberId: numberId,
        bodySnapshot: body,
        txn: txn,
      );

      await messageRepo.markSent(
        messageId,
        numberId: numberId,
        at: DateTime.now(),
        txn: txn,
      );
    });

    // Step 2 — pace the interstitial. Persisted, so the cadence survives
    // restarts rather than resetting to zero on every cold start.
    final sendCount = await AppPreferences.incrementSendCount();
    final showInterstitial =
        sendCount % AdPolicy.interstitialEveryNSends == 0;

    // Step 3 — stop the app-open ad firing when the user returns from
    // WhatsApp. Must happen before the launch, not after.
    AdService.instance.suppressNextAppOpen();

    // Step 4 — launch, optionally behind the interstitial. showThenRun
    // guarantees the launch runs even if the ad never loads or never
    // dismisses.
    var outcome = SendOutcome.failed;
    Future<void> launch() async {
      outcome = await _launchWhatsApp(waDigits, body);
    }

    if (showInterstitial) {
      await AdService.instance.interstitial.showThenRun(launch);
    } else {
      await launch();
    }

    if (outcome != SendOutcome.launched) {
      await sendRepo.markStatus(sendId, SendStatus.failed);
    }

    return SendResult(
      outcome,
      messageId: messageId,
      numberId: numberId,
      body: body,
    );
  }

  /// Records a send that the caller has already validated, reusing an existing
  /// stored number. Used by the resend flow.
  Future<SendResult> resend({
    required int messageId,
    required String title,
    required String body,
    required String countryCode,
    required String rawNational,
  }) => send(
    title: title,
    body: body,
    countryCode: countryCode,
    rawNational: rawNational,
    existingMessageId: messageId,
  );

  String? _whatsAppDigits(String countryCode, String rawNational) =>
      PhoneNormalizer.toWhatsAppDigits(countryCode, rawNational);

  Future<SendOutcome> _launchWhatsApp(String digits, String body) async {
    final uri = Uri.parse(
      'https://wa.me/$digits?text=${Uri.encodeComponent(body)}',
    );
    try {
      // Requires the https VIEW intent in AndroidManifest <queries>; without
      // it this returns false on Android 11+ even when WhatsApp is installed.
      if (!await canLaunchUrl(uri)) return SendOutcome.whatsappMissing;

      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      return launched ? SendOutcome.launched : SendOutcome.whatsappMissing;
    } catch (_) {
      // Deliberately surfaced rather than swallowed: the old share sheet
      // caught this and left the user with no feedback at all.
      return SendOutcome.failed;
    }
  }
}
