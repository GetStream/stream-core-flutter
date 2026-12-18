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
/// final jwt = Jwt.parse(rawToken);
/// print(jwt.userId); // jane
/// print(jwt.expiresAt); // 2030-03-17 17:46:40.000Z
/// ```
///
/// See also:
///
///  * [UserToken], which reads its user ID and expiry from a token.
final class Jwt {
  const Jwt._(this.claims);

  /// Reads the JWT in [token].
  ///
  /// Accepts segments with or without base64url padding. Parsing succeeds whatever type the claims
  /// hold; a getter throws a [FormatException] when it reads a claim of the wrong type.
  ///
  /// Throws a [FormatException] if [token] is not a JWT in the compact form. The message never
  /// quotes [token].
  factory Jwt.parse(String token) {
    final parts = token.replaceAll('=', '').split('.');
    if (parts.length != 3) {
      throw FormatException('Not a JWT: expected 3 parts separated by ".", found ${parts.length}');
    }

    _decodeObject(parts[0], 'header');
    final claims = _decodeObject(parts[1], 'payload');
    _decodeBytes(parts[2], 'signature');

    return Jwt._(Map.unmodifiable(claims));
  }

  /// Every claim in the token's payload, keyed by claim name.
  ///
  /// Includes claims this class has no getter for. Values are as decoded from JSON.
  final Map<String, Object?> claims;

  /// Who issued the token, from its 'iss' claim.
  ///
  /// Throws a [FormatException] if the claim is not a string.
  String? get issuer => _string(claims, 'iss');

  /// Who the token is about, from its 'sub' claim.
  ///
  /// Throws a [FormatException] if the claim is not a string.
  String? get subject => _string(claims, 'sub');

  /// Who the token is meant for, from its 'aud' claim.
  ///
  /// A single audience comes back as a list of one. Throws a [FormatException] if the claim is not a
  /// string or a list of strings.
  List<String>? get audience => _audience(claims);

  /// The moment the token stops being valid, from its 'exp' claim, in UTC to the nearest second.
  ///
  /// Throws a [FormatException] if the claim is not a number, or is outside the range of [DateTime].
  DateTime? get expiresAt => _numericDate(claims, 'exp');

  /// The moment the token starts being valid, from its 'nbf' claim, in UTC to the nearest second.
  ///
  /// Throws a [FormatException] if the claim is not a number, or is outside the range of [DateTime].
  DateTime? get notBefore => _numericDate(claims, 'nbf');

  /// The moment the token was issued, from its 'iat' claim, in UTC to the nearest second.
  ///
  /// Throws a [FormatException] if the claim is not a number, or is outside the range of [DateTime].
  DateTime? get issuedAt => _numericDate(claims, 'iat');

  /// The token's unique identifier, from its 'jti' claim.
  ///
  /// Throws a [FormatException] if the claim is not a string.
  String? get jwtId => _string(claims, 'jti');

  /// The Stream user the token belongs to, from its 'user_id' claim.
  ///
  /// Throws a [FormatException] if the claim is not a string.
  String? get userId => _string(claims, 'user_id');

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
      return base64Url.decode(base64Url.normalize(segment));
    } on FormatException {
      throw FormatException('Not a JWT: the $name is not base64url');
    }
  }

  static String? _string(Map<String, Object?> claims, String name) {
    return switch (claims[name]) {
      null => null,
      final String value => value,
      _ => throw FormatException('The "$name" claim is not a string'),
    };
  }

  static List<String>? _audience(Map<String, Object?> claims) {
    return switch (claims['aud']) {
      null => null,
      final String value => List.unmodifiable([value]),
      final List<Object?> values when values.every((it) => it is String) => List.unmodifiable(values.cast<String>()),
      _ => throw const FormatException('The "aud" claim is not a string or a list of strings'),
    };
  }

  static final _maxDateSeconds = const Duration(days: 100000000).inSeconds;

  static DateTime? _numericDate(Map<String, Object?> claims, String name) {
    final value = claims[name];
    if (value == null) return null;
    if (value is! num) throw FormatException('The "$name" claim is not a number of seconds');
    if (value.abs() > _maxDateSeconds) throw FormatException('The "$name" claim is out of the range of a date');

    return DateTime.fromMillisecondsSinceEpoch(value.round() * Duration.millisecondsPerSecond, isUtc: true);
  }
}
