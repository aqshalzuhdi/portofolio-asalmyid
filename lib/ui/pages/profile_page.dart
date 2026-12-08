part of 'page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late ScrollController _scrollController;
  bool _isScrolled = false;
  bool _isLoggingOut = false;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController()..addListener(_onScroll);
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final shouldShowTitle = _scrollController.offset > 60;
    if (shouldShowTitle != _isScrolled) {
      setState(() => _isScrolled = shouldShowTitle);
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _refreshData() async {
    context.read<DashboardOverviewCubit>().fetch();
  }

  Future<void> _confirmAndLogout() async {
    if (_isLoggingOut) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: kWhiteColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: Color(0xFFE4E4E7), width: 1),
        ),
        title: Text(
          'Logout',
          style: textStyle.copyWith(
            fontSize: 16,
            fontWeight: extraBold,
            color: kBlackColor,
          ),
        ),
        content: Text(
          'End your current session on this device?',
          style: textStyle.copyWith(
            fontSize: 13,
            height: 1.4,
            color: kDarkColor,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(
              'Cancel',
              style: textStyle.copyWith(
                fontSize: 13,
                fontWeight: semiBold,
                color: kGreyColor,
              ),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(
              'Logout',
              style: textStyle.copyWith(
                fontSize: 13,
                fontWeight: bold,
                color: kRedColor,
              ),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() => _isLoggingOut = true);
    try {
      await PushNotificationService.instance.revokeDeviceToken();
      await AuthService().logout();
      await Session.clearSession();
      if (!mounted) return;
      Get.offAll(() => const LoginPage());
    } finally {
      if (mounted) {
        setState(() => _isLoggingOut = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    const techStacks = ['Laravel', 'Flutter', 'MySQL'];

    return FutureBuilder(
      future: Session.getUser(),
      builder: (context, snapshot) {
        final sessionName = (snapshot.data?.name ?? '').trim();
        final displayName = sessionName.isNotEmpty
            ? sessionName
            : 'Muhammad Aqshal Falasifah Zuhdi';

        return InitialPage(
          onRefresh: _refreshData,
          scrollController: _scrollController,
          title: AppBarLogoWidget(
            alternativeText: _isScrolled ? displayName : null,
          ),
          children: [
            _buildProfileHeaderCard(displayName, techStacks),
            const SizedBox(height: 24),
            _buildOverviewSummaryBar(),
            const SizedBox(height: 24),
            _buildSectionHeader(
              icon: Icons.school_outlined,
              title: 'Education',
            ),
            const SizedBox(height: 10),
            _buildEducationCard(),
            const SizedBox(height: 24),
            _buildSectionHeader(icon: Icons.tune_rounded, title: 'Account'),
            const SizedBox(height: 10),
            _buildAccountMenuCard(),
            const SizedBox(height: 28),
            // _buildLogoutButton(),
            ButtonWidget(
              text: 'Logout',
              loadingText: 'Signing out...',
              icon: Icons.logout_rounded,
              iconLeading: true,
              height: 42,
              fontSize: 13,
              color: const Color(0xFFFEF2F2),
              textColor: kRedColor,
              borderColor: const Color(0xFFFECACA),
              isLoading: _isLoggingOut,
              onPressed: _confirmAndLogout,
            ),
            const SizedBox(height: 16),
          ],
        );
      },
    );
  }

  Widget _buildProfileHeaderCard(String displayName, List<String> techStacks) {
    return Column(
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: 96,
              height: 96,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFFFAFAFA),
                border: Border.all(color: const Color(0xFFE4E4E7), width: 1),
              ),
              child: ClipOval(
                child: Image.network(
                  'https://asal.my.id/_nuxt/my-avatar.xOFCNaZO.png',
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      color: const Color(0xFFF4F4F5),
                      alignment: Alignment.center,
                      child: Icon(
                        Icons.person_outline_rounded,
                        size: 42,
                        color: kGreyColor,
                      ),
                    );
                  },
                ),
              ),
            ),
            Positioned(
              right: -2,
              bottom: -2,
              child: Material(
                color: kBlackColor,
                shape: const CircleBorder(),
                child: InkWell(
                  onTap: () => Get.to(() => UserPage()),
                  customBorder: const CircleBorder(),
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: kWhiteColor, width: 2),
                    ),
                    child: Icon(
                      Icons.edit_outlined,
                      size: 14,
                      color: kWhiteColor,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          displayName,
          textAlign: TextAlign.center,
          style: textStyle.copyWith(
            fontSize: 17,
            fontWeight: extraBold,
            color: kBlackColor,
            letterSpacing: -0.2,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Software Engineer',
          textAlign: TextAlign.center,
          style: textStyle.copyWith(
            fontSize: 13,
            fontWeight: medium,
            color: kGreyColor,
          ),
        ),
        const SizedBox(height: 14),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 6,
          runSpacing: 6,
          children: techStacks.map((tech) {
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFF4F4F5),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: const Color(0xFFE4E4E7), width: 1),
              ),
              child: Text(
                tech,
                style: textStyle.copyWith(
                  fontSize: 11,
                  fontWeight: semiBold,
                  color: kDarkColor,
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildOverviewSummaryBar() {
    return BlocBuilder<DashboardOverviewCubit, DashboardOverviewState>(
      builder: (context, state) {
        final isLoading = state is DashboardOverviewInitial;
        final totalApply = (state is DashboardOverviewSuccess)
            ? state.data.totalApplications.toString()
            : '0';
        final totalViews = (state is DashboardOverviewSuccess)
            ? state.data.totalCvViews.toString()
            : '0';
        final uniqueVisitors = (state is DashboardOverviewSuccess)
            ? state.data.uniqueVisitors.toString()
            : '0';

        return Container(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
          decoration: BoxDecoration(
            color: kWhiteColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE4E4E7), width: 1),
          ),
          child: Row(
            children: [
              _ProfileMetricItem(
                label: 'Applications',
                value: totalApply,
                isLoading: isLoading,
              ),
              Container(width: 1, height: 28, color: const Color(0xFFE4E4E7)),
              _ProfileMetricItem(
                label: 'CV Views',
                value: totalViews,
                isLoading: isLoading,
              ),
              Container(width: 1, height: 28, color: const Color(0xFFE4E4E7)),
              _ProfileMetricItem(
                label: 'Visitors',
                value: uniqueVisitors,
                isLoading: isLoading,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSectionHeader({required IconData icon, required String title}) {
    return Row(
      children: [
        Icon(icon, size: 16, color: kBlackColor),
        const SizedBox(width: 8),
        Text(
          title,
          style: textStyle.copyWith(
            fontSize: 14,
            fontWeight: extraBold,
            color: kBlackColor,
            letterSpacing: 0.2,
          ),
        ),
      ],
    );
  }

  Widget _buildEducationCard() {
    return Material(
      color: kWhiteColor,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: () => Get.to(() => EducationPage()),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE4E4E7), width: 1),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: const Color(0xFFF4F4F5),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFE4E4E7), width: 1),
                ),
                child: Icon(
                  Icons.school_outlined,
                  size: 20,
                  color: kBlackColor,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Politeknik Elektronika Negeri Surabaya',
                      style: textStyle.copyWith(
                        fontSize: 13,
                        fontWeight: bold,
                        color: kBlackColor,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Teknik Elektronika · 2020 – 2024',
                      style: textStyle.copyWith(
                        fontSize: 12,
                        fontWeight: regular,
                        color: kGreyColor,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFAFAFA),
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(
                          color: const Color(0xFFE4E4E7),
                          width: 1,
                        ),
                      ),
                      child: Text(
                        'GPA 3.47 / 4.00',
                        style: textStyle.copyWith(
                          fontSize: 10,
                          fontWeight: bold,
                          color: kBlackColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(Icons.chevron_right_rounded, size: 20, color: kGreyColor),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAccountMenuCard() {
    return Container(
      decoration: BoxDecoration(
        color: kWhiteColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE4E4E7), width: 1),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          _AccountMenuTile(
            icon: Icons.lock_outline_rounded,
            title: 'Change Password & Account',
            subtitle: 'Manage user credentials and profile data',
            onTap: () => Get.to(() => UserPage()),
          ),
          const Divider(height: 1, thickness: 1, color: Color(0xFFE4E4E7)),
          _AccountMenuTile(
            icon: Icons.notifications_none_rounded,
            title: 'Notification Center',
            subtitle: 'Review HR views and delivery status',
            onTap: () => Get.to(() => const NotificationPage()),
          ),
        ],
      ),
    );
  }
}

class _ProfileMetricItem extends StatelessWidget {
  final String label;
  final String value;
  final bool isLoading;

  const _ProfileMetricItem({
    required this.label,
    required this.value,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isLoading)
            Shimmer.fromColors(
              baseColor: Colors.grey.shade300,
              highlightColor: Colors.grey.shade100,
              child: Container(
                width: 32,
                height: 18,
                decoration: BoxDecoration(
                  color: kWhiteColor,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            )
          else
            Text(
              value,
              style: textStyle.copyWith(
                fontSize: 16,
                fontWeight: extraBold,
                color: kBlackColor,
              ),
            ),
          const SizedBox(height: 2),
          Text(
            label,
            style: textStyle.copyWith(
              fontSize: 11,
              fontWeight: medium,
              color: kGreyColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _AccountMenuTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _AccountMenuTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: kWhiteColor,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: const Color(0xFFF4F4F5),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFE4E4E7), width: 1),
                ),
                child: Icon(icon, size: 18, color: kBlackColor),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: textStyle.copyWith(
                        fontSize: 13,
                        fontWeight: bold,
                        color: kBlackColor,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: textStyle.copyWith(
                        fontSize: 11,
                        fontWeight: regular,
                        color: kGreyColor,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(Icons.chevron_right_rounded, size: 20, color: kGreyColor),
            ],
          ),
        ),
      ),
    );
  }
}
