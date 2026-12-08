part of 'page.dart';

class AnalyticsPage extends StatefulWidget {
  const AnalyticsPage({super.key});

  @override
  State<AnalyticsPage> createState() => _AnalyticsPageState();
}

class _AnalyticsPageState extends State<AnalyticsPage> {
  late ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _initialize();
  }

  void _initialize() {
    context.read<AnalyticsCubit>().fetch();
  }

  Future<void> _refreshData() async {
    await context.read<AnalyticsCubit>().fetch();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AnalyticsCubit, AnalyticsState>(
      builder: (context, state) {
        final totalApplications = (state is AnalyticsSuccess)
            ? (state.data.summary?.totalApplications ?? 0)
            : 0;

        return InitialPage(
          state: state,
          onRefresh: _refreshData,
          scrollController: _scrollController,
          title: AppBarLogoWidget(),
          children: (state is AnalyticsSuccess)
              ? [
                  _AnalyticsKpiGrid(
                    summary:
                        state.data.summary ?? const AnalyticsSummaryModel(),
                    applicationsBreakdown:
                        state.data.applicationsBreakdown ??
                        const AnalyticsApplicationsBreakdownModel(),
                  ),
                  const SizedBox(height: 16),
                  _ApplicationFunnelCard(
                    totalApplications: totalApplications,
                    summary:
                        state.data.summary ?? const AnalyticsSummaryModel(),
                    funnel: state.data.funnel ?? const AnalyticsFunnelModel(),
                    applicationsBreakdown:
                        state.data.applicationsBreakdown ??
                        const AnalyticsApplicationsBreakdownModel(),
                  ),
                  const SizedBox(height: 16),
                  _ApplicationsBreakdownCard(
                    funnel: state.data.funnel ?? const AnalyticsFunnelModel(),
                    breakdown:
                        state.data.applicationsBreakdown ??
                        const AnalyticsApplicationsBreakdownModel(),
                  ),
                  const SizedBox(height: 16),
                  _ChannelEffectivenessCard(
                    effectiveness:
                        state.data.channelEffectiveness ??
                        const AnalyticsChannelEffectivenessModel(),
                  ),
                  const SizedBox(height: 16),
                  _IndustryDistributionCard(
                    distribution:
                        state.data.industryDistribution ??
                        const AnalyticsIndustryDistributionModel(),
                  ),
                  const SizedBox(height: 16),
                  _LocationDistributionCard(
                    distribution:
                        state.data.locationDistribution ??
                        const AnalyticsLocationDistributionModel(),
                  ),
                  const SizedBox(height: 16),
                  _TopReAppliedCompaniesCard(
                    repeat:
                        state.data.repeatApplications ??
                        const AnalyticsRepeatApplicationsModel(),
                  ),
                ]
              : const [_AnalyticsLoadingView()],
        );
      },
    );
  }
}

class _SectionCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const _SectionCard({
    required this.child,
    this.padding = const EdgeInsets.all(16),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: kWhiteColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: kGreyLightColor, width: 1),
      ),
      child: child,
    );
  }
}

class _SectionCardHeader extends StatelessWidget {
  final String title;
  final String trailingLabel;

  const _SectionCardHeader({required this.title, required this.trailingLabel});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            title,
            style: blackTextStyle.copyWith(fontSize: 14, fontWeight: extraBold),
          ),
        ),
        if (trailingLabel.isNotEmpty) ...[
          const SizedBox(width: 8),
          Text(
            trailingLabel.toUpperCase(),
            style: textStyle.copyWith(
              fontSize: 10,
              fontWeight: semiBold,
              letterSpacing: 0.8,
              color: kGreyColor,
            ),
          ),
        ],
      ],
    );
  }
}

class _ExpandableListToggle extends StatelessWidget {
  final bool isExpanded;
  final String collapsedLabel;
  final String expandedLabel;
  final VoidCallback onTap;

  const _ExpandableListToggle({
    required this.isExpanded,
    required this.collapsedLabel,
    required this.expandedLabel,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(4),
      child: Padding(
        padding: const EdgeInsets.only(top: 10, bottom: 2),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              isExpanded ? expandedLabel : collapsedLabel,
              style: textStyle.copyWith(
                fontSize: 11,
                fontWeight: semiBold,
                color: kGreyColor,
              ),
            ),
            const SizedBox(width: 4),
            Icon(
              isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
              size: 16,
              color: kGreyColor,
            ),
          ],
        ),
      ),
    );
  }
}

class _AnalyticsKpiGrid extends StatelessWidget {
  final AnalyticsSummaryModel summary;
  final AnalyticsApplicationsBreakdownModel applicationsBreakdown;

  const _AnalyticsKpiGrid({
    required this.summary,
    required this.applicationsBreakdown,
  });

