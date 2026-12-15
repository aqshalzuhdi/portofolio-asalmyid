part of 'shared.dart';

class UrlLauncherHelper {
  static bool isGoogleDriveUrl(String? rawUrl) {
    final clean = (rawUrl ?? '').trim();
    if (clean.isEmpty) return false;

    final normalized = _normalizeUrl(clean);
    final uri = Uri.tryParse(normalized);
    if (uri == null) return false;

    final host = uri.host.toLowerCase();
    return host == 'drive.google.com' ||
        host.endsWith('.drive.google.com') ||
        host == 'docs.google.com' ||
        host.endsWith('.docs.google.com');
  }

  static String extractDriveFileId(String rawUrl) {
    final clean = rawUrl.trim();
    if (clean.isEmpty) return '';

    final filePathMatch = RegExp(r'/file/d/([a-zA-Z0-9_-]+)').firstMatch(clean);
    if (filePathMatch != null && filePathMatch.group(1) != null) {
      return filePathMatch.group(1)!;
    }

    final genericDMatch = RegExp(r'/d/([a-zA-Z0-9_-]+)').firstMatch(clean);
    if (genericDMatch != null && genericDMatch.group(1) != null) {
      return genericDMatch.group(1)!;
    }

    final idParamMatch = RegExp(r'[?&]id=([a-zA-Z0-9_-]+)').firstMatch(clean);
    if (idParamMatch != null && idParamMatch.group(1) != null) {
      return idParamMatch.group(1)!;
    }

    return '';
  }

  static String _normalizeUrl(String rawUrl) {
    final trimmed = rawUrl.trim();
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }
    return 'https://$trimmed';
  }

  static Uri _resolveTargetUri(String rawUrl) {
    final normalized = _normalizeUrl(rawUrl);
    final parsed = Uri.parse(normalized);

    if (isGoogleDriveUrl(normalized)) {
      final isFolder = parsed.path.toLowerCase().contains('/folders/');
      final fileId = extractDriveFileId(normalized);
      if (!isFolder && fileId.isNotEmpty) {
        // Canonical Drive file link memicu Android App Links langsung ke aplikasi Google Drive
        return Uri.parse('https://drive.google.com/file/d/$fileId/view');
      }
    }

    return parsed;
  }

  static Future<bool> openUrl(
    BuildContext context,
    String? rawUrl, {
    void Function(String message, {bool isError})? onFeedback,
  }) async {
    final clean = (rawUrl ?? '').trim();
    if (clean.isEmpty) {
      _notify(context, 'URL is empty.', isError: true, onFeedback: onFeedback);
      return false;
    }

    try {
      final targetUri = _resolveTargetUri(clean);
      final launchedExternal = await launchUrl(
        targetUri,
        mode: LaunchMode.externalApplication,
      );

      if (launchedExternal) return true;

      final fallbackUri = Uri.parse(_normalizeUrl(clean));
      final launchedDefault = await launchUrl(
        fallbackUri,
        mode: LaunchMode.platformDefault,
      );

      if (!launchedDefault && context.mounted) {
        _notify(
          context,
          'Unable to open link.',
          isError: true,
          onFeedback: onFeedback,
        );
      }
      return launchedDefault;
    } catch (e) {
      if (context.mounted) {
        _notify(
          context,
          'Failed to open link: $e',
          isError: true,
          onFeedback: onFeedback,
        );
      }
      return false;
    }
  }

  static void _notify(
    BuildContext context,
    String message, {
    required bool isError,
    void Function(String message, {bool isError})? onFeedback,
  }) {
    if (onFeedback != null) {
      onFeedback(message, isError: isError);
      return;
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            message,
            style: textStyle.copyWith(
              fontSize: 12,
              fontWeight: medium,
              color: kWhiteColor,
            ),
          ),
          backgroundColor: isError ? kRedColor : kDarkColor,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          margin: const EdgeInsets.all(16),
          duration: const Duration(seconds: 2),
        ),
      );
  }
}