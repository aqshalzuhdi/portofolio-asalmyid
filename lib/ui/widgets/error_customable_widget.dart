part of 'widget.dart';

enum _ErrorIllustrationType { network, server, timeout, format, general }

class ErrorCustomableWidget extends StatefulWidget {
  final dynamic payload;
  final Map<String, String>? telemetry;
  final String? layer;
  final String? badgeCode;
  final String? memoryPointer;
  final bool shrinkWrap;
  final bool? showDiagnostics;

  final Future<void> Function()? onRefresh;
  final VoidCallback? onReportIssue;
  final Future<String> Function()? onPingGateway;

  const ErrorCustomableWidget({
    super.key,
    required this.payload,
    this.telemetry,
    this.layer,
    this.badgeCode,
    this.memoryPointer,
    this.shrinkWrap = false,
    this.showDiagnostics,
    this.onRefresh,
    this.onReportIssue,
    this.onPingGateway,
  });

  @override
  State<ErrorCustomableWidget> createState() => _ErrorCustomableWidgetState();
}

class _ErrorCustomableWidgetState extends State<ErrorCustomableWidget> {
  static const Color _errorColor = Color(0xFFD92D20);
  static const Color _successColor = Color(0xFF059669);

  bool _isRefreshing = false;
  bool _isCopied = false;
  // bool _isPinging = false;
  // String? _pingResult;
  int? _expandedLogIndex;
  double? _fixedViewportHeight;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _syncViewportHeight());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _fixedViewportHeight = null;
    WidgetsBinding.instance.addPostFrameCallback((_) => _syncViewportHeight());
  }

  @override
  void didUpdateWidget(covariant ErrorCustomableWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    WidgetsBinding.instance.addPostFrameCallback((_) => _syncViewportHeight());
  }

  // Menghitung tinggi pas sesuai viewport aktif agar tidak scrollable dan konten tetap center.
  void _syncViewportHeight() {
    if (!mounted || widget.shrinkWrap || _isDiagnosticVisible) return;

    final scrollable = Scrollable.maybeOf(context);
    final widgetBox = context.findRenderObject() as RenderBox?;
    if (scrollable == null || widgetBox == null || !widgetBox.hasSize) return;

    final position = scrollable.position;
    if (!position.hasViewportDimension) return;

    final scrollableBox = scrollable.context.findRenderObject() as RenderBox?;
    if (scrollableBox == null || !scrollableBox.hasSize) return;

    final viewportHeight = position.viewportDimension;
    final topInViewport = widgetBox
        .localToGlobal(Offset.zero, ancestor: scrollableBox)
        .dy;

    final targetHeight = (viewportHeight - topInViewport).clamp(
      0.0,
      viewportHeight,
    );

    if (targetHeight <= 0) return;

    if (_fixedViewportHeight == null ||
        (targetHeight - _fixedViewportHeight!).abs() > 0.5) {
      setState(() {
        _fixedViewportHeight = targetHeight;
      });
    }

    // Mengurangi sisa padding bawah dari parent (misalnya InitialPage) jika masih memicu scroll.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || widget.shrinkWrap || _isDiagnosticVisible) return;
      final pos = Scrollable.maybeOf(context)?.position;
      if (pos != null &&
          pos.hasViewportDimension &&
          pos.pixels <= 0 &&
          pos.maxScrollExtent > 0.5 &&
          _fixedViewportHeight != null) {
        final adjustedHeight = (_fixedViewportHeight! - pos.maxScrollExtent)
            .clamp(0.0, pos.viewportDimension);
        if ((adjustedHeight - _fixedViewportHeight!).abs() > 0.5) {
          setState(() {
            _fixedViewportHeight = adjustedHeight;
          });
        }
      }
    });
  }

  bool get _isDiagnosticVisible {
    if (widget.showDiagnostics != null) {
      return widget.showDiagnostics!;
    }

    final environment = (Config.environment).trim().toLowerCase();
    if(environment == 'testing' || Config.isDebug) {
      return true;
    }

    if (kReleaseMode) {
      return false;
    }

    return true;
  }

  Map<String, dynamic> get _parsedPayload {
    final raw = widget.payload;
    if (raw is Map<String, dynamic>) return raw;
    if (raw is Map) return Map<String, dynamic>.from(raw);
    if (raw is String && raw.trim().isNotEmpty) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is Map) return Map<String, dynamic>.from(decoded);
        return {'data': decoded};
      } catch (_) {
        return {'raw': raw};
      }
    }
    return const {};
  }

  Map<String, dynamic> get _exceptionMap {
    final exc = _parsedPayload['exception'];
    if (exc is Map<String, dynamic>) return exc;
    if (exc is Map) return Map<String, dynamic>.from(exc);
    return const {};
  }

  String? _nonEmpty(dynamic val) {
    final str = val?.toString().trim();
    return (str != null && str.isNotEmpty) ? str : null;
  }

  String get _exceptionType =>
      _nonEmpty(_exceptionMap['type']) ??
      _nonEmpty(_parsedPayload['type']) ??
      'AppException';

  String get _title =>
      _nonEmpty(_parsedPayload['title']) ?? 'Something went wrong';

  bool get _hasCustomSubTitle =>
      _nonEmpty(_parsedPayload['subTitle']) != null ||
      _nonEmpty(_parsedPayload['subtitle']) != null;

  String get _subTitle =>
      _nonEmpty(_parsedPayload['subTitle']) ??
      _nonEmpty(_parsedPayload['subtitle']) ??
      _exceptionType;

  String get _message =>
      _nonEmpty(_parsedPayload['message']) ??
      _nonEmpty(_exceptionMap['osError']) ??
      _nonEmpty(_exceptionMap['message']) ??
      'An unexpected error occurred while processing your request.';

  String get _buttonLabel => _nonEmpty(_parsedPayload['button']) ?? 'Try Again';

  String get _memoryPointer =>
      widget.memoryPointer ??
      _parsedPayload['pointer']?.toString() ??
      '0x${identityHashCode(_parsedPayload).toRadixString(16).padLeft(8, '0')}';

  _ExceptionVisualMeta get _visualMeta {
    final typeLower = _exceptionType.toLowerCase();
    final statusCode =
        _exceptionMap['statusCode'] ?? _parsedPayload['statusCode'];

    if (typeLower.contains('socket')) {
      return _ExceptionVisualMeta(
        layer: widget.layer ?? 'Network Layer',
        badgeCode: widget.badgeCode ?? 'NO_CONNECTION',
        illustrationType: _ErrorIllustrationType.network,
      );
    }
    if (typeLower.contains('http')) {
      return _ExceptionVisualMeta(
        layer: widget.layer ?? 'HTTP Layer',
        badgeCode:
            widget.badgeCode ??
            (statusCode != null ? 'HTTP_$statusCode' : 'HTTP_ERROR'),
        illustrationType: _ErrorIllustrationType.server,
      );
    }
    if (typeLower.contains('timeout')) {
      return _ExceptionVisualMeta(
        layer: widget.layer ?? 'Timeout Layer',
        badgeCode: widget.badgeCode ?? 'REQUEST_TIMEOUT',
        illustrationType: _ErrorIllustrationType.timeout,
      );
    }
    if (typeLower.contains('format') || typeLower.contains('parse')) {
      return _ExceptionVisualMeta(
        layer: widget.layer ?? 'Serialization Layer',
        badgeCode: widget.badgeCode ?? 'FORMAT_ERROR',
        illustrationType: _ErrorIllustrationType.format,
      );
    }

    final fallbackCode = _exceptionType
        .replaceAllMapped(
          RegExp(r'([a-z0-9])([A-Z])'),
          (m) => '${m[1]}_${m[2]}',
        )
        .toUpperCase();

    return _ExceptionVisualMeta(
      layer: widget.layer ?? 'Application Layer',
      badgeCode: widget.badgeCode ?? fallbackCode,
      illustrationType: _ErrorIllustrationType.general,
    );
  }

  List<_TelemetryItem> get _telemetryItems {
    if (widget.telemetry != null && widget.telemetry!.isNotEmpty) {
      return widget.telemetry!.entries.map((entry) {
        return _TelemetryItem(
          label: entry.key,
          value: entry.value,
          valueColor: _resolveTelemetryColor(entry.key, entry.value),
        );
      }).toList();
    }

    final items = <_TelemetryItem>[];

    final handler =
        _parsedPayload['handler']?.toString() ??
        'AppExceptionHandler.on$_exceptionType';
    items.add(
      _TelemetryItem(
        label: 'Handler',
        value: handler,
        valueColor: kBlackColor,
      ),
    );

    final endpoint =
        _parsedPayload['endpoint']?.toString() ??
        _parsedPayload['url']?.toString() ??
        _buildHostEndpoint();
    if (endpoint != null && endpoint.isNotEmpty) {
      items.add(
        _TelemetryItem(
          label: 'Target Endpoint',
          value: endpoint,
          valueColor: kDarkColor,
        ),
      );
    }

    final debugMemo =
        _exceptionMap['osError']?.toString() ??
        _exceptionMap['message']?.toString() ??
        _parsedPayload['error']?.toString() ??
        '$_exceptionType: $_message';
    items.add(
      _TelemetryItem(
        label: 'Debug Memo',
        value: debugMemo,
        valueColor: _errorColor,
      ),
    );

    final stackOffset =
        _parsedPayload['stackOffset']?.toString() ??
        _parsedPayload['stackTrace']?.toString();
    if (stackOffset != null && stackOffset.isNotEmpty) {
      items.add(
        _TelemetryItem(
          label: 'Stack Offset',
          value: stackOffset,
          valueColor: kGreyColor,
        ),
      );
    }

    return items;
  }

  String? _buildHostEndpoint() {
    final address = _exceptionMap['address']?.toString();
    if (address == null || address.isEmpty) return null;
    final port = _exceptionMap['port']?.toString();
    return port != null && port.isNotEmpty ? '$address:$port' : address;
  }

  Color _resolveTelemetryColor(String key, String value) {
    final k = key.toLowerCase();
    if (k.contains('handler')) return kBlackColor;
    if (k.contains('error') ||
        k.contains('memo') ||
        value.contains('Exception')) {
      return _errorColor;
    }
    if (k.contains('stack')) return kGreyColor;
    return kDarkColor;
  }

  Future<void> _handleRefresh() async {
    if (_isRefreshing) return;
    HapticFeedback.mediumImpact();

    setState(() => _isRefreshing = true);

    try {
      if (widget.onRefresh != null) {
        await widget.onRefresh!();
      } else {
        await Future.delayed(const Duration(milliseconds: 1200));
      }
    } finally {
      if (mounted) {
        setState(() => _isRefreshing = false);
        _showFeedbackBanner('Re-check completed.');
      }
    }
  }

  Future<void> _handleCopyTrace([String? customText, String? toastMsg]) async {
    HapticFeedback.lightImpact();
    final prettyJson = const JsonEncoder.withIndent('  ')
        .convert(_parsedPayload);
    final traceBundle =
        customText ??
        '=== EXCEPTION TRACE ===\n'
            'Layer: $_exceptionType | ${_visualMeta.layer}\n'
            'Memory Ptr: $_memoryPointer\n\n'
            '--- PAYLOAD ---\n$prettyJson\n\n'
            '--- TELEMETRY ---\n'
            '${_telemetryItems.map((e) => '${e.label}: ${e.value}').join('\n')}';

    await Clipboard.setData(ClipboardData(text: traceBundle));
    if (!mounted) return;

    if (customText == null) {
      setState(() => _isCopied = true);
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) setState(() => _isCopied = false);
      });
    }

    _showFeedbackBanner(
      toastMsg ?? 'Full diagnostic trace copied to clipboard',
    );
  }

  // Future<void> _handlePingGateway() async {
  //   if (_isPinging) return;
  //   HapticFeedback.selectionClick();
  //   setState(() {
  //     _isPinging = true;
  //     _pingResult = null;
  //   });

  //   String result;
  //   if (widget.onPingGateway != null) {
  //     result = await widget.onPingGateway!();
  //   } else {
  //     await Future.delayed(const Duration(milliseconds: 850));
  //     final target = _buildHostEndpoint() ?? 'Gateway';
  //     result = 'Unreachable ($target)';
  //   }

  //   if (!mounted) return;
  //   setState(() {
  //     _isPinging = false;
  //     _pingResult = result;
  //   });
  // }

  void _handleReportIssue() {
    HapticFeedback.lightImpact();
    if (widget.onReportIssue != null) {
      widget.onReportIssue!();
      return;
    }

    showModalBottomSheet(
      context: context,
      backgroundColor: kWhiteColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(14)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 14, 24, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: kGreyColor.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Dispatch Exception Bundle',
              style: textStyle.copyWith(
                fontSize: 16,
                fontWeight: extraBold,
                color: kBlackColor,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Bundle includes $_exceptionType trace, memory pointer ($_memoryPointer), and sanitized client payload.',
              style: textStyle.copyWith(
                fontSize: 12,
                color: kGreyColor,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 46,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.pop(context);
                  _showFeedbackBanner(
                    'Diagnostic report queued for engineering triage',
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: kPrimaryColor,
                  foregroundColor: kWhiteColor,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: const Icon(Icons.send_rounded, size: 16),
                label: Text(
                  'Send Diagnostic Report',
                  style: textStyle.copyWith(
                    fontSize: 13,
                    fontWeight: bold,
                    color: kWhiteColor,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showFeedbackBanner(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(
                Icons.check_circle_rounded,
                color: Color(0xFF6EE7B7),
                size: 16,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  message,
                  style: textStyle.copyWith(
                    fontSize: 12,
                    fontWeight: medium,
                    color: kWhiteColor,
                  ),
                ),
              ),
            ],
          ),
          behavior: SnackBarBehavior.floating,
          backgroundColor: kDarkColor,
          duration: const Duration(seconds: 2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          margin: const EdgeInsets.all(16),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final showDiagnostics = _isDiagnosticVisible;

    if (widget.shrinkWrap) {
      return ColoredBox(
        color: kWhiteColor,
        child: SizedBox(
          width: double.infinity,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildMainInfoSection(showDiagnostics: showDiagnostics),
                if (showDiagnostics) ...[
                  const SizedBox(height: 28),
                  _buildDiagnosticsPanel(),
                ],
              ],
            ),
          ),
        ),
      );
    }

    return ColoredBox(
      color: kWhiteColor,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final hasBoundedHeight = constraints.hasBoundedHeight;
          final mediaQuery = MediaQuery.of(context);
          final estimatedInitialHeight =
              (mediaQuery.size.height -
                      mediaQuery.padding.top -
                      mediaQuery.padding.bottom -
                      kToolbarHeight -
                      kBottomNavigationBarHeight -
                      28.0)
                  .clamp(280.0, mediaQuery.size.height);

          final resolvedMinHeight = hasBoundedHeight
              ? constraints.maxHeight
              : (showDiagnostics
                    ? 0.0
                    : (_fixedViewportHeight ?? estimatedInitialHeight));

          final body = ConstrainedBox(
            constraints: BoxConstraints(
              minWidth: double.infinity,
              minHeight: resolvedMinHeight,
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: 24,
                vertical: showDiagnostics ? 28 : 20,
              ),
              child: Column(
                mainAxisSize: showDiagnostics
                    ? MainAxisSize.min
                    : MainAxisSize.max,
                mainAxisAlignment: showDiagnostics
                    ? MainAxisAlignment.start
                    : MainAxisAlignment.center,
                children: [
                  if (showDiagnostics) const SizedBox(height: 12),
                  _buildMainInfoSection(showDiagnostics: showDiagnostics),
                  if (showDiagnostics) ...[
                    const SizedBox(height: 32),
                    _buildDiagnosticsPanel(),
                  ],
                ],
              ),
            ),
          );

          if (!hasBoundedHeight) {
            return body;
          }

          return SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: body,
          );
        },
      ),
    );
  }

  Widget _buildMainInfoSection({required bool showDiagnostics}) {
    final meta = _visualMeta;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showDiagnostics) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: _errorColor.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(
                color: _errorColor.withValues(alpha: 0.2),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(
                    color: _errorColor,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    '$_exceptionType · ${meta.badgeCode}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textStyle.copyWith(
                      fontFamily: 'monospace',
                      fontSize: 10,
                      fontWeight: bold,
                      color: _errorColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
        ],
        SizedBox(
          width: 164,
          height: 124,
          child: CustomPaint(
            painter: _ErrorSpotIllustrationPainter(
              type: meta.illustrationType,
              primaryColor: kPrimaryColor,
              errorColor: _errorColor,
              neutralColor: kGreyColor,
              darkColor: kDarkColor,
            ),
          ),
        ),
        const SizedBox(height: 22),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 320),
          child: Text(
            _title,
            textAlign: TextAlign.center,
            style: textStyle.copyWith(
              fontSize: 18,
              fontWeight: extraBold,
              color: kBlackColor,
              height: 1.3,
            ),
          ),
        ),
        if (_hasCustomSubTitle) ...[
          const SizedBox(height: 4),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 320),
            child: Text(
              _subTitle,
              textAlign: TextAlign.center,
              style: textStyle.copyWith(
                fontSize: 13,
                fontWeight: bold,
                color: kDarkColor,
              ),
            ),
          ),
        ],
        const SizedBox(height: 8),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 310),
          child: Text(
            _message,
            textAlign: TextAlign.center,
            style: textStyle.copyWith(
              fontSize: 13,
              fontWeight: regular,
              color: kGreyColor,
              height: 1.5,
            ),
          ),
        ),
        const SizedBox(height: 24),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 320),
          child: SizedBox(
            width: double.infinity,
            height: 38,
            child: ElevatedButton(
              onPressed: (_isRefreshing) ? null : _handleRefresh,
              style: ElevatedButton.styleFrom(
                backgroundColor: kPrimaryColor,
                foregroundColor: kWhiteColor,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: _isRefreshing
                  ? Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: kWhiteColor,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Reconnecting...',
                          style: textStyle.copyWith(
                            fontSize: 14,
                            fontWeight: bold,
                            color: kWhiteColor,
                          ),
                        ),
                      ],
                    )
                  : Text(
                      _buttonLabel,
                      style: textStyle.copyWith(
                        fontSize: 14,
                        fontWeight: bold,
                        color: kWhiteColor,
                      ),
                    ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDiagnosticsPanel() {
    final telemetryList = _telemetryItems;
    final payloadMap = _parsedPayload;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: kWhiteColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: kGreyColor.withValues(alpha: 0.22),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 4,
                height: 14,
                decoration: BoxDecoration(
                  color: kDarkColor,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'DEVELOPER DIAGNOSTICS',
                  style: textStyle.copyWith(
                    fontSize: 11,
                    fontWeight: extraBold,
                    color: kBlackColor,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
              Text(
                _visualMeta.layer,
                style: textStyle.copyWith(
                  fontSize: 10,
                  fontWeight: medium,
                  color: kGreyColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _SecondaryActionButton(
                  icon: _isCopied
                      ? Icons.check_rounded
                      : Icons.content_copy_rounded,
                  label: _isCopied ? 'Copied' : 'Copy Trace',
                  iconColor: _isCopied ? _successColor : kDarkColor,
                  textColor: _isCopied ? _successColor : kDarkColor,
                  borderColor: _isCopied
                      ? _successColor.withValues(alpha: 0.4)
                      : kGreyColor.withValues(alpha: 0.25),
                  backgroundColor: _isCopied
                      ? _successColor.withValues(alpha: 0.08)
                      : kGreyColor.withValues(alpha: 0.05),
                  onTap: () => _handleCopyTrace(),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _SecondaryActionButton(
                  icon: Icons.flag_outlined,
                  label: 'Report Issue',
                  onTap: _handleReportIssue,
                ),
              ),
            ],
          ),
          Divider(
            color: kGreyColor.withValues(alpha: 0.16),
            thickness: 1,
            height: 24,
          ),
          Text(
            'TELEMETRY TRACE',
            style: textStyle.copyWith(
              fontSize: 10,
              fontWeight: bold,
              color: kGreyColor,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 8),
          ...List.generate(telemetryList.length, (index) {
            final item = telemetryList[index];
            final isExpanded = _expandedLogIndex == index;

            return Padding(
              padding: EdgeInsets.only(
                bottom: index == telemetryList.length - 1 ? 0 : 6,
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: () {
                  HapticFeedback.selectionClick();
                  setState(() {
                    _expandedLogIndex = isExpanded ? null : index;
                  });
                },
                onLongPress: () => _handleCopyTrace(
                  '${item.label}: ${item.value}',
                  '${item.label} copied',
                ),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: kGreyColor.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isExpanded
                          ? kDarkColor.withValues(alpha: 0.3)
                          : Colors.transparent,
                    ),
                  ),
                  child: isExpanded
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.label.toUpperCase(),
                              style: textStyle.copyWith(
                                fontSize: 8,
                                fontWeight: bold,
                                color: kGreyColor,
                                letterSpacing: 1.0,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              item.value,
                              style: textStyle.copyWith(
                                fontFamily: 'monospace',
                                fontSize: 11,
                                fontWeight: bold,
                                color: item.valueColor,
                              ),
                            ),
                          ],
                        )
                      : Row(
                          children: [
                            Text(
                              '${item.label}: ',
                              style: textStyle.copyWith(
                                fontFamily: 'monospace',
                                fontSize: 11,
                                color: kGreyColor,
                              ),
                            ),
                            Expanded(
                              child: Text(
                                item.value,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textStyle.copyWith(
                                  fontFamily: 'monospace',
                                  fontSize: 11,
                                  fontWeight: bold,
                                  color: item.valueColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                ),
              ),
            );
          }),
          Divider(
            color: kGreyColor.withValues(alpha: 0.16),
            thickness: 1,
            height: 24,
          ),
          Row(
            children: [
              Text(
                'CLIENT RESPONSE PAYLOAD',
                style: textStyle.copyWith(
                  fontSize: 10,
                  fontWeight: bold,
                  color: kGreyColor,
                  letterSpacing: 0.8,
                ),
              ),
              const Spacer(),
              InkWell(
                borderRadius: BorderRadius.circular(6),
                onTap: () => _handleCopyTrace(
                  const JsonEncoder.withIndent('  ').convert(payloadMap),
                  'JSON payload copied to clipboard',
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        widget.payload is String ? 'JSON String' : 'Map',
                        style: textStyle.copyWith(
                          fontFamily: 'monospace',
                          fontSize: 10,
                          fontWeight: bold,
                          color: kDarkColor,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(
                        Icons.copy_all_rounded,
                        size: 13,
                        color: kDarkColor,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: kGreyColor.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: kGreyColor.withValues(alpha: 0.16),
              ),
            ),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              child: SelectableText.rich(
                _buildHighlightedJsonSpan(payloadMap),
                style: textStyle.copyWith(
                  fontFamily: 'monospace',
                  fontSize: 11,
                  height: 1.5,
                ),
              ),
            ),
          ),
          Divider(
            color: kGreyColor.withValues(alpha: 0.16),
            thickness: 1,
            height: 22,
          ),
          Row(
            children: [
              InkWell(
                borderRadius: BorderRadius.circular(6),
                onTap: () => _handleCopyTrace(
                  _memoryPointer,
                  'Memory pointer $_memoryPointer copied',
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.memory_rounded,
                      size: 13,
                      color: kGreyColor,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      'Ptr: $_memoryPointer',
                      style: textStyle.copyWith(
                        fontFamily: 'monospace',
                        fontSize: 10,
                        color: kGreyColor,
                        fontWeight: medium,
                      ),
                    ),
                  ],
                ),
              ),
              // const SizedBox(width: 12),
              // Expanded(
              //   child: Align(
              //     alignment: Alignment.centerRight,
              //     child: InkWell(
              //       borderRadius: BorderRadius.circular(6),
              //       onTap: _handlePingGateway,
              //       child: Padding(
              //         padding: const EdgeInsets.symmetric(
              //           horizontal: 6,
              //           vertical: 2,
              //         ),
              //         child: Row(
              //           mainAxisSize: MainAxisSize.min,
              //           children: [
              //             if (_isPinging) ...[
              //               SizedBox(
              //                 width: 11,
              //                 height: 11,
              //                 child: CircularProgressIndicator(
              //                   strokeWidth: 1.8,
              //                   color: kDarkColor,
              //                 ),
              //               ),
              //               const SizedBox(width: 6),
              //               Text(
              //                 'Pinging...',
              //                 style: textStyle.copyWith(
              //                   fontSize: 11,
              //                   fontWeight: bold,
              //                   color: kDarkColor,
              //                 ),
              //               ),
              //             ] else if (_pingResult != null) ...[
              //               Flexible(
              //                 child: Text(
              //                   _pingResult!,
              //                   maxLines: 1,
              //                   overflow: TextOverflow.ellipsis,
              //                   style: textStyle.copyWith(
              //                     fontSize: 11,
              //                     fontWeight: bold,
              //                     color: _errorColor,
              //                   ),
              //                 ),
              //               ),
              //               const SizedBox(width: 4),
              //               const Icon(
              //                 Icons.refresh_rounded,
              //                 size: 13,
              //                 color: _errorColor,
              //               ),
              //             ] else ...[
              //               Text(
              //                 'Ping Gateway',
              //                 style: textStyle.copyWith(
              //                   fontSize: 11,
              //                   fontWeight: bold,
              //                   color: kDarkColor,
              //                 ),
              //               ),
              //               const SizedBox(width: 2),
              //               Icon(
              //                 Icons.chevron_right_rounded,
              //                 size: 15,
              //                 color: kDarkColor,
              //               ),
              //             ],
              //           ],
              //         ),
              //       ),
              //     ),
              //   ),
              // ),
            ],
          ),
        ],
      ),
    );
  }

  TextSpan _buildHighlightedJsonSpan(
    dynamic data, {
    int indent = 0,
    String? currentKey,
  }) {
    final braceStyle = textStyle.copyWith(
      fontFamily: 'monospace',
      fontSize: 11,
      color: kGreyColor,
      fontWeight: bold,
    );
    final keyStyle = textStyle.copyWith(
      fontFamily: 'monospace',
      fontSize: 11,
      color: kBlackColor,
      fontWeight: bold,
    );
    final stringStyle = textStyle.copyWith(
      fontFamily: 'monospace',
      fontSize: 11,
      color: kDarkColor,
    );
    final errorStringStyle = textStyle.copyWith(
      fontFamily: 'monospace',
      fontSize: 11,
      color: _errorColor,
      fontWeight: bold,
    );
    final boolStyle = textStyle.copyWith(
      fontFamily: 'monospace',
      fontSize: 11,
      color: const Color(0xFFB45309),
      fontWeight: bold,
    );
    final numberStyle = textStyle.copyWith(
      fontFamily: 'monospace',
      fontSize: 11,
      color: _successColor,
      fontWeight: bold,
    );
    final nullStyle = textStyle.copyWith(
      fontFamily: 'monospace',
      fontSize: 11,
      color: kGreyColor,
      fontStyle: FontStyle.italic,
    );

    final currentIndent = '  ' * indent;
    final nextIndent = '  ' * (indent + 1);
    final spans = <InlineSpan>[];

    if (data is Map) {
      if (data.isEmpty) {
        return TextSpan(text: '{}', style: braceStyle);
      }
      spans.add(TextSpan(text: '{\n', style: braceStyle));
      final entries = data.entries.toList();

      for (var i = 0; i < entries.length; i++) {
        final entry = entries[i];
        final isLast = i == entries.length - 1;
        final keyStr = entry.key.toString();

        spans.add(TextSpan(text: '$nextIndent"$keyStr"', style: keyStyle));
        spans.add(TextSpan(text: ': ', style: braceStyle));
        spans.add(
          _buildHighlightedJsonSpan(
            entry.value,
            indent: indent + 1,
            currentKey: keyStr,
          ),
        );
        spans.add(TextSpan(text: isLast ? '\n' : ',\n', style: braceStyle));
      }

      spans.add(TextSpan(text: '$currentIndent}', style: braceStyle));
      return TextSpan(children: spans);
    }

    if (data is List) {
      if (data.isEmpty) {
        return TextSpan(text: '[]', style: braceStyle);
      }
      spans.add(TextSpan(text: '[\n', style: braceStyle));

      for (var i = 0; i < data.length; i++) {
        final isLast = i == data.length - 1;
        spans.add(TextSpan(text: nextIndent, style: braceStyle));
        spans.add(_buildHighlightedJsonSpan(data[i], indent: indent + 1));
        spans.add(TextSpan(text: isLast ? '\n' : ',\n', style: braceStyle));
      }

      spans.add(TextSpan(text: '$currentIndent]', style: braceStyle));
      return TextSpan(children: spans);
    }

    if (data is String) {
      final isErrorField =
          const {
            'type',
            'osError',
            'error',
            'stackTrace',
          }.contains(currentKey) ||
          data.contains('Exception') ||
          data.startsWith('OS Error');

      return TextSpan(
        text: jsonEncode(data),
        style: isErrorField ? errorStringStyle : stringStyle,
      );
    }

    if (data is bool) {
      return TextSpan(text: data.toString(), style: boolStyle);
    }

    if (data is num) {
      return TextSpan(text: data.toString(), style: numberStyle);
    }

    return TextSpan(text: 'null', style: nullStyle);
  }
}

