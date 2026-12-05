part of 'page.dart';

enum _SectionCardType { text, heading, callout, hScroll }

class JobApplicationActivityPage extends StatefulWidget {
  final int? jobApplicationId;
  const JobApplicationActivityPage({super.key, required this.jobApplicationId});

  @override
  State<JobApplicationActivityPage> createState() =>
      _JobApplicationActivityPageState();
}

class _JobApplicationActivityPageState
    extends State<JobApplicationActivityPage> {
  @override
  void initState() {
    super.initState();
    _initialize();
  }

  void _initialize() async {
    context.read<JobApplicationFindCubit>().fetch(
      id: Utils.toStringSafe(widget.jobApplicationId),
    );
  }

  Future<void> _refreshData() async {
    _initialize();
    await Future.delayed(const Duration(seconds: 2));
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<JobApplicationFindCubit, JobApplicationFindState>(
      builder: (context, state) {
        return InitialPage(
          state: state,
          onRefresh: _refreshData,
          title: Text(
            'Job Application Detail',
            style: textStyle.copyWith(fontSize: 16, fontWeight: bold),
          ),
          centerTitle: true,
          appBarActions: [
            IconButton(
              icon: Icon(Icons.edit, color: kBlackColor, size: 18),
              onPressed: () {},
            ),
          ],
          children: (state is JobApplicationFindSuccess)
              ? [
                  _JobActivityApplicationWidget(data: state.data),
                  const SizedBox(height: 14),
                  _JobActivityRecruitmentPipelineWidget(data: state.data),
                  const SizedBox(height: 14),
                  _JobApplicationDetail(data: state.data),
                  const SizedBox(height: 14),
                  _JobApplicationCompanyProfileWidget(data: state.data),
                  const SizedBox(height: 14),
                  _JobApplicationSectionWidget(data: state.data),
                ]
              : [
                  _LoadingCardWidget(),
                  const SizedBox(height: 14),
                  _LoadingCardWidget(),
                  const SizedBox(height: 14),
                  _LoadingCardWidget(),
                  const SizedBox(height: 14),
                  _LoadingCardWidget(),
                  const SizedBox(height: 14),
                  _LoadingCardWidget(),
                  const SizedBox(height: 14),
                  _LoadingCardWidget(),
                ],
        );
      },
    );
  }
}

class _JobActivityApplicationWidget extends StatelessWidget {
  final JobApplicationModel? data;
  const _JobActivityApplicationWidget({this.data});

