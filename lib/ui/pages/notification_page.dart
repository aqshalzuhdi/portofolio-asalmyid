part of 'page.dart';

class NotificationPage extends StatefulWidget {
  const NotificationPage({super.key});

  @override
  State<NotificationPage> createState() => _NotificationPageState();
}

class _NotificationPageState extends State<NotificationPage>
    with WidgetsBindingObserver {
  late ScrollController _scrollController;
  String _selectedFilter = 'all';
  VoidCallback? _previousForegroundCallback;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _scrollController = ScrollController()..addListener(_onScroll);
    context.read<NotificationCubit>().fetch(filter: _selectedFilter);

    _previousForegroundCallback =
        PushNotificationService.instance.onForegroundNotificationReceived;
    PushNotificationService.instance.onForegroundNotificationReceived = () {
      _previousForegroundCallback?.call();
      if (mounted) {
        context.read<NotificationCubit>().silentRefresh();
      }
    };
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      context.read<NotificationCubit>().silentRefresh();
    }
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.position.pixels;
    if (currentScroll >= (maxScroll - 160)) {
      context.read<NotificationCubit>().fetchNextPage();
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

  Future<void> _onRefresh() async {
    await context.read<NotificationCubit>().fetch(filter: _selectedFilter);
  }

  void _changeFilter(String filter) {
    if (_selectedFilter == filter) return;
    setState(() => _selectedFilter = filter);
    context.read<NotificationCubit>().fetch(filter: filter);
  }

  bool _isPendingStatus(String? status) {
    return (status ?? 'pending').trim().toLowerCase() == 'pending';
  }

  bool _isSentStatus(String? status) {
    return (status ?? '').trim().toLowerCase() == 'sent';
  }

  bool _isFailedStatus(String? status) {
    return (status ?? '').trim().toLowerCase() == 'failed';
  }

  List<NotificationModel> _filterVisibleNotifications(
    List<NotificationModel> items,
  ) {
    if (_selectedFilter == 'unread') {
      return items
          .where((item) => !item.isRead && _isSentStatus(item.deliveryStatus))
          .toList();
    }
    if (_selectedFilter == 'failed') {
      return items
          .where((item) => _isFailedStatus(item.deliveryStatus))
          .toList();
    }
    return items
        .where((item) => !_isPendingStatus(item.deliveryStatus))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<NotificationCubit, NotificationState>(
      builder: (context, state) {
        final cubit = context.read<NotificationCubit>();
        int unreadCount = cubit.unreadCount;
        int failedCount = cubit.failedCount;
        List<NotificationModel> visibleNotifications = const [];

        if (state is NotificationSuccess) {
          unreadCount = state.unreadCount;
          failedCount = state.failedCount;
          visibleNotifications = _filterVisibleNotifications(state.data);
        }

        return InitialPage(
          state: state,
          onRefresh: _onRefresh,
          scrollController: _scrollController,
          centerTitle: true,
          title: Text(
            'Notifications',
            style: textStyle.copyWith(
              fontSize: 16,
              fontWeight: bold,
              color: kBlackColor,
            ),
          ),
          appBarActions: [
            if (unreadCount > 0)
              IconButton(
                tooltip: 'Mark all as read',
                icon: Icon(
                  Icons.done_all_rounded,
                  color: kBlackColor,
                  size: 20,
                ),
                onPressed: () async {
                  final messenger = ScaffoldMessenger.of(context);
                  final syncFuture = cubit.markAllAsRead();
                  messenger.showSnackBar(
                    SnackBar(
                      content: Text(
                        'All notifications marked as read.',
                        style: textStyle.copyWith(color: kWhiteColor),
                      ),
                      backgroundColor: kBlackColor,
                    ),
                  );
                  final ok = await syncFuture;
                  if (!ok && mounted) {
                    messenger.showSnackBar(
                      SnackBar(
                        content: Text(
                          'Failed to sync read status.',
                          style: textStyle.copyWith(color: kWhiteColor),
                        ),
                        backgroundColor: kRedColor,
                      ),
                    );
                  }
                },
              ),
          ],
          children: [
            _buildFilterBar(unreadCount, failedCount),
            const SizedBox(height: 16),
            if (state is NotificationInitial)
              ...List.generate(
                5,
                (_) => const Padding(
                  padding: EdgeInsets.only(bottom: 10),
                  child: _LoadingCardWidget(),
                ),
              )
            else if (state is NotificationSuccess) ...[
              if (visibleNotifications.isEmpty)
                _buildEmptyState()
              else
                ...visibleNotifications.map(
                  (item) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _NotificationItemCard(
                      item: item,
                      onTap: () {
                        if (item.id != null && !item.isRead) {
                          context.read<NotificationCubit>().markAsRead(
                            item.id!,
                          );
                        }
                        if (item.jobApplicationId != null &&
                            item.jobApplicationId! > 0) {
                          Get.to(
                            () => JobApplicationActivityPage(
                              jobApplicationId: item.jobApplicationId,
                            ),
                          );
                        }
                      },
                      onRetry:
                          (item.id != null &&
                              _isFailedStatus(item.deliveryStatus))
                          ? () {
                              final messenger = ScaffoldMessenger.of(context);
                              cubit.retryNotification(
                                item.id!,
                                onError: (message) {
                                  if (!mounted) return;
                                  messenger
                                    ..hideCurrentSnackBar()
                                    ..showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          message,
                                          style: textStyle.copyWith(
                                            color: kWhiteColor,
                                          ),
                                        ),
                                        backgroundColor: kRedColor,
                                      ),
                                    );
                                },
                              );
                              messenger
                                ..hideCurrentSnackBar()
                                ..showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      'Notification queued for retry.',
                                      style: textStyle.copyWith(
                                        color: kWhiteColor,
                                      ),
                                    ),
                                    backgroundColor: kBlackColor,
                                  ),
                                );
                            }
                          : null,
                      onDismissed: item.id != null
                          ? () => context
                                .read<NotificationCubit>()
                                .deleteNotification(item.id!)
                          : null,
                    ),
                  ),
                ),
              if (state.isNextPage)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Center(
                    child: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: kBlackColor,
                      ),
                    ),
                  ),
                ),
            ],
          ],
        );
      },
    );
  }

  Widget _buildFilterBar(int unreadCount, int failedCount) {
    final filters = [
      {'key': 'all', 'label': 'All'},
      {
        'key': 'unread',
        'label': unreadCount > 0 ? 'Unread ($unreadCount)' : 'Unread',
      },
      {
        'key': 'failed',
        'label': failedCount > 0 ? 'Failed ($failedCount)' : 'Failed',
      },
    ];

    return Row(
      children: filters.map((f) {
        final key = f['key']!;
        final isSelected = _selectedFilter == key;
        return Padding(
          padding: const EdgeInsets.only(right: 8),
          child: InkWell(
            onTap: () => _changeFilter(key),
            borderRadius: BorderRadius.circular(6),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: isSelected ? kBlackColor : kWhiteColor,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: isSelected ? kBlackColor : const Color(0xFFE4E4E7),
                  width: 1,
                ),
              ),
              child: Text(
                f['label']!,
                style: textStyle.copyWith(
                  fontSize: 12,
                  fontWeight: isSelected ? bold : medium,
                  color: isSelected ? kWhiteColor : kDarkColor,
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
      decoration: BoxDecoration(
        color: kWhiteColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE4E4E7), width: 1),
      ),
      child: Column(
        children: [
          Text(
            'No notifications yet',
            style: textStyle.copyWith(
              fontSize: 14,
              fontWeight: bold,
              color: kBlackColor,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Visitor and HR views on your portfolio or CV links will appear here.',
            textAlign: TextAlign.center,
            style: textStyle.copyWith(
              fontSize: 12,
              height: 1.4,
              color: kGreyColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _NotificationItemCard extends StatelessWidget {
  final NotificationModel item;
  final VoidCallback onTap;
  final VoidCallback? onRetry;
  final VoidCallback? onDismissed;

  const _NotificationItemCard({
    required this.item,
    required this.onTap,
    this.onRetry,
    this.onDismissed,
  });

  // Color _statusTextColor(String? status) {
  //   switch ((status ?? '').toLowerCase()) {
  //     case 'sent':
  //       return kBlackColor;
  //     case 'failed':
  //       return kRedColor;
  //     case 'processing':
  //     case 'pending':
  //     default:
  //       return kDarkColor;
  //   }
  // }

  // Color _statusBorderColor(String? status) {
  //   switch ((status ?? '').toLowerCase()) {
  //     case 'failed':
  //       return kRedColor.withValues(alpha: 0.4);
  //     case 'sent':
  //     case 'processing':
  //     case 'pending':
  //     default:
  //       return const Color(0xFFE4E4E7);
  //   }
  // }

  @override
  Widget build(BuildContext context) {
    // final statusText = (item.deliveryStatus ?? 'pending').toUpperCase();
    // final statusTextColor = _statusTextColor(item.deliveryStatus);
    // final statusBorderColor = _statusBorderColor(item.deliveryStatus);

    final card = InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: kWhiteColor,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: item.isRead ? const Color(0xFFE4E4E7) : kBlackColor,
            width: 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (!item.isRead) ...[
                  Container(
                    margin: const EdgeInsets.only(top: 5, right: 8),
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: kPrimaryColor,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.title ?? 'Notification',
                        style: textStyle.copyWith(
                          fontSize: 13,
                          fontWeight: item.isRead ? semiBold : extraBold,
                          color: kBlackColor,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.body ?? '',
                        style: textStyle.copyWith(
                          fontSize: 12,
                          height: 1.4,
                          color: kDarkColor,
                        ),
                      ),
                    ],
                  ),
                ),
                // const SizedBox(width: 8),
                // Container(
                //   padding: const EdgeInsets.symmetric(
                //     horizontal: 7,
                //     vertical: 3,
                //   ),
                //   decoration: BoxDecoration(
                //     color: const Color(0xFFFAFAFA),
                //     borderRadius: BorderRadius.circular(4),
                //     border: Border.all(color: statusBorderColor, width: 1),
                //   ),
                //   child: Text(
                //     statusText,
                //     style: textStyle.copyWith(
                //       fontSize: 9,
                //       fontWeight: bold,
                //       color: statusTextColor,
                //     ),
                //   ),
                // ),
              ],
            ),
            if ((item.lastError ?? '').trim().isNotEmpty) ...[
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: kRedColor.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: kRedColor.withValues(alpha: 0.3),
                    width: 1,
                  ),
                ),
                child: Text(
                  item.lastError!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: textStyle.copyWith(fontSize: 10, color: kRedColor),
                ),
              ),
            ],
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  Utils.formatDateTime(item.createdAt, withDay: true),
                  style: textStyle.copyWith(fontSize: 10, color: kGreyColor),
                ),
                Row(
                  children: [
                    if (item.jobIdentity != null &&
                        item.jobIdentity!.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF4F4F5),
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(
                            color: const Color(0xFFE4E4E7),
                            width: 1,
                          ),
                        ),
                        child: Text(
                          '#${item.jobIdentity}',
                          style: textStyle.copyWith(
                            fontSize: 10,
                            fontWeight: bold,
                            color: kBlackColor,
                          ),
                        ),
                      ),
                    if (onRetry != null) ...[
                      const SizedBox(width: 8),
                      InkWell(
                        onTap: onRetry,
                        borderRadius: BorderRadius.circular(6),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: kPrimaryColor,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            'Retry',
                            style: textStyle.copyWith(
                              fontSize: 10,
                              fontWeight: bold,
                              color: kWhiteColor,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );

    if (onDismissed == null) return card;

    return Dismissible(
      key: ValueKey('notif_${item.id}'),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDismissed!(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: kRedColor,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(Icons.delete_outline_rounded, color: kWhiteColor, size: 20),
      ),
      child: card,
    );
  }
}