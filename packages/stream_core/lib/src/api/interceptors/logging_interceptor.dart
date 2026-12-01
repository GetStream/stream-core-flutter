// coverage:ignore-file

import 'dart:collection';
import 'dart:convert';
import 'dart:math' as math;

import 'package:dio/dio.dart';

import '../../logger.dart';

/// The stage of a request a record came from.
enum InterceptStep {
  /// A request on its way out.
  request,

  /// A response that came back.
  response,

  /// A request that failed.
  error,
}

/// Takes one line of the log, in place of the logger.
typedef LogPrint = void Function(InterceptStep step, Object object);

/// An interceptor that reports each request and the response it gets.
///
/// Records go out under `SC:Http`, at [StreamLogPriority.debug], or [StreamLogPriority.warning]
/// for a request that failed. Nothing is written, or even formatted, until an app installs a
/// [StreamLogHandler].
class LoggingInterceptor extends Interceptor {
  /// Creates an interceptor that reports each request it sees.
  ///
  /// The values of the headers in `redactedHeaders` and of the query parameters in `redactedQueryParameters` are
  /// reported as `<redacted>`, matching names regardless of case. The `redactedHeaders` argument replaces
  /// [defaultRedactedHeaders], so consider spreading it in when adding a header. An empty collection reports every
  /// header as is.
  ///
  /// Headers and bodies can contain sensitive data, such as credentials and the contents of messages, so consider
  /// reporting them only in a controlled or non-production environment.
  LoggingInterceptor({
    this.request = true,
    this.requestHeader = false,
    this.requestBody = true,
    this.responseHeader = false,
    this.responseBody = true,
    this.error = true,
    this.maxWidth = 120,
    this.compact = true,
    this.logPrint,
    Iterable<String> redactedHeaders = defaultRedactedHeaders,
    Iterable<String> redactedQueryParameters = const {},
    String tag = 'SC:Http',
  }) : _logger = StreamLogger(tag),
       _headersToRedact = _caseInsensitiveSetOf(redactedHeaders),
       _queryParametersToRedact = _caseInsensitiveSetOf(redactedQueryParameters);

  final StreamLogger _logger;

  /// Whether to report the request line.
  final bool request;

  /// Whether to report the request's headers, query parameters and extras.
  final bool requestHeader;

  /// Whether to report the request body.
  final bool requestBody;

  /// Whether to report the response body.
  final bool responseBody;

  /// Whether to report the response headers.
  final bool responseHeader;

  /// Whether to report a request that failed.
  final bool error;

  /// The indent a nested value starts at.
  static const initialTab = 1;

  /// One level of indent.
  static const tabStep = '    ';

  /// Whether to report a nested map on one line, rather than one key per line.
  final bool compact;

  /// The width a line is wrapped at.
  final int maxWidth;

  /// Takes each line instead of the logger, for a caller routing them somewhere of its own.
  final LogPrint? logPrint;

  /// The headers whose values are reported as `<redacted>` when the constructor is given no others.
  static const Iterable<String> defaultRedactedHeaders = {'Authorization', 'Cookie', 'Proxy-Authorization'};

  static const _redacted = '<redacted>';

  final Set<String> _headersToRedact;

  final Set<String> _queryParametersToRedact;

  static Set<String> _caseInsensitiveSetOf(Iterable<String> names) {
    return SplayTreeSet<String>((a, b) => a.toLowerCase().compareTo(b.toLowerCase()))..addAll(names);
  }

  Object? _redactHeader(String name, Object? value) => _headersToRedact.contains(name) ? _redacted : value;

  Object? _redactQueryParameter(String name, Object? value) {
    return _queryParametersToRedact.contains(name) ? _redacted : value;
  }

  String _redactUrl(Uri uri) {
    if (_queryParametersToRedact.isEmpty || !uri.hasQuery) return '$uri';

    final query = uri.query.split('&').map(_redactQueryPair).join('&');
    return '$uri'.replaceFirst('?${uri.query}', '?$query');
  }

  String _redactQueryPair(String pair) {
    final [name, ...] = pair.split('=');
    final decodedName = Uri.decodeQueryComponent(name, encoding: const Utf8Codec(allowMalformed: true));
    if (!_queryParametersToRedact.contains(decodedName)) return pair;

    return pair.contains('=') ? '$name=$_redacted' : pair;
  }

  // Consulted before a line is formatted, so a request costs nothing while nothing wants it.
  bool _wants(InterceptStep step) {
    if (logPrint != null) return true;
    return _logger.isLoggable(_priorityOf(step));
  }

  StreamLogPriority _priorityOf(InterceptStep step) {
    return switch (step) {
      InterceptStep.error => StreamLogPriority.warning,
      InterceptStep.request || InterceptStep.response => StreamLogPriority.debug,
    };
  }