  @override
  Widget build(BuildContext context) {
    CompanyModel company = data?.company ?? CompanyModel();

    return Container(
      padding: EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: kWhiteColor,
        boxShadow: [BoxShadow()],
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 50,
                height: 50,
                padding: const EdgeInsets.all(10),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                ),
                child: ClipOval(
                  child: Image.network(
                    company.logo ?? '',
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
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      company.name ?? '',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textStyle.copyWith(
                        color: kBlackColor,
                        fontSize: 10,
                        fontWeight: regular,
                      ),
                    ),
                    Text(
                      data?.position ?? '',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: textStyle.copyWith(
                        fontWeight: extraBold,
                        fontSize: 12,
                      ),
                    ),
                    Text(
                      company.industry ?? '',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textStyle.copyWith(
                        color: kGreyColor,
                        fontSize: 8,
                        fontWeight: bold,
                      ),
                    ),
                  ],
                ),
              ),
              if ((data?.jobIdentity ?? '').isNotEmpty) ...[
                const SizedBox(width: 8),
                _BadgeWidget(
                  text: '#${data!.jobIdentity}',
                  color: kDarkColor,
                  fontSize: 10,
                  fontWeight: medium,
                  borderRadius: 24,
                ),
              ],
            ],
          ),
          const SizedBox(height: 14),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              spacing: 3,
              children: [
                (Utils.toStringSafe(data!.location)!.isNotEmpty)
                    ? _BadgeWidget(
                        icon: Icons.location_pin,
                        text: data!.location ?? '',
                        color: kDarkColor,
                        fontSize: 10,
                        fontWeight: medium,
                        borderRadius: 24,
                      )
                    : const SizedBox(),
                (Utils.toStringSafe(data!.jobType)!.isNotEmpty)
                    ? _BadgeWidget(
                        icon: Icons.business_center,
                        text: data!.jobType ?? '',
                        color: kDarkColor,
                        fontSize: 10,
                        fontWeight: medium,
                        borderRadius: 24,
                      )
                    : const SizedBox(),
                (Utils.isNotEmpty(data!.salary) &&
                        Utils.toIntSafe(data!.salary) != 0)
                    ? _BadgeWidget(
                        icon: Icons.payments,
                        text: data!.salary!.toIdr(),
                        color: kDarkColor,
                        fontSize: 10,
                        fontWeight: medium,
                        borderRadius: 24,
                      )
                    : const SizedBox(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _JobApplicationDetail extends StatelessWidget {
  final JobApplicationModel? data;
  const _JobApplicationDetail({this.data});

  @override
  Widget build(BuildContext context) {
    return Column(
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
              'APPLICATION DETAILS',
              style: textStyle.copyWith(
                fontWeight: extraBold,
                fontSize: 12,
                letterSpacing: 0.8,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          padding: EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            color: kWhiteColor,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              IntrinsicHeight(
                child: Row(
                  spacing: 8,
                  children: [
                    Expanded(
                      child: _BadgeJobApplicationDetailWidget(
                        title: 'SOURCE',
                        content: data?.source ?? '',
                      ),
                    ),
                    Expanded(
                      child: _BadgeJobApplicationDetailWidget(
                        title: 'SUBMISSION',
                        content: data?.applyIn ?? '',
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              IntrinsicHeight(
                child: Row(
                  spacing: 8,
                  children: [
                    Expanded(
                      child: _BadgeJobApplicationDetailWidget(
                        title: 'APPLIED AT',
                        content: Utils.formatDateTime(data?.appliedAt),
                      ),
                    ),
                    Expanded(
                      child: _BadgeJobApplicationDetailWidget(
                        title: 'LATEST ACTIVITY',
                        content: Utils.formatDateTime(
                          data?.jobApplicationActivities?.first.activityDate,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              ((data?.notes ?? '').isNotEmpty)
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: 8),
                        _BadgeJobApplicationDetailWidget(
                          title: 'NOTES',
                          content:
                              Utils.toStringSafe(data?.notes ?? '-') ?? '-',
                          textOverflow: null,
                          textMaxLines: null,
                        ),
                      ],
                    )
                  : const SizedBox(),
              if ((data?.cvUrl ?? '').isNotEmpty) ...[
                const SizedBox(height: 8),
                Container(
                  padding: EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: kPrimaryColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Row(
                          children: [
                            Container(
                              width: 30,
                              height: 30,
                              decoration: BoxDecoration(
                                color: kPrimaryColor.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(24),
                              ),
                              child: Icon(
                                Icons.picture_as_pdf_rounded,
                                color: kPrimaryColor,
                                size: 14,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    Utils.generateCvFileName(
                                      companyName: data?.company?.name ?? '',
                                      jobIdentity: data?.jobIdentity ?? '',
                                    ),
                                    style: textStyle.copyWith(
                                      fontSize: 10,
                                      fontWeight: bold,
                                      color: kBlackColor,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  Text(
                                    'Save in Google Drive',
                                    style: textStyle.copyWith(
                                      fontSize: 8,
                                      fontWeight: regular,
                                      color: kGreyColor,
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
                      const SizedBox(width: 10),
                      InkWell(
                        onTap: () {},
                        child: Icon(
                          Icons.download,
                          color: kPrimaryColor,
                          size: 16,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _BadgeJobApplicationDetailWidget extends StatelessWidget {
  final String title;
  final String content;
  final TextOverflow? textOverflow;
  final int? textMaxLines;

  const _BadgeJobApplicationDetailWidget({
    required this.title,
    required this.content,
    this.textOverflow = TextOverflow.ellipsis,
    this.textMaxLines = 1,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: kGreyColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: textStyle.copyWith(
              fontSize: 8,
              color: kBlackColor.withValues(alpha: 0.6),
              letterSpacing: 1.3,
            ),
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
          ),
          const SizedBox(height: 4),
          Text(
            content,
            style: textStyle.copyWith(fontSize: 10, color: kBlackColor),
            overflow: textOverflow,
            maxLines: textMaxLines,
            textAlign: TextAlign.justify,
          ),
        ],
      ),
    );
  }
}

class _JobApplicationCompanyProfileWidget extends StatelessWidget {
  final JobApplicationModel? data;

  const _JobApplicationCompanyProfileWidget({this.data});

  @override
  Widget build(BuildContext context) {
    CompanyModel company = data?.company ?? CompanyModel();
    return Container(
      padding: EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: kWhiteColor,
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Icon(Icons.corporate_fare, size: 14, color: kPrimaryColor),
              const SizedBox(width: 8),
              Text(
                'COMPANY PROFILE',
                style: textStyle.copyWith(
                  fontSize: 12,
                  color: kBlackColor,
                  fontWeight: bold,
                ),
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
            ],
          ),
          Divider(
            color: kGreyColor.withValues(alpha: 0.3),
            thickness: 1,
            height: 24,
          ),
          Row(
            children: [
              Icon(Icons.apartment_outlined, size: 14, color: kPrimaryColor),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ((company.name ?? '').isNotEmpty)
                        ? Text(
                            company.name ?? '',
                            style: textStyle.copyWith(
                              fontSize: 12,
                              fontWeight: bold,
                              color: kBlackColor,
                            ),
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                          )
                        : const SizedBox(),
                    ((company.industry ?? '').isNotEmpty)
                        ? Text(
                            company.industry ?? '',
                            style: textStyle.copyWith(
                              fontSize: 10,
                              fontWeight: regular,
                              color: kGreyColor,
                            ),
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                          )
                        : const SizedBox(),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ((company.address ?? '').isNotEmpty)
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.location_pin, size: 14, color: kPrimaryColor),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        company.address ?? '',
                        style: textStyle.copyWith(
                          fontSize: 12,
                          color: kGreyColor,
                        ),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    ),
                  ],
                )
              : const SizedBox(),
          const SizedBox(height: 8),
          ((company.website ?? '').isNotEmpty)
              ? Row(
                  children: [
                    Icon(Icons.language, size: 14, color: kPrimaryColor),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        company.website ?? '',
                        style: textStyle.copyWith(
                          fontSize: 12,
                          color: kGreyColor,
                        ),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    ),
                  ],
                )
              : const SizedBox(),
          const SizedBox(height: 8),
          ((company.email ?? '').isNotEmpty)
              ? Row(
                  children: [
                    Icon(Icons.email_outlined, size: 14, color: kPrimaryColor),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        company.email ?? '',
                        style: textStyle.copyWith(
                          fontSize: 12,
                          color: kGreyColor,
                        ),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    ),
                  ],
                )
              : const SizedBox(),
        ],
      ),
    );
  }
}

class _JobActivityRecruitmentPipelineWidget extends StatelessWidget {
  final JobApplicationModel? data;

  const _JobActivityRecruitmentPipelineWidget({this.data});

  @override
  Widget build(BuildContext context) {
    List<JobApplicationActivityModel> jobApplicationActivities =
        data?.jobApplicationActivities ?? [];
    return Container(
      padding: EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: kWhiteColor,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'RECRUITMENT PIPELINE',
                    style: textStyle.copyWith(
                      fontSize: 12,
                      fontWeight: bold,
                      letterSpacing: 0.6,
                    ),
                  ),
                  Text(
                    'Stage updates and activity log',
                    style: textStyle.copyWith(
                      fontSize: 10,
                      fontWeight: regular,
                      color: kGreyColor,
                    ),
                  ),
                ],
              ),
              IconButton(
                onPressed: () {},
                icon: Row(
                  children: [
                    Icon(Icons.add, size: 10),
                    const SizedBox(width: 4),
                    Text(
                      'Add',
                      style: textStyle.copyWith(
                        fontSize: 10,
                        fontWeight: regular,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Column(
            children: List.generate(jobApplicationActivities.length, (index) {
              final item = jobApplicationActivities[index];
              final status = JobApplicationStatus.fromInt(item.status ?? 1);
              final isLatest = index == 0;
              final isNextData = index < jobApplicationActivities.length - 1;

              return _JobApplicationActivityPipelineDetailWidget(
                activityType: item.activityType ?? '',
                path: item.path,
                status: status,
                date: Utils.formatDateTime(item.activityDate, withDay: true),
                notes: item.notes,
                ipAddress: item.ipAddress,
                userAgent: item.userAgent,
                jobApplicationActivityLocation:
                    item.jobApplicationActivityLocation,
                isLatest: isLatest,
                isNextData: isNextData,
              );
            }),
          ),
        ],
      ),
    );
  }
}

class _JobApplicationActivityPipelineDetailWidget extends StatelessWidget {
  final String activityType;
  final String? path;
  final JobApplicationStatus status;
  final String date;
  final String? notes;
  final String? ipAddress;
  final String? userAgent;
  final JobApplicationActivityLocationModel? jobApplicationActivityLocation;
  final bool isLatest;
  final bool isNextData;

  const _JobApplicationActivityPipelineDetailWidget({
    required this.activityType,
    this.path,
    required this.status,
    required this.date,
    this.notes,
    this.ipAddress,
    this.userAgent,
    this.jobApplicationActivityLocation,
    this.isLatest = false,
    this.isNextData = false,
  });

  @override
  Widget build(BuildContext context) {
    final config = JobStatusHelper.getConfig(status);
    String cleanNotes = (notes ?? '').trim();

    if (cleanNotes == 'First activity') cleanNotes = '';
    if (cleanNotes.isEmpty) {
      cleanNotes = JobApplicationStatus.defaultNote(status);
    }

    final metaParts = <String>[
      if ((ipAddress ?? '').trim().isNotEmpty) 'IP: ${ipAddress!.trim()}',
      if ((userAgent ?? '').trim().isNotEmpty) 'UA: ${userAgent!.trim()}',
    ];

    final validLocation =
        jobApplicationActivityLocation ?? JobApplicationActivityLocationModel();
    final hasLocation =
        Utils.toStringSafe(validLocation.id)?.isNotEmpty ?? false;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 20,
            child: Column(
              children: [
                const SizedBox(height: 3),
                Container(
                  width: 15,
                  height: 15,
                  decoration: BoxDecoration(
                    color: kWhiteColor,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isLatest ? config.primary : kDarkColor,
                      width: 2.5,
                    ),
                  ),
                ),
                if (isNextData)
                  Expanded(
                    child: Center(
                      child: Container(
                        width: 1.5,
                        color: kGreyColor.withValues(alpha: 0.25),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isNextData ? 18 : 0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: kGreyColor.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: kGreyColor.withValues(alpha: 0.2),
                          ),
                        ),
                        child: Text(
                          config.label,
                          style: textStyle.copyWith(
                            fontSize: 10,
                            fontWeight: bold,
                            letterSpacing: 0.4,
                            color: kDarkColor,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          date,
                          textAlign: TextAlign.end,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textStyle.copyWith(
                            fontSize: 10,
                            fontWeight: regular,
                            color: kGreyColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (cleanNotes.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      cleanNotes,
                      style: textStyle.copyWith(
                        fontSize: 11,
                        height: 1.45,
                        fontWeight: regular,
                        color: kGreyColor,
                      ),
                      textAlign: TextAlign.justify,
                    ),
                  ],
                  if (metaParts.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: kGreyColor.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.fingerprint_rounded,
                            size: 14,
                            color: kGreyColor,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              metaParts.join(' • '),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: textStyle.copyWith(
                                fontSize: 10,
                                fontWeight: regular,
                                color: kGreyColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  if (hasLocation) ...[
                    const SizedBox(height: 8),
                    // ...List.generate(validLocations.length, (locIndex) {
                    //   final loc = validLocations[locIndex];
                    //   final isLastLoc = locIndex == validLocations.length - 1;
                    //   return
                    // Padding(
                    //   padding: EdgeInsets.only(bottom: isLastLoc ? 0 : 8),
                    // child:
                    _VisitorLocationCardWidget(
                      location: validLocation,
                      fallbackIp: ipAddress,
                      path: path,
                    ),
                    // )
                    // }),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _VisitorLocationCardWidget extends StatelessWidget {
  final JobApplicationActivityLocationModel location;
  final String? fallbackIp;
  final String? path;

  const _VisitorLocationCardWidget({
    required this.location,
    this.fallbackIp,
    this.path,
  });

  String _capitalize(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return '';
    return '${trimmed[0].toUpperCase()}${trimmed.substring(1)}';
  }

  void _showRawPayloadSheet(BuildContext context, String rawPayload) {
    String formatted = rawPayload;
    try {
      final decoded = jsonDecode(rawPayload);
      formatted = const JsonEncoder.withIndent('  ').convert(decoded);
    } catch (_) {}

    showModalBottomSheet(
      context: context,
      backgroundColor: kWhiteColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(14)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'RAW VISITOR PAYLOAD',
                      style: textStyle.copyWith(
                        fontSize: 11,
                        fontWeight: bold,
                        letterSpacing: 0.6,
                        color: kBlackColor,
                      ),
                    ),
                    InkWell(
                      onTap: () {
                        Clipboard.setData(ClipboardData(text: formatted));
                        Navigator.of(sheetContext).pop();
                      },
                      borderRadius: BorderRadius.circular(6),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: kGreyColor.withValues(alpha: 0.25),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.copy_rounded,
                              size: 11,
                              color: kDarkColor,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Copy',
                              style: textStyle.copyWith(
                                fontSize: 9.5,
                                fontWeight: medium,
                                color: kDarkColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Flexible(
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: kGreyColor.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: kGreyColor.withValues(alpha: 0.2),
                      ),
                    ),
                    child: SingleChildScrollView(
                      child: SelectableText(
                        formatted,
                        style: textStyle.copyWith(
                          fontSize: 10,
                          height: 1.4,
                          color: kDarkColor,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    String id = Utils.toStringSafe(location.id) ?? '';
    id =
        (id.isNotEmpty &&
            (kDebugMode ||
                Config.isDebug ||
                Config.environment.toUpperCase() != 'PRODUCTION'))
        ? ('#') + id + (' ')
        : '';

    final primaryLocationParts = <String>[
      if ((location.city ?? '').trim().isNotEmpty) location.city!.trim(),
      if ((location.region ?? '').trim().isNotEmpty) location.region!.trim(),
      if ((location.countryName ?? '').trim().isNotEmpty)
        location.countryName!.trim()
      else if ((location.country ?? '').trim().isNotEmpty)
        location.country!.trim(),
    ];

    final subLocationParts = <String>[
      if ((location.district ?? '').trim().isNotEmpty)
        location.district!.trim(),
      if (Utils.toIntSafe(location.postal) != null)
        'Postal ${location.postal?.toString().trim()}',
      if ((location.continent ?? '').trim().isNotEmpty)
        location.continent!.trim(),
    ];

    final typeBadges = <String>[
      if ((location.connectionType ?? '').trim().isNotEmpty)
        _capitalize(location.connectionType!),
      if ((location.userType ?? '').trim().isNotEmpty)
        _capitalize(location.userType!),
      if (location.isAnycast ?? false) 'Anycast',
      ?path,
    ];

    final hasCoordinates =
        location.latitude != null && location.longitude != null;
    final timezone = (location.timezone ?? '').trim();
    final geoMetaParts = <String>[
      if (hasCoordinates) '${location.latitude}, ${location.longitude}',
      if (timezone.isNotEmpty) timezone,
    ];

    final ispName = (Utils.toStringSafe(location.isp) ?? '').trim().isNotEmpty
        ? Utils.toStringSafe(location.isp)?.trim()
        : (Utils.toStringSafe(location.asName) ?? '').trim();
    final asnCode = (Utils.toStringSafe(location.asn) ?? '').trim();
    final orgName = (location.org ?? '').trim();

    final displayIp = Utils.toStringSafe(location.ipAddress)!.isNotEmpty
        ? location.ipAddress
        : (Utils.toStringSafe(fallbackIp) ?? '').trim();
    final rawPayload = (location.rawPayload ?? '').trim();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: kGreyColor.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: kGreyColor.withValues(alpha: 0.2), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 1),
                child: Icon(
                  Icons.location_on_outlined,
                  size: 14,
                  color: kPrimaryColor,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        if (id.isNotEmpty)
                          Text(
                            id,
                            style: textStyle.copyWith(
                              fontSize: 10.5,
                              fontWeight: extraBold,
                              color: kRedColor,
                            ),
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                          ),
                        if (primaryLocationParts.isNotEmpty)
                          Flexible(
                            child: Text(
                              primaryLocationParts.join(', '),
                              style: textStyle.copyWith(
                                fontSize: 10.5,
                                fontWeight: bold,
                                color: kBlackColor,
                              ),
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                            ),
                          ),
                      ],
                    ),
                    if (subLocationParts.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        subLocationParts.join(' • '),
                        style: textStyle.copyWith(
                          fontSize: 9.5,
                          fontWeight: regular,
                          color: kGreyColor,
                        ),
                      ),
                    ],
                    if (typeBadges.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 4,
                        runSpacing: 4,
                        children: typeBadges.map((label) {
                          return Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: kWhiteColor,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                color: kGreyColor.withValues(alpha: 0.25),
                                width: 1,
                              ),
                            ),
                            child: Text(
                              label,
                              style: textStyle.copyWith(
                                fontSize: 8.5,
                                fontWeight: medium,
                                color: kDarkColor,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          if (geoMetaParts.isNotEmpty) ...[
            const SizedBox(height: 7),
            Row(
              children: [
                Icon(Icons.public_rounded, size: 12, color: kGreyColor),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    geoMetaParts.join(' • '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textStyle.copyWith(
                      fontSize: 9.5,
                      fontWeight: regular,
                      color: kGreyColor,
                    ),
                  ),
                ),
              ],
            ),
          ],
          if (ispName!.isNotEmpty ||
              orgName.isNotEmpty ||
              displayIp!.isNotEmpty ||
              rawPayload.isNotEmpty)
            Divider(
              height: 14,
              thickness: 1,
              color: kGreyColor.withValues(alpha: 0.15),
            ),
          if (ispName.isNotEmpty || orgName.isNotEmpty) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 1),
                  child: Icon(Icons.dns_outlined, size: 12, color: kGreyColor),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (ispName.isNotEmpty)
                        Text(
                          asnCode.isNotEmpty
                              ? 'ISP: $ispName (AS$asnCode)'
                              : 'ISP: $ispName',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textStyle.copyWith(
                            fontSize: 9.5,
                            fontWeight: medium,
                            color: kDarkColor,
                          ),
                        ),
                      if (orgName.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          'Org: $orgName',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textStyle.copyWith(
                            fontSize: 9.5,
                            fontWeight: regular,
                            color: kGreyColor,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
            if (displayIp!.isNotEmpty || rawPayload.isNotEmpty)
              const SizedBox(height: 6),
          ],
          if (displayIp!.isNotEmpty || rawPayload.isNotEmpty)
            Row(
              children: [
                Icon(Icons.lan_outlined, size: 12, color: kGreyColor),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    displayIp.isNotEmpty ? 'IP: $displayIp' : 'Visitor Payload',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textStyle.copyWith(
                      fontSize: 9.5,
                      fontWeight: medium,
                      color: kDarkColor,
                    ),
                  ),
                ),
                if (rawPayload.isNotEmpty) ...[
                  const SizedBox(width: 8),
                  InkWell(
                    onTap: () => _showRawPayloadSheet(context, rawPayload),
                    borderRadius: BorderRadius.circular(6),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: kWhiteColor,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: kGreyColor.withValues(alpha: 0.25),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Raw',
                            style: textStyle.copyWith(
                              fontSize: 8.5,
                              fontWeight: medium,
                              color: kDarkColor,
                            ),
                          ),
                          const SizedBox(width: 2),
                          Icon(Icons.code_rounded, size: 10, color: kDarkColor),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
        ],
      ),
    );
  }
}

class _JobApplicationSectionWidget extends StatelessWidget {
  final JobApplicationModel? data;

  const _JobApplicationSectionWidget({this.data});

  @override
  Widget build(BuildContext context) {
    final rawSections = data?.jobApplicationSections;
    if (rawSections == null || rawSections.isEmpty) {
      return const SizedBox.shrink();
    }

    final sortedSections = [...rawSections]
      ..sort((a, b) => (a.displayOrder ?? 0).compareTo(b.displayOrder ?? 0));

    final renderableSections = sortedSections.where((s) {
      final isTitleVisible =
          (s.visibility ?? 1) == 1 && (s.title ?? '').trim().isNotEmpty;
      final hasItems = (s.jobApplicationSectionItems ?? []).isNotEmpty;
      return isTitleVisible || hasItems;
    }).toList();

    if (renderableSections.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 4,
              height: 16,
              decoration: BoxDecoration(
                color: kPrimaryColor,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'JOB DETAILS & REQUIREMENTS',
                style: textStyle.copyWith(
                  fontSize: 12,
                  fontWeight: extraBold,
                  letterSpacing: 0.8,
                  color: kBlackColor,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ...List.generate(renderableSections.length, (index) {
          final section = renderableSections[index];
          final isLast = index == renderableSections.length - 1;

          return Padding(
            padding: EdgeInsets.only(bottom: isLast ? 0 : 12),
            child: _DynamicSectionCardWidget(section: section),
          );
        }),
      ],
    );
  }
}

class _DynamicSectionCardWidget extends StatelessWidget {
  final JobApplicationSectionModel section;

  const _DynamicSectionCardWidget({required this.section});

  _SectionCardType _resolveSectionType() {
    switch ((section.sectionType ?? 'TEXT').toUpperCase().trim()) {
      case 'HEADING':
        return _SectionCardType.heading;
      case 'CALLOUT':
        return _SectionCardType.callout;
      case 'H_SCROLL':
        return _SectionCardType.hScroll;
      case 'TEXT':
      default:
        return _SectionCardType.text;
    }
  }

  bool _isBadgeType(String? itemType) {
    final type = (itemType ?? '').toUpperCase().trim();
    return type == 'BADGE' || type == 'BADGE_CHECK' || type == 'BADGE_ICON';
  }

  @override
  Widget build(BuildContext context) {
    final items = [
      ...(section.jobApplicationSectionItems ??
          <JobApplicationSectionItemModel>[]),
    ]..sort((a, b) => (a.displayOrder ?? 0).compareTo(b.displayOrder ?? 0));

    final cardType = _resolveSectionType();
    final isCalloutCard = cardType == _SectionCardType.callout;
    final showTitle =
        (section.visibility ?? 1) == 1 &&
        (section.title ?? '').trim().isNotEmpty;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isCalloutCard
            ? kPrimaryColor.withValues(alpha: 0.06)
            : kWhiteColor,
        borderRadius: BorderRadius.circular(16),
        border: isCalloutCard
            ? Border.all(
                color: kPrimaryColor.withValues(alpha: 0.3),
                width: 1.2,
              )
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (showTitle) ...[
            _buildSectionHeader(cardType),
            Divider(
              height: 20,
              thickness: 1,
              color: isCalloutCard
                  ? kPrimaryColor.withValues(alpha: 0.15)
                  : kGreyColor.withValues(alpha: 0.15),
            ),
          ],
          if (items.isEmpty)
            Text(
              'No details provided.',
              style: textStyle.copyWith(fontSize: 12, color: kGreyColor),
            )
          else
            _buildItemsContainer(items, cardType),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(_SectionCardType cardType) {
    final titleText = (section.title ?? '').trim();

    if (cardType == _SectionCardType.callout) {
      return Row(
        children: [
          Icon(Icons.campaign_rounded, size: 16, color: kPrimaryColor),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              titleText,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textStyle.copyWith(
                fontSize: 12,
                fontWeight: extraBold,
                color: kPrimaryColor,
              ),
            ),
          ),
        ],
      );
    }

    final isHeading = cardType == _SectionCardType.heading;

    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: kDarkColor,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            titleText,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textStyle.copyWith(
              fontSize: isHeading ? 13 : 12,
              fontWeight: isHeading ? extraBold : regular,
              letterSpacing: isHeading ? 0.5 : 0,
              color: kBlackColor,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildItemsContainer(
    List<JobApplicationSectionItemModel> items,
    _SectionCardType cardType,
  ) {
    if (cardType == _SectionCardType.hScroll) {
      int orderedCounter = 0;

      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: List.generate(items.length, (index) {
            final item = items[index];
            final itemType = (item.itemType ?? 'PARAGRAPH')
                .toUpperCase()
                .trim();

            if (itemType == 'ORDERED_LIST') {
              orderedCounter++;
            } else {
              orderedCounter = 0;
            }

            final isLast = index == items.length - 1;
            final isBadge = _isBadgeType(item.itemType);

            final child = _DynamicSectionItemWidget(
              item: item,
              orderedNumber: orderedCounter,
              isLast: true,
            );

            return Padding(
              padding: EdgeInsets.only(right: isLast ? 0 : 8),
              child: isBadge ? child : SizedBox(width: 240, child: child),
            );
          }),
        ),
      );
    }

    return _buildGroupedVerticalItems(items);
  }

  Widget _buildGroupedVerticalItems(
    List<JobApplicationSectionItemModel> items,
  ) {
    final children = <Widget>[];
    int i = 0;
    int orderedCounter = 0;

    while (i < items.length) {
      if (_isBadgeType(items[i].itemType)) {
        orderedCounter = 0;
        final badgeGroup = <Widget>[];
        while (i < items.length && _isBadgeType(items[i].itemType)) {
          badgeGroup.add(
            _DynamicSectionItemWidget(
              item: items[i],
              orderedNumber: 0,
              isLast: true,
            ),
          );
          i++;
        }
        final isLastGroup = i == items.length;
        children.add(
          Padding(
            padding: EdgeInsets.only(bottom: isLastGroup ? 0 : 8),
            child: Wrap(spacing: 6, runSpacing: 6, children: badgeGroup),
          ),
        );
      } else {
        final itemType = (items[i].itemType ?? 'PARAGRAPH')
            .toUpperCase()
            .trim();

        if (itemType == 'ORDERED_LIST') {
          orderedCounter++;
        } else {
          orderedCounter = 0;
        }

        final isLast = i == items.length - 1;
        children.add(
          _DynamicSectionItemWidget(
            item: items[i],
            orderedNumber: orderedCounter,
            isLast: isLast,
          ),
        );
        i++;
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: children,
    );
  }
}

class _DynamicSectionItemWidget extends StatelessWidget {
  final JobApplicationSectionItemModel item;
  final int orderedNumber;
  final bool isLast;

  const _DynamicSectionItemWidget({
    required this.item,
    required this.orderedNumber,
    required this.isLast,
  });

  @override
  Widget build(BuildContext context) {
    final itemType = (item.itemType ?? 'PARAGRAPH').toUpperCase().trim();
    final content = item.content ?? '';

    switch (itemType) {
      case 'PARAGRAPH':
        return _buildParagraph(content);

      case 'UNORDERED_LIST':
        return _buildUnorderedListItem(content);

      case 'ORDERED_LIST':
        return _buildOrderedListItem(content: content, number: orderedNumber);

      case 'CHECKLIST':
        return _buildChecklistRow(content);

      case 'QUOTE':
        return _buildQuoteBox(content);

      case 'CALLOUT':
        return _buildCalloutBox(content);

      case 'BADGE':
        return _BadgeWidget(
          text: content,
          fontSize: 11,
          color: kGreyColor,
          borderRadius: 6,
        );

      case 'BADGE_CHECK':
      case 'BADGE_ICON':
        return _BadgeWidget(
          text: content,
          fontSize: 11,
          color: kGreyColor,
          borderRadius: 6,
          icon: Icons.check_circle_outline_outlined,
        );

      default:
        return _buildParagraph(content);
    }
  }

  Widget _buildParagraph(String content) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 10),
      child: Text(
        content,
        textAlign: TextAlign.justify,
        style: textStyle.copyWith(
          fontSize: 12,
          height: 1.55,
          fontWeight: regular,
          color: kBlackColor.withValues(alpha: 0.85),
        ),
      ),
    );
  }

  Widget _buildUnorderedListItem(String content) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                margin: const EdgeInsets.only(top: 2),
                width: 14,
                height: 14,
                decoration: BoxDecoration(
                  color: kPrimaryColor.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Container(
                    width: 5,
                    height: 5,
                    decoration: BoxDecoration(
                      color: kPrimaryColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  content,
                  style: textStyle.copyWith(
                    fontSize: 12,
                    height: 1.5,
                    color: kBlackColor.withValues(alpha: 0.85),
                  ),
                ),
              ),
            ],
          ),
        ),
        if (!isLast)
          Divider(
            height: 10,
            thickness: 1,
            color: kGreyColor.withValues(alpha: 0.1),
          ),
      ],
    );
  }

  Widget _buildOrderedListItem({required String content, required int number}) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 20,
            child: Text(
              '$number.',
              style: textStyle.copyWith(
                fontSize: 12,
                fontWeight: bold,
                color: kPrimaryColor,
              ),
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Text(
              content,
              style: textStyle.copyWith(
                fontSize: 12,
                height: 1.45,
                color: kBlackColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChecklistRow(String content) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 1),
                child: Icon(
                  Icons.check_circle_outline_rounded,
                  size: 16,
                  color: kPrimaryColor,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  content,
                  style: textStyle.copyWith(
                    fontSize: 12,
                    height: 1.45,
                    color: kBlackColor,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (!isLast)
          Divider(
            height: 14,
            thickness: 1,
            color: kGreyColor.withValues(alpha: 0.12),
          ),
      ],
    );
  }

  Widget _buildQuoteBox(String content) {
    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(bottom: isLast ? 0 : 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: kGreyColor.withValues(alpha: 0.06),
        borderRadius: const BorderRadius.only(
          topRight: Radius.circular(8),
          bottomRight: Radius.circular(8),
        ),
        border: Border(
          left: BorderSide(color: kGreyColor.withValues(alpha: 0.6), width: 3),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.format_quote_rounded, size: 16, color: kGreyColor),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              content,
              style: textStyle.copyWith(
                fontSize: 12,
                height: 1.5,
                fontStyle: FontStyle.italic,
                color: kBlackColor.withValues(alpha: 0.75),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCalloutBox(String content) {
    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(bottom: isLast ? 0 : 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: kPrimaryColor.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: kPrimaryColor.withValues(alpha: 0.25)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.lightbulb_outline_rounded, size: 16, color: kPrimaryColor),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              content,
              style: textStyle.copyWith(
                fontSize: 12,
                height: 1.45,
                fontWeight: medium,
                color: kBlackColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LoadingCardWidget extends StatelessWidget {
  const _LoadingCardWidget();

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: Colors.grey.shade300,
      highlightColor: Colors.grey.shade100,
      child: Container(
        height: 140,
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
    );
  }
}

class _BadgeWidget extends StatelessWidget {
  final IconData? icon;
  final String text;
  final Color color;
  final double borderRadius;
  final FontWeight fontWeight;
  final double fontSize;

  const _BadgeWidget({
    this.icon,
    required this.text,
    this.color = Colors.green,
    this.borderRadius = 24,
    this.fontWeight = FontWeight.w500,
    this.fontSize = 10,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: fontSize, color: color),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              text,
              style: textStyle.copyWith(
                fontSize: fontSize,
                fontWeight: fontWeight,
                color: color,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
