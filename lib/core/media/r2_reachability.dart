import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:exom_app/core/media/media_fallback_url.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';

/// MF-D8 host check for uploads: true only for `https` URLs on
/// `*.r2.cloudflarestorage.com`. Only answers "is this R2"; it never derives
/// the read fallback URL, so upload code can use it without touching MF-D14.
bool isR2Url(String url) => MediaFallbackUrl.isR2Url(url);

/// Where a medium on R2 should be loaded from.
enum R2Route { primary, fallback }

/// In-memory "R2 is down" breaker (MF-D9). Never persisted.
///
/// A confirmed network failure against R2 marks it DOWN for [downFor]: every
/// R2 medium goes straight to the API fallback. When that expires the breaker
/// is half-open: the next medium probes R2 (with the short connect timeout of
/// its loader) and the rest keep using the fallback until the probe reports,
/// or until [probeLease] passes without a report.
class R2Reachability {
  R2Reachability({
    DateTime Function()? clock,
    this.downFor = const Duration(minutes: 10),
    this.probeLease = const Duration(seconds: 15),
  }) : _clock = clock ?? DateTime.now;

  /// Process-wide instance used by the app.
  static final R2Reachability instance = R2Reachability();

  final DateTime Function() _clock;
  final Duration downFor;
  final Duration probeLease;

  DateTime? _downUntil;
  DateTime? _probeUntil;

  /// True while the DOWN window is open.
  bool get isDown {
    final until = _downUntil;
    return until != null && _clock().isBefore(until);
  }

  /// Route for the next R2 medium. In half-open state the first caller gets
  /// [R2Route.primary] and becomes the probe.
  R2Route route() {
    final downUntil = _downUntil;
    if (downUntil == null) return R2Route.primary;
    final now = _clock();
    if (now.isBefore(downUntil)) return R2Route.fallback;
    final probeUntil = _probeUntil;
    if (probeUntil != null && now.isBefore(probeUntil)) {
      return R2Route.fallback;
    }
    _probeUntil = now.add(probeLease);
    return R2Route.primary;
  }

  /// A network failure reaching R2 was confirmed.
  void markDown() {
    _downUntil = _clock().add(downFor);
    _probeUntil = null;
  }

  /// R2 answered (any HTTP status): it is reachable.
  void reportReachable() {
    _downUntil = null;
    _probeUntil = null;
  }

  /// Back to the normal state, cancelling DOWN and the half-open probe.
  ///
  /// Called when a load through the API fallback fails: the DOWN verdict may
  /// have come from the device being offline, so the next medium tries R2
  /// first again instead of going only to the API for [downFor].
  void reset() {
    _downUntil = null;
    _probeUntil = null;
  }
}

/// Outcome of [probeR2].
enum R2ProbeResult {
  /// R2 answered with an HTTP response (any status).
  reachable,

  /// A network failure: R2 could not be reached.
  unreachable,

  /// Failed for another reason; says nothing about R2.
  inconclusive,
}

/// MF-D12: asks R2 for the first byte of [uri] (`GET`, `Range: bytes=0-0`)
/// with a 5 s connect timeout, to tell a network failure from an HTTP one
/// after `video_player` fails without a usable status. [adapter] lets tests
/// replace the transport.
Future<R2ProbeResult> probeR2(Uri uri, {HttpClientAdapter? adapter}) async {
  final dio = Dio(
    BaseOptions(
      connectTimeout: r2ProbeTimeout,
      receiveTimeout: r2ProbeTimeout,
      responseType: ResponseType.stream,
    ),
  );
  if (adapter != null) dio.httpClientAdapter = adapter;
  final cancelToken = CancelToken();
  try {
    await dio.getUri<ResponseBody>(
      uri,
      options: Options(headers: const <String, String>{'Range': 'bytes=0-0'}),
      cancelToken: cancelToken,
    );
    // Headers are enough: if R2 ignored `Range`, stop the body download
    // instead of reading the whole video.
    cancelToken.cancel();
    return R2ProbeResult.reachable;
  } on DioException catch (error) {
    if (error.type == DioExceptionType.badResponse) {
      return R2ProbeResult.reachable;
    }
    return isNetworkFailure(error)
        ? R2ProbeResult.unreachable
        : R2ProbeResult.inconclusive;
  } finally {
    dio.close(force: true);
  }
}

/// Connect (and first byte) timeout of [probeR2].
const Duration r2ProbeTimeout = Duration(seconds: 5);

/// MF-D8: true only for failures that never got an HTTP response (connect
/// timeout, DNS, reset, TLS). An HTTP status (403/404/5xx) is not a network
/// failure and never triggers the fallback.
///
/// `package:http` network errors (`ClientException` from `IOClient`) implement
/// [SocketException], so they are covered by that branch.
bool isNetworkFailure(Object error) {
  if (error is HttpExceptionWithStatus) return false;
  if (error is DioException) {
    return switch (error.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.connectionError ||
      DioExceptionType.badCertificate => true,
      DioExceptionType.badResponse || DioExceptionType.cancel => false,
      DioExceptionType.unknown => switch (error.error) {
        final Object inner => isNetworkFailure(inner),
        null => false,
      },
    };
  }
  return error is SocketException ||
      error is TlsException ||
      error is TimeoutException ||
      error is HttpException;
}