  void _write(InterceptStep step, Object object) {
    if (logPrint case final logPrint?) return logPrint(step, object);
    return _logger.log(_priorityOf(step), () => '$object');
  }

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (!_wants(InterceptStep.request)) return super.onRequest(options, handler);

    if (request) {
      _printRequestHeader(_logPrintRequest, options);
    }
    if (requestHeader) {
      _printMapAsTable(
        _logPrintRequest,
        {for (final MapEntry(:key, :value) in options.queryParameters.entries) key: _redactQueryParameter(key, value)},
        header: 'Query Parameters',
      );
      final requestHeaders = {
        for (final MapEntry(:key, :value) in options.headers.entries) key: _redactHeader(key, value),
      };
      requestHeaders['contentType'] = options.contentType?.toString();
      requestHeaders['responseType'] = options.responseType.toString();
      requestHeaders['followRedirects'] = options.followRedirects;
      requestHeaders['connectTimeout'] = options.connectTimeout?.toString();
      requestHeaders['receiveTimeout'] = options.receiveTimeout?.toString();
      _printMapAsTable(_logPrintRequest, requestHeaders, header: 'Headers');
      _printMapAsTable(_logPrintRequest, options.extra, header: 'Extras');
    }
    if (requestBody && options.method != 'GET') {
      final dynamic data = options.data;
      if (data != null) {
        if (data is Map) {
          _printMapAsTable(
            _logPrintRequest,
            options.data as Map?,
            header: 'Body',
          );
        } else if (data is FormData) {
          final formDataMap = <String, dynamic>{}
            ..addEntries(data.fields)
            ..addEntries(data.files);
          _printMapAsTable(
            _logPrintRequest,
            formDataMap,
            header: 'Form data | ${data.boundary}',
          );
        } else {
          _printBlock(_logPrintRequest, data.toString());
        }
      }
    }
    super.onRequest(options, handler);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (!_wants(InterceptStep.error)) return super.onError(err, handler);

    if (error) {
      if (err.type == DioExceptionType.badResponse) {
        final uri = err.response?.requestOptions.uri;
        _printBoxed(
          _logPrintError,
          header: 'DioException ║ Status: ${err.response?.statusCode} ${err.response?.statusMessage}',
          text: uri == null ? 'null' : _redactUrl(uri),
        );
        if (err.response != null && err.response?.data != null) {
          _logPrintError('╔ ${err.type}');
          _printResponse(_logPrintError, err.response!);
        }
        _printLine(_logPrintError, '╚');
        _logPrintError('');
      } else {
        _printBoxed(
          _logPrintError,
          header: 'DioException ║ ${err.type}',
          text: err.message,
        );
        _printRequestHeader(_logPrintError, err.requestOptions);
      }
    }
    super.onError(err, handler);
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    if (!_wants(InterceptStep.response)) return super.onResponse(response, handler);

    _printResponseHeader(_logPrintResponse, response);
    if (responseHeader) {
      final responseHeaders = <String, Object?>{};
      response.headers.forEach((name, values) => responseHeaders[name] = _redactHeader(name, values.toString()));
      _printMapAsTable(_logPrintResponse, responseHeaders, header: 'Headers');
    }

