import '../error/error_type.dart';
import '../error/xerkonix_error.dart';
import 'xerkonix_message.dart';

/// A `code`-keyed, localizable message registry.
///
/// Resolution order (see [resolve]):
///   1. business `code` (e.g. `XK_NETWORK_TIMEOUT`)
///   2. HTTP `statusCode` (e.g. 401 → auth message)
///   3. `type` string
///   4. generic fallback ([fallback])
///
/// Unlike the legacy static single-slot [XkErrorMessageHandler], a registry is
/// an ordinary instance you can create, register tables into, and query
/// per-lookup — so multiple apps/tenants can each carry their own tables without
/// clobbering a global mutable slot.
class XkMessageRegistry {
  XkMessageRegistry({
    Map<String, XkErrorMessage>? codeMessages,
    Map<int, XkErrorMessage>? statusMessages,
    XkErrorMessage? fallback,
  })  : _codeMessages = <String, XkErrorMessage>{...?codeMessages},
        _statusMessages = <int, XkErrorMessage>{...?statusMessages},
        fallback = fallback ??
            XkErrorMessage(
              title: '오류',
              detail: '요청을 처리하지 못했습니다. 잠시 후 다시 시도해주세요.',
            );

  final Map<String, XkErrorMessage> _codeMessages;
  final Map<int, XkErrorMessage> _statusMessages;

  /// Returned when nothing else matches.
  final XkErrorMessage fallback;

  /// Registers/overrides a single `code`-keyed message.
  void registerCode(String code, XkErrorMessage message) {
    _codeMessages[code] = message;
  }

  /// Bulk-registers `code`-keyed messages (later entries win).
  void registerCodes(Map<String, XkErrorMessage> messages) {
    _codeMessages.addAll(messages);
  }

  /// Registers/overrides an HTTP status-keyed message.
  void registerStatus(int statusCode, XkErrorMessage message) {
    _statusMessages[statusCode] = message;
  }

  /// `true` if [code] has a registered message.
  bool hasCode(String code) => _codeMessages.containsKey(code);

  /// Resolves the best [XkErrorMessage] for [error] using the documented order.
  XkErrorMessage resolve(XkError error) {
    final String? code = error.code?.trim();
    if (code != null && code.isNotEmpty) {
      final XkErrorMessage? byCode = _codeMessages[code];
      if (byCode != null) {
        return byCode;
      }
    }

    final int? status = error.statusCode;
    if (status != null) {
      final XkErrorMessage? byStatus = _statusMessages[status];
      if (byStatus != null) {
        return byStatus;
      }
    }

    // Prefer server-supplied title/detail before the generic fallback.
    final String? detail = error.detail?.trim();
    final String? message = error.message?.trim();
    if ((detail != null && detail.isNotEmpty) ||
        (message != null && message.isNotEmpty)) {
      return XkErrorMessage(
        title: (error.title?.trim().isNotEmpty ?? false)
            ? error.title!.trim()
            : fallback.title,
        detail: (detail != null && detail.isNotEmpty) ? detail : message!,
      );
    }

    return fallback;
  }

  /// Resolves only the human-facing detail string for [error].
  String messageFor(XkError error) => resolve(error).detail;

  /// The default Korean registry shipped with the package. It bundles the
  /// package's synthetic network codes ([koreanMessages]) plus HTTP status
  /// fallbacks. Product-specific business codes are not bundled — apps
  /// [registerCodes] their own tables on top.
  factory XkMessageRegistry.korean() {
    final registry = XkMessageRegistry(
      fallback: XkErrorMessage(
        title: '오류',
        detail: '요청을 처리하지 못했습니다. 잠시 후 다시 시도해주세요.',
      ),
    );
    registry.registerCodes(<String, XkErrorMessage>{
      for (final MapEntry<String, String> e in koreanMessages.entries)
        e.key: XkErrorMessage(title: '오류', detail: e.value),
    });
    registry.registerStatus(
      401,
      XkErrorMessage(title: '오류', detail: '로그인 정보가 유효하지 않습니다. 다시 로그인해주세요.'),
    );
    registry.registerStatus(
      403,
      XkErrorMessage(title: '오류', detail: '이 작업을 실행할 권한이 없습니다.'),
    );
    registry.registerStatus(
      402,
      XkErrorMessage(title: '오류', detail: '사용 가능한 분석 크레딧을 모두 사용했습니다.'),
    );
    registry.registerStatus(
      429,
      XkErrorMessage(title: '오류', detail: '요청이 너무 많습니다. 잠시 후 다시 시도해주세요.'),
    );
    registry.registerStatus(
      404,
      XkErrorMessage(title: '오류', detail: '요청한 데이터를 찾지 못했습니다.'),
    );
    registry.registerStatus(
      409,
      XkErrorMessage(title: '오류', detail: '현재 상태에서는 요청을 처리할 수 없습니다.'),
    );
    registry.registerStatus(
      422,
      XkErrorMessage(title: '오류', detail: '입력 형식을 다시 확인해주세요.'),
    );
    registry.registerStatus(
      500,
      XkErrorMessage(title: '오류', detail: '서비스에서 문제가 발생했습니다. 잠시 후 다시 시도해주세요.'),
    );
    registry.registerStatus(
      503,
      XkErrorMessage(title: '오류', detail: '일시적으로 서비스에 연결할 수 없습니다. 잠시 후 다시 시도해주세요.'),
    );
    return registry;
  }

  /// The raw Korean code→message table for the package's synthetic network
  /// codes ([XkErrorCodes.networkTimeout] / [XkErrorCodes.networkUnknown]). Exposed
  /// so apps can reuse or diff it.
  static const Map<String, String> koreanMessages = <String, String>{
    // --- Network (synthetic, emitted by this package) --------------------
    'XK_NETWORK_TIMEOUT': '네트워크 응답 시간이 초과되었습니다. 잠시 후 다시 시도해주세요.',
    'XK_NETWORK_UNKNOWN': '요청을 처리하지 못했습니다. 네트워크 상태를 확인해주세요.',
  };

  /// Convenience: the network type constants (kept here so `error_type` needn't
  /// be imported at call sites that only need the registry).
  static String get unstableNetworkType => ErrorType.unstableNetwork;
}
