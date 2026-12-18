import 'dart:convert';

/// Builds a compact JWT whose payload is [payload], encoded as JSON, with a stand-in signature.
///
/// [header] defaults to an HS256 header and [signature] to a short base64url stand-in. Pass
/// [padded] to keep the base64url padding most encoders strip.
String encodeTestJwt(
  Object? payload, {
  Object? header = const {'alg': 'HS256', 'typ': 'JWT'},
  String signature = 'c2lnbmF0dXJl',
  bool padded = false,
}) {
  return '${encodeTestSegment(header, padded: padded)}.${encodeTestSegment(payload, padded: padded)}.$signature';
}

/// Encodes [json] as one base64url segment of a JWT, without padding unless [padded] is set.
String encodeTestSegment(Object? json, {bool padded = false}) {
  return encodeTestBytes(utf8.encode(jsonEncode(json)), padded: padded);
}

/// Encodes [bytes] as one base64url segment of a JWT, without padding unless [padded] is set.
String encodeTestBytes(List<int> bytes, {bool padded = false}) {
  final encoded = base64Url.encode(bytes);
  return padded ? encoded : encoded.replaceAll('=', '');
}
