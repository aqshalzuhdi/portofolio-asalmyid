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
        _sessions = result.data!;
      } else {
        _errorMessage = result.message ?? 'Unable to load active sessions.';
      }
    });
  }

  Future<void> _revokeSingle(SessionModel item) async {
    if (item.id == null || _revokingId != null) return;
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
        SnackBar(content: Text(result.message ?? 'Unable to revoke session.')),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Device session revoked.')),
    );
    await _loadSessions();
  }

  Future<void> _revokeOthers() async {
    if (_isRevokingOthers) return;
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
        SnackBar(content: Text(result.message ?? 'Unable to revoke other sessions.')),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(result.message ?? 'All other sessions revoked.')),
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
    final hasOtherSessions = _sessions.any((s) => !s.isCurrent);

    return Scaffold(
      backgroundColor: kWhiteColor,
      appBar: AppBar(
        backgroundColor: kWhiteColor,
        surfaceTintColor: kTransparentColor,
        elevation: 0,
        title: Text(
          'Active Sessions',
          style: textStyle.copyWith(
            fontSize: 16,
            fontWeight: extraBold,
            color: kBlackColor,
          ),
        ),
        actions: [
          if (hasOtherSessions)
            TextButton(
              onPressed: _isRevokingOthers ? null : _revokeOthers,
              child: Text(
                _isRevokingOthers ? 'Revoking...' : 'Revoke Others',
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
                            'No active sessions found.',
                            style: textStyle.copyWith(color: kGreyColor),
                          ),
                        ],
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: _sessions.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final item = _sessions[index];
                          final isRevoking = _revokingId == item.id;

                          return Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: kWhiteColor,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: kBorderColor, width: 1),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Flexible(
                                            child: Text(
                                              item.deviceName,
                                              style: textStyle.copyWith(
                                                fontSize: 14,
                                                fontWeight: bold,
                                                color: kBlackColor,
                                              ),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                          const SizedBox(width: 8),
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
                                                    ? Colors.green.shade200
                                                    : kBorderColor,
                                              ),
                                            ),
                                            child: Text(
                                              item.isCurrent ? 'Current' : 'Active',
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
                                      isRevoking ? 'Revoking...' : 'Revoke',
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
