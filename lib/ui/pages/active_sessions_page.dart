part of 'page.dart';

class ActiveSessionsPage extends StatefulWidget {
  const ActiveSessionsPage({super.key});

  @override
  State<ActiveSessionsPage> createState() => _ActiveSessionsPageState();
}

class _ActiveSessionsPageState extends State<ActiveSessionsPage> {
  final AuthService _authService = AuthService();
  List<SessionModel> _sessions = [];
  bool _isLoading = true;
  bool _isRevokingOthers = false;
  int? _revokingId;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadSessions();
  }

  DateTime? _parseDate(String raw) {
    if (raw.trim().isEmpty) return null;
    return DateTime.tryParse(raw);
  }

  List<SessionModel> _sortSessions(List<SessionModel> items) {
    final sorted = List<SessionModel>.from(items);
    sorted.sort((a, b) {
      if (a.isCurrent && !b.isCurrent) return -1;
      if (!a.isCurrent && b.isCurrent) return 1;
      final aDate = _parseDate(a.lastUsedAt) ?? _parseDate(a.createdAt);
      final bDate = _parseDate(b.lastUsedAt) ?? _parseDate(b.createdAt);
      if (aDate == null && bDate == null) return 0;
      if (aDate == null) return 1;
      if (bDate == null) return -1;
      return bDate.compareTo(aDate);
    });
    return sorted;
  }

  Future<void> _loadSessions() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final result = await _authService.getActiveSessions();
    if (!mounted) return;

    setState(() {
      _isLoading = false;
      if (result.data != null) {
        _sessions = _sortSessions(result.data!);
      } else {
        _errorMessage = result.message ?? 'Gagal memuat daftar session aktif.';
      }
    });
  }

  Future<bool> _confirmDialog({
    required String title,
    required String content,
    required String confirmLabel,
  }) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title, style: textStyle.copyWith(fontWeight: bold, fontSize: 15)),
        content: Text(content, style: textStyle.copyWith(fontSize: 13)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text('Batal', style: textStyle.copyWith(color: kGreyColor)),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(
              confirmLabel,
              style: textStyle.copyWith(
                fontWeight: bold,
                color: Colors.red.shade700,
              ),
            ),
          ),
        ],
      ),
    );
    return confirmed == true;
  }

  Future<void> _revokeSingle(SessionModel item) async {
    if (item.id == null || item.isCurrent || _revokingId != null) return;
    final ok = await _confirmDialog(
      title: 'Putuskan Session',
      content: 'Putuskan session aktif untuk "${item.deviceName}"?',
      confirmLabel: 'Putuskan',
    );
    if (!ok || !mounted) return;

    setState(() {
      _revokingId = item.id;
    });

    final result = await _authService.revokeSession(item.id!);
    if (!mounted) return;

    setState(() {
      _revokingId = null;
    });

    if (result.exception != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result.message ?? 'Gagal memutuskan session.')),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Session "${item.deviceName}" berhasil diputuskan.')),
    );
    await _loadSessions();
  }

  Future<void> _revokeOthers() async {
    final otherCount = _sessions.where((s) => !s.isCurrent).length;
    if (_isRevokingOthers || otherCount == 0) return;

    final ok = await _confirmDialog(
      title: 'Putuskan Device Lain',
      content: 'Putuskan $otherCount session device lain? Device saat ini tetap login.',
      confirmLabel: 'Putuskan Semua',
    );
    if (!ok || !mounted) return;

    setState(() {
      _isRevokingOthers = true;
    });

    final result = await _authService.revokeOtherSessions();
    if (!mounted) return;

    setState(() {
      _isRevokingOthers = false;
    });

    if (result.exception != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result.message ?? 'Gagal memutuskan session device lain.')),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(result.message ?? 'Semua session device lain berhasil diputuskan.')),
    );
    await _loadSessions();
  }

  String _formatDate(String raw) {
    if (raw.trim().isEmpty) return '-';
    final parsed = DateTime.tryParse(raw);
    if (parsed == null) return raw;
    final local = parsed.toLocal();
    final mm = local.month.toString().padLeft(2, '0');
    final dd = local.day.toString().padLeft(2, '0');
    final hh = local.hour.toString().padLeft(2, '0');
    final min = local.minute.toString().padLeft(2, '0');
    return '${local.year}-$mm-$dd $hh:$min';
  }

  @override
  Widget build(BuildContext context) {
    final otherCount = _sessions.where((s) => !s.isCurrent).length;

    return Scaffold(
      backgroundColor: kWhiteColor,
      appBar: AppBar(
        backgroundColor: kWhiteColor,
        surfaceTintColor: kTransparentColor,
        elevation: 0,
        title: Text(
          'Manage Session',
          style: textStyle.copyWith(
            fontSize: 16,
            fontWeight: extraBold,
            color: kBlackColor,
          ),
        ),
        actions: [
          if (otherCount > 0)
            TextButton(
              onPressed: _isRevokingOthers ? null : _revokeOthers,
              child: Text(
                _isRevokingOthers ? 'Memutuskan...' : 'Putuskan Lain ($otherCount)',
                style: textStyle.copyWith(
                  fontSize: 12,
                  fontWeight: bold,
                  color: Colors.red.shade700,
                ),
              ),
            ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadSessions,
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _errorMessage != null
                ? ListView(
                    padding: const EdgeInsets.all(20),
                    children: [
                      Text(
                        _errorMessage!,
                        style: textStyle.copyWith(color: Colors.red.shade700),
                      ),
                    ],
                  )
                : _sessions.isEmpty
                    ? ListView(
                        padding: const EdgeInsets.all(20),
                        children: [
                          Text(
                            'Belum ada session aktif ditemukan.',
                            style: textStyle.copyWith(color: kGreyColor),
                          ),
                        ],
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: _sessions.length + 1,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          if (index == 0) {
                            return Text(
                              '${_sessions.length} device aktif saat ini. Tarik ke bawah untuk memuat ulang.',
                              style: textStyle.copyWith(
                                fontSize: 12,
                                color: kGreyColor,
                              ),
                            );
                          }

                          final item = _sessions[index - 1];
                          final isRevoking = _revokingId == item.id;

                          return Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: item.isCurrent
                                  ? Colors.green.shade50.withOpacity(0.45)
                                  : kWhiteColor,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                color: item.isCurrent
                                    ? Colors.green.shade200
                                    : kBorderColor,
                                width: 1,
                              ),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Wrap(
                                        spacing: 8,
                                        runSpacing: 4,
                                        crossAxisAlignment: WrapCrossAlignment.center,
                                        children: [
                                          Text(
                                            item.deviceName,
                                            style: textStyle.copyWith(
                                              fontSize: 14,
                                              fontWeight: bold,
                                              color: kBlackColor,
                                            ),
                                          ),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 6,
                                              vertical: 2,
                                            ),
                                            decoration: BoxDecoration(
                                              color: item.isCurrent
                                                  ? Colors.green.shade50
                                                  : Colors.grey.shade100,
                                              borderRadius: BorderRadius.circular(4),
                                              border: Border.all(
                                                color: item.isCurrent
                                                    ? Colors.green.shade300
                                                    : kBorderColor,
                                              ),
                                            ),
                                            child: Text(
                                              item.isCurrent ? 'Device saat ini' : 'Aktif',
                                              style: textStyle.copyWith(
                                                fontSize: 10,
                                                fontWeight: bold,
                                                color: item.isCurrent
                                                    ? Colors.green.shade800
                                                    : kBlackColor,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        'Terakhir aktif: ${_formatDate(item.lastUsedAt)}',
                                        style: textStyle.copyWith(
                                          fontSize: 11,
                                          color: kBlackColor,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        'Mulai login: ${_formatDate(item.createdAt)}',
                                        style: textStyle.copyWith(
                                          fontSize: 11,
                                          color: kGreyColor,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        'Access expires: ${_formatDate(item.accessExpiresAt)}',
                                        style: textStyle.copyWith(
                                          fontSize: 11,
                                          color: kGreyColor,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        'Refresh expires: ${_formatDate(item.expiresAt)}',
                                        style: textStyle.copyWith(
                                          fontSize: 11,
                                          color: kGreyColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                if (!item.isCurrent)
                                  TextButton(
                                    onPressed: isRevoking
                                        ? null
                                        : () => _revokeSingle(item),
                                    child: Text(
                                      isRevoking ? 'Memutuskan...' : 'Putuskan',
                                      style: textStyle.copyWith(
                                        fontSize: 12,
                                        fontWeight: bold,
                                        color: Colors.red.shade700,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          );
                        },
                      ),
      ),
    );
  }
}
