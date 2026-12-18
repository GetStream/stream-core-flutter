import 'dart:convert';

import 'package:stream_core/src/user/stream_jwt.dart';
import 'package:test/test.dart';

import '../helpers/jwt.dart';

void main() {
  test('reads the signed example token from RFC 7519', () {
    // RFC 7519, section 3.1.
    const token =
        'eyJ0eXAiOiJKV1QiLA0KICJhbGciOiJIUzI1NiJ9'
        '.eyJpc3MiOiJqb2UiLA0KICJleHAiOjEzMDA4MTkzODAsDQogImh0dHA6Ly9leGFtcGxlLmNvbS9pc19yb290Ijp0cnVlfQ'
        '.dBjftJeZ4CVP-mB92K27uhbUJU1p1r_wW1gFWFOEjXk';

    final jwt = StreamJwt.parse(token);

    expect(jwt.claims, {'iss': 'joe', 'exp': 1300819380, 'http://example.com/is_root': true});
  });

  test('reads the unsecured example token from RFC 7519, which has an empty signature', () {
    // RFC 7519, section 6.1.
    const token =
        'eyJhbGciOiJub25lIn0'
        '.eyJpc3MiOiJqb2UiLA0KICJleHAiOjEzMDA4MTkzODAsDQogImh0dHA6Ly9leGFtcGxlLmNvbS9pc19yb290Ijp0cnVlfQ'
        '.';

    final jwt = StreamJwt.parse(token);

    expect(jwt.claims, {'iss': 'joe', 'exp': 1300819380, 'http://example.com/is_root': true});
  });

  test('reads a token whose segments keep their base64url padding', () {
    final token = encodeTestJwt({'user_id': 'jane'}, padded: true);

    final jwt = StreamJwt.parse(token);

    expect(jwt.userId, 'jane');
  });

  test('reads a token whose signature keeps its base64url padding', () {
    final token = encodeTestJwt({'user_id': 'jane'}, signature: 'c2lnbmE=');

    final jwt = StreamJwt.parse(token);

    expect(jwt.userId, 'jane');
  });

  test('does not check the signature', () {
    final token = encodeTestJwt({'user_id': 'jane'}, signature: encodeTestBytes(utf8.encode('not a real signature')));

    final jwt = StreamJwt.parse(token);

    expect(jwt.userId, 'jane');
  });

  test('refuses an empty string', () {
    _expectRefused('', 'expected 3 parts');
  });

  test('refuses a token with fewer than three parts', () {
    final token = encodeTestJwt({'user_id': 'jane'});
    final twoParts = token.substring(0, token.lastIndexOf('.'));

    _expectRefused(twoParts, 'expected 3 parts separated by ".", found 2');
  });

  test('refuses a token with more than three parts', () {
    _expectRefused('${encodeTestJwt({'user_id': 'jane'})}.extra', 'found 4');
  });

  test('refuses an encrypted token, which has five parts', () {
    _expectRefused('aGVhZGVy.a2V5.aXY.Y2lwaGVydGV4dA.dGFn', 'found 5');
  });

  test('refuses a header that is not base64url', () {
    _expectRefused('!!!.${encodeTestSegment({'user_id': 'jane'})}.c2ln', 'the header is not base64url');
  });

  test('refuses a payload that is not base64url', () {
    _expectRefused('${encodeTestSegment({'alg': 'none'})}.!!!.c2ln', 'the payload is not base64url');
  });

  test('refuses a payload whose length cannot be base64url', () {
    final token = encodeTestJwt({'user_id': 'jane'});
    final parts = token.split('.');

    _expectRefused('${parts[0]}.${parts[1]}a.${parts[2]}', 'the payload is not base64url');
  });

  test('refuses a signature that is not base64url', () {
    _expectRefused(encodeTestJwt({'user_id': 'jane'}, signature: '!!!'), 'the signature is not base64url');
  });

  test('refuses a percent-escaped character', () {
    _expectRefused(encodeTestJwt({'user_id': 'jane'}, signature: 'c2ln%41'), 'the signature is not base64url');
  });

  test('refuses surrounding whitespace', () {
    _expectRefused(' ${encodeTestJwt({'user_id': 'jane'})} ', 'is not base64url');
  });

  test('refuses a header that is not JSON', () {
    final token = '${encodeTestBytes(utf8.encode('not json'))}.${encodeTestSegment({'user_id': 'jane'})}.c2ln';

    _expectRefused(token, 'the header is not JSON');
  });

  test('refuses a payload that is not JSON', () {
    final token = '${encodeTestSegment({'alg': 'none'})}.${encodeTestBytes(utf8.encode('not json'))}.c2ln';

    _expectRefused(token, 'the payload is not JSON');
  });

  test('refuses a payload that is not UTF-8', () {
    final token = '${encodeTestSegment({'alg': 'none'})}.${encodeTestBytes([0xff, 0xfe, 0xfd])}.c2ln';

    _expectRefused(token, 'the payload is not JSON');
  });

  test('refuses an empty header', () {
    _expectRefused('.${encodeTestSegment({'user_id': 'jane'})}.c2ln', 'the header is not JSON');
  });

  test('refuses a header that is JSON but not an object', () {
    _expectRefused(encodeTestJwt({'user_id': 'jane'}, header: ['alg', 'none']), 'the header is not a JSON object');
  });

  test('refuses a payload that is a JSON array', () {
    _expectRefused(encodeTestJwt(['jane']), 'the payload is not a JSON object');
  });

  test('refuses a payload that is a JSON string', () {
    _expectRefused(encodeTestJwt('jane'), 'the payload is not a JSON object');
  });

  test('refuses a payload that is JSON null', () {
    _expectRefused(encodeTestJwt(null), 'the payload is not a JSON object');
  });
}

void _expectRefused(String token, String reason) {
  expect(
    () => StreamJwt.parse(token),
    throwsA(
      isA<FormatException>()
          .having((it) => it.message, 'message', contains(reason))
          .having((it) => it.source, 'source', isNull)
          .having((it) => '$it', 'description', token.trim().isEmpty ? anything : isNot(contains(token.trim()))),
    ),
  );
}
