import 'dart:convert';

import 'package:stream_core/stream_core.dart';
import 'package:test/test.dart';

import '../helpers/jwt.dart';

void main() {
  test('reads a user id outside ASCII as written', () {
    final token = UserToken(encodeTestJwt({'user_id': 'jösé-用户-🙂'}));

    expect(token.userId, 'jösé-用户-🙂');
  });

  test('reads a whole-number user id as its decimal digits', () {
    final token = UserToken(encodeTestJwt({'user_id': 123}));

    expect(token.userId, '123');
  });

  test('reads a whole-number user id written as a decimal as its digits', () {
    final token = UserToken(encodeTestJwt({'user_id': 123.0}));

    expect(token.userId, '123');
  });

  test('reads a negative whole-number user id with its sign', () {
    final token = UserToken(encodeTestJwt({'user_id': -7}));

    expect(token.userId, '-7');
  });

  test('reads the largest whole-number user id every platform holds exactly', () {
    final token = UserToken(encodeTestJwt({'user_id': 9007199254740991}));

    expect(token.userId, '9007199254740991');
  });

  test('refuses a token whose user id is null', () {
    expect(() => UserToken(encodeTestJwt({'user_id': null})), throwsFormatException);
  });

  test('refuses a user id that is a fractional number', () {
    _expectRefused({'user_id': 123.5}, 'The "user_id" claim is not a string or a whole number');
  });

  test('refuses a whole-number user id too large for every platform to hold exactly', () {
    final rawValue =
        '${encodeTestSegment({'alg': 'none'})}.${encodeTestBytes(utf8.encode('{"user_id":9007199254740993}'))}.';

    expect(() => UserToken(rawValue), throwsFormatException);
  });

  test('refuses a user id too large to be a finite number', () {
    final rawValue = '${encodeTestSegment({'alg': 'none'})}.${encodeTestBytes(utf8.encode('{"user_id":1e400}'))}.';

    expect(() => UserToken(rawValue), throwsFormatException);
  });

  test('refuses a user id that is a boolean', () {
    _expectRefused({'user_id': true}, 'The "user_id" claim is not a string or a whole number');
  });

  test('refuses a user id that is a list', () {
    _expectRefused({
      'user_id': ['jane'],
    }, 'The "user_id" claim is not a string or a whole number');
  });

  test('reads an expiry written as a decimal', () {
    final token = UserToken(encodeTestJwt({'user_id': 'jane', 'exp': 1300819380.0}));

    expect(token.expiresAt, DateTime.utc(2011, 3, 22, 18, 43));
  });

  test('rounds the expiry to the nearest second', () {
    final roundedDown = UserToken(encodeTestJwt({'user_id': 'jane', 'exp': 1300819380.4}));
    final roundedUp = UserToken(encodeTestJwt({'user_id': 'jane', 'exp': 1300819380.5}));

    expect(roundedDown.expiresAt, DateTime.utc(2011, 3, 22, 18, 43));
    expect(roundedUp.expiresAt, DateTime.utc(2011, 3, 22, 18, 43, 1));
  });

  test('reads an expiry before 1970', () {
    final token = UserToken(encodeTestJwt({'user_id': 'jane', 'exp': -10}));

    expect(token.expiresAt, DateTime.utc(1969, 12, 31, 23, 59, 50));
  });

  test('reports an expiry set to null as null', () {
    final token = UserToken(encodeTestJwt({'user_id': 'jane', 'exp': null}));

    expect(token.expiresAt, isNull);
  });

  test('refuses an expiry that is not a number', () {
    _expectRefused({'user_id': 'jane', 'exp': '1900000000'}, 'The "exp" claim is not a number of seconds');
  });

  test('refuses an expiry too far in the future to be a date', () {
    _expectRefused({'user_id': 'jane', 'exp': 9000000000000000}, 'The "exp" claim is out of the range of a date');
  });

  test('refuses an expiry too far in the past to be a date', () {
    _expectRefused({'user_id': 'jane', 'exp': -1e300}, 'The "exp" claim is out of the range of a date');
  });

  test('refuses an anonymous token whose expiry is not a number', () {
    final rawValue = encodeTestJwt({'user_id': User.anonymousUserId, 'exp': 'tomorrow'});

    expect(() => UserToken.anonymous(rawValue: rawValue), throwsFormatException);
  });
}

void _expectRefused(Map<String, Object?> payload, String reason) {
  final rawValue = encodeTestJwt(payload);

  expect(
    () => UserToken(rawValue),
    throwsA(
      isA<FormatException>()
          .having((it) => it.message, 'message', reason)
          .having((it) => '$it', 'description', isNot(contains(rawValue))),
    ),
  );
}
