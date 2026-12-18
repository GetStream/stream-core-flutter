import 'package:stream_core/stream_core.dart';
import 'package:test/test.dart';

import '../helpers/jwt.dart';

void main() {
  test('reads every registered claim', () {
    final jwt = Jwt.parse(
      encodeTestJwt({
        'iss': 'https://issuer.example',
        'sub': 'subject-1',
        'aud': ['chat', 'video'],
        'exp': 1900000000,
        'nbf': 1800000000,
        'iat': 1800000001,
        'jti': 'token-1',
      }),
    );

    expect(jwt.issuer, 'https://issuer.example');
    expect(jwt.subject, 'subject-1');
    expect(jwt.audience, ['chat', 'video']);
    expect(jwt.expiresAt, DateTime.utc(2030, 3, 17, 17, 46, 40));
    expect(jwt.notBefore, DateTime.utc(2027, 1, 15, 8));
    expect(jwt.issuedAt, DateTime.utc(2027, 1, 15, 8, 0, 1));
    expect(jwt.jwtId, 'token-1');
  });

  test('reads the user ID from the user_id claim', () {
    final jwt = Jwt.parse(encodeTestJwt({'user_id': 'jane'}));

    expect(jwt.userId, 'jane');
  });

  test('reads a user ID outside ASCII as written', () {
    final jwt = Jwt.parse(encodeTestJwt({'user_id': 'jösé-用户-🙂'}));

    expect(jwt.userId, 'jösé-用户-🙂');
  });

  test('reads an empty user ID as written', () {
    final jwt = Jwt.parse(encodeTestJwt({'user_id': ''}));

    expect(jwt.userId, isEmpty);
  });

  test('reports a claim the token leaves out as null', () {
    final jwt = Jwt.parse(encodeTestJwt(<String, Object?>{}));

    expect(
      [jwt.issuer, jwt.subject, jwt.audience, jwt.expiresAt, jwt.notBefore, jwt.issuedAt, jwt.jwtId, jwt.userId],
      everyElement(isNull),
    );
  });

  test('reports a claim set to null as null', () {
    final jwt = Jwt.parse(encodeTestJwt({'exp': null, 'user_id': null}));

    expect(jwt.expiresAt, isNull);
    expect(jwt.userId, isNull);
  });

  test('reads a single audience as a list of one', () {
    final jwt = Jwt.parse(encodeTestJwt({'aud': 'chat'}));

    expect(jwt.audience, ['chat']);
  });

  test('reads a time written as a decimal', () {
    final jwt = Jwt.parse(encodeTestJwt({'exp': 1300819380.0}));

    expect(jwt.expiresAt, DateTime.utc(2011, 3, 22, 18, 43));
  });

  test('rounds a time to the nearest second', () {
    final roundedDown = Jwt.parse(encodeTestJwt({'exp': 1300819380.4}));
    final roundedUp = Jwt.parse(encodeTestJwt({'exp': 1300819380.5}));

    expect(roundedDown.expiresAt, DateTime.utc(2011, 3, 22, 18, 43));
    expect(roundedUp.expiresAt, DateTime.utc(2011, 3, 22, 18, 43, 1));
  });

  test('reads a time before 1970', () {
    final jwt = Jwt.parse(encodeTestJwt({'exp': -10}));

    expect(jwt.expiresAt, DateTime.utc(1969, 12, 31, 23, 59, 50));
  });

  test('reads times in UTC', () {
    final jwt = Jwt.parse(encodeTestJwt({'exp': 1900000000, 'nbf': 1800000000, 'iat': 1800000000}));

    expect([jwt.expiresAt!.isUtc, jwt.notBefore!.isUtc, jwt.issuedAt!.isUtc], everyElement(isTrue));
  });

  test('keeps claims it has no getter for', () {
    final jwt = Jwt.parse(
      encodeTestJwt({
        'user_id': 'jane',
        'role': 'admin',
        'meta': {
          'teams': ['blue'],
        },
      }),
    );

    expect(jwt.claims, {
      'user_id': 'jane',
      'role': 'admin',
      'meta': {
        'teams': ['blue'],
      },
    });
  });

  test('does not let the claims be changed', () {
    final jwt = Jwt.parse(encodeTestJwt({'user_id': 'jane'}));

    expect(() => jwt.claims['user_id'] = 'john', throwsUnsupportedError);
  });

  test('parses a token whose claims have the wrong type, until one of them is read', () {
    final jwt = Jwt.parse(encodeTestJwt({'user_id': 'jane', 'sub': 5, 'aud': 7, 'iat': 'yesterday'}));

    expect(jwt.userId, 'jane');
  });

  test('does not let the audience be changed', () {
    final jwt = Jwt.parse(encodeTestJwt({'aud': 'chat'}));

    expect(() => jwt.audience!.add('video'), throwsUnsupportedError);
  });

  test('refuses a user ID that is a number', () {
    _expectRefusedOnRead({'user_id': 123}, (jwt) => jwt.userId, 'The "user_id" claim is not a string');
  });

  test('refuses a user ID that is a boolean', () {
    _expectRefusedOnRead({'user_id': true}, (jwt) => jwt.userId, 'The "user_id" claim is not a string');
  });

  test('refuses an issuer that is not a string', () {
    _expectRefusedOnRead({'iss': 5}, (jwt) => jwt.issuer, 'The "iss" claim is not a string');
  });

  test('refuses a subject that is not a string', () {
    _expectRefusedOnRead({'sub': 5}, (jwt) => jwt.subject, 'The "sub" claim is not a string');
  });

  test('refuses a token ID that is not a string', () {
    _expectRefusedOnRead({'jti': 5}, (jwt) => jwt.jwtId, 'The "jti" claim is not a string');
  });

  test('refuses an audience that is not a string or a list', () {
    _expectRefusedOnRead({'aud': 7}, (jwt) => jwt.audience, 'The "aud" claim is not a string or a list of strings');
  });

  test('refuses an audience list holding something other than strings', () {
    _expectRefusedOnRead(
      {
        'aud': ['chat', 1],
      },
      (jwt) => jwt.audience,
      'The "aud" claim is not a string or a list of strings',
    );
  });

  test('refuses an expiry that is not a number', () {
    _expectRefusedOnRead({'exp': '1900000000'}, (jwt) => jwt.expiresAt, 'The "exp" claim is not a number of seconds');
  });

  test('refuses a not-before time that is not a number', () {
    _expectRefusedOnRead({'nbf': '1800000000'}, (jwt) => jwt.notBefore, 'The "nbf" claim is not a number of seconds');
  });

  test('refuses an issued-at time that is not a number', () {
    _expectRefusedOnRead({'iat': true}, (jwt) => jwt.issuedAt, 'The "iat" claim is not a number of seconds');
  });

  test('refuses a time too far in the future to be a date', () {
    _expectRefusedOnRead(
      {'exp': 9000000000000000},
      (jwt) => jwt.expiresAt,
      'The "exp" claim is out of the range of a date',
    );
  });

  test('refuses a time too far in the past to be a date', () {
    _expectRefusedOnRead({'iat': -1e300}, (jwt) => jwt.issuedAt, 'The "iat" claim is out of the range of a date');
  });
}

void _expectRefusedOnRead(Map<String, Object?> payload, Object? Function(Jwt jwt) read, String reason) {
  final token = encodeTestJwt(payload);
  final jwt = Jwt.parse(token);

  expect(
    () => read(jwt),
    throwsA(
      isA<FormatException>()
          .having((it) => it.message, 'message', reason)
          .having((it) => '$it', 'description', isNot(contains(token))),
    ),
  );
}
