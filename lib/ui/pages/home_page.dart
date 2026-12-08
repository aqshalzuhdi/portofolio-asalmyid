part of 'page.dart';

class HomePage extends StatefulWidget {
  final Function(int) onNavigate;
  const HomePage({super.key, required this.onNavigate});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with WidgetsBindingObserver {
  late ScrollController _scrollController;
  bool _isScrolled = false;
  VoidCallback? _previousForegroundCallback;
  int _foregroundSyncGeneration = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _registerForegroundNotificationListener();
    _initialize();

    _scrollController = ScrollController();

    _scrollController.addListener(() {
      if (_scrollController.offset > 60 && !_isScrolled) {
        setState(() => _isScrolled = true);
      } else if (_scrollController.offset <= 60 && _isScrolled) {
        setState(() => _isScrolled = false);
      }
    });
  }

  void _registerForegroundNotificationListener() {
    _previousForegroundCallback =
        PushNotificationService.instance.onForegroundNotificationReceived;
    PushNotificationService.instance.onForegroundNotificationReceived = () {
      _previousForegroundCallback?.call();
      _syncNotificationBadgeWithRetry();
    };
  }

  void _syncNotificationBadgeWithRetry() {
    if (!mounted) return;
    final generation = ++_foregroundSyncGeneration;
    final notifCubit = context.read<NotificationCubit>();
    notifCubit.fetchUnreadCount();

    Future.delayed(const Duration(seconds: 2), () {
      if (!mounted || generation != _foregroundSyncGeneration) return;
      notifCubit.fetchUnreadCount();
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      _syncNotificationBadgeWithRetry();
    }
  }

  Future<void> _initialize() async {
    context.read<DashboardOverviewCubit>().fetch();
    context.read<DashboardLatestActivityCubit>().fetch();
    context.read<NotificationCubit>().fetchUnreadCount();

    bool isAuthenticated = await Session.isAuthenticated();
    await PushNotificationService.instance.syncDeviceToken();
    if (!mounted) return;

    context.read<NotificationCubit>().fetchUnreadCount();
    PushNotificationService.instance.handleInitialMessage();

    Utils.log(('isAuthenticated: ') + isAuthenticated.toString());

    if (!isAuthenticated) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Session expired, please login again.',
            style: textStyle.copyWith(color: kWhiteColor),
          ),
          backgroundColor: Colors.redAccent,
        ),
      );

      Get.off(() => LoginPage());
      return;
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    PushNotificationService.instance.onForegroundNotificationReceived =
        _previousForegroundCallback;
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _refreshData() async {
    await _initialize();
  }

  int _resolveEffectiveUnreadCount(
    BuildContext context,
    NotificationState notifState,
  ) {
    int unreadCount = context.read<NotificationCubit>().badgeCount;
    if (notifState is NotificationSuccess) {
      unreadCount = notifState.badgeCount;
    }
    return unreadCount;
  }

  @override
  Widget build(BuildContext context) {
    final List menuItemData = [
      {
        'label': 'Experience',
        'icon': Icons.timeline,
        'iconColor': const Color(0xFF0F7A3D),
        'bgColor': const Color(0xFF8DF0B5),
      },
      {
        'label': 'Company',
        'icon': Icons.business,
        'iconColor': const Color(0xFF2C329A),
        'bgColor': const Color(0xFFDEE5F8),
      },
      {
        'label': 'Skill',
        'icon': Icons.bolt,
        'iconColor': const Color(0xFF0D6775),
        'bgColor': const Color(0xFFB4F0FF),
      },
      {
        'label': 'Education',
        'icon': Icons.school_outlined,
        'iconColor': const Color(0xFF2C197C),
        'bgColor': const Color(0xFFBDBDFF),
      },
      {
        'label': 'User',
        'icon': Icons.badge_outlined,
        'iconColor': const Color(0xFFA31A13),
        'bgColor': const Color(0xFFFFDDD7),
      },
    ];

    return InitialPage(
      onRefresh: _refreshData,
      scrollController: _scrollController,
      title: FutureBuilder(
        future: Session.getUser(),
        builder: (context, snapshot) {
          var name = '';

          if (snapshot.connectionState == ConnectionState.waiting) {
            name = '';
          } else if (snapshot.hasError) {
            name = '';
            Utils.log('user: Error; ${snapshot.error}');
          } else if (!snapshot.hasData || snapshot.data == null) {
            name = '';
            Utils.log('user: data not available');
          } else {
            name = snapshot.data?.name ?? '';
          }

          return AppBarLogoWidget(
            alternativeText: _isScrolled ? Utils.getGreeting(name: name) : null,
          );
        },
      ),
      appBarActions: [
        BlocBuilder<NotificationCubit, NotificationState>(
          builder: (context, notifState) {
            final unreadCount = _resolveEffectiveUnreadCount(
              context,
              notifState,
            );

            return Stack(
              alignment: Alignment.center,
              children: [
                IconButton(
                  icon: Icon(
                    Icons.notifications_none_rounded,
                    color: kBlackColor,
                    size: 28,
                  ),
                  onPressed: () async {
                    final notifCubit = context.read<NotificationCubit>();
                    await Get.to(() => const NotificationPage());
                    if (mounted) {
                      notifCubit.fetchUnreadCount();
                    }
                  },
                ),
                if (unreadCount > 0)
                  Positioned(
                    top: 8,
                    right: (unreadCount > 9) ? 4 : 6,
                    child: IgnorePointer(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 1.5,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.redAccent,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.white, width: 1.5),
                        ),
                        child: Text(
                          (unreadCount > 9) ? '9+' : unreadCount.toString(),
                          style: textStyle.copyWith(
                            fontSize: 9,
                            fontWeight: bold,
                            color: kWhiteColor,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
      stickyHeaderHeight: MediaQuery.of(context).size.height / 5,
      stickyHeader: Container(
        margin: const EdgeInsets.symmetric(horizontal: 24),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        alignment: Alignment.centerLeft,
        decoration: BoxDecoration(
          color: kWhiteColor,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: kBlackColor.withValues(alpha: 0.03),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FutureBuilder(
              future: Session.getUser(),
              builder: (context, snapshot) {
                var name = '';

                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Shimmer.fromColors(
                    baseColor: Colors.grey.shade300,
                    highlightColor: Colors.grey.shade100,
                    child: Container(
                      height: 20,
                      decoration: BoxDecoration(
                        color: kWhiteColor,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                  );
                } else if (snapshot.hasError) {
                  name = '';
                  Utils.log('user: Error; ${snapshot.error}');
                } else if (!snapshot.hasData || snapshot.data == null) {
                  name = '';
                  Utils.log('user: data not available');
                } else {
                  name = snapshot.data?.name ?? '';
                }

                return Text(
                  Utils.getGreeting(name: name),
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: kBlackColor,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                );
              },
            ),
            const SizedBox(height: 8),
            Text(
              'Engagement Monitoring',
              style: TextStyle(
                fontSize: 12,
                color: kPrimaryColor,
                fontWeight: regular,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 6),
            BlocBuilder<DashboardOverviewCubit, DashboardOverviewState>(
              builder: (context, state) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _HrEngagementCard(
                      icon: Icons.trending_up,
                      title: 'Total Views',
                      subTitle: 'All-time visits',
                      value: (state is DashboardOverviewSuccess)
                          ? state.data.totalCvViews.toString()
                          : '0',
                      isLoading: state is DashboardOverviewInitial,
                    ),
                    const SizedBox(width: 4),
                    _HrEngagementCard(
                      icon: Icons.visibility,
                      title: 'Unique Visitor',
                      subTitle: 'Based on IP Address',
                      value: (state is DashboardOverviewSuccess)
                          ? state.data.uniqueVisitors.toString()
                          : '0',
                      isLoading: state is DashboardOverviewInitial,
                    ),
                    const SizedBox(width: 4),
                    _HrEngagementCard(
                      icon: Icons.date_range,
                      title: 'Last Visit',
                      subTitle: 'Most recent CV visit',
                      value: (state is DashboardOverviewSuccess)
                          ? Utils.formatDateTime(state.data.lastCvAccess)
                          : '-',
                      isLoading: state is DashboardOverviewInitial,
                      valueScaleDown: true,
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: kWhiteColor,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: kBlackColor.withValues(alpha: 0.03),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Menu',
                    style: textStyle.copyWith(
                      fontSize: 14,
                      fontWeight: black,
                      color: kBlackColor,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
              GridView.builder(
                shrinkWrap: true,
                itemCount: menuItemData.length,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 5,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 16,
                  childAspectRatio: 0.75,
                ),
                itemBuilder: (context, index) {
                  final item = menuItemData[index];
                  return _MenuItemWidget(
                    label: item['label'],
                    icon: item['icon'],
                    iconColor: item['iconColor'],
                    bgColor: item['bgColor'],
                    onTap: () {
                      if (index == 0) {
                        Get.to(ExperiencePage());
                      } else if (index == 1) {
                        Get.to(CompanyPage());
                      } else if (index == 2) {
                        Get.to(SkillPage());
                      } else if (index == 3) {
                        Get.to(EducationPage());
                      } else if (index == 4) {
                        Get.to(UserPage());
                      }
                    },
                  );
                },
              ),
            ],
          ),
        ),
        const _JobApplicationOverviewWidget(),
        _LatestActivityWidget(
          onTap: () {
            widget.onNavigate(2);
          },
        ),
      ],
    );
  }
}

class _HrEngagementCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subTitle;
  final String value;
  final bool isLoading;
  final bool valueScaleDown;

  const _HrEngagementCard({
    required this.icon,
    required this.title,
    required this.subTitle,
    required this.value,
    this.isLoading = false,
    this.valueScaleDown = false,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Icon(icon, size: 14),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  title,
                  style: textStyle.copyWith(fontSize: 14),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 24,
            child: Align(
              alignment: Alignment.centerLeft,
              child: (!isLoading)
                  ? (valueScaleDown)
                        ? FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              value,
                              style: textStyle.copyWith(
                                fontSize: 18,
                                fontWeight: extraBold,
                              ),
                            ),
                          )
                        : Text(
                            value,
                            style: textStyle.copyWith(
                              fontSize: 18,
                              fontWeight: extraBold,
                            ),
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                          )
                  : Shimmer.fromColors(
                      baseColor: Colors.grey.shade300,
                      highlightColor: Colors.grey.shade100,
                      child: Container(
                        height: 16,
                        decoration: BoxDecoration(
                          color: kWhiteColor,
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            subTitle,
            style: textStyle.copyWith(fontSize: 10, color: kGreyColor),
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
          ),
        ],
      ),
    );
  }
}

class _MenuItemWidget extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color iconColor;
  final Color bgColor;
  final VoidCallback onTap;

  const _MenuItemWidget({
    required this.label,
    required this.icon,
    required this.iconColor,
    required this.bgColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Expanded(
            child: AspectRatio(
              aspectRatio: 1,
              child: Container(
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(icon, color: iconColor, size: 28),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textStyle.copyWith(
              fontSize: 12,
              fontWeight: semiBold,
              color: kBlackColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _JobApplicationOverviewWidget extends StatelessWidget {
  const _JobApplicationOverviewWidget();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DashboardOverviewCubit, DashboardOverviewState>(
      builder: (context, state) {
        return Container(
          padding: const EdgeInsets.only(top: 24),
          child: Column(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 4,
                    height: 18,
                    decoration: BoxDecoration(
                      color: kBlackColor,
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Job Application Overview',
                    style: textStyle.copyWith(
                      fontWeight: extraBold,
                      fontSize: 14,
                      letterSpacing: 0.4,
                    ),
                  ),
                ],
              ),
              GridView(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 1.2,
                ),
                children: [
                  _OverviewCard(
                    title: 'Total Apply',
                    value: (state is DashboardOverviewSuccess)
                        ? state.data.totalApplications.toString()
                        : '0',
                    icon: Icons.folder_shared,
                    iconColor: JobStatusHelper
                        .properties[JobApplicationStatus.applied]!
                        .primary,
                    iconBgColor: JobStatusHelper
                        .properties[JobApplicationStatus.applied]!
                        .text
                        .withValues(alpha: 0.1),
                    isLoading: state is DashboardOverviewInitial,
                  ),
                  _OverviewCard(
                    title: 'Interview',
                    value: (state is DashboardOverviewSuccess)
                        ? Utils.toStringSafe(
                            state.data.applicationStatus!.interview,
                          ).toString()
                        : '0',
                    icon: Icons.video_camera_front,
                    iconColor: JobStatusHelper
                        .properties[JobApplicationStatus.interviewHr]!
                        .primary,
                    iconBgColor: JobStatusHelper
                        .properties[JobApplicationStatus.interviewHr]!
                        .text
                        .withValues(alpha: 0.1),
                    isLoading: state is DashboardOverviewInitial,
                  ),
                  _OverviewCard(
                    title: 'Screening',
                    value: (state is DashboardOverviewSuccess)
                        ? Utils.toStringSafe(
                            state.data.applicationStatus!.screening,
                          ).toString()
                        : '0',
                    icon: Icons.search,
                    iconColor: JobStatusHelper
                        .properties[JobApplicationStatus.shortlisted]!
                        .primary,
                    iconBgColor: JobStatusHelper
                        .properties[JobApplicationStatus.shortlisted]!
                        .text
                        .withValues(alpha: 0.1),
                    isLoading: state is DashboardOverviewInitial,
                  ),
                  _OverviewCard(
                    title: 'Rejected',
                    value: (state is DashboardOverviewSuccess)
                        ? state.data.applicationStatus!.rejected.toString()
                        : '0',
                    icon: Icons.close,
                    iconColor: JobStatusHelper
                        .properties[JobApplicationStatus.rejected]!
                        .primary,
                    iconBgColor: JobStatusHelper
                        .properties[JobApplicationStatus.rejected]!
                        .text
                        .withValues(alpha: 0.1),
                    isLoading: state is DashboardOverviewInitial,
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _OverviewCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final String value;
  final Color iconColor;
  final Color iconBgColor;
  final bool isLoading;

  const _OverviewCard({
    required this.title,
    required this.icon,
    required this.value,
    required this.iconColor,
    required this.iconBgColor,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return (isLoading)
        ? Shimmer.fromColors(
            baseColor: Colors.grey.shade300,
            highlightColor: Colors.grey.shade100,
            child: Container(
              decoration: BoxDecoration(
                color: kWhiteColor,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: kBlackColor.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -5),
                  ),
                ],
              ),
            ),
          )
        : Container(
            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 16),
            decoration: BoxDecoration(
              color: kWhiteColor,
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: kBlackColor.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, -5),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Flexible(
                      child: Text(
                        title,
                        style: textStyle.copyWith(
                          fontSize: 14,
                          fontWeight: medium,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(24),
                        color: iconBgColor,
                      ),
                      child: Icon(icon, color: iconColor, size: 16),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  value,
                  style: textStyle.copyWith(
                    fontSize: 42,
                    fontWeight: extraBold,
                    color: kBlackColor,
                    height: 1.1,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          );
  }
}

class _LatestActivityWidget extends StatelessWidget {
  final VoidCallback onTap;
  const _LatestActivityWidget({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<
      DashboardLatestActivityCubit,
      DashboardLatestActivityState
    >(
      builder: (context, state) {
        return Container(
          padding: const EdgeInsets.only(top: 24),
          child: Column(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 4,
                    height: 18,
                    decoration: BoxDecoration(
                      color: kBlackColor,
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Latest Activities',
                    style: textStyle.copyWith(
                      fontWeight: extraBold,
                      fontSize: 14,
                      letterSpacing: 0.4,
                    ),
                  ),
                  const Spacer(),
                  InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: onTap,
                    child: Padding(
                      padding: EdgeInsets.all(4),
                      child: Text(
                        'Show All',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: bold,
                          color: Color(0xFF3B2A99),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 150,
                child: GridView(
                  shrinkWrap: true,
                  scrollDirection: Axis.horizontal,
                  clipBehavior: Clip.none,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 1,
                    mainAxisSpacing: 16,
                    childAspectRatio: 0.5,
                  ),
                  children: (state is DashboardLatestActivitySuccess)
                      ? state.data
                            .map(
                              (e) => _LatestActivityCard(
                                position: e.jobApplication?.position ?? '',
                                companyLogoUrl:
                                    e.jobApplication?.company?.logo ?? '',
                                companyName:
                                    e.jobApplication?.company?.name ?? '',
                                salary: e.jobApplication?.salary ?? 0,
                                activityDate: Utils.formatDateTime(
                                  e.activityDate,
                                ),
                                status: Utils.toIntSafe(e.status) ?? 0,
                                onTap: () {
                                  Get.to(
                                    JobApplicationActivityPage(
                                      jobApplicationId: Utils.toIntSafe(
                                        e.jobApplication?.id,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            )
                            .toList()
                      : List.generate(
                          5,
                          (index) => const _LatestActivityCard(
                            position: '',
                            companyName: '',
                            companyLogoUrl: '',
                            activityDate: '',
                            status: 0,
                            isLoading: true,
                          ),
                        ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _LatestActivityCard extends StatelessWidget {
  final String position;
  final String companyLogoUrl;
  final String companyName;
  final int? salary;
  final String activityDate;
  final int status;
  final VoidCallback? onTap;
  final bool isLoading;

  const _LatestActivityCard({
    required this.position,
    required this.companyLogoUrl,
    required this.companyName,
    this.salary,
    required this.activityDate,
    required this.status,
    this.onTap,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return (isLoading)
        ? Shimmer.fromColors(
            baseColor: Colors.grey.shade300,
            highlightColor: Colors.grey.shade100,
            child: Container(
              decoration: BoxDecoration(
                color: kWhiteColor,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: kBlackColor.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -5),
                  ),
                ],
              ),
            ),
          )
        : GestureDetector(
            onTap: onTap,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: kWhiteColor,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: kBlackColor.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -5),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: kBlackColor.withValues(alpha: 0.05),
                              blurRadius: 10,
                              offset: const Offset(0, -5),
                            ),
                          ],
                        ),
                        child: ClipOval(
                          child: Image.network(
                            companyLogoUrl,
                            width: 32,
                            height: 32,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                width: 32,
                                height: 32,
                                color: kGreyColor.withValues(alpha: 0.1),
                                child: Icon(
                                  Icons.business,
                                  size: 16,
                                  color: kGreyColor,
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Flexible(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              position,
                              style: textStyle.copyWith(
                                fontSize: 14,
                                fontWeight: bold,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              companyName,
                              style: textStyle.copyWith(
                                fontSize: 12,
                                fontWeight: medium,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  Text(
                    activityDate,
                    style: textStyle.copyWith(fontSize: 12, fontWeight: medium),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      spacing: 8,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        JobStatusWidget(
                          status: JobApplicationStatus.fromInt(status),
                        ),
                        if ((salary ?? 0) > 0)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            decoration: BoxDecoration(
                              color: kDarkColor.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(24),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.payments,
                                  size: 10,
                                  color: kDarkColor,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  Utils.toIntSafe(salary)?.toIdr() ?? '',
                                  style: textStyle.copyWith(
                                    fontSize: 10,
                                    fontWeight: semiBold,
                                    color: kDarkColor,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
  }
}