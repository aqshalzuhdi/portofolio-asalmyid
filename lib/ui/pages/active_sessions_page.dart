part of 'page.dart';

class ActiveSessionsPage extends StatefulWidget {
  const ActiveSessionsPage({super.key});

  @override
  State<ActiveSessionsPage> createState() => _ActiveSessionsPageState();
}

class _ActiveSessionsPageState extends State<ActiveSessionsPage> {
  final AuthService _authService = AuthService();
  List<SessionModel> _sessions = [];
  String _accountName = '';
  String _accountDetail = '';
  bool _isLoading = true;
  bool _isRevokingOthers = false;
  int? _revokingId;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadAccountAndSessions();
  }

  Future<void> _loadAccountAndSessions() async {
    await _loadCurrentAccount();
    await _loadSessions();
  }

  Future<void> _loadCurrentAccount() async {
    final user = await Session.getUser();
    if (!mounted || user == null) return;

    final name = (user['name'] ?? '').toString().trim();
    final username = (user['username'] ?? '').toString().trim();
    final email = (user['email'] ?? '').toString().trim();

    String primary = name.isNotEmpty
        ? name
        : (username.isNotEmpty ? username : (email.isNotEmpty ? email : 'Akun aktif'));
    String detail = '';
    if (email.isNotEmpty && email != primary) {
      detail = email;
    } else if (username.isNotEmpty && username != primary) {
      detail = '@$username';
    }

    setState(() {
      _accountName = primary;
      _accountDetail = detail;
    });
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
        backgroundColor: kWhiteColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        title: Text(
          title,
          style: textStyle.copyWith(
            fontWeight: bold,
            fontSize: 15,
            color: kBlackColor,
          ),
        ),
        content: Text(
          content,
          style: textStyle.copyWith(
            fontSize: 13,
            color: kGreyColor,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(
              'Batal',
              style: textStyle.copyWith(color: kTextMutedColor),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(
              confirmLabel,
              style: textStyle.copyWith(
                fontWeight: bold,
                color: kRedColor,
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
      title: 'Putuskan Akses',
      content: 'Perangkat "${item.deviceName}" akan dikeluarkan dari akun ini.',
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
        SnackBar(content: Text(result.message ?? 'Gagal memutuskan akses perangkat.')),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Akses perangkat "${item.deviceName}" berhasil diputuskan.')),
    );
    await _loadSessions();
  }

  Future<void> _revokeOthers() async {
    final otherCount = _sessions.where((s) => !s.isCurrent).length;
    if (_isRevokingOthers || otherCount == 0) return;

    final ok = await _confirmDialog(
      title: 'Putuskan Semua Perangkat Lain',
      content: '$otherCount perangkat lain akan dikeluarkan. Device saat ini tetap login.',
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
        SnackBar(content: Text(result.message ?? 'Gagal memutuskan akses perangkat lain.')),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(result.message ?? 'Semua perangkat lain berhasil dikeluarkan.')),
    );
    await _loadSessions();
  }

  String _formatDate(String raw) {
    if (raw.trim().isEmpty) return '-';
    final parsed = DateTime.tryParse(raw);
    if (parsed == null) return raw;
    final local = parsed.toLocal();
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
    ];
    final monthLabel = months[local.month - 1];
    final dd = local.day.toString().padLeft(2, '0');
    final hh = local.hour.toString().padLeft(2, '0');
    final min = local.minute.toString().padLeft(2, '0');
    return '$dd $monthLabel ${local.year}, $hh:$min';
  }

  IconData _deviceIcon(String deviceName) {
    final lower = deviceName.toLowerCase();
    if (lower.contains('ipad') || lower.contains('tablet')) {
      return Icons.tablet_mac_rounded;
    }
    if (lower.contains('android') ||
        lower.contains('ios') ||
        lower.contains('iphone') ||
        lower.contains('mobile') ||
        lower.contains('phone') ||
        lower.contains('flutter') ||
        lower.contains('samsung') ||
        lower.contains('pixel')) {
      return Icons.smartphone_rounded;
    }
    if (lower.contains('web') ||
        lower.contains('chrome') ||
        lower.contains('firefox') ||
        lower.contains('safari') ||
        lower.contains('edge') ||
        lower.contains('browser')) {
      return Icons.language_rounded;
    }
    if (lower.contains('postman') ||
        lower.contains('api') ||
        lower.contains('insomnia') ||
        lower.contains('curl')) {
      return Icons.api_rounded;
    }
    if (lower.contains('mac') ||
        lower.contains('windows') ||
        lower.contains('linux') ||
        lower.contains('desktop') ||
        lower.contains('laptop')) {
      return Icons.laptop_mac_rounded;
    }
    return Icons.devices_rounded;
  }

  String _deviceCategory(String deviceName) {
    final lower = deviceName.toLowerCase();
    if (lower.contains('ipad') || lower.contains('tablet')) {
      return 'Tablet';
    }
    if (lower.contains('android') ||
        lower.contains('ios') ||
        lower.contains('iphone') ||
        lower.contains('mobile') ||
        lower.contains('phone') ||
        lower.contains('flutter') ||
        lower.contains('samsung') ||
        lower.contains('pixel')) {
      return 'Aplikasi Mobile';
    }
    if (lower.contains('web') ||
        lower.contains('chrome') ||
        lower.contains('firefox') ||
        lower.contains('safari') ||
        lower.contains('edge') ||
        lower.contains('browser')) {
      return 'Browser Web';
    }
    if (lower.contains('postman') ||
        lower.contains('api') ||
        lower.contains('insomnia') ||
        lower.contains('curl')) {
      return 'API Client';
    }
    return 'Perangkat Terhubung';
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
    String? subValue,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 1),
          child: Icon(icon, size: 16, color: kTextMutedColor),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: textStyle.copyWith(
                  fontSize: 11,
                  color: kTextMutedColor,
                ),
              ),
              const SizedBox(height: 1),
              Text(
                value,
                style: textStyle.copyWith(
                  fontSize: 13,
                  fontWeight: semiBold,
                  color: kBlackColor,
                ),
              ),
              if (subValue != null && subValue.isNotEmpty)
                Text(
                  subValue,
                  style: textStyle.copyWith(
                    fontSize: 11,
                    color: kTextMutedColor,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDeviceCard(SessionModel item) {
    final isRevoking = _revokingId == item.id;
    final loginAsName = _accountName.isNotEmpty ? _accountName : 'Akun aktif';
    final loginDateText = _formatDate(item.createdAt);
    final hasLastUsed = item.lastUsedAt.trim().isNotEmpty;

    return Container(
      decoration: BoxDecoration(
        color: kWhiteColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: item.isCurrent ? kSuccessColor.withOpacity(0.45) : kBorderColor,
          width: 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (item.isCurrent) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: kSuccessColor.withOpacity(0.10),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: kSuccessColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Device saat ini',
                          style: textStyle.copyWith(
                            fontSize: 11,
                            fontWeight: bold,
                            color: kSuccessColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: kSurfaceMutedColor,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: kBorderColor, width: 1),
                      ),
                      child: Icon(
                        _deviceIcon(item.deviceName),
                        size: 21,
                        color: kBlackColor,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.deviceName,
                            style: textStyle.copyWith(
                              fontSize: 15,
                              fontWeight: extraBold,
                              color: kBlackColor,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _deviceCategory(item.deviceName),
                            style: textStyle.copyWith(
                              fontSize: 12,
                              color: kTextMutedColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Divider(height: 1, thickness: 1, color: kBorderColor),
                const SizedBox(height: 14),
                _buildInfoRow(
                  icon: Icons.person_outline_rounded,
                  label: 'Login sebagai',
                  value: loginAsName,
                  subValue: _accountDetail,
                ),
                const SizedBox(height: 10),
                _buildInfoRow(
                  icon: Icons.calendar_today_outlined,
                  label: 'Tanggal login',
                  value: loginDateText,
                ),
                if (hasLastUsed) ...[
                  const SizedBox(height: 10),
                  _buildInfoRow(
                    icon: Icons.schedule_rounded,
                    label: 'Terakhir aktif',
                    value: _formatDate(item.lastUsedAt),
                  ),
                ],
              ],
            ),
          ),
          Divider(height: 1, thickness: 1, color: kBorderColor),
          if (item.isCurrent)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 16),
              child: Center(
                child: Text(
                  'Sedang digunakan pada perangkat ini',
                  style: textStyle.copyWith(
                    fontSize: 12,
                    color: kTextMutedColor,
                  ),
                ),
              ),
            )
          else
            InkWell(
              onTap: isRevoking ? null : () => _revokeSingle(item),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                child: Center(
                  child: isRevoking
                      ? SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: kRedColor,
                          ),
                        )
                      : Text(
                          'Putuskan Akses',
                          style: textStyle.copyWith(
                            fontSize: 13,
                            fontWeight: bold,
                            color: kRedColor,
                          ),
                        ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final otherCount = _sessions.where((s) => !s.isCurrent).length;

    return Scaffold(
      backgroundColor: kBgSurfaceColor,
      appBar: AppBar(
        backgroundColor: kWhiteColor,
        surfaceTintColor: kTransparentColor,
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: kBorderColor),
        ),
        title: Text(
          'Manage Session',
          style: textStyle.copyWith(
            fontSize: 16,
            fontWeight: extraBold,
            color: kBlackColor,
          ),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: _loadAccountAndSessions,
        color: kBlackColor,
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _errorMessage != null
                ? ListView(
                    padding: const EdgeInsets.all(20),
                    children: [
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: kWhiteColor,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: kBorderColor, width: 1),
                        ),
                        child: Text(
                          _errorMessage!,
                          style: textStyle.copyWith(
                            fontSize: 13,
                            color: kRedColor,
                          ),
                        ),
                      ),
                    ],
                  )
                : _sessions.isEmpty
                    ? ListView(
                        padding: const EdgeInsets.all(20),
                        children: [
                          Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: kWhiteColor,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: kBorderColor, width: 1),
                            ),
                            child: Text(
                              'Belum ada perangkat aktif yang terhubung.',
                              style: textStyle.copyWith(
                                fontSize: 13,
                                color: kTextMutedColor,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ],
                      )
                    : ListView(
                        padding: const EdgeInsets.fromLTRB(16, 18, 16, 28),
                        children: [
                          Text(
                            'Kelola Akses & Perangkat',
                            style: textStyle.copyWith(
                              fontSize: 18,
                              fontWeight: extraBold,
                              color: kBlackColor,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${_sessions.length} perangkat aktif saat ini. Tarik ke bawah untuk memperbarui daftar.',
                            style: textStyle.copyWith(
                              fontSize: 12,
                              color: kTextMutedColor,
                            ),
                          ),
                          const SizedBox(height: 16),
                          ..._sessions.map(
                            (item) => Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: _buildDeviceCard(item),
                            ),
                          ),
                          if (otherCount > 0) ...[
                            const SizedBox(height: 6),
                            SizedBox(
                              width: double.infinity,
                              height: 44,
                              child: OutlinedButton(
                                onPressed: _isRevokingOthers ? null : _revokeOthers,
                                style: OutlinedButton.styleFrom(
                                  backgroundColor: kWhiteColor,
                                  side: BorderSide(color: kRedColor.withOpacity(0.5), width: 1),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                ),
                                child: Text(
                                  _isRevokingOthers
                                      ? 'Memutuskan...'
                                      : 'Putuskan Semua Perangkat Lain ($otherCount)',
                                  style: textStyle.copyWith(
                                    fontSize: 13,
                                    fontWeight: bold,
                                    color: kRedColor,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
      ),
    );
  }
}
