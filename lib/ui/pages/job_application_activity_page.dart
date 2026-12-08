part of 'page.dart';

enum _SectionCardType { text, heading, callout, hScroll }

class _PreparedLocationData {
  final String rawId;
  final String primaryLocation;
  final String subLocation;
  final List<String> typeBadges;
  final String geoMeta;
  final String ispLabel;
  final String orgName;
  final String displayIp;
  final String rawPayload;

  const _PreparedLocationData({
    required this.rawId,
    required this.primaryLocation,
    required this.subLocation,
    required this.typeBadges,
    required this.geoMeta,
    required this.ispLabel,
    required this.orgName,
    required this.displayIp,
    required this.rawPayload,
  });
}

class _PreparedActivityItem {
  final int statusCode;
  final String formattedDate;
  final String rawNotes;
  final String metaLine;
  final _PreparedLocationData? location;

  const _PreparedActivityItem({
    required this.statusCode,
    required this.formattedDate,
    required this.rawNotes,
    required this.metaLine,
    this.location,
  });
}

class _PreparedSectionItemData {
  final String itemType;
  final String content;
  final int orderedNumber;

  const _PreparedSectionItemData({
    required this.itemType,
    required this.content,
    required this.orderedNumber,
  });
}

class _PreparedSectionGroup {
  final bool isBadgeGroup;
  final List<_PreparedSectionItemData> items;

  const _PreparedSectionGroup({
    required this.isBadgeGroup,
    required this.items,
  });
}

class _PreparedSectionData {
  final _SectionCardType cardType;
  final bool showTitle;
  final String title;
  final List<_PreparedSectionItemData> flatItems;
  final List<_PreparedSectionGroup> groupedItems;

  const _PreparedSectionData({
    required this.cardType,
    required this.showTitle,
    required this.title,
    required this.flatItems,
    required this.groupedItems,
  });
}

class _PreparedActivityPageData {
  final List<_PreparedActivityItem> activities;
  final List<_PreparedSectionData> sections;

  const _PreparedActivityPageData({
    required this.activities,
    required this.sections,
  });
}

String _capitalizeWorkerText(String value) {
  final trimmed = value.trim();
  if (trimmed.isEmpty) return '';
  return '${trimmed[0].toUpperCase()}${trimmed.substring(1)}';
}

bool _isBadgeItemTypeWorker(String itemType) {
  final type = itemType.toUpperCase().trim();
  return type == 'BADGE' || type == 'BADGE_CHECK' || type == 'BADGE_ICON';
}

