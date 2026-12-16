part of '../../flutter_voximplant_calls.dart';

/// Parameters of a call created or answered by the client.
class CallSettings {
  /// Creates call settings.
  ///
  /// [callKitSupport] enables CallKit for this call on iOS. The value is
  /// ignored on other platforms. The default is `false`.
  const CallSettings({
    this.customData,
    this.extraHeaders,
    this.callKitSupport = false,
  });

  /// Custom string associated with the call session.
  final String? customData;

  /// Headers sent to the Voximplant cloud.
  ///
  /// Names should begin with `X-` to be processed by the SDK.
  final Map<String, String>? extraHeaders;

  /// Whether CallKit integration is enabled for this call.
  ///
  /// iOS only.
  final bool callKitSupport;
}
