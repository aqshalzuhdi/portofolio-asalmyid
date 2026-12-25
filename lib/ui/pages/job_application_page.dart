part of 'page.dart';

class JobApplicationPage extends StatefulWidget {
  const JobApplicationPage({super.key});

  @override
  State<JobApplicationPage> createState() => _JobApplicationPageState();
}

class _JobApplicationPageState extends State<JobApplicationPage> {
  late ScrollController _scrollController;
  late TextEditingController _searchController;
  late FocusNode _searchFocusNode;
  Timer? _searchDebounce;
  bool _onlyTrashed = false;
  bool _isSearching = false;
  String _gateFilter = '';

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController()..addListener(_onScroll);
    _searchController = TextEditingController();
    _searchFocusNode = FocusNode();
    context.read<JobApplicationCubit>().fetch(search: '', onlyTrashed: false);
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _scrollController.dispose();
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 200) {
      context.read<JobApplicationCubit>().fetchNextPage();
    }
  }

  void _onSearchChanged(String value) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 400), () {
      if (!mounted) return;
      context.read<JobApplicationCubit>().fetch(
        search: value,
        onlyTrashed: Config.isDebug ? _onlyTrashed : false,
      );
    });
  }

  void _onSwitchTab(bool trashed) {
    if (!Config.isDebug || _onlyTrashed == trashed) return;
    setState(() => _onlyTrashed = trashed);
    context.read<JobApplicationCubit>().fetch(
      search: _searchController.text,
      gateStatus: _gateFilter,
      onlyTrashed: trashed,
    );
  }

  void _onSwitchGateFilter(String gateStatus) {
    if (_gateFilter == gateStatus) return;
    setState(() => _gateFilter = gateStatus);
    context.read<JobApplicationCubit>().fetch(
      search: _searchController.text,
      gateStatus: gateStatus,
      onlyTrashed: Config.isDebug ? _onlyTrashed : false,
    );
  }

  Future<void> _onRefresh() async {
    await context.read<JobApplicationCubit>().fetch(
      search: _searchController.text,
      gateStatus: _gateFilter,
      onlyTrashed: Config.isDebug ? _onlyTrashed : false,
    );
  }

  void _showFeedback(String message, {bool isError = false}) {
    if (!mounted) return;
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

  Future<void> _confirmAction({
    required String title,
    required String message,
    required String confirmLabel,
    required Color confirmColor,
    required Future<ApiReturnValueModel<bool>> Function() action,
  }) async {
    bool isSubmitting = false;
    final res = await showDialog<ApiReturnValueModel<bool>>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => PopScope(
          canPop: !isSubmitting,
          child: AlertDialog(
            backgroundColor: kWhiteColor,
            surfaceTintColor: kTransparentColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
              side: BorderSide(color: kBorderColor, width: 1),
            ),
            title: Text(
              title,
              style: textStyle.copyWith(
                fontSize: 16,
                fontWeight: bold,
                color: kBlackColor,
              ),
            ),
            content: Text(
              message,
              style: textStyle.copyWith(
                fontSize: 13,
                color: kGreyColor,
                height: 1.5,
              ),
            ),
            actions: [
              TextButton(
                onPressed: isSubmitting
                    ? null
                    : () => Navigator.pop(dialogContext, null),
                style: TextButton.styleFrom(
                  foregroundColor: kGreyColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                child: Text(
                  'Cancel',
                  style: textStyle.copyWith(fontSize: 13, fontWeight: semiBold),
                ),
              ),
              ElevatedButton(
                onPressed: isSubmitting
                    ? null
                    : () async {
                        setDialogState(() {
                          isSubmitting = true;
                        });
                        final result = await action();
                        if (dialogContext.mounted) {
                          Navigator.pop(dialogContext, result);
                        }
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: confirmColor,
                  disabledBackgroundColor: confirmColor.withValues(alpha: 0.7),
                  foregroundColor: kWhiteColor,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                child: isSubmitting
                    ? const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: kWhiteColor,
                        ),
                      )
                    : Text(
                        confirmLabel,
                        style: textStyle.copyWith(
                          fontSize: 13,
                          fontWeight: semiBold,
                          color: kWhiteColor,
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );

    if (res == null || !mounted) return;
    _showFeedback(
      res.message ??
          (res.status == true ? 'Action completed.' : 'Action failed.'),
      isError: res.status != true,
    );
  }

  Future<void> _openForm([JobApplicationModel? application]) async {
    final result = await Get.to<bool>(
      () => JobApplicationFormPage(jobApplication: application),
    );
    if (result == true && mounted) {
      _onRefresh();
    }
  }

  Future<void> _openDetail(JobApplicationModel application) async {
    if (application.id == null) return;
    await Get.to(
      () => JobApplicationActivityPage(jobApplicationId: application.id),
    );
    if (mounted) {
      _onRefresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    final showTrashTab = Config.isDebug;

    return InitialPage(
      onRefresh: _onRefresh,
      scrollController: _scrollController,
      title: _isSearching
          ? TextField(
              controller: _searchController,
              focusNode: _searchFocusNode,
              autofocus: true,
              onChanged: _onSearchChanged,
              onSubmitted: (value) {
                _searchDebounce?.cancel();
                context.read<JobApplicationCubit>().fetch(
                  search: value,
                  onlyTrashed: Config.isDebug ? _onlyTrashed : false,
                );
              },
              style: textStyle.copyWith(
                fontSize: 14,
                fontWeight: medium,
                color: kBlackColor,
              ),
              decoration: InputDecoration(
                hintText: 'Search position, company, or identity...',
                hintStyle: textStyle.copyWith(
                  fontSize: 14,
                  color: kTextMutedColor,
                ),
                border: InputBorder.none,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 8),
              ),
            )
          : AppBarLogoWidget(),
      appBarActions: [
        if (_isSearching)
          IconButton(
            icon: Icon(Icons.close, color: kBlackColor),
            onPressed: () {
              _searchDebounce?.cancel();
              final hadQuery = _searchController.text.trim().isNotEmpty;
              _searchController.clear();
              setState(() {
                _isSearching = false;
              });
              if (hadQuery) {
                context.read<JobApplicationCubit>().fetch(
                  search: '',
                  onlyTrashed: Config.isDebug ? _onlyTrashed : false,
                );
              }
            },
          )
        else
          IconButton(
            icon: Icon(Icons.search, color: kBlackColor, size: 26),
            onPressed: () {
              setState(() {
                _isSearching = true;
              });
              _searchFocusNode.requestFocus();
            },
          ),
      ],
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openForm(),
        backgroundColor: kDarkColor,
        foregroundColor: kWhiteColor,
        elevation: 0,
        shape: const CircleBorder(),
        child: const Icon(Icons.add),
      ),
      children: [
        if (showTrashTab) ...[_buildTrashTabs(), const SizedBox(height: 10)],
        _buildGateFilterBar(),
        const SizedBox(height: 12),
        BlocBuilder<JobApplicationCubit, JobApplicationState>(
          builder: (context, state) {
            if (state is JobApplicationInitial) {
              return _buildLoadingSkeleton();
            }

            if (state is JobApplicationFailed) {
              return ErrorCustomableWidget(
                payload: state.exception,
                onRefresh: _onRefresh,
              );
            }

            if (state is JobApplicationSuccess) {
              if (state.data.isEmpty) {
                return _buildEmptyState(isTrashed: state.onlyTrashed);
              }

              return Column(
                children: [
                  ...List.generate(state.data.length, (index) {
                    final application = state.data[index];
                    return Padding(
                      padding: EdgeInsets.only(
                        bottom: index == state.data.length - 1 ? 0 : 10,
                      ),
                      child: _JobApplicationCard(
                        application: application,
                        isTrashed: state.onlyTrashed && showTrashTab,
                        onTap: () => _openDetail(application),
                        onEdit: () => _openForm(application),
                        onDelete: () {
                          if (application.id == null) return;
                          _confirmAction(
                            title: 'Delete Job Application',
                            message:
                                'Move "${application.position ?? 'this application'}" to trash?',
                            confirmLabel: 'Delete',
                            confirmColor: kRedColor,
                            action: () => context
                                .read<JobApplicationCubit>()
                                .deleteJobApplication(application.id!),
                          );
                        },
                        onRestore: () {
                          if (application.id == null) return;
                          _confirmAction(
                            title: 'Restore Job Application',
                            message:
                                'Restore "${application.position ?? 'this application'}" back to active list?',
                            confirmLabel: 'Restore',
                            confirmColor: kSuccessColor,
                            action: () => context
                                .read<JobApplicationCubit>()
                                .restoreJobApplication(application.id!),
                          );
                        },
                        onForceDelete: () {
                          if (application.id == null) return;
                          _confirmAction(
                            title: 'Permanent Delete',
                            message:
                                'Permanently delete "${application.position ?? 'this application'}"? This action cannot be undone.',
                            confirmLabel: 'Force Delete',
                            confirmColor: kRedColor,
                            action: () => context
                                .read<JobApplicationCubit>()
                                .forceDeleteJobApplication(application.id!),
                          );
                        },
                        onMarkApplied: () {
                          if (application.id == null) return;
                          _confirmAction(
                            title: 'Mark as Applied',
                            message:
                                'Record activity status Applied (1) for "${application.position ?? 'this job'}"?',
                            confirmLabel: 'Mark as Applied',
                            confirmColor: kSuccessColor,
                            action: () => context
                                .read<JobApplicationCubit>()
                                .markGateStatus(
                                  application.id!,
                                  gateStatus: 'APPLIED',
                                ),
                          );
                        },
                        onSkipGate: () {
                          if (application.id == null) return;
                          _confirmAction(
                            title: 'Skip Job',
                            message:
                                'Record activity status Skipped Pre-Apply (17) for "${application.position ?? 'this job'}"?',
                            confirmLabel: 'Skip',
                            confirmColor: kGreyColor,
                            action: () => context
                                .read<JobApplicationCubit>()
                                .markGateStatus(
                                  application.id!,
                                  gateStatus: 'SKIPPED',
                                ),
                          );
                        },
                      ),
                    );
                  }),
                  if (state.isNextPage)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      child: SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: kDarkColor,
                        ),
                      ),
                    ),
                ],
              );
            }

            return const SizedBox.shrink();
          },
        ),
      ],
    );
  }

  Widget _buildGateFilterBar() {
    const options = <MapEntry<String, String>>[
      MapEntry('', 'All'),
      MapEntry('16', 'Discovered'),
      MapEntry('1', 'Applied'),
      MapEntry('17', 'Skipped'),
      MapEntry('2', 'Under Review'),
    ];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: options.map((entry) {
          final selected = _gateFilter == entry.key;
          return Padding(
            padding: const EdgeInsets.only(right: 6),
            child: InkWell(
              onTap: () => _onSwitchGateFilter(entry.key),
              borderRadius: BorderRadius.circular(6),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: selected ? kDarkColor : kWhiteColor,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: selected ? kDarkColor : kBorderColor,
                    width: 1,
                  ),
                ),
                child: Text(
                  entry.value,
                  style: textStyle.copyWith(
                    fontSize: 12,
                    fontWeight: semiBold,
                    color: selected ? kWhiteColor : kBlackColor,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildTrashTabs() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: kSurfaceMutedColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: kBorderColor, width: 1),
      ),
      child: Row(
        children: [
          Expanded(
            child: _SegmentTab(
              label: 'Active',
              selected: !_onlyTrashed,
              onTap: () => _onSwitchTab(false),
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: _SegmentTab(
              label: 'Trash',
              selected: _onlyTrashed,
              isDestructive: true,
              onTap: () => _onSwitchTab(true),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingSkeleton() {
    return Column(
      children: List.generate(4, (index) {
        return Padding(
          padding: EdgeInsets.only(bottom: index == 3 ? 0 : 10),
          child: Shimmer.fromColors(
            baseColor: kSurfaceMutedColor,
            highlightColor: kBorderColor,
            child: Container(
              height: 142,
              decoration: BoxDecoration(
                color: kWhiteColor,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: kBorderColor, width: 1),
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildEmptyState({required bool isTrashed}) {
    final hasSearch = _searchController.text.trim().isNotEmpty;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
      decoration: BoxDecoration(
        color: kWhiteColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: kBorderColor, width: 1),
      ),
      child: Column(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: kSurfaceMutedColor,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: kBorderColor, width: 1),
            ),
            child: Icon(
              isTrashed ? Icons.delete_outline : Icons.work_history_outlined,
              size: 20,
              color: kTextMutedColor,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            isTrashed
                ? 'Trash is empty'
                : (hasSearch
                      ? 'No matching applications'
                      : 'No job applications yet'),
            style: textStyle.copyWith(
              fontSize: 15,
              fontWeight: bold,
              color: kBlackColor,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            isTrashed
                ? 'Deleted job application records will appear here while debug mode is active.'
                : (hasSearch
                      ? 'Try adjusting your search keyword.'
                      : 'Track your submitted applications, pipeline stages, and recruiter activity.'),
            textAlign: TextAlign.center,
            style: textStyle.copyWith(
              fontSize: 12,
              color: kTextMutedColor,
              height: 1.5,
            ),
          ),
          if (!isTrashed && !hasSearch) ...[
            const SizedBox(height: 18),
            SizedBox(
              width: 210,
              child: ButtonWidget(
                text: 'Add Job Application',
                icon: Icons.add,
                iconLeading: true,
                height: 40,
                borderRadius: 8,
                color: kDarkColor,
                onPressed: () => _openForm(),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _JobApplicationCard extends StatelessWidget {
  final JobApplicationModel application;
  final bool isTrashed;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onRestore;
  final VoidCallback onForceDelete;
  final VoidCallback onMarkApplied;
  final VoidCallback onSkipGate;

  const _JobApplicationCard({
    required this.application,
    required this.isTrashed,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
    required this.onRestore,
    required this.onForceDelete,
    required this.onMarkApplied,
    required this.onSkipGate,
  });

  @override
  Widget build(BuildContext context) {
    final position = (application.position ?? '').trim();
    final companyName = (application.company?.name ?? '').trim();
    final companyLogo = (application.company?.logo ?? '').trim();
    final location = (application.location ?? '').trim();
    final jobType = (application.jobType ?? '').trim();
    final source = (application.source ?? '').trim();
    final applyIn = (application.applyIn ?? '').trim();
    final jobIdentity = (application.jobIdentity ?? '').trim();
    final salary = application.salary ?? 0;

    final resolvedCompany = companyName.isNotEmpty
        ? companyName
        : (application.companyId != null
              ? 'Company #${application.companyId}'
              : '');

    final channelParts = <String>[
      if (source.isNotEmpty) source,
      if (applyIn.isNotEmpty) applyIn,
    ];
    final channelLabel = channelParts.join(' • ');

    final viewerCount =
        application.jobApplicationActivities
            ?.where(
              (item) =>
                  item.status == JobApplicationStatus.portfolioReview.code,
            )
            .length ??
        0;

    final lastUpdate = Utils.formatDateTime(application.latestActivityDate);

    return Material(
      color: kWhiteColor,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: isTrashed ? null : onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: kBorderColor, width: 1),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: kSurfaceMutedColor,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: kBorderColor, width: 1),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: companyLogo.isNotEmpty
                        ? Image.network(
                            companyLogo,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => _buildFallbackIcon(),
                          )
                        : _buildFallbackIcon(),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                position.isNotEmpty
                                    ? position
                                    : 'Untitled Position',
                                style: textStyle.copyWith(
                                  fontSize: 15,
                                  fontWeight: bold,
                                  color: kBlackColor,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        if (resolvedCompany.isNotEmpty) ...[
                          const SizedBox(height: 3),
                          Text(
                            resolvedCompany,
                            style: textStyle.copyWith(
                              fontSize: 13,
                              fontWeight: semiBold,
                              color: kGreyColor,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  JobStatusWidget(
                    status: JobApplicationStatus.fromInt(
                      application.latestStatus,
                    ),
                  ),
                ],
              ),
              if (application.normalizedGateStatus.isNotEmpty) ...[
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    _JobApplicationTag(
                      icon: application.isPendingReview
                          ? Icons.pending_actions_outlined
                          : (application.isGateApplied
                                ? Icons.check_circle_outline
                                : Icons.block_outlined),
                      text: application.normalizedGateStatus.replaceAll('_', ' '),
                    ),
                    if ((application.gateScore ?? '').trim().isNotEmpty)
                      _JobApplicationTag(
                        icon: Icons.analytics_outlined,
                        text: 'Score: ${application.gateScore!.trim()}',
                      ),
                    if ((application.sourcePortalKey ?? '').trim().isNotEmpty)
                      _JobApplicationTag(
                        icon: Icons.public_outlined,
                        text: application.sourcePortalKey!.trim(),
                      ),
                    if (application.hasSafeApplyUrl)
                      InkWell(
                        onTap: () => UrlLauncherHelper.openUrl(
                          context,
                          application.sourceApplyUrl!.trim(),
                        ),
                        borderRadius: BorderRadius.circular(4),
                        child: const _JobApplicationTag(
                          icon: Icons.open_in_new,
                          text: 'Apply Link',
                        ),
                      ),
                  ],
                ),
              ],
              if (jobIdentity.isNotEmpty ||
                  location.isNotEmpty ||
                  jobType.isNotEmpty ||
                  salary > 0 ||
                  channelLabel.isNotEmpty) ...[
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    if (jobIdentity.isNotEmpty)
                      _JobApplicationTag(icon: Icons.tag, text: jobIdentity),
                    if (jobType.isNotEmpty)
                      _JobApplicationTag(
                        icon: Icons.business_center_outlined,
                        text: jobType,
                      ),
                    if (salary > 0)
                      _JobApplicationTag(
                        icon: Icons.payments_outlined,
                        text: salary.toIdr(isCompact: true),
                      ),
                    if (location.isNotEmpty)
                      _JobApplicationTag(
                        icon: Icons.location_on_outlined,
                        text: location,
                      ),
                    if (channelLabel.isNotEmpty)
                      _JobApplicationTag(
                        icon: Icons.send_outlined,
                        text: channelLabel,
                      ),
                  ],
                ),
              ],
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.visibility_outlined,
                        size: 13,
                        color: kTextMutedColor,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '$viewerCount views',
                        style: textStyle.copyWith(
                          fontSize: 11,
                          fontWeight: medium,
                          color: kTextMutedColor,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Icon(
                        Icons.schedule_outlined,
                        size: 13,
                        color: kTextMutedColor,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        lastUpdate,
                        style: textStyle.copyWith(
                          fontSize: 11,
                          fontWeight: medium,
                          color: kTextMutedColor,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Divider(height: 1, thickness: 1, color: kSurfaceMutedColor),
              const SizedBox(height: 10),
              if (!isTrashed && application.isPendingReview) ...[
                Row(
                  children: [
                    Expanded(
                      child: _CardActionButton(
                        label: 'Mark as Applied',
                        icon: Icons.check_outlined,
                        textColor: kSuccessColor,
                        borderColor: kSuccessColor.withValues(alpha: 0.35),
                        backgroundColor: kSuccessColor.withValues(alpha: 0.08),
                        onTap: onMarkApplied,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _CardActionButton(
                        label: 'Skip',
                        icon: Icons.close_outlined,
                        textColor: kGreyColor,
                        borderColor: kBorderColor,
                        backgroundColor: kSurfaceMutedColor,
                        onTap: onSkipGate,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
              ],
              Row(
                children: isTrashed
                    ? [
                        Expanded(
                          child: _CardActionButton(
                            label: 'Restore',
                            icon: Icons.restore_outlined,
                            textColor: kSuccessColor,
                            borderColor: kSuccessColor.withValues(alpha: 0.3),
                            backgroundColor: kSuccessColor.withValues(
                              alpha: 0.08,
                            ),
                            onTap: onRestore,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _CardActionButton(
                            label: 'Force Delete',
                            icon: Icons.delete_forever_outlined,
                            textColor: kRedColor,
                            borderColor: kRedColor.withValues(alpha: 0.25),
                            backgroundColor: kRedColor.withValues(alpha: 0.07),
                            onTap: onForceDelete,
                          ),
                        ),
                      ]
                    : [
                        Expanded(
                          child: _CardActionButton(
                            label: 'Edit',
                            icon: Icons.edit_outlined,
                            textColor: kBlackColor,
                            borderColor: kBorderColor,
                            backgroundColor: kWhiteColor,
                            onTap: onEdit,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _CardActionButton(
                            label: 'Delete',
                            icon: Icons.delete_outline,
                            textColor: kRedColor,
                            borderColor: kRedColor.withValues(alpha: 0.25),
                            backgroundColor: kRedColor.withValues(alpha: 0.07),
                            onTap: onDelete,
                          ),
                        ),
                      ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFallbackIcon() {
    return Center(
      child: Icon(Icons.business_outlined, size: 20, color: kDarkColor),
    );
  }
}

class _JobApplicationTag extends StatelessWidget {
  final IconData icon;
  final String text;

  const _JobApplicationTag({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: kSurfaceMutedColor,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: kBorderColor, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: kTextMutedColor),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textStyle.copyWith(
                fontSize: 11,
                fontWeight: semiBold,
                color: kDarkColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
