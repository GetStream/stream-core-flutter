import 'package:clock/clock.dart';
import 'package:equatable/equatable.dart';

import '../utils/object.dart';
import 'stream_jwt.dart';
import 'user.dart';

/// A function that loads user tokens.
///
/// Takes a [userId] and returns a [Future] that resolves to a [UserToken].
/// This loader can return either JWT tokens or anonymous tokens depending
/// on the authentication requirements. Typically used to fetch tokens from
/// a backend service or authentication provider.
typedef UserTokenLoader = Future<UserToken> Function(String userId);

/// A user authentication token for Stream Core API access.
///
/// Represents user authentication credentials that can be either JWT-based
/// or anonymous. The token encapsulates the authentication type, user identity,
/// and raw token value needed for API requests.
///
/// ## Usage
///
/// Create a JWT token:
/// ```dart
/// final token = UserToken('eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...');
/// print(token.userId); // Extracted from JWT claims
/// ```
///
/// Create an anonymous token:
/// ```dart
/// final token = UserToken.anonymous();
/// print(token.authType); // AuthType.anonymous
/// ```
class UserToken extends Equatable {
  /// Creates a JWT user token from [rawValue], reading the user ID from its 'user_id' claim.
  ///
  /// A whole-number 'user_id' is read as its decimal digits, so `123` becomes `'123'`.
  ///
  /// The signature is not checked, and [expiresAt] comes from the 'exp' claim.
  ///
  /// Throws a [FormatException] if [rawValue] is not a JWT in the compact form, its 'user_id' claim is
  /// missing or empty, or its 'user_id' or 'exp' claim is malformed.
  factory UserToken(String rawValue) {
    final jwt = StreamJwt.parse(rawValue);
    final userId = jwt.userId;
    if (userId == null || userId.isEmpty) {
      throw const FormatException('The "user_id" claim is missing or empty');
    }

    return UserToken._(
      rawValue: rawValue,
      userId: userId,
      authType: AuthType.jwt,
      expiresAt: jwt.expiresAt,
    );
  }

  /// Creates an anonymous user token.
  ///
  /// Anonymous tokens always use [User.anonymousUserId] as their user ID.
  ///
  /// An optional [rawValue] can carry a JWT that is sent along with anonymous requests, granting access
  /// to the specific resources its claims name. When omitted, the token carries no raw value and requests
  /// are sent without credentials.
  ///
  /// Throws a [FormatException] if [rawValue] is given but is not a JWT in the compact form, its
  /// 'user_id' claim is missing or empty, or its 'user_id' or 'exp' claim is malformed, and an
  /// [ArgumentError] if its 'user_id' claim names a user other than [User.anonymousUserId].
  factory UserToken.anonymous({String rawValue = ''}) {
    DateTime? expiresAt;
    if (rawValue.isNotEmpty) {
      final jwt = StreamJwt.parse(rawValue);
      expiresAt = jwt.expiresAt;
      final userId = jwt.userId;
      if (userId == null || userId.isEmpty) {
        throw const FormatException('The "user_id" claim is missing or empty');
      }
      if (userId != User.anonymousUserId) {
        throw ArgumentError.value(
          userId,
          'rawValue',
          'Expected a JWT claiming user_id "${User.anonymousUserId}"',
        );
      }
    }

    return UserToken._(
      rawValue: rawValue,
      userId: User.anonymousUserId,
      authType: AuthType.anonymous,
      expiresAt: expiresAt,
    );
  }

  const UserToken._({
    required this.rawValue,
    required this.userId,
    required this.authType,
    this.expiresAt,
  });

  /// The raw token value.
  ///
  /// For JWT tokens, contains the complete JWT string. For anonymous tokens,
  /// it is empty unless one was supplied to grant restricted access.
  final String rawValue;

  /// The unique identifier of the user.
  ///
  /// For JWT tokens, this value is extracted from the 'user_id' claim.
  /// For anonymous tokens, it is always [User.anonymousUserId].
  final String userId;

  /// The authentication type of this token.
  ///
  /// Indicates whether this token uses JWT authentication or anonymous access.
  final AuthType authType;

  /// The moment this token stops being valid, from its 'exp' claim, in UTC.
  ///
  /// `null` when the token names no expiry, including an anonymous token carrying no raw value.
  /// Such a token is never considered expired.
  final DateTime? expiresAt;

  /// Whether this token has expired, or expires within [leeway].
  ///
  /// A [leeway] covers the gap between the check and the token being used, so one that would run
  /// out mid-request counts as expired before it is sent. It also absorbs a client clock running
  /// behind.
  bool isExpired({Duration leeway = Duration.zero}) {
    final expiresAt = this.expiresAt;
    if (expiresAt == null) return false;

    // Not `isAfter`: a token expiring at exactly this moment has expired.
    return !clock.now().add(leeway).isBefore(expiresAt);
  }

  @override
  List<Object?> get props => [rawValue, userId, authType, expiresAt];

  /// A description of this token, without its [rawValue].
  @override
  String toString() {
    final type = objectRuntimeType(this, 'UserToken');
    return '$type(userId: $userId, authType: ${authType.name}, expiresAt: $expiresAt)';
  }
}

/// Represents the types of authentication available for API access.
///
/// Defines the authentication methods supported by the Stream Core SDK
/// for securing API requests and establishing user identity.
enum AuthType {
  /// JSON Web Token authentication.
  ///
  /// Uses JWT tokens for authenticated requests with user identity verification.
  /// The token contains user claims and is validated by the server.
  jwt('jwt'),

  /// Anonymous authentication.
  ///
  /// Allows unauthenticated access with limited permissions.
  /// Used for public content access or guest user scenarios.
  anonymous('anonymous');

  /// Constructs an [AuthType] with the associated header value.
  const AuthType(this.headerValue);

  /// The string value used in authentication headers.
  ///
  /// This value is sent in HTTP headers to identify the authentication
  /// method being used for API requests.
  final String headerValue;
}