  @override
  Widget build(BuildContext context) {
    final totalApplications = summary.totalApplications ?? 0;
    final responseRate =
        summary.responseRate ?? const AnalyticsResponseRateModel();
    final interviewPassRate =
        summary.interviewPassRate ?? const AnalyticsInterviewPassRateModel();
    final totalRejected = applicationsBreakdown.totalRejected ?? 0;

    final responsePercent = responseRate.percentage ?? 0;
    final interviewPercent = interviewPassRate.percentage ?? 0;
    final rejectionPercent = totalApplications > 0
        ? (totalRejected / totalApplications) * 100
        : 0.0;

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _KpiMetricCard(
                title: 'TOTAL APPLIED',
                value: '$totalApplications',
                subtitle: totalApplications > 0
                    ? '100.0% pipeline'
                    : '0.0% pipeline',
                icon: Icons.send_outlined,
                isAlert: false,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _KpiMetricCard(
                title: 'RESPONSE RATE',
                value: '${_formatFixedPercent(responsePercent)}%',
                subtitle:
                    '${responseRate.respondedCount ?? 0} of ${responseRate.totalCount ?? 0} replied',
                icon: Icons.people_outline,
                isAlert: false,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _KpiMetricCard(
                title: 'REJECTION RATE',
                value: '${_formatFixedPercent(rejectionPercent)}%',
                subtitle: '$totalRejected rejected',
                icon: Icons.cancel_outlined,
                isAlert: true,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _KpiMetricCard(
                title: 'INTERVIEW PASS',
                value: '${_formatFixedPercent(interviewPercent)}%',
                subtitle:
                    '${interviewPassRate.passedCount ?? 0}/${interviewPassRate.interviewedCount ?? 0} passed',
                icon: Icons.access_time,
                isAlert: false,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _KpiMetricCard extends StatelessWidget {
  final String title;
  final String value;
  final String subtitle;
  final IconData icon;
  final bool isAlert;

  const _KpiMetricCard({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.isAlert,
  });

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textStyle.copyWith(
                    fontSize: 9.5,
                    fontWeight: bold,
                    letterSpacing: 0.7,
                    color: kGreyColor,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Icon(icon, size: 16, color: isAlert ? kRedColor : kGreyColor),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textStyle.copyWith(
              fontSize: 26,
              fontWeight: extraBold,
              height: 1.1,
              color: isAlert ? kRedColor : kBlackColor,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textStyle.copyWith(
              fontSize: 10.5,
              fontWeight: regular,
              color: kGreyColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _ApplicationFunnelCard extends StatelessWidget {
  final int totalApplications;
  final AnalyticsSummaryModel summary;
  final AnalyticsFunnelModel funnel;
  final AnalyticsApplicationsBreakdownModel applicationsBreakdown;

  const _ApplicationFunnelCard({
    required this.totalApplications,
    required this.summary,
    required this.funnel,
    required this.applicationsBreakdown,
  });

  @override
  Widget build(BuildContext context) {
    final stages = funnel.stages ?? const <AnalyticsFunnelStageModel>[];
    final dropOff = funnel.dropOff ?? const AnalyticsFunnelDropOffModel();
    // final topStage = dropOff.topStage ?? const AnalyticsDropOffTopStageModel();
    final rejectedBreakdown =
        dropOff.rejectedBreakdown ?? const AnalyticsRejectedBreakdownModel();
    final ghostedAndExpired =
        funnel.ghostedAndExpired ?? const AnalyticsGhostedExpiredModel();
    final noResponse = summary.noResponse ?? const AnalyticsNoResponseModel();
    final breakdown =
        noResponse.breakdown ?? const AnalyticsNoResponseBreakdownModel();

    final talentPoolCount = breakdown.talentPool ?? 0;

    return _SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SectionCardHeader(
            title: 'Application Funnel',
            trailingLabel: '',
          ),
          const SizedBox(height: 16),
          ...List.generate(stages.length, (index) {
            final stage = stages[index];
            final isLast = index == stages.length - 1;
            final percentage = stage.percentageOfTotal ?? 0;
            final ratio = (percentage / 100).clamp(0.0, 1.0);
            final isMaxDropOff = false; // DISABLED MAX DROP-OFF
            // (topStage.key != null &&
            //     topStage.key!.isNotEmpty &&
            //     topStage.key == stage.key) ||
            // (topStage.label != null &&
            //     topStage.label!.isNotEmpty &&
            //     topStage.label == stage.label);

            final barColor = isLast && index > 0 ? kRedColor : kBlackColor;

            final rowContent = Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Flexible(
                            child: Text(
                              stage.label ?? '',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: blackTextStyle.copyWith(
                                fontSize: 12,
                                fontWeight: semiBold,
                              ),
                            ),
                          ),
                          if (isMaxDropOff == true) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: kRedColor.withValues(alpha: 0.06),
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(
                                  color: kRedColor.withValues(alpha: 0.35),
                                  width: 1,
                                ),
                              ),
                              child: Text(
                                'MAX DROP-OFF',
                                style: textStyle.copyWith(
                                  fontSize: 8.5,
                                  fontWeight: extraBold,
                                  letterSpacing: 0.4,
                                  color: kRedColor,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    RichText(
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: '${stage.count ?? 0} ',
                            style: blackTextStyle.copyWith(
                              fontSize: 11.5,
                              fontWeight: extraBold,
                            ),
                          ),
                          TextSpan(
                            text: '(${_formatFixedPercent(percentage)}%)',
                            style: textStyle.copyWith(
                              fontSize: 11,
                              fontWeight: regular,
                              color: kGreyColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Container(
                  height: 5,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: kGreyLightColor.withValues(alpha: 0.6),
                    borderRadius: BorderRadius.circular(3),
                  ),
                  child: FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: ratio,
                    child: Container(
                      decoration: BoxDecoration(
                        color: barColor,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
                ),
              ],
            );

            return Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 14),
              child: isMaxDropOff == true
                  ? Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: kGreyLightColor.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: kGreyLightColor, width: 1),
                      ),
                      child: rowContent,
                    )
                  : rowContent,
            );
          }),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            decoration: BoxDecoration(
              color: kGreyLightColor.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: kGreyLightColor, width: 1),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _InlineStatCell(
                        label: 'Applied:',
                        value: '${breakdown.applied ?? 0}',
                      ),
                    ),
                    Container(width: 1, height: 14, color: kGreyLightColor),
                    Expanded(
                      child: _InlineStatCell(
                        label: 'On Hold:',
                        value: '${breakdown.onHold ?? 0}',
                      ),
                    ),
                    Container(width: 1, height: 14, color: kGreyLightColor),
                    Expanded(
                      child: _InlineStatCell(
                        label: 'Ghosted:',
                        value: '${ghostedAndExpired.count ?? 0}',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: _InlineStatCell(
                        label: 'Reject:',
                        value: '${applicationsBreakdown.totalRejected ?? 0}',
                        valueColor: kRedColor,
                      ),
                    ),
                    Container(width: 1, height: 14, color: kGreyLightColor),
                    Expanded(
                      child: _InlineStatCell(
                        label: 'CV Drop:',
                        value: '${rejectedBreakdown.cvScreening ?? 0}',
                      ),
                    ),
                    Container(width: 1, height: 14, color: kGreyLightColor),
                    Expanded(
                      child: _InlineStatCell(
                        label: 'Stale 30d:',
                        value: '${ghostedAndExpired.staleApplied30dCount ?? 0}',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(Icons.check, size: 14, color: kBlackColor),
              const SizedBox(width: 6),
              Expanded(
                child: RichText(
                  text: TextSpan(
                    style: textStyle.copyWith(
                      fontSize: 11,
                      fontWeight: medium,
                      color: kGreyColor,
                    ),
                    children: [
                      const TextSpan(text: 'Talent Pool / Re-Opened: '),
                      TextSpan(
                        text: '$talentPoolCount applications',
                        style: blackTextStyle.copyWith(
                          fontSize: 11,
                          fontWeight: bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InlineStatCell extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _InlineStatCell({
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textStyle.copyWith(
                fontSize: 10.5,
                fontWeight: regular,
                color: kGreyColor,
              ),
            ),
          ),
          const SizedBox(width: 4),
          Text(
            value,
            style: textStyle.copyWith(
              fontSize: 10.5,
              fontWeight: extraBold,
              color: valueColor ?? kBlackColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _ApplicationsBreakdownCard extends StatefulWidget {
  final AnalyticsFunnelModel funnel;
  final AnalyticsApplicationsBreakdownModel breakdown;

  const _ApplicationsBreakdownCard({
    required this.funnel,
    required this.breakdown,
  });

  @override
  State<_ApplicationsBreakdownCard> createState() =>
      _ApplicationsBreakdownCardState();
}

class _ApplicationsBreakdownCardState
    extends State<_ApplicationsBreakdownCard> {
  final Set<String> _expandedKeys = <String>{};
  String _selectedSlice = 'all';
  bool _showAll = false;

  void _toggleItem(String itemKey) {
    setState(() {
      if (_expandedKeys.contains(itemKey)) {
        _expandedKeys.remove(itemKey);
      } else {
        _expandedKeys.add(itemKey);
      }
    });
  }

  void _switchSlice(String slice) {
    if (_selectedSlice == slice) return;
    setState(() {
      _selectedSlice = slice;
      _showAll = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final allItems =
        widget.breakdown.items ??
        const <AnalyticsApplicationBreakdownItemModel>[];

    final statusSliceTotal =
        widget.breakdown.nonRejectedCount ??
        allItems
            .where((e) => (e.source ?? '').toLowerCase() != 'rejection_reason')
            .fold<int>(0, (sum, e) => sum + (e.count ?? 0));

    final reasonSliceTotal =
        widget.breakdown.totalReasonMentions ??
        allItems
            .where((e) => (e.source ?? '').toLowerCase() == 'rejection_reason')
            .fold<int>(0, (sum, e) => sum + (e.count ?? 0));

    final filteredItems = allItems.where((item) {
      final isReason = (item.source ?? '').toLowerCase() == 'rejection_reason';
      if (_selectedSlice == 'status') return !isReason;
      if (_selectedSlice == 'reason') return isReason;
      return true;
    }).toList();

    final visibleItems = _showAll
        ? filteredItems
        : filteredItems.take(5).toList();
    final hasMore = filteredItems.length > 5;

    final totalApplications = widget.breakdown.totalApplications ?? 0;
    final activePipelineCount = widget.breakdown.activePipelineCount ?? 0;
    final totalRejected = widget.breakdown.totalRejected ?? 0;
    final rejectedAndClosedCount = widget.breakdown.rejectedAndClosedCount ?? 0;

    final rejectedBreakdown =
        widget.funnel.dropOff?.rejectedBreakdown ??
        const AnalyticsRejectedBreakdownModel();
    final atScreening = rejectedBreakdown.cvScreening ?? 0;
    final postInterview =
        (rejectedBreakdown.interview ?? 0) + (rejectedBreakdown.offering ?? 0);

    final activePct = totalApplications > 0
        ? (activePipelineCount / totalApplications) * 100
        : 0.0;
    final rejectedPct = totalApplications > 0
        ? (totalRejected / totalApplications) * 100
        : 0.0;
    final closedTotalPct = totalApplications > 0
        ? (rejectedAndClosedCount / totalApplications) * 100
        : 0.0;

    final sliceCaption = _selectedSlice == 'status'
        ? 'Percentage calculated within non-rejected statuses ($statusSliceTotal applications = 100%)'
        : (_selectedSlice == 'reason'
              ? 'Percentage calculated within rejection reason tags ($reasonSliceTotal mentions = 100%)'
              : 'Each badge shows share within its own slice: STATUS ($statusSliceTotal) or REASON ($reasonSliceTotal)');

    return _SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Text(
                  'Applications Breakdown',
                  style: blackTextStyle.copyWith(
                    fontSize: 14,
                    fontWeight: extraBold,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              _BreakdownSliceSwitch(
                selectedSlice: _selectedSlice,
                onChanged: _switchSlice,
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            sliceCaption,
            style: textStyle.copyWith(
              fontSize: 11,
              fontWeight: regular,
              color: kGreyColor,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _StageSummaryChip(
                  label: 'Active Pipeline',
                  value:
                      '$activePipelineCount (${_formatCompactPercent(activePct)}%)',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _StageSummaryChip(
                  label: 'Rejected',
                  value:
                      '$totalRejected (${_formatCompactPercent(rejectedPct)}%)',
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _StageSummaryChip(
                  label: 'Rejected & Closed',
                  value:
                      '$rejectedAndClosedCount (${_formatCompactPercent(closedTotalPct)}%)',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _StageSummaryChip(
                  label: 'Screen / Post-Int',
                  value: '$atScreening / $postInterview',
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...List.generate(visibleItems.length, (index) {
            final item = visibleItems[index];
            final isLast = index == visibleItems.length - 1;
            final isRejectionReason =
                (item.source ?? '').toLowerCase() == 'rejection_reason';
            final itemKey =
                item.key ??
                '${item.source ?? ''}_${item.code ?? item.statusId ?? index}';
            final count = item.count ?? 0;
            final denominator = isRejectionReason
                ? reasonSliceTotal
                : statusSliceTotal;
            final percentage = denominator > 0
                ? (count / denominator) * 100
                : (item.percentage ?? 0.0);
            final ratio = (percentage / 100).clamp(0.0, 1.0);
            final isNegativeHighlight = isRejectionReason && count > 0;
            final isEmpty = count <= 0;
            final isExpanded = _expandedKeys.contains(itemKey);
            final applications =
                item.applications ?? const <AnalyticsApplicationBriefModel>[];

            return Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  InkWell(
                    onTap: applications.isNotEmpty
                        ? () => _toggleItem(itemKey)
                        : null,
                    borderRadius: BorderRadius.circular(4),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 5,
                              vertical: 1.5,
                            ),
                            decoration: BoxDecoration(
                              color: isNegativeHighlight
                                  ? kRedColor.withValues(alpha: 0.06)
                                  : kGreyLightColor.withValues(alpha: 0.25),
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(
                                color: isNegativeHighlight
                                    ? kRedColor.withValues(alpha: 0.35)
                                    : kGreyLightColor,
                                width: 1,
                              ),
                            ),
                            child: Text(
                              isRejectionReason ? 'REASON' : 'STATUS',
                              style: textStyle.copyWith(
                                fontSize: 8,
                                fontWeight: extraBold,
                                letterSpacing: 0.4,
                                color: isNegativeHighlight
                                    ? kRedColor
                                    : kGreyColor,
                              ),
                            ),
                          ),
                          const SizedBox(width: 7),
                          Expanded(
                            child: Text(
                              item.label ?? '',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: textStyle.copyWith(
                                fontSize: 12,
                                fontWeight: semiBold,
                                color: isEmpty ? kGreyColor : kBlackColor,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          RichText(
                            text: TextSpan(
                              children: [
                                TextSpan(
                                  text: '$count ',
                                  style: textStyle.copyWith(
                                    fontSize: 11.5,
                                    fontWeight: extraBold,
                                    color: isNegativeHighlight
                                        ? kRedColor
                                        : (isEmpty ? kGreyColor : kBlackColor),
                                  ),
                                ),
                                TextSpan(
                                  text: '(${_formatFixedPercent(percentage)}%)',
                                  style: textStyle.copyWith(
                                    fontSize: 11,
                                    fontWeight: regular,
                                    color: kGreyColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    height: 4,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: kGreyLightColor.withValues(alpha: 0.6),
                      borderRadius: BorderRadius.circular(2),
                    ),
                    child: FractionallySizedBox(
                      alignment: Alignment.centerLeft,
                      widthFactor: ratio,
                      child: Container(
                        decoration: BoxDecoration(
                          color: isNegativeHighlight
                              ? kRedColor
                              : (isEmpty ? kGreyColor : kBlackColor),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                  ),
                  if (isExpanded && applications.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: applications.map((app) {
                        final hasNonRejectedStatus =
                            isRejectionReason &&
                            app.latestStatus != null &&
                            app.latestStatus != 0 &&
                            (app.latestStatusLabel ?? '').isNotEmpty;
                        final chipTitle = hasNonRejectedStatus
                            ? '${app.companyName ?? ''} - ${app.position ?? ''} (${app.latestStatusLabel})'
                            : '${app.companyName ?? ''} - ${app.position ?? ''}';

                        return InkWell(
                          onTap: () {
                            Get.to(
                              JobApplicationActivityPage(
                                jobApplicationId: app.id,
                              ),
                            );
                          },
                          borderRadius: BorderRadius.circular(4),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: kGreyLightColor.withValues(alpha: 0.25),
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(
                                color: kGreyLightColor,
                                width: 1,
                              ),
                            ),
                            child: Text(
                              chipTitle,
                              style: blackTextStyle.copyWith(
                                fontSize: 10,
                                fontWeight: medium,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ],
              ),
            );
          }),
          if (hasMore) ...[
            const SizedBox(height: 14),
            Divider(height: 1, thickness: 1, color: kGreyLightColor),
            _ExpandableListToggle(
              isExpanded: _showAll,
              collapsedLabel: 'Show all ${filteredItems.length} categories',
              expandedLabel: 'Show top 5',
              onTap: () {
                setState(() {
                  _showAll = !_showAll;
                });
              },
            ),
          ],
        ],
      ),
    );
  }
}

class _BreakdownSliceSwitch extends StatelessWidget {
  final String selectedSlice;
  final ValueChanged<String> onChanged;

  const _BreakdownSliceSwitch({
    required this.selectedSlice,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: kGreyLightColor.withValues(alpha: 0.25),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: kGreyLightColor, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _LocationScopeButton(
            label: 'ALL',
            isSelected: selectedSlice == 'all',
            onTap: () => onChanged('all'),
          ),
          _LocationScopeButton(
            label: 'STATUS',
            isSelected: selectedSlice == 'status',
            onTap: () => onChanged('status'),
          ),
          _LocationScopeButton(
            label: 'REASON',
            isSelected: selectedSlice == 'reason',
            onTap: () => onChanged('reason'),
          ),
        ],
      ),
    );
  }
}

class _StageSummaryChip extends StatelessWidget {
  final String label;
  final String value;

  const _StageSummaryChip({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: kGreyLightColor.withValues(alpha: 0.22),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: kGreyLightColor, width: 1),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Tooltip(
              message: label,
              triggerMode: TooltipTriggerMode.tap,
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textStyle.copyWith(
                  fontSize: 10.5,
                  fontWeight: medium,
                  color: kGreyColor,
                ),
              ),
            ),
          ),
          const SizedBox(width: 4),
          Text(
            value,
            style: blackTextStyle.copyWith(
              fontSize: 10.5,
              fontWeight: extraBold,
            ),
          ),
        ],
      ),
    );
  }
}

class _ChannelEffectivenessCard extends StatefulWidget {
  final AnalyticsChannelEffectivenessModel effectiveness;

  const _ChannelEffectivenessCard({required this.effectiveness});

  @override
  State<_ChannelEffectivenessCard> createState() =>
      _ChannelEffectivenessCardState();
}

class _ChannelEffectivenessCardState extends State<_ChannelEffectivenessCard> {
  bool _showAll = false;

  @override
  Widget build(BuildContext context) {
    final channels =
        widget.effectiveness.channels ?? const <AnalyticsChannelItemModel>[];
    final visibleChannels = _showAll ? channels : channels.take(5).toList();
    final hasMore = channels.length > 5;

    return _SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SectionCardHeader(
            title: 'Channel Effectiveness',
            trailingLabel: 'RANKED BY SCORE',
          ),
          const SizedBox(height: 4),
          Text(
            'Ranked by positive response rate (screening or beyond) smoothed against average channel volume',
            style: textStyle.copyWith(
              fontSize: 11,
              fontWeight: regular,
              color: kGreyColor,
            ),
          ),
          const SizedBox(height: 16),
          ...List.generate(visibleChannels.length, (index) {
            final item = visibleChannels[index];
            final isLast = index == visibleChannels.length - 1;
            final rank = (index + 1).toString().padLeft(2, '0');
            final volume = item.volume ?? 0;
            final screeningCount = item.screeningCount ?? 0;
            final rate =
                item.screeningConversionRate ??
                (volume > 0 ? (screeningCount / volume) * 100 : 0.0);
            final ratio = (rate / 100).clamp(0.0, 1.0);
            final isZeroEffectiveness = screeningCount <= 0;

            return Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        '$rank. ',
                        style: textStyle.copyWith(
                          fontSize: 11.5,
                          fontWeight: semiBold,
                          color: kGreyColor,
                        ),
                      ),
                      Expanded(
                        child: Text(
                          item.channel ?? '',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textStyle.copyWith(
                            fontSize: 12,
                            fontWeight: semiBold,
                            color: isZeroEffectiveness
                                ? kGreyColor
                                : kBlackColor,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      RichText(
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text: '${_formatFixedPercent(rate)}% ',
                              style: textStyle.copyWith(
                                fontSize: 11.5,
                                fontWeight: extraBold,
                                color: isZeroEffectiveness
                                    ? kGreyColor
                                    : kBlackColor,
                              ),
                            ),
                            TextSpan(
                              text: '($screeningCount/$volume)',
                              style: textStyle.copyWith(
                                fontSize: 11,
                                fontWeight: regular,
                                color: kGreyColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Container(
                    height: 4,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: kGreyLightColor.withValues(alpha: 0.6),
                      borderRadius: BorderRadius.circular(2),
                    ),
                    child: FractionallySizedBox(
                      alignment: Alignment.centerLeft,
                      widthFactor: ratio,
                      child: Container(
                        decoration: BoxDecoration(
                          color: isZeroEffectiveness ? kGreyColor : kBlackColor,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
          if (hasMore) ...[
            const SizedBox(height: 14),
            Divider(height: 1, thickness: 1, color: kGreyLightColor),
            _ExpandableListToggle(
              isExpanded: _showAll,
              collapsedLabel: 'Show all ${channels.length} channels',
              expandedLabel: 'Show top 5',
              onTap: () {
                setState(() {
                  _showAll = !_showAll;
                });
              },
            ),
          ],
        ],
      ),
    );
  }
}

class _IndustryDistributionCard extends StatefulWidget {
  final AnalyticsIndustryDistributionModel distribution;

  const _IndustryDistributionCard({required this.distribution});

  @override
  State<_IndustryDistributionCard> createState() =>
      _IndustryDistributionCardState();
}

class _IndustryDistributionCardState extends State<_IndustryDistributionCard> {
  bool _showAll = false;

  @override
  Widget build(BuildContext context) {
    final industries =
        widget.distribution.industries ??
        const <AnalyticsIndustryDistributionItemModel>[];
    final totalIndustries =
        widget.distribution.totalIndustries ?? industries.length;
    final totalCompanies = widget.distribution.totalCompanies ?? 0;
    final totalApplications =
        widget.distribution.totalApplications ??
        industries.fold<int>(
          0,
          (sum, item) => sum + (item.applicationCount ?? 0),
        );
    final avgAppsPerCompany = totalCompanies > 0
        ? (totalApplications / totalCompanies)
        : 0.0;

    final topItem = industries.isNotEmpty ? industries.first : null;
    final maxApplications = topItem?.applicationCount ?? 0;
    final remainingIndustries = industries.length > 1
        ? industries.sublist(1)
        : const <AnalyticsIndustryDistributionItemModel>[];
    final visibleRemaining = _showAll
        ? remainingIndustries
        : remainingIndustries.take(4).toList();
    final hasMore = remainingIndustries.length > 4;

    return _SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SectionCardHeader(
            title: 'Industry Distribution',
            trailingLabel: 'BY VOLUME',
          ),
          const SizedBox(height: 4),
          Text(
            'Application volume and unique company reach across industry sectors',
            style: textStyle.copyWith(
              fontSize: 11,
              fontWeight: regular,
              color: kGreyColor,
            ),
          ),
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(color: kGreyLightColor, width: 1),
                bottom: BorderSide(color: kGreyLightColor, width: 1),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _DistributionSummaryMetric(
                    label: 'SECTORS',
                    value: '$totalIndustries',
                  ),
                ),
                Container(width: 1, height: 26, color: kGreyLightColor),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(left: 12),
                    child: _DistributionSummaryMetric(
                      label: 'COMPANIES',
                      value: '$totalCompanies',
                    ),
                  ),
                ),
                Container(width: 1, height: 26, color: kGreyLightColor),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(left: 12),
                    child: _DistributionSummaryMetric(
                      label: 'AVG / COMPANY',
                      value: '${avgAppsPerCompany.toStringAsFixed(2)}x',
                      tooltipMessage:
                          'Average: $totalApplications applications ÷ $totalCompanies companies',
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (topItem != null) ...[
            const SizedBox(height: 14),
            _PrimaryDistributionRow(
              badgeLabel: '01 · LEAD SECTOR',
              title: topItem.industry ?? '',
              companyCount: topItem.companyCount ?? 0,
              applicationCount: topItem.applicationCount ?? 0,
              sharePercentage: topItem.sharePercentage ?? 0.0,
            ),
          ],
          if (visibleRemaining.isNotEmpty) ...[
            const SizedBox(height: 14),
            Divider(height: 1, thickness: 1, color: kGreyLightColor),
            const SizedBox(height: 14),
            ...List.generate(visibleRemaining.length, (idx) {
              final item = visibleRemaining[idx];
              final actualRank = idx + 2;
              final isLast = idx == visibleRemaining.length - 1;
              final rankText = actualRank.toString().padLeft(2, '0');
              final companyCount = item.companyCount ?? 0;
              final applicationCount = item.applicationCount ?? 0;
              final sharePct = item.sharePercentage ?? 0.0;
              final ratio = maxApplications > 0
                  ? (applicationCount / maxApplications).clamp(0.0, 1.0)
                  : 0.0;
              final isTopTier = actualRank <= 3;
              final companyLabel = companyCount == 1 ? 'company' : 'companies';

              return Padding(
                padding: EdgeInsets.only(bottom: isLast ? 0 : 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          '$rankText. ',
                          style: textStyle.copyWith(
                            fontSize: 11.5,
                            fontWeight: isTopTier ? bold : semiBold,
                            color: isTopTier ? kBlackColor : kGreyColor,
                          ),
                        ),
                        Expanded(
                          child: Text(
                            item.industry ?? '',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: blackTextStyle.copyWith(
                              fontSize: 12,
                              fontWeight: isTopTier ? bold : semiBold,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        RichText(
                          text: TextSpan(
                            children: [
                              TextSpan(
                                text: '${_formatFixedPercent(sharePct)}% ',
                                style: textStyle.copyWith(
                                  fontSize: 11.5,
                                  fontWeight: extraBold,
                                  color: isTopTier ? kBlackColor : kGreyColor,
                                ),
                              ),
                              TextSpan(
                                text: '($applicationCount)',
                                style: textStyle.copyWith(
                                  fontSize: 11,
                                  fontWeight: regular,
                                  color: kGreyColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Padding(
                      padding: const EdgeInsets.only(left: 22),
                      child: Text(
                        '$companyCount $companyLabel',
                        style: textStyle.copyWith(
                          fontSize: 10.5,
                          fontWeight: regular,
                          color: kGreyColor,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      height: 3.5,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: kGreyLightColor.withValues(alpha: 0.6),
                        borderRadius: BorderRadius.circular(2),
                      ),
                      child: FractionallySizedBox(
                        alignment: Alignment.centerLeft,
                        widthFactor: ratio,
                        child: Container(
                          decoration: BoxDecoration(
                            color: isTopTier
                                ? kBlackColor.withValues(alpha: 0.78)
                                : kGreyColor.withValues(alpha: 0.7),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
          if (hasMore) ...[
            const SizedBox(height: 14),
            Divider(height: 1, thickness: 1, color: kGreyLightColor),
            _ExpandableListToggle(
              isExpanded: _showAll,
              collapsedLabel: 'Show all ${industries.length} sectors',
              expandedLabel: 'Show top 5',
              onTap: () {
                setState(() {
                  _showAll = !_showAll;
                });
              },
            ),
          ],
        ],
      ),
    );
  }
}

class _LocationDistributionCard extends StatefulWidget {
  final AnalyticsLocationDistributionModel distribution;

  const _LocationDistributionCard({required this.distribution});

  @override
  State<_LocationDistributionCard> createState() =>
      _LocationDistributionCardState();
}

class _LocationDistributionCardState extends State<_LocationDistributionCard> {
  bool _showRegions = false;
  bool _showAll = false;

  void _switchMode(bool regionsMode) {
    if (_showRegions == regionsMode) return;
    setState(() {
      _showRegions = regionsMode;
      _showAll = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final locations =
        widget.distribution.locations ?? const <AnalyticsLocationItemModel>[];
    final regions =
        widget.distribution.regions ?? const <AnalyticsRegionItemModel>[];

    final totalLocations =
        widget.distribution.totalLocations ?? locations.length;
    final totalRegions = widget.distribution.totalRegions ?? regions.length;
    final totalCompanies = widget.distribution.totalCompanies ?? 0;
    final totalApplications =
        widget.distribution.totalApplications ??
        locations.fold<int>(
          0,
          (sum, item) => sum + (item.applicationCount ?? 0),
        );
    final remoteApplicationsCount =
        widget.distribution.remoteApplicationsCount ?? 0;

    final int activeItemCount = _showRegions
        ? regions.length
        : locations.length;
    final bool hasTopItem = activeItemCount > 0;
    final int maxApplications = hasTopItem
        ? (_showRegions
              ? (regions.first.applicationCount ?? 0)
              : (locations.first.applicationCount ?? 0))
        : 0;

    final int remainingTotal = activeItemCount > 1 ? activeItemCount - 1 : 0;
    final int visibleRemainingCount = _showAll
        ? remainingTotal
        : (remainingTotal > 4 ? 4 : remainingTotal);
    final bool hasMore = remainingTotal > 4;

    String buildPrimaryMeta() {
      if (_showRegions) {
        final top = regions.first;
        final cities = top.cityCount ?? 0;
        final cityLabel = cities == 1 ? 'city' : 'cities';
        return '$cities $cityLabel';
      }
      final top = locations.first;
      final regionName = (top.region ?? '').trim();
      final remoteCount = top.remoteCount ?? 0;
      if (remoteCount > 0 && regionName.isNotEmpty) {
        return '$regionName · $remoteCount remote';
      }
      if (remoteCount > 0) {
        return '$remoteCount remote';
      }
      return regionName;
    }

    return _SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Text(
                  'Application by Location',
                  style: blackTextStyle.copyWith(
                    fontSize: 14,
                    fontWeight: extraBold,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              _LocationScopeSwitch(
                isRegions: _showRegions,
                onChanged: _switchMode,
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            _showRegions
                ? 'Geographic concentration across provinces and regional areas'
                : 'Application volume and unique company reach across cities',
            style: textStyle.copyWith(
              fontSize: 11,
              fontWeight: regular,
              color: kGreyColor,
            ),
          ),
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(color: kGreyLightColor, width: 1),
                bottom: BorderSide(color: kGreyLightColor, width: 1),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _DistributionSummaryMetric(
                    label: _showRegions ? 'REGIONS' : 'CITIES',
                    value: _showRegions ? '$totalRegions' : '$totalLocations',
                  ),
                ),
                Container(width: 1, height: 26, color: kGreyLightColor),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(left: 12),
                    child: _DistributionSummaryMetric(
                      label: 'COMPANIES',
                      value: '$totalCompanies',
                    ),
                  ),
                ),
                Container(width: 1, height: 26, color: kGreyLightColor),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(left: 12),
                    child: _DistributionSummaryMetric(
                      label: 'REMOTE',
                      value: '$remoteApplicationsCount',
                      tooltipMessage:
                          '$remoteApplicationsCount of $totalApplications applications marked remote',
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (hasTopItem) ...[
            const SizedBox(height: 14),
            _PrimaryDistributionRow(
              badgeLabel: _showRegions ? '01 · TOP REGION' : '01 · TOP CITY',
              title: _showRegions
                  ? (regions.first.region ?? '')
                  : (locations.first.location ?? ''),
              secondaryMeta: buildPrimaryMeta(),
              companyCount: _showRegions
                  ? (regions.first.companyCount ?? 0)
                  : (locations.first.companyCount ?? 0),
              applicationCount: _showRegions
                  ? (regions.first.applicationCount ?? 0)
                  : (locations.first.applicationCount ?? 0),
              sharePercentage: _showRegions
                  ? (regions.first.sharePercentage ?? 0.0)
                  : (locations.first.sharePercentage ?? 0.0),
            ),
          ],
          if (visibleRemainingCount > 0) ...[
            const SizedBox(height: 14),
            Divider(height: 1, thickness: 1, color: kGreyLightColor),
            const SizedBox(height: 14),
            ...List.generate(visibleRemainingCount, (idx) {
              final actualRank = idx + 2;
              final isLast = idx == visibleRemainingCount - 1;
              final rankText = actualRank.toString().padLeft(2, '0');
              final isTopTier = actualRank <= 3;

              final String title;
              final String subtitle;
              final int applicationCount;
              final double sharePct;

              if (_showRegions) {
                final item = regions[idx + 1];
                final companies = item.companyCount ?? 0;
                final cities = item.cityCount ?? 0;
                final companyLabel = companies == 1 ? 'company' : 'companies';
                final cityLabel = cities == 1 ? 'city' : 'cities';
                title = item.region ?? '';
                subtitle = '$companies $companyLabel · $cities $cityLabel';
                applicationCount = item.applicationCount ?? 0;
                sharePct = item.sharePercentage ?? 0.0;
              } else {
                final item = locations[idx + 1];
                final companies = item.companyCount ?? 0;
                final companyLabel = companies == 1 ? 'company' : 'companies';
                final regionName = (item.region ?? '').trim();
                final remoteCount = item.remoteCount ?? 0;
                final parts = <String>['$companies $companyLabel'];
                if (regionName.isNotEmpty) {
                  parts.add(regionName);
                }
                if (remoteCount > 0) {
                  parts.add('$remoteCount remote');
                }
                title = item.location ?? '';
                subtitle = parts.join(' · ');
                applicationCount = item.applicationCount ?? 0;
                sharePct = item.sharePercentage ?? 0.0;
              }

              final ratio = maxApplications > 0
                  ? (applicationCount / maxApplications).clamp(0.0, 1.0)
                  : 0.0;

              return Padding(
                padding: EdgeInsets.only(bottom: isLast ? 0 : 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          '$rankText. ',
                          style: textStyle.copyWith(
                            fontSize: 11.5,
                            fontWeight: isTopTier ? bold : semiBold,
                            color: isTopTier ? kBlackColor : kGreyColor,
                          ),
                        ),
                        Expanded(
                          child: Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: blackTextStyle.copyWith(
                              fontSize: 12,
                              fontWeight: isTopTier ? bold : semiBold,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        RichText(
                          text: TextSpan(
                            children: [
                              TextSpan(
                                text: '${_formatFixedPercent(sharePct)}% ',
                                style: textStyle.copyWith(
                                  fontSize: 11.5,
                                  fontWeight: extraBold,
                                  color: isTopTier ? kBlackColor : kGreyColor,
                                ),
                              ),
                              TextSpan(
                                text: '($applicationCount)',
                                style: textStyle.copyWith(
                                  fontSize: 11,
                                  fontWeight: regular,
                                  color: kGreyColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Padding(
                      padding: const EdgeInsets.only(left: 22),
                      child: Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textStyle.copyWith(
                          fontSize: 10.5,
                          fontWeight: regular,
                          color: kGreyColor,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      height: 3.5,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: kGreyLightColor.withValues(alpha: 0.6),
                        borderRadius: BorderRadius.circular(2),
                      ),
                      child: FractionallySizedBox(
                        alignment: Alignment.centerLeft,
                        widthFactor: ratio,
                        child: Container(
                          decoration: BoxDecoration(
                            color: isTopTier
                                ? kBlackColor.withValues(alpha: 0.78)
                                : kGreyColor.withValues(alpha: 0.7),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
          if (hasMore) ...[
            const SizedBox(height: 14),
            Divider(height: 1, thickness: 1, color: kGreyLightColor),
            _ExpandableListToggle(
              isExpanded: _showAll,
              collapsedLabel: _showRegions
                  ? 'Show all ${regions.length} regions'
                  : 'Show all ${locations.length} cities',
              expandedLabel: 'Show top 5',
              onTap: () {
                setState(() {
                  _showAll = !_showAll;
                });
              },
            ),
          ],
        ],
      ),
    );
  }
}

class _LocationScopeSwitch extends StatelessWidget {
  final bool isRegions;
  final ValueChanged<bool> onChanged;

  const _LocationScopeSwitch({
    required this.isRegions,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: kGreyLightColor.withValues(alpha: 0.25),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: kGreyLightColor, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _LocationScopeButton(
            label: 'CITIES',
            isSelected: !isRegions,
            onTap: () => onChanged(false),
          ),
          _LocationScopeButton(
            label: 'REGIONS',
            isSelected: isRegions,
            onTap: () => onChanged(true),
          ),
        ],
      ),
    );
  }
}

class _LocationScopeButton extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _LocationScopeButton({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
        decoration: BoxDecoration(
          color: isSelected ? kBlackColor : Colors.transparent,
          borderRadius: BorderRadius.circular(4),
        ),
        child: Text(
          label,
          style: textStyle.copyWith(
            fontSize: 9,
            fontWeight: extraBold,
            letterSpacing: 0.5,
            color: isSelected ? kWhiteColor : kGreyColor,
          ),
        ),
      ),
    );
  }
}

class _DistributionSummaryMetric extends StatelessWidget {
  final String label;
  final String value;
  final String? tooltipMessage;

  const _DistributionSummaryMetric({
    required this.label,
    required this.value,
    this.tooltipMessage,
  });

  @override
  Widget build(BuildContext context) {
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textStyle.copyWith(
                  fontSize: 9,
                  fontWeight: bold,
                  letterSpacing: 0.6,
                  color: kGreyColor,
                ),
              ),
            ),
            if (tooltipMessage != null) ...[
              const SizedBox(width: 3),
              Icon(Icons.functions_rounded, size: 11, color: kGreyColor),
            ],
          ],
        ),
        const SizedBox(height: 3),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: blackTextStyle.copyWith(
            fontSize: 15,
            fontWeight: extraBold,
            height: 1.1,
          ),
        ),
      ],
    );

    if (tooltipMessage == null) {
      return content;
    }

    return Tooltip(
      message: tooltipMessage!,
      triggerMode: TooltipTriggerMode.tap,
      child: content,
    );
  }
}

class _PrimaryDistributionRow extends StatelessWidget {
  final String badgeLabel;
  final String title;
  final String? secondaryMeta;
  final int companyCount;
  final int applicationCount;
  final double sharePercentage;

  const _PrimaryDistributionRow({
    required this.badgeLabel,
    required this.title,
    this.secondaryMeta,
    required this.companyCount,
    required this.applicationCount,
    required this.sharePercentage,
  });

  @override
  Widget build(BuildContext context) {
    final avgApps = companyCount > 0 ? (applicationCount / companyCount) : 0.0;
    final companyLabel = companyCount == 1 ? 'company' : 'companies';
    final appLabel = applicationCount == 1 ? 'application' : 'applications';
    final hasSecondary =
        secondaryMeta != null && secondaryMeta!.trim().isNotEmpty;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(left: 10),
      decoration: BoxDecoration(
        border: Border(left: BorderSide(color: kBlackColor, width: 2.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      badgeLabel,
                      style: textStyle.copyWith(
                        fontSize: 9,
                        fontWeight: extraBold,
                        letterSpacing: 0.7,
                        color: kGreyColor,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: blackTextStyle.copyWith(
                        fontSize: 13.5,
                        fontWeight: extraBold,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 5,
                      runSpacing: 2,
                      children: [
                        if (hasSecondary) ...[
                          Text(
                            secondaryMeta!,
                            style: textStyle.copyWith(
                              fontSize: 10.5,
                              fontWeight: semiBold,
                              color: kGreyColor,
                            ),
                          ),
                          Text(
                            '·',
                            style: textStyle.copyWith(
                              fontSize: 10.5,
                              fontWeight: bold,
                              color: kGreyColor,
                            ),
                          ),
                        ],
                        Text(
                          '$companyCount $companyLabel',
                          style: textStyle.copyWith(
                            fontSize: 10.5,
                            fontWeight: medium,
                            color: kGreyColor,
                          ),
                        ),
                        Text(
                          '·',
                          style: textStyle.copyWith(
                            fontSize: 10.5,
                            fontWeight: bold,
                            color: kGreyColor,
                          ),
                        ),
                        Tooltip(
                          message:
                              'Average: $applicationCount $appLabel ÷ $companyCount $companyLabel',
                          triggerMode: TooltipTriggerMode.tap,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.functions_rounded,
                                size: 12.5,
                                color: kGreyColor,
                              ),
                              const SizedBox(width: 2),
                              Text(
                                '${avgApps.toStringAsFixed(1)} apps/company',
                                style: textStyle.copyWith(
                                  fontSize: 10.5,
                                  fontWeight: medium,
                                  color: kGreyColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${_formatFixedPercent(sharePercentage)}%',
                    style: blackTextStyle.copyWith(
                      fontSize: 18,
                      fontWeight: extraBold,
                      height: 1.05,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '$applicationCount $appLabel',
                    style: textStyle.copyWith(
                      fontSize: 10.5,
                      fontWeight: semiBold,
                      color: kGreyColor,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 9),
          Container(
            height: 4.5,
            width: double.infinity,
            decoration: BoxDecoration(
              color: kBlackColor,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ],
      ),
    );
  }
}

class _TopReAppliedCompaniesCard extends StatefulWidget {
  final AnalyticsRepeatApplicationsModel repeat;

  const _TopReAppliedCompaniesCard({required this.repeat});

  @override
  State<_TopReAppliedCompaniesCard> createState() =>
      _TopReAppliedCompaniesCardState();
}

class _TopReAppliedCompaniesCardState
    extends State<_TopReAppliedCompaniesCard> {
  final Set<int> _expandedCompanyIds = <int>{};
  bool _showAll = false;

  void _toggleCompany(int companyId) {
    setState(() {
      if (_expandedCompanyIds.contains(companyId)) {
        _expandedCompanyIds.remove(companyId);
      } else {
        _expandedCompanyIds.add(companyId);
      }
    });
  }

  String _buildStatusSummary(AnalyticsRepeatCompanyModel company) {
    final apps = company.applications ?? const <AnalyticsRepeatAttemptModel>[];
    if (apps.isEmpty) {
      return company.comparisonLabel ?? '';
    }

    final Map<String, int> grouped = <String, int>{};
    for (final app in apps) {
      final label = (app.latestStatusLabel ?? '').trim();
      if (label.isEmpty) continue;
      grouped[label] = (grouped[label] ?? 0) + 1;
    }

    if (grouped.isEmpty) {
      return company.comparisonLabel ?? '';
    }

    return grouped.entries.map((e) => '${e.value} ${e.key}').join(', ');
  }

  @override
  Widget build(BuildContext context) {
    final companies =
        widget.repeat.companies ?? const <AnalyticsRepeatCompanyModel>[];
    final visibleCompanies = _showAll ? companies : companies.take(5).toList();
    final hasMore = companies.length > 5;

    return _SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SectionCardHeader(
            title: 'Top Re-Applied Companies',
            trailingLabel: '',
          ),
          const SizedBox(height: 8),
          ...List.generate(visibleCompanies.length, (index) {
            final company = visibleCompanies[index];
            final companyId = company.companyId ?? index;
            final isLast = index == visibleCompanies.length - 1;
            final isExpanded = _expandedCompanyIds.contains(companyId);
            final rank = (index + 1).toString().padLeft(2, '0');
            final applications =
                company.applications ?? const <AnalyticsRepeatAttemptModel>[];
            final statusSummary = _buildStatusSummary(company);

            return Column(
              children: [
                InkWell(
                  onTap: () => _toggleCompany(companyId),
                  borderRadius: BorderRadius.circular(6),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    '$rank. ',
                                    style: textStyle.copyWith(
                                      fontSize: 12,
                                      fontWeight: semiBold,
                                      color: kGreyColor,
                                    ),
                                  ),
                                  Flexible(
                                    child: Text(
                                      company.companyName ?? '',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: blackTextStyle.copyWith(
                                        fontSize: 12.5,
                                        fontWeight: extraBold,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: kGreyLightColor.withValues(
                                        alpha: 0.25,
                                      ),
                                      borderRadius: BorderRadius.circular(4),
                                      border: Border.all(
                                        color: kGreyLightColor,
                                        width: 1,
                                      ),
                                    ),
                                    child: Text(
                                      '${company.applicationCount ?? 0}',
                                      style: blackTextStyle.copyWith(
                                        fontSize: 10,
                                        fontWeight: extraBold,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              if (statusSummary.isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Text(
                                  statusSummary,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: textStyle.copyWith(
                                    fontSize: 11,
                                    fontWeight: regular,
                                    color: kGreyColor,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(
                          isExpanded
                              ? Icons.keyboard_arrow_down
                              : Icons.chevron_right,
                          size: 18,
                          color: kGreyColor,
                        ),
                      ],
                    ),
                  ),
                ),
                if (isExpanded && applications.isNotEmpty) ...[
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Column(
                      children: List.generate(applications.length, (appIndex) {
                        final app = applications[appIndex];
                        final isLastApp = appIndex == applications.length - 1;

                        return Padding(
                          padding: EdgeInsets.only(bottom: isLastApp ? 0 : 6),
                          child: InkWell(
                            onTap: () {
                              Get.to(
                                JobApplicationActivityPage(
                                  jobApplicationId: app.id,
                                ),
                              );
                            },
                            borderRadius: BorderRadius.circular(6),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: kGreyLightColor.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(
                                  color: kGreyLightColor,
                                  width: 1,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Text(
                                    '#${app.attempt ?? 0}',
                                    style: blackTextStyle.copyWith(
                                      fontSize: 10,
                                      fontWeight: extraBold,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      '${app.position ?? ''} (${app.latestStatusLabel ?? ''})',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: blackTextStyle.copyWith(
                                        fontSize: 10.5,
                                        fontWeight: medium,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Icon(
                                    Icons.chevron_right,
                                    size: 15,
                                    color: kGreyColor,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                  ),
                ],
                if (!isLast)
                  Divider(height: 1, thickness: 1, color: kGreyLightColor),
              ],
            );
          }),
          if (hasMore) ...[
            Divider(height: 1, thickness: 1, color: kGreyLightColor),
            _ExpandableListToggle(
              isExpanded: _showAll,
              collapsedLabel: 'Show all ${companies.length} companies',
              expandedLabel: 'Show top 5',
              onTap: () {
                setState(() {
                  _showAll = !_showAll;
                });
              },
            ),
          ],
        ],
      ),
    );
  }
}

class _AnalyticsLoadingView extends StatelessWidget {
  const _AnalyticsLoadingView();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: List.generate(4, (index) {
        return Padding(
          padding: EdgeInsets.only(bottom: index == 3 ? 0 : 14),
          child: Shimmer.fromColors(
            baseColor: kGreyLightColor,
            highlightColor: kWhiteColor,
            child: Container(
              height: 130,
              width: double.infinity,
              decoration: BoxDecoration(
                color: kWhiteColor,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: kGreyLightColor, width: 1),
              ),
            ),
          ),
        );
      }),
    );
  }
}

String _formatFixedPercent(double value) {
  return value.toStringAsFixed(1);
}

String _formatCompactPercent(double value) {
  if (value == value.roundToDouble()) {
    return value.toInt().toString();
  }
  return value.toStringAsFixed(1);
}