    if (responseBody) {
      _logPrintResponse('╔ Body');
      _logPrintResponse('║');
      _printResponse(_logPrintResponse, response);
      _logPrintResponse('║');
      _printLine(_logPrintResponse, '╚');
    }
    super.onResponse(response, handler);
  }

  void _printBoxed(
    void Function(Object) logPrint, {
    String? header,
    String? text,
  }) {
    logPrint('');
    logPrint('╔╣ $header');
    logPrint('║  $text');
    _printLine(logPrint, '╚');
  }

  void _printResponse(
    void Function(Object) logPrint,
    Response<dynamic> response,
  ) {
    if (response.data != null) {
      if (response.data is Map) {
        _printPrettyMap(logPrint, response.data as Map);
      } else if (response.data is List) {
        logPrint('║${_indent()}[');
        _printList(logPrint, response.data as List);
        logPrint('║${_indent()}[');
      } else {
        _printBlock(logPrint, response.data.toString());
      }
    }
  }

  void _printResponseHeader(
    void Function(Object) logPrint,
    Response<dynamic> response,
  ) {
    final uri = response.requestOptions.uri;
    final method = response.requestOptions.method;
    _printBoxed(
      logPrint,
      header: 'Response ║ $method ║ Status: ${response.statusCode} ${response.statusMessage}',
      text: _redactUrl(uri),
    );
  }

  void _printRequestHeader(
    void Function(Object) logPrint,
    RequestOptions options,
  ) {
    final uri = options.uri;
    final method = options.method;
    _printBoxed(logPrint, header: 'Request ║ $method ', text: _redactUrl(uri));
  }

  void _printLine(
    void Function(Object) logPrint, [
    String pre = '',
    String suf = '╝',
  ]) => logPrint('$pre${'═' * maxWidth}$suf');

  void _printKV(void Function(Object) logPrint, String? key, Object? v) {
    final pre = '╟ $key: ';
    final msg = v.toString();

    if (pre.length + msg.length > maxWidth) {
      logPrint(pre);
      _printBlock(logPrint, msg);
    } else {
      logPrint('$pre$msg');
    }
  }

  void _printBlock(void Function(Object) logPrint, String msg) {
    final lines = (msg.length / maxWidth).ceil();
    for (var i = 0; i < lines; ++i) {
      logPrint(
        (i >= 0 ? '║ ' : '') +
            msg.substring(
              i * maxWidth,
              math.min<int>(i * maxWidth + maxWidth, msg.length),
            ),
      );
    }
  }

  String _indent([int tabCount = initialTab]) => tabStep * tabCount;

  // Reports [entry] on one line, cut to [maxWidth] with the count of what was dropped in its place.
  // Cut here rather than left to whatever reads these: a platform that cuts a line of its own
  // accord says nothing about having done so, and takes the rest of the record with it.
  void _printCompact(void Function(Object) logPrint, String indent, String entry) {
    final prefix = '║$indent ';
    final room = math.max(1, maxWidth - prefix.length);
    if (entry.length <= room) return logPrint('$prefix$entry');

    final omitted = ' … +${entry.length - room} chars';
    final kept = math.max(0, room - omitted.length);
    return logPrint('$prefix${entry.substring(0, kept)}$omitted');
  }

  // Reports [entry] over as many lines as it takes, each of them inside the box.
  void _printWrapped(void Function(Object) logPrint, String indent, String entry) {
    final prefix = '║$indent ';
    final room = math.max(1, maxWidth - prefix.length);

    for (var i = 0; i < entry.length; i += room) {
      logPrint('$prefix${entry.substring(i, math.min(i + room, entry.length))}');
    }
  }

  void _printPrettyMap(
    void Function(Object) logPrint,
    Map<dynamic, dynamic> data, {
    int tabs = initialTab,
    bool isListItem = false,
    bool isLast = false,
  }) {
    var indentedTabs = tabs;
    final isRoot = indentedTabs == initialTab;
    final initialIndent = _indent(indentedTabs);
    indentedTabs++;

    if (isRoot || isListItem) logPrint('║$initialIndent{');

    data.keys.toList().asMap().forEach((index, dynamic key) {
      final isLast = index == data.length - 1;
      dynamic value = data[key];
      if (value is String) {
        value = '"${value.replaceAll(RegExp(r'(\r|\n)+'), " ")}"';
      }
      final indent = _indent(indentedTabs);
      if (value is Map) {
        if (compact) {
          _printCompact(logPrint, indent, '$key: $value${!isLast ? ',' : ''}');
        } else {
          logPrint('║$indent $key: {');
          _printPrettyMap(logPrint, value, tabs: indentedTabs);
        }
      } else if (value is List) {
        if (compact) {
          _printCompact(logPrint, indent, '$key: $value');
        } else {
          logPrint('║$indent $key: [');
          _printList(logPrint, value, tabs: indentedTabs);
          logPrint('║$indent ]${isLast ? '' : ','}');
        }
      } else {
        final msg = value.toString().replaceAll('\n', '');
        final entry = '$key: $msg${!isLast ? ',' : ''}';

        // Wrapped rather than cut, so nothing a caller asked to see in full goes missing.
        if (compact) {
          _printCompact(logPrint, indent, entry);
        } else {
          _printWrapped(logPrint, indent, entry);
        }
      }
    });

    logPrint('║$initialIndent}${isListItem && !isLast ? ',' : ''}');
  }

  void _printList(
    void Function(Object) logPrint,
    List<dynamic> list, {
    int tabs = initialTab,
  }) {
    list.asMap().forEach((i, dynamic e) {
      final isLast = i == list.length - 1;
      if (e is Map) {
        if (compact) {
          _printCompact(logPrint, '${_indent(tabs)} ', '$e${!isLast ? ',' : ''}');
        } else {
          _printPrettyMap(
            logPrint,
            e,
            tabs: tabs + 1,
            isListItem: true,
            isLast: isLast,
          );
        }
      } else {
        logPrint('║${_indent(tabs + 2)} $e${isLast ? '' : ','}');
      }
    });
  }

  void _printMapAsTable(
    void Function(Object) logPrint,
    Map<dynamic, dynamic>? map, {
    String? header,
  }) {
    if (map == null || map.isEmpty) return;
    logPrint('╔ $header ');
    map.forEach(
      (dynamic key, dynamic value) => _printKV(logPrint, key.toString(), value),
    );
    _printLine(logPrint, '╚');
  }

  void _logPrintRequest(Object object) => _write(InterceptStep.request, object);

  void _logPrintResponse(Object object) => _write(InterceptStep.response, object);

  void _logPrintError(Object object) => _write(InterceptStep.error, object);
}