class _ErrorSpotIllustrationPainter extends CustomPainter {
  final _ErrorIllustrationType type;
  final Color primaryColor;
  final Color errorColor;
  final Color neutralColor;
  final Color darkColor;

  const _ErrorSpotIllustrationPainter({
    required this.type,
    required this.primaryColor,
    required this.errorColor,
    required this.neutralColor,
    required this.darkColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;

    final backdropPaint = Paint()
      ..color = neutralColor.withValues(alpha: 0.08)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(cx, cy + 2), 52, backdropPaint);

    final smallOrbitPaint = Paint()
      ..color = primaryColor.withValues(alpha: 0.14)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(cx - 56, cy - 26), 6, smallOrbitPaint);
    canvas.drawCircle(Offset(cx + 58, cy + 22), 4, smallOrbitPaint);

    final cardRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(cx - 4, cy + 2), width: 92, height: 68),
      const Radius.circular(10),
    );

    final cardFill = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    final cardBorder = Paint()
      ..color = neutralColor.withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;

    canvas.drawRRect(cardRect, cardFill);
    canvas.drawRRect(cardRect, cardBorder);

    final headerLinePaint = Paint()
      ..color = neutralColor.withValues(alpha: 0.22)
      ..strokeWidth = 1.4;
    final topY = cardRect.top + 14;
    canvas.drawLine(
      Offset(cardRect.left, topY),
      Offset(cardRect.right, topY),
      headerLinePaint,
    );

    final dotPaint = Paint()
      ..color = neutralColor.withValues(alpha: 0.4)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(cardRect.left + 10, cardRect.top + 7), 2, dotPaint);
    canvas.drawCircle(Offset(cardRect.left + 17, cardRect.top + 7), 2, dotPaint);
    canvas.drawCircle(Offset(cardRect.left + 24, cardRect.top + 7), 2, dotPaint);

    final skeletonPaint = Paint()
      ..color = neutralColor.withValues(alpha: 0.2)
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 4;
    canvas.drawLine(
      Offset(cardRect.left + 14, topY + 14),
      Offset(cardRect.left + 54, topY + 14),
      skeletonPaint,
    );
    canvas.drawLine(
      Offset(cardRect.left + 14, topY + 25),
      Offset(cardRect.left + 68, topY + 25),
      skeletonPaint,
    );
    canvas.drawLine(
      Offset(cardRect.left + 14, topY + 36),
      Offset(cardRect.left + 42, topY + 36),
      skeletonPaint,
    );

    final badgeCenter = Offset(cardRect.right - 2, cardRect.bottom - 4);
    final badgeRing = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    final badgeFill = Paint()
      ..color = type == _ErrorIllustrationType.timeout
          ? darkColor
          : errorColor
      ..style = PaintingStyle.fill;

    canvas.drawCircle(badgeCenter, 20, badgeRing);
    canvas.drawCircle(badgeCenter, 17, badgeFill);

    final symbolPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    switch (type) {
      case _ErrorIllustrationType.network:
        canvas.drawArc(
          Rect.fromCenter(
            center: badgeCenter.translate(0, 3),
            width: 18,
            height: 14,
          ),
          3.6,
          2.2,
          false,
          symbolPaint,
        );
        canvas.drawArc(
          Rect.fromCenter(
            center: badgeCenter.translate(0, 3),
            width: 10,
            height: 8,
          ),
          3.6,
          2.2,
          false,
          symbolPaint,
        );
        canvas.drawLine(
          badgeCenter.translate(-6, 6),
          badgeCenter.translate(6, -6),
          symbolPaint,
        );
        break;
      case _ErrorIllustrationType.timeout:
        canvas.drawCircle(badgeCenter, 8, symbolPaint);
        canvas.drawLine(
          badgeCenter,
          badgeCenter.translate(0, -4),
          symbolPaint,
        );
        canvas.drawLine(
          badgeCenter,
          badgeCenter.translate(3, 2),
          symbolPaint,
        );
        break;
      case _ErrorIllustrationType.format:
        canvas.drawLine(
          badgeCenter.translate(-4, -5),
          badgeCenter.translate(-7, 0),
          symbolPaint,
        );
        canvas.drawLine(
          badgeCenter.translate(-7, 0),
          badgeCenter.translate(-4, 5),
          symbolPaint,
        );
        canvas.drawLine(
          badgeCenter.translate(4, -5),
          badgeCenter.translate(7, 0),
          symbolPaint,
        );
        canvas.drawLine(
          badgeCenter.translate(7, 0),
          badgeCenter.translate(4, 5),
          symbolPaint,
        );
        break;
      case _ErrorIllustrationType.server:
      case _ErrorIllustrationType.general:
        canvas.drawLine(
          badgeCenter.translate(0, -6),
          badgeCenter.translate(0, 1),
          symbolPaint,
        );
        final dot = Paint()
          ..color = Colors.white
          ..style = PaintingStyle.fill;
        canvas.drawCircle(badgeCenter.translate(0, 6), 1.4, dot);
        break;
    }
  }

  @override
  bool shouldRepaint(covariant _ErrorSpotIllustrationPainter oldDelegate) {
    return oldDelegate.type != type ||
        oldDelegate.primaryColor != primaryColor ||
        oldDelegate.errorColor != errorColor;
  }
}

class _SecondaryActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? backgroundColor;
  final Color? borderColor;
  final Color? iconColor;
  final Color? textColor;

  const _SecondaryActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.backgroundColor,
    this.borderColor,
    this.iconColor,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    final resolvedBg = backgroundColor ?? kGreyColor.withValues(alpha: 0.05);
    final resolvedBorder = borderColor ?? kGreyColor.withValues(alpha: 0.25);
    final resolvedIcon = iconColor ?? kDarkColor;
    final resolvedText = textColor ?? kDarkColor;

    return Material(
      color: resolvedBg,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          height: 38,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: resolvedBorder, width: 1),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 14, color: resolvedIcon),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textStyle.copyWith(
                    fontSize: 11,
                    fontWeight: bold,
                    color: resolvedText,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ExceptionVisualMeta {
  final String layer;
  final String badgeCode;
  final _ErrorIllustrationType illustrationType;

  const _ExceptionVisualMeta({
    required this.layer,
    required this.badgeCode,
    required this.illustrationType,
  });
}

class _TelemetryItem {
  final String label;
  final String value;
  final Color valueColor;

  const _TelemetryItem({
    required this.label,
    required this.value,
    required this.valueColor,
  });
}