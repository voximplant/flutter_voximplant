part of '../../flutter_voximplant_calls.dart';

Map<String, String>? _headersFromDto(Map<String, String>? headers) {
  if (headers == null) {
    return null;
  }
  return Map<String, String>.from(headers);
}

CallDisconnectReason _disconnectReasonFromDto(CallDisconnectReasonDto reason) {
  return switch (reason) {
    CallDisconnectReasonDto.answeredElsewhere =>
      CallDisconnectReason.answeredElsewhere,
    CallDisconnectReasonDto.connectionLost =>
      CallDisconnectReason.connectionLost,
    CallDisconnectReasonDto.localEnded => CallDisconnectReason.localEnded,
    CallDisconnectReasonDto.remoteEnded => CallDisconnectReason.remoteEnded,
  };
}

CallSettingsDto _toCallSettingsDto(CallSettings settings) {
  return CallSettingsDto(
    customData: settings.customData,
    extraHeaders: settings.extraHeaders == null
        ? null
        : Map<String, String>.from(settings.extraHeaders!),
    callKitSupport: settings.callKitSupport,
  );
}

/// Maps `PlatformException.code` from the platform plugin to [CallError].
CallException _callExceptionFromPlatform(PlatformException error) {
  return CallException(
    _callErrorFromPlatformCode(error.code) ?? CallError.internalError,
    message: error.message,
  );
}

/// Maps `PlatformException.code` from the platform plugin to [CallError].
CallError? _callErrorFromPlatformCode(String code) {
  return switch (code) {
    'alreadyInThisState' => CallError.alreadyInThisState,
    'cameraNotFound' => CallError.cameraNotFound,
    'callNotFound' => CallError.callNotFound,
    'clientNotLoggedIn' => CallError.clientNotLoggedIn,
    'incorrectOperation' => CallError.incorrectOperation,
    'internalError' => CallError.internalError,
    'interrupted' => CallError.interrupted,
    'invalidArgument' => CallError.invalidArgument,
    'invalidCallState' => CallError.invalidCallState,
    'mediaIsOnHold' => CallError.mediaIsOnHold,
    'missingPermission' => CallError.missingPermission,
    // Apple VICallErrorType.permissionRequired (call methods, not createCall).
    'permissionRequired' => CallError.missingPermission,
    'operationIsNotSupported' => CallError.operationIsNotSupported,
    'rejected' => CallError.rejected,
    'rejectedByUser' => CallError.rejectedByUser,
    'timeout' => CallError.timeout,
    'unknown' => CallError.unknown,
    _ => null,
  };
}
