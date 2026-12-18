import 'dart:convert';

import 'package:stream_core/src/user/stream_jwt.dart';
import 'package:test/test.dart';

import '../helpers/jwt.dart';

void main() {
  test('reads the user ID from the user_id claim', () {
    final jwt = StreamJwt.parse(encodeTestJwt({'user_id': 'jane'}));

    expect(jwt.userId, 'jane');
  });

  test('reads a user ID outside ASCII as written', () {
    final jwt = StreamJwt.parse(encodeTestJwt({'user_id': 'jösé-用户-🙂'}));

    expect(jwt.userId, 'jösé-用户-🙂');
  });

  test('reads an empty user ID as written', () {
    final jwt = StreamJwt.parse(encodeTestJwt({'user_id': ''}));

    expect(jwt.userId, isEmpty);
  });

  test('reads a whole-number user ID as its decimal digits', () {
    final jwt = StreamJwt.parse(encodeTestJwt({'user_id': 123}));

    expect(jwt.userId, '123');
  });

  test('reads a whole-number user ID written as a decimal as its digits', () {
    final jwt = StreamJwt.parse(encodeTestJwt({'user_id': 123.0}));

    expect(jwt.userId, '123');
  });

  test('reads a negative whole-number user ID with its sign', () {
    final jwt = StreamJwt.parse(encodeTestJwt({'user_id': -7}));

    expect(jwt.userId, '-7');
  });

  test('reads the largest whole-number user ID every platform holds exactly', () {
    final jwt = StreamJwt.parse(encodeTestJwt({'user_id': 9007199254740991}));

    expect(jwt.userId, '9007199254740991');
  });

  test('reads the expiry from the exp claim, in UTC', () {
    final jwt = StreamJwt.parse(encodeTestJwt({'exp': 1900000000}));

    expect(jwt.expiresAt, DateTime.utc(2030, 3, 17, 17, 46, 40));
  });

  test('reads an expiry written as a decimal', () {
    final jwt = StreamJwt.parse(encodeTestJwt({'exp': 1300819380.0}));

    expect(jwt.expiresAt, DateTime.utc(2011, 3, 22, 18, 43));
  });

  test('rounds the expiry to the nearest second', () {
    final roundedDown = StreamJwt.parse(encodeTestJwt({'exp': 1300819380.4}));
    final roundedUp = StreamJwt.parse(encodeTestJwt({'exp': 1300819380.5}));

    expect(roundedDown.expiresAt, DateTime.utc(2011, 3, 22, 18, 43));
    expect(roundedUp.expiresAt, DateTime.utc(2011, 3, 22, 18, 43, 1));
  });

  test('reads an expiry before 1970', () {
    final jwt = StreamJwt.parse(encodeTestJwt({'exp': -10}));

    expect(jwt.expiresAt, DateTime.utc(1969, 12, 31, 23, 59, 50));
  });

  test('reports a user ID the token leaves out as null', () {
    final jwt = StreamJwt.parse(encodeTestJwt({'exp': 1900000000}));

    expect(jwt.userId, isNull);
  });

  test('reports an expiry the token leaves out as null', () {
    final jwt = StreamJwt.parse(encodeTestJwt({'user_id': 'jane'}));

    expect(jwt.expiresAt, isNull);
  });

  test('reports a user ID set to null as null', () {
    final jwt = StreamJwt.parse(encodeTestJwt({'user_id': null}));

    expect(jwt.userId, isNull);
  });

  test('reports an expiry set to null as null', () {
    final jwt = StreamJwt.parse(encodeTestJwt({'exp': null}));

    expect(jwt.expiresAt, isNull);
  });

  test('keeps claims it has no getter for', () {
    final jwt = StreamJwt.parse(
      encodeTestJwt({
        'user_id': 'jane',
        'iss': 'https://issuer.example',
        'meta': {
          'teams': ['blue'],
        },
      }),
    );

    expect(jwt.claims, {
      'user_id': 'jane',
      'iss': 'https://issuer.example',
      'meta': {
        'teams': ['blue'],
      },
    });
  });

  test('does not let the claims be changed', () {
    final jwt = StreamJwt.parse(encodeTestJwt({'user_id': 'jane'}));

    expect(() => jwt.claims['user_id'] = 'john', throwsUnsupportedError);
  });

  test('parses a token whose claims have the wrong type', () {
    final jwt = StreamJwt.parse(encodeTestJwt({'user_id': true, 'exp': 'tomorrow'}));

    expect(jwt.claims, {'user_id': true, 'exp': 'tomorrow'});
  });

  test('refuses a user ID that is a fractional number', () {
    _expectRefusedOnRead(
      {'user_id': 123.5},
      (jwt) => jwt.userId,
      'The "user_id" claim is not a string or a whole number',
    );
  });

  test('refuses a whole-number user ID too large for every platform to hold exactly', () {
    final token =
        '${encodeTestSegment({'alg': 'none'})}.${encodeTestBytes(utf8.encode('{"user_id":9007199254740993}'))}.';
    final jwt = StreamJwt.parse(token);

    expect(
      () => jwt.userId,
      throwsA(
        isA<FormatException>().having(
          (it) => it.message,
          'message',
          'The "user_id" claim is not a string or a whole number',
        ),
      ),
    );
  });

  test('refuses a user ID too large to be a finite number', () {
    final token = '${encodeTestSegment({'alg': 'none'})}.${encodeTestBytes(utf8.encode('{"user_id":1e400}'))}.';
    final jwt = StreamJwt.parse(token);

    expect(() => jwt.userId, throwsFormatException);
  });

  test('refuses a user ID that is a boolean', () {
    _expectRefusedOnRead(
      {'user_id': true},
      (jwt) => jwt.userId,
      'The "user_id" claim is not a string or a whole number',
    );
  });

  test('refuses a user ID that is a list', () {
    _expectRefusedOnRead(
      {
        'user_id': ['jane'],
      },
      (jwt) => jwt.userId,
      'The "user_id" claim is not a string or a whole number',
    );
  });

  test('refuses an expiry that is not a number', () {
    _expectRefusedOnRead({'exp': '1900000000'}, (jwt) => jwt.expiresAt, 'The "exp" claim is not a number of seconds');
  });

  test('refuses an expiry too far in the future to be a date', () {
    _expectRefusedOnRead(
      {'exp': 9000000000000000},
      (jwt) => jwt.expiresAt,
      'The "exp" claim is out of the range of a date',
    );
  });

  test('refuses an expiry too far in the past to be a date', () {
    _expectRefusedOnRead({'exp': -1e300}, (jwt) => jwt.expiresAt, 'The "exp" claim is out of the range of a date');
  });
}

void _expectRefusedOnRead(Map<String, Object?> payload, Object? Function(StreamJwt jwt) read, String reason) {
  final token = encodeTestJwt(payload);
  final jwt = StreamJwt.parse(token);

  expect(
    () => read(jwt),
    throwsA(
      isA<FormatException>()
          .having((it) => it.message, 'message', reason)
          .having((it) => '$it', 'description', isNot(contains(token))),
    ),
  );
}
