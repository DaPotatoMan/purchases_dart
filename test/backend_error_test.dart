import 'package:flutter_test/flutter_test.dart';
import 'package:purchases_dart/src/helper/backend_error.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

void main() {
  test('maps invalid subscriber attributes error', () {
    final e = backendErrorToPlatformException({
      'code': 7263,
      'message': 'Some subscriber attributes keys were unable to be saved.',
      'attribute_errors': [
        {'key_name': r'$email', 'message': 'Email address is not valid.'},
      ],
    })!;

    expect(PurchasesErrorHelper.getErrorCode(e),
        PurchasesErrorCode.invalidSubscriberAttributesError);
    final error =
        PurchasesError.fromJson(Map<String, dynamic>.from(e.details as Map));
    expect(error.code, PurchasesErrorCode.invalidSubscriberAttributesError);
    expect((e.details as Map)['attributeErrors'], hasLength(1));
  });

  test('maps unknown backend code to unknownBackendError', () {
    final e = backendErrorToPlatformException({'code': 1, 'message': 'x'})!;
    expect(PurchasesErrorHelper.getErrorCode(e),
        PurchasesErrorCode.unknownBackendError);
    expect(e.message, 'Backend Code: 1 - x');
  });

  test('returns null for non backend error bodies', () {
    expect(backendErrorToPlatformException(null), isNull);
    expect(backendErrorToPlatformException('oops'), isNull);
  });
}