_SectionCardType _resolveSectionCardTypeWorker(String rawType) {
  switch (rawType.toUpperCase().trim()) {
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

_PreparedActivityPageData _prepareActivityPageDataWorker(
  Map<String, dynamic> payload,
) {
  final rawActivities =
      (payload['activities'] as List<dynamic>? ?? const <dynamic>[])
          .cast();
  final preparedActivities = <_PreparedActivityItem>[];

  for (final act in rawActivities) {
    final ip = (act['ipAddress'] as String? ?? '').trim();
    final ua = (act['userAgent'] as String? ?? '').trim();
    final metaParts = <String>[
      if (ip.isNotEmpty) 'IP: $ip',
      if (ua.isNotEmpty) 'UA: $ua',
    ];

    _PreparedLocationData? preparedLoc;
    final loc = act['location'] as Map<String, dynamic>?;
    final locId = (loc?['id'] as String? ?? '').trim();
    if (loc != null && locId.isNotEmpty) {
      final city = (loc['city'] as String? ?? '').trim();
      final region = (loc['region'] as String? ?? '').trim();
      final countryName = (loc['countryName'] as String? ?? '').trim();
      final country = (loc['country'] as String? ?? '').trim();
      final primaryParts = <String>[
        if (city.isNotEmpty) city,
        if (region.isNotEmpty) region,
        if (countryName.isNotEmpty)
          countryName
        else if (country.isNotEmpty)
          country,
      ];

      final district = (loc['district'] as String? ?? '').trim();
      final postal = (loc['postal'] as String? ?? '').trim();
      final continent = (loc['continent'] as String? ?? '').trim();
      final subParts = <String>[
        if (district.isNotEmpty) district,
        if (postal.isNotEmpty) 'Postal $postal',
        if (continent.isNotEmpty) continent,
      ];

      final connType = (loc['connectionType'] as String? ?? '').trim();
      final userType = (loc['userType'] as String? ?? '').trim();
      final isAnycast = loc['isAnycast'] as bool? ?? false;
      final path = (act['path'] as String? ?? '').trim();
      final typeBadges = <String>[
        if (connType.isNotEmpty) _capitalizeWorkerText(connType),
        if (userType.isNotEmpty) _capitalizeWorkerText(userType),
        if (isAnycast) 'Anycast',
        if (path.isNotEmpty) path,
      ];

      final lat = (loc['latitude'] as String? ?? '').trim();
      final lng = (loc['longitude'] as String? ?? '').trim();
      final timezone = (loc['timezone'] as String? ?? '').trim();
      final geoParts = <String>[
        if (lat.isNotEmpty && lng.isNotEmpty) '$lat, $lng',
        if (timezone.isNotEmpty) timezone,
      ];

      final isp = (loc['isp'] as String? ?? '').trim();
      final asName = (loc['asName'] as String? ?? '').trim();
      final resolvedIsp = isp.isNotEmpty ? isp : asName;
      final asn = (loc['asn'] as String? ?? '').trim();
      final ispLabel = resolvedIsp.isNotEmpty
          ? (asn.isNotEmpty ? 'ISP: $resolvedIsp (AS$asn)' : 'ISP: $resolvedIsp')
          : '';

      final locIp = (loc['ipAddress'] as String? ?? '').trim();
      preparedLoc = _PreparedLocationData(
        rawId: locId,
        primaryLocation: primaryParts.join(', '),
        subLocation: subParts.join(' • '),
        typeBadges: typeBadges,
        geoMeta: geoParts.join(' • '),
        ispLabel: ispLabel,
        orgName: (loc['org'] as String? ?? '').trim(),
        displayIp: locIp.isNotEmpty ? locIp : ip,
        rawPayload: (loc['rawPayload'] as String? ?? '').trim(),
      );
    }

    preparedActivities.add(
      _PreparedActivityItem(
        statusCode: act['status'] as int? ?? 1,
        formattedDate: act['formattedDate'] as String? ?? '',
        rawNotes: (act['notes'] as String? ?? '').trim(),
        metaLine: metaParts.join(' • '),
        location: preparedLoc,
      ),
    );
  }

  final rawSections =
      (payload['sections'] as List<dynamic>? ?? const <dynamic>[])
          .cast();
  final sortedSections = [...rawSections]
    ..sort(
      (a, b) =>
          (a['displayOrder'] as int? ?? 0).compareTo(b['displayOrder'] as int? ?? 0),
    );

  final preparedSections = <_PreparedSectionData>[];
  for (final sec in sortedSections) {
    final visibility = sec['visibility'] as int? ?? 1;
    final title = (sec['title'] as String? ?? '').trim();
    final showTitle = visibility == 1 && title.isNotEmpty;

    final rawItems = (sec['items'] as List<dynamic>? ?? const <dynamic>[])
        .cast();
    if (!showTitle && rawItems.isEmpty) {
      continue;
    }

    final sortedItems = [...rawItems]
      ..sort(
        (a, b) => (a['displayOrder'] as int? ?? 0).compareTo(
          b['displayOrder'] as int? ?? 0,
        ),
      );

    final cardType = _resolveSectionCardTypeWorker(
      sec['sectionType'] as String? ?? 'TEXT',
    );

    final flatItems = <_PreparedSectionItemData>[];
    int flatCounter = 0;
    for (final rawItem in sortedItems) {
      final itemType = (rawItem['itemType'] as String? ?? 'PARAGRAPH')
          .toUpperCase()
          .trim();
      if (itemType == 'ORDERED_LIST') {
        flatCounter++;
      } else {
        flatCounter = 0;
      }
      flatItems.add(
        _PreparedSectionItemData(
          itemType: itemType,
          content: rawItem['content'] as String? ?? '',
          orderedNumber: flatCounter,
        ),
      );
    }

    final groupedItems = <_PreparedSectionGroup>[];
    int idx = 0;
    int groupCounter = 0;
    while (idx < sortedItems.length) {
      final currentType = (sortedItems[idx]['itemType'] as String? ?? 'PARAGRAPH')
          .toUpperCase()
          .trim();
      if (_isBadgeItemTypeWorker(currentType)) {
        groupCounter = 0;
        final badges = <_PreparedSectionItemData>[];
        while (idx < sortedItems.length) {
          final nextType =
              (sortedItems[idx]['itemType'] as String? ?? 'PARAGRAPH')
                  .toUpperCase()
                  .trim();
          if (!_isBadgeItemTypeWorker(nextType)) break;
          badges.add(
            _PreparedSectionItemData(
              itemType: nextType,
              content: sortedItems[idx]['content'] as String? ?? '',
              orderedNumber: 0,
            ),
          );
          idx++;
        }
        groupedItems.add(
          _PreparedSectionGroup(isBadgeGroup: true, items: badges),
        );
      } else {
        if (currentType == 'ORDERED_LIST') {
          groupCounter++;
        } else {
          groupCounter = 0;
        }
        groupedItems.add(
          _PreparedSectionGroup(
            isBadgeGroup: false,
            items: [
              _PreparedSectionItemData(
                itemType: currentType,
                content: sortedItems[idx]['content'] as String? ?? '',
                orderedNumber: groupCounter,
              ),
            ],
          ),
        );
        idx++;
      }
    }

    preparedSections.add(
      _PreparedSectionData(
        cardType: cardType,
        showTitle: showTitle,
        title: title,
        flatItems: flatItems,
        groupedItems: groupedItems,
      ),
    );
  }

  return _PreparedActivityPageData(
    activities: preparedActivities,
    sections: preparedSections,
  );
}

String _formatJsonPayloadWorker(String rawPayload) {
  try {
    final decoded = jsonDecode(rawPayload);
    return const JsonEncoder.withIndent('  ').convert(decoded);
  } catch (_) {
    return rawPayload;
  }
}

class JobApplicationActivityPage extends StatefulWidget {
  final int? jobApplicationId;
  const JobApplicationActivityPage({super.key, required this.jobApplicationId});

  @override
  State<JobApplicationActivityPage> createState() =>
      _JobApplicationActivityPageState();
}

class _JobApplicationActivityPageState
    extends State<JobApplicationActivityPage> {
  static const int _initialActivityBatch = 6;
  static const int _incrementalActivityBatch = 12;

  int? _preparedDataSignature;
  _PreparedActivityPageData? _preparedData;
  int _visibleActivityCount = 0;
  int _prepareGeneration = 0;

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  void _initialize() {
    context.read<JobApplicationFindCubit>().fetch(
      id: Utils.toStringSafe(widget.jobApplicationId),
    );
  }

  Future<void> _refreshData() async {
    final cubit = context.read<JobApplicationFindCubit>();
    _initialize();
    await cubit.stream
        .firstWhere((s) => s is! JobApplicationFindInitial)
        .timeout(const Duration(seconds: 4), onTimeout: () => cubit.state);
  }

  int _computeDataSignature(JobApplicationModel data) {
    return Object.hash(
      data.id,
      data.updatedAt,
      data.jobApplicationActivities?.length ?? 0,
      data.jobApplicationSections?.length ?? 0,
    );
  }

  Map<String, dynamic> _extractRawPayload(JobApplicationModel data) {
    final activities = (data.jobApplicationActivities ?? const [])
        .map((item) {
          final loc = item.jobApplicationActivityLocation;
          Map<String, dynamic>? locMap;
          if (loc != null) {
            final postalInt = Utils.toIntSafe(loc.postal);
            locMap = <String, dynamic>{
              'id': Utils.toStringSafe(loc.id) ?? '',
              'ipAddress': Utils.toStringSafe(loc.ipAddress) ?? '',
              'continent': loc.continent ?? '',
              'country': loc.country ?? '',
              'countryName': loc.countryName ?? '',
              'region': loc.region ?? '',
              'city': loc.city ?? '',
              'district': loc.district ?? '',
              'postal': postalInt != null
                  ? (loc.postal?.toString().trim() ?? '')
                  : '',
              'latitude': loc.latitude?.toString() ?? '',
              'longitude': loc.longitude?.toString() ?? '',
              'timezone': loc.timezone ?? '',
              'asn': Utils.toStringSafe(loc.asn) ?? '',
              'asName': Utils.toStringSafe(loc.asName) ?? '',
              'isp': Utils.toStringSafe(loc.isp) ?? '',
              'org': loc.org ?? '',
              'connectionType': loc.connectionType ?? '',
              'userType': loc.userType ?? '',
              'isAnycast': loc.isAnycast ?? false,
              'rawPayload': loc.rawPayload ?? '',
            };
          }

          return <String, dynamic>{
            'status': item.status ?? 1,
            'formattedDate': Utils.formatDateTime(
              item.activityDate,
              withDay: true,
            ),
            'notes': item.notes ?? '',
            'ipAddress': item.ipAddress ?? '',
            'userAgent': item.userAgent ?? '',
            'path': item.path ?? '',
            'location': locMap,
          };
        })
        .toList(growable: false);

    final sections = (data.jobApplicationSections ?? const [])
        .map((sec) {
          final items = (sec.jobApplicationSectionItems ?? const [])
              .map(
                (it) => <String, dynamic>{
                  'itemType': it.itemType ?? 'PARAGRAPH',
                  'content': it.content ?? '',
                  'displayOrder': it.displayOrder ?? 0,
                },
              )
              .toList(growable: false);

          return <String, dynamic>{
            'title': sec.title ?? '',
            'sectionType': sec.sectionType ?? 'TEXT',
            'visibility': sec.visibility ?? 1,
            'displayOrder': sec.displayOrder ?? 0,
            'items': items,
          };
        })
        .toList(growable: false);

    return <String, dynamic>{
      'activities': activities,
      'sections': sections,
    };
  }

  void _scheduleBackgroundPreparation(JobApplicationModel data) {
    final signature = _computeDataSignature(data);
    if (_preparedDataSignature == signature) return;

    _preparedDataSignature = signature;
    final generation = ++_prepareGeneration;
    final rawPayload = _extractRawPayload(data);

    compute(_prepareActivityPageDataWorker, rawPayload).then((prepared) {
      if (!mounted || generation != _prepareGeneration) return;

      final totalActivities = prepared.activities.length;
      final initialCount = totalActivities > _initialActivityBatch
          ? _initialActivityBatch
          : totalActivities;

      setState(() {
        _preparedData = prepared;
        _visibleActivityCount = initialCount;
      });

      if (initialCount < totalActivities) {
        _scheduleRemainingActivities(generation, totalActivities);
      }
    });
  }

  void _scheduleRemainingActivities(int generation, int totalActivities) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || generation != _prepareGeneration) return;
      if (_visibleActivityCount >= totalActivities) return;

      final nextCount = (_visibleActivityCount + _incrementalActivityBatch)
          .clamp(0, totalActivities);

      setState(() {
        _visibleActivityCount = nextCount;
      });

      if (nextCount < totalActivities) {
        _scheduleRemainingActivities(generation, totalActivities);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<JobApplicationFindCubit, JobApplicationFindState>(
      listener: (context, state) {
        if (state is JobApplicationFindSuccess) {
          _scheduleBackgroundPreparation(state.data);
        } else if (state is JobApplicationFindInitial) {
          _prepareGeneration++;
          setState(() {
            _preparedDataSignature = null;
            _preparedData = null;
            _visibleActivityCount = 0;
          });
        }
      },
      builder: (context, state) {
        if (state is JobApplicationFindSuccess &&
            _preparedDataSignature != _computeDataSignature(state.data)) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              _scheduleBackgroundPreparation(state.data);
            }
          });
        }

        final isReady =
            state is JobApplicationFindSuccess && _preparedData != null;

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
          children: isReady
              ? [
                  _JobActivityApplicationWidget(data: state.data),
                  const SizedBox(height: 14),
                  _JobActivityRecruitmentPipelineWidget(
                    activities: _preparedData!.activities
                        .take(_visibleActivityCount)
                        .toList(growable: false),
                  ),
                  const SizedBox(height: 14),
                  _JobApplicationDetail(data: state.data),
                  const SizedBox(height: 14),
                  _JobApplicationCompanyProfileWidget(data: state.data),
                  const SizedBox(height: 14),
                  _JobApplicationSectionWidget(
                    sections: _preparedData!.sections,
                  ),
                ]
              : const [
                  _LoadingCardWidget(),
                  SizedBox(height: 14),
                  _LoadingCardWidget(),
                  SizedBox(height: 14),
                  _LoadingCardWidget(),
                  SizedBox(height: 14),
                  _LoadingCardWidget(),
                  SizedBox(height: 14),
                  _LoadingCardWidget(),
                  SizedBox(height: 14),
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
    final locationText = Utils.toStringSafe(data?.location) ?? '';
    final jobTypeText = Utils.toStringSafe(data?.jobType) ?? '';

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: kWhiteColor,
        boxShadow: const [BoxShadow()],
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
                    cacheWidth: 96,
                    cacheHeight: 96,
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
                if (locationText.isNotEmpty)
                  _BadgeWidget(
                    icon: Icons.location_pin,
                    text: locationText,
                    color: kDarkColor,
                    fontSize: 10,
                    fontWeight: medium,
                    borderRadius: 24,
                  ),
                if (jobTypeText.isNotEmpty)
                  _BadgeWidget(
                    icon: Icons.business_center,
                    text: jobTypeText,
                    color: kDarkColor,
                    fontSize: 10,
                    fontWeight: medium,
                    borderRadius: 24,
                  ),
                if (Utils.isNotEmpty(data?.salary) &&
                    Utils.toIntSafe(data?.salary) != 0)
                  _BadgeWidget(
                    icon: Icons.payments,
                    text: data!.salary!.toIdr(),
                    color: kDarkColor,
                    fontSize: 10,
                    fontWeight: medium,
                    borderRadius: 24,
                  ),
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
    final activities = data?.jobApplicationActivities;
    final latestActivityDate =
        (activities != null && activities.isNotEmpty)
            ? activities.first.activityDate
            : null;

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
          padding: const EdgeInsets.all(14),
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
                        content: Utils.formatDateTime(latestActivityDate),
                      ),
                    ),
                  ],
                ),
              ),
              if ((data?.notes ?? '').isNotEmpty)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 8),
                    _BadgeJobApplicationDetailWidget(
                      title: 'NOTES',
                      content: Utils.toStringSafe(data?.notes ?? '-') ?? '-',
                      textOverflow: null,
                      textMaxLines: null,
                    ),
                  ],
                ),
              if ((data?.cvUrl ?? '').isNotEmpty) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(14),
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
      padding: const EdgeInsets.all(10),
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
      padding: const EdgeInsets.all(14),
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
                    if ((company.name ?? '').isNotEmpty)
                      Text(
                        company.name ?? '',
                        style: textStyle.copyWith(
                          fontSize: 12,
                          fontWeight: bold,
                          color: kBlackColor,
                        ),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                    if ((company.industry ?? '').isNotEmpty)
                      Text(
                        company.industry ?? '',
                        style: textStyle.copyWith(
                          fontSize: 10,
                          fontWeight: regular,
                          color: kGreyColor,
                        ),
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if ((company.address ?? '').isNotEmpty)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.location_pin, size: 14, color: kPrimaryColor),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    company.address ?? '',
                    style: textStyle.copyWith(fontSize: 12, color: kGreyColor),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                ),
              ],
            ),
          const SizedBox(height: 8),
          if ((company.website ?? '').isNotEmpty)
            Row(
              children: [
                Icon(Icons.language, size: 14, color: kPrimaryColor),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    company.website ?? '',
                    style: textStyle.copyWith(fontSize: 12, color: kGreyColor),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                ),
              ],
            ),
          const SizedBox(height: 8),
          if ((company.email ?? '').isNotEmpty)
            Row(
              children: [
                Icon(Icons.email_outlined, size: 14, color: kPrimaryColor),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    company.email ?? '',
                    style: textStyle.copyWith(fontSize: 12, color: kGreyColor),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _JobActivityRecruitmentPipelineWidget extends StatelessWidget {
  final List<_PreparedActivityItem> activities;

  const _JobActivityRecruitmentPipelineWidget({required this.activities});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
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
                    const Icon(Icons.add, size: 10),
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
            children: List.generate(activities.length, (index) {
              final item = activities[index];
              final status = JobApplicationStatus.fromInt(item.statusCode);
              final isLatest = index == 0;
              final isNextData = index < activities.length - 1;

              return _JobApplicationActivityPipelineDetailWidget(
                item: item,
                status: status,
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
  final _PreparedActivityItem item;
  final JobApplicationStatus status;
  final bool isLatest;
  final bool isNextData;

  const _JobApplicationActivityPipelineDetailWidget({
    required this.item,
    required this.status,
    this.isLatest = false,
    this.isNextData = false,
  });

  @override
  Widget build(BuildContext context) {
    final config = JobStatusHelper.getConfig(status);
    String cleanNotes = item.rawNotes;

    if (cleanNotes == 'First activity') cleanNotes = '';
    if (cleanNotes.isEmpty) {
      cleanNotes = JobApplicationStatus.defaultNote(status);
    }

    return Stack(
      children: [
        if (isNextData)
          Positioned(
            left: 9.25,
            top: 18,
            bottom: 0,
            child: Container(
              width: 1.5,
              color: kGreyColor.withValues(alpha: 0.25),
            ),
          ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 20,
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.only(top: 3),
                  child: Container(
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
                ),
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
                            item.formattedDate,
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
                    if (item.metaLine.isNotEmpty) ...[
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
                                item.metaLine,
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
                    if (item.location != null) ...[
                      const SizedBox(height: 8),
                      _VisitorLocationCardWidget(location: item.location!),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _VisitorLocationCardWidget extends StatelessWidget {
  final _PreparedLocationData location;

  const _VisitorLocationCardWidget({required this.location});

  void _showRawPayloadSheet(BuildContext context, String rawPayload) {
    final formattedFuture = compute(_formatJsonPayloadWorker, rawPayload);

    showModalBottomSheet(
      context: context,
      backgroundColor: kWhiteColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(14)),
      ),
      builder: (sheetContext) {
        return FutureBuilder<String>(
          future: formattedFuture,
          initialData: rawPayload,
          builder: (context, snapshot) {
            final formatted = snapshot.data ?? rawPayload;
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
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final showDebugId = location.rawId.isNotEmpty &&
        (kDebugMode ||
            Config.isDebug ||
            Config.environment.toUpperCase() != 'PRODUCTION');
    final idPrefix = showDebugId ? '#${location.rawId} ' : '';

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
                        if (idPrefix.isNotEmpty)
                          Text(
                            idPrefix,
                            style: textStyle.copyWith(
                              fontSize: 10.5,
                              fontWeight: extraBold,
                              color: kRedColor,
                            ),
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                          ),
                        if (location.primaryLocation.isNotEmpty)
                          Flexible(
                            child: Text(
                              location.primaryLocation,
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
                    if (location.subLocation.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        location.subLocation,
                        style: textStyle.copyWith(
                          fontSize: 9.5,
                          fontWeight: regular,
                          color: kGreyColor,
                        ),
                      ),
                    ],
                    if (location.typeBadges.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 4,
                        runSpacing: 4,
                        children: location.typeBadges.map((label) {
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
          if (location.geoMeta.isNotEmpty) ...[
            const SizedBox(height: 7),
            Row(
              children: [
                Icon(Icons.public_rounded, size: 12, color: kGreyColor),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    location.geoMeta,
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
          if (location.ispLabel.isNotEmpty ||
              location.orgName.isNotEmpty ||
              location.displayIp.isNotEmpty ||
              location.rawPayload.isNotEmpty)
            Divider(
              height: 14,
              thickness: 1,
              color: kGreyColor.withValues(alpha: 0.15),
            ),
          if (location.ispLabel.isNotEmpty || location.orgName.isNotEmpty) ...[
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
                      if (location.ispLabel.isNotEmpty)
                        Text(
                          location.ispLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textStyle.copyWith(
                            fontSize: 9.5,
                            fontWeight: medium,
                            color: kDarkColor,
                          ),
                        ),
                      if (location.orgName.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          'Org: ${location.orgName}',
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
            if (location.displayIp.isNotEmpty || location.rawPayload.isNotEmpty)
              const SizedBox(height: 6),
          ],
          if (location.displayIp.isNotEmpty || location.rawPayload.isNotEmpty)
            Row(
              children: [
                Icon(Icons.lan_outlined, size: 12, color: kGreyColor),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    location.displayIp.isNotEmpty
                        ? 'IP: ${location.displayIp}'
                        : 'Visitor Payload',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textStyle.copyWith(
                      fontSize: 9.5,
                      fontWeight: medium,
                      color: kDarkColor,
                    ),
                  ),
                ),
                if (location.rawPayload.isNotEmpty) ...[
                  const SizedBox(width: 8),
                  InkWell(
                    onTap: () =>
                        _showRawPayloadSheet(context, location.rawPayload),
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
  final List<_PreparedSectionData> sections;

  const _JobApplicationSectionWidget({required this.sections});

  @override
  Widget build(BuildContext context) {
    if (sections.isEmpty) {
      return const SizedBox.shrink();
    }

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
        ...List.generate(sections.length, (index) {
          final section = sections[index];
          final isLast = index == sections.length - 1;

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
  final _PreparedSectionData section;

  const _DynamicSectionCardWidget({required this.section});

  @override
  Widget build(BuildContext context) {
    final isCalloutCard = section.cardType == _SectionCardType.callout;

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
          if (section.showTitle) ...[
            _buildSectionHeader(),
            Divider(
              height: 20,
              thickness: 1,
              color: isCalloutCard
                  ? kPrimaryColor.withValues(alpha: 0.15)
                  : kGreyColor.withValues(alpha: 0.15),
            ),
          ],
          if (section.flatItems.isEmpty)
            Text(
              'No details provided.',
              style: textStyle.copyWith(fontSize: 12, color: kGreyColor),
            )
          else
            _buildItemsContainer(),
        ],
      ),
    );
  }

  Widget _buildSectionHeader() {
    if (section.cardType == _SectionCardType.callout) {
      return Row(
        children: [
          Icon(Icons.campaign_rounded, size: 16, color: kPrimaryColor),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              section.title,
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

    final isHeading = section.cardType == _SectionCardType.heading;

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
            section.title,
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

  Widget _buildItemsContainer() {
    if (section.cardType == _SectionCardType.hScroll) {
      final items = section.flatItems;
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: List.generate(items.length, (index) {
            final item = items[index];
            final isLast = index == items.length - 1;
            final isBadge = _isBadgeItemTypeWorker(item.itemType);

            final child = _DynamicSectionItemWidget(
              item: item,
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

    final groups = section.groupedItems;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: List.generate(groups.length, (index) {
        final group = groups[index];
        final isLast = index == groups.length - 1;

        if (group.isBadgeGroup) {
          return Padding(
            padding: EdgeInsets.only(bottom: isLast ? 0 : 8),
            child: Wrap(
              spacing: 6,
              runSpacing: 6,
              children: group.items
                  .map(
                    (badge) => _DynamicSectionItemWidget(
                      item: badge,
                      isLast: true,
                    ),
                  )
                  .toList(growable: false),
            ),
          );
        }

        return _DynamicSectionItemWidget(
          item: group.items.first,
          isLast: isLast,
        );
      }),
    );
  }
}

class _DynamicSectionItemWidget extends StatelessWidget {
  final _PreparedSectionItemData item;
  final bool isLast;

  const _DynamicSectionItemWidget({
    required this.item,
    required this.isLast,
  });

  @override
  Widget build(BuildContext context) {
    switch (item.itemType) {
      case 'PARAGRAPH':
        return _buildParagraph(item.content);

      case 'UNORDERED_LIST':
        return _buildUnorderedListItem(item.content);

      case 'ORDERED_LIST':
        return _buildOrderedListItem(
          content: item.content,
          number: item.orderedNumber,
        );

      case 'CHECKLIST':
        return _buildChecklistRow(item.content);

      case 'QUOTE':
        return _buildQuoteBox(item.content);

      case 'CALLOUT':
        return _buildCalloutBox(item.content);

      case 'BADGE':
        return _BadgeWidget(
          text: item.content,
          fontSize: 11,
          color: kGreyColor,
          borderRadius: 6,
        );

      case 'BADGE_CHECK':
      case 'BADGE_ICON':
        return _BadgeWidget(
          text: item.content,
          fontSize: 11,
          color: kGreyColor,
          borderRadius: 6,
          icon: Icons.check_circle_outline_outlined,
        );

      default:
        return _buildParagraph(item.content);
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