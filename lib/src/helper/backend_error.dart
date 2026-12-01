import 'package:flutter/services.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

/// Maps a RevenueCat backend error code to a [PurchasesErrorCode], following
/// the web SDK. Only codes reachable from the endpoints this package calls
/// (customer info, offerings, products, virtual currencies, attributes).
///
/// Returns null for unknown codes.
PurchasesErrorCode? _mapBackendErrorCode(int code) => switch (code) {
      7000 => PurchasesErrorCode.configurationError, // invalid platform
      7224 || 7225 => PurchasesErrorCode.invalidCredentialsError,
      7110 || 7114 || 7226 => PurchasesErrorCode.unexpectedBackendResponseError,
      7220 || 7256 => PurchasesErrorCode.invalidAppUserIdError,
      7259 => PurchasesErrorCode.customerInfoError, // subscriber not found
      7263 || 7264 => PurchasesErrorCode.invalidSubscriberAttributesError,
      7629 || 7638 => PurchasesErrorCode.operationAlreadyInProgressError,
      7662 => PurchasesErrorCode.unsupportedError, // product ids malformed
      _ => null,
    };

/// Converts a RevenueCat backend error body into a [PlatformException]
/// matching the native SDKs, so [PurchasesErrorHelper.getErrorCode] and
/// [PurchasesError.fromJson] (on `details`) work as usual.
///
/// Returns null if [body] is not a backend error.
PlatformException? backendErrorToPlatformException(Object? body) {
  if (body is! Map || body['code'] is! num) return null;
  final backendCode = (body['code'] as num).toInt();
  final backendMessage = body['message']?.toString() ?? '';
  final mappedCode = _mapBackendErrorCode(backendCode);
  final code = mappedCode ?? PurchasesErrorCode.unknownBackendError;
  final underlyingErrorMessage = mappedCode != null
      ? backendMessage
      : 'Backend Code: $backendCode - $backendMessage';

  return PlatformException(
    code: code.index.toString(),
    message: underlyingErrorMessage,
    details: {
      'code': code.index,
      'message': underlyingErrorMessage,
      'underlyingErrorMessage': underlyingErrorMessage,
      'readableErrorCode': code.name,
      if (body['attribute_errors'] != null)
        'attributeErrors': body['attribute_errors'],
    },
  );
}
