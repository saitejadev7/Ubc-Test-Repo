import 'package:flutter/foundation.dart';

/// Resolves the HTTP(S) base URL for a local backend service on [port].
///
/// - Uses [override] when non-empty (e.g. passed via `--dart-define`).
/// - On Web inside GitHub Codespaces (`<name>-<uiPort>.app.github.dev`,
///   `preview.app.github.dev`, or `githubpreview.dev`), maps to
///   `<scheme>://<name>-<port>.<domain>`.
/// - On Web locally (`localhost`, `127.0.0.1`, or LAN IP), uses
///   `<scheme>://<host>:<port>`.
/// - On Android, uses `http://10.0.2.2:<port>`.
/// - On Desktop/iOS, uses `http://localhost:<port>`.
String resolveBackendUrl(
  int port, {
  String override = '',
  Uri? baseUri,
  bool? isWebOverride,
  TargetPlatform? platformOverride,
}) {
  final trimmed = override.trim();
  if (trimmed.isNotEmpty) {
    return trimmed.endsWith('/')
        ? trimmed.substring(0, trimmed.length - 1)
        : trimmed;
  }

  final isWeb = isWebOverride ?? kIsWeb;
  if (isWeb) {
    final uri = baseUri ?? Uri.base;
    final host = uri.host.isNotEmpty ? uri.host : 'localhost';
    final scheme = uri.scheme == 'https' ? 'https' : 'http';

    final codespaceMatch = RegExp(
      r'^(.+)-(\d+)\.(app\.github\.dev|preview\.app\.github\.dev|githubpreview\.dev)$',
      caseSensitive: false,
    ).firstMatch(host);

    if (codespaceMatch != null) {
      final name = codespaceMatch.group(1)!;
      final domain = codespaceMatch.group(3)!;
      return '$scheme://$name-$port.$domain';
    }

    return '$scheme://$host:$port';
  }

  final platform = platformOverride ?? defaultTargetPlatform;
  if (platform == TargetPlatform.android) {
    return 'http://10.0.2.2:$port';
  }
  return 'http://localhost:$port';
}
