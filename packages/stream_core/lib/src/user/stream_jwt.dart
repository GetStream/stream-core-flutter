/// @docImport 'user_token.dart';
library;

import 'dart:convert';

/// A JSON Web Token, read without checking its signature.
///
/// Reads a token in the compact form `header.payload.signature`. No claim is enforced: an expired
/// token still parses, and [expiresAt] says when it expired. Consider it a record of what a token
/// claims, not proof that it can be trusted.
///
/// ```dart
/// final jwt = StreamJwt.parse(rawToken);
/// print(jwt.userId); // jane
/// print(jwt.expiresAt); // 2030-03-17 17:46:40.000Z
/// ```
///
/// See also:
///
///  * [UserToken], which reads its user ID and expiry from a token.
final class StreamJwt {
  const StreamJwt._(this.claims);

  /// Reads the JWT in [token].
  ///
  /// Accepts segments with or without base64url padding. Parsing succeeds whatever type the claims
  /// hold; a getter throws a [FormatException] when it reads a claim of the wrong type.
  ///
  /// Throws a [FormatException] if [token] is not a JWT in the compact form. The message never
  /// quotes [token].
  factory StreamJwt.parse(String token) {
    final parts = token.replaceAll('=', '').split('.');
    if (parts.length != 3) {
      throw FormatException('Not a JWT: expected 3 parts separated by ".", found ${parts.length}');
    }

    _decodeObject(parts[0], 'header');
    final claims = _decodeObject(parts[1], 'payload');
    _decodeBytes(parts[2], 'signature');

    return StreamJwt._(Map.unmodifiable(claims));
  }

  /// Every claim in the token's payload, keyed by claim name.
  ///
  /// Includes claims this class has no getter for. Values are as decoded from JSON.
  final Map<String, Object?> claims;

  /// The moment the token stops being valid, from its 'exp' claim, in UTC to the nearest second.
  ///
  /// `null` when the claim is absent or null. Throws a [FormatException] if the claim is not a number, or
  /// is outside the range of [DateTime].
  DateTime? get expiresAt => _numericDate(claims, 'exp');

  /// The ID of the Stream user the token belongs to, from its 'user_id' claim.
  ///
  /// `null` when the claim is absent or null. A whole number comes back as its decimal digits, so `123`
  /// reads as `'123'`. Throws a [FormatException] if the claim is neither a string nor a whole number
  /// whose magnitude is at most 2^53 - 1.
  String? get userId {
    return switch (claims['user_id']) {
      null => null,
      final String value => value,
      final num value when value.abs() <= _maxExactInteger && value == value.truncate() => '${value.toInt()}',
      _ => throw const FormatException('The "user_id" claim is not a string or a whole number'),
    };
  }

  static Map<String, Object?> _decodeObject(String segment, String name) {
    final bytes = _decodeBytes(segment, name);
    final Object? decoded;
    try {
      decoded = json.decode(utf8.decode(bytes));
    } on FormatException {
      throw FormatException('Not a JWT: the $name is not JSON');
    }

    if (decoded is! Map<String, Object?>) {
      throw FormatException('Not a JWT: the $name is not a JSON object');
    }

    return decoded;
  }

  static List<int> _decodeBytes(String segment, String name) {
    try {
      return base64Url.decode(segment.padRight((segment.length + 3) ~/ 4 * 4, '='));
    } on FormatException {
      throw FormatException('Not a JWT: the $name is not base64url');
    }
  }

  static const _maxExactInteger = 9_007_199_254_740_991;

  static const _maxDateSeconds = 100_000_000 * Duration.secondsPerDay;

  static DateTime? _numericDate(Map<String, Object?> claims, String name) {
    final value = claims[name];
    if (value == null) return null;
    if (value is! num) throw FormatException('The "$name" claim is not a number of seconds');
    if (value.abs() > _maxDateSeconds) throw FormatException('The "$name" claim is out of the range of a date');

    return DateTime.fromMillisecondsSinceEpoch(value.round() * Duration.millisecondsPerSecond, isUtc: true);
  }
}
