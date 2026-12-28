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
  final int? id;
  final int statusCode;
  final String activityType;
  final String formattedDate;
  final String rawNotes;
  final String metaLine;
  final _PreparedLocationData? location;

  const _PreparedActivityItem({
    this.id,
    required this.statusCode,
    required this.activityType,
    required this.formattedDate,
    required this.rawNotes,
    required this.metaLine,
    this.location,
  });
}

class _PreparedSectionItemData {
  final int? id;
  final int? sectionId;
  final String itemType;
  final String content;
  final int orderedNumber;

  const _PreparedSectionItemData({
    this.id,
    this.sectionId,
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
  final int? id;
  final _SectionCardType cardType;
  final bool isVisible;
  final bool showTitle;
  final String title;
  final List<_PreparedSectionItemData> flatItems;
  final List<_PreparedSectionGroup> groupedItems;

  const _PreparedSectionData({
    this.id,
    required this.cardType,
    required this.isVisible,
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

Map<String, dynamic> _safeMap(dynamic value) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) {
    return value.map((k, v) => MapEntry(k.toString(), v));
  }
  return const <String, dynamic>{};
}

List _safeMapList(dynamic value) {
  if (value is! List) return const [];
  return value.map(_safeMap).toList(growable: false);
}

int? _safeInt(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value.trim());
  return null;
}

String _safeStr(dynamic value, [String fallback = '']) {
  if (value == null) return fallback;
  return value.toString();
}

bool _safeBool(dynamic value, [bool fallback = false]) {
  if (value is bool) return value;
  if (value is int) return value == 1;
  if (value is String) {
    final lower = value.trim().toLowerCase();
    if (lower == 'true' || lower == '1') return true;
    if (lower == 'false' || lower == '0') return false;
  }
  return fallback;
}

_PreparedActivityPageData _prepareActivityPageDataWorker(
  Map<String, dynamic> payload,
) {
  final rawActivities = _safeMapList(payload['activities']);
  final preparedActivities = <_PreparedActivityItem>[];

  for (final act in rawActivities) {
    final ip = _safeStr(act['ipAddress']).trim();
    final ua = _safeStr(act['userAgent']).trim();
    final metaParts = <String>[
      if (ip.isNotEmpty) 'IP: $ip',
      if (ua.isNotEmpty) 'UA: $ua',
    ];

    _PreparedLocationData? preparedLoc;
    final locRaw = act['location'];
    if (locRaw is Map) {
      final loc = _safeMap(locRaw);
      final locId = _safeStr(loc['id']).trim();
      if (locId.isNotEmpty) {
        final city = _safeStr(loc['city']).trim();
        final region = _safeStr(loc['region']).trim();
        final countryName = _safeStr(loc['countryName']).trim();
        final country = _safeStr(loc['country']).trim();
        final primaryParts = <String>[
          if (city.isNotEmpty) city,
          if (region.isNotEmpty) region,
          if (countryName.isNotEmpty)
            countryName
          else if (country.isNotEmpty)
            country,
        ];

        final district = _safeStr(loc['district']).trim();
        final postal = _safeStr(loc['postal']).trim();
        final continent = _safeStr(loc['continent']).trim();
        final subParts = <String>[
          if (district.isNotEmpty) district,
          if (postal.isNotEmpty) 'Postal $postal',
          if (continent.isNotEmpty) continent,
        ];

        final connType = _safeStr(loc['connectionType']).trim();
        final userType = _safeStr(loc['userType']).trim();
        final isAnycast = _safeBool(loc['isAnycast']);
        final path = _safeStr(act['path']).trim();
        final typeBadges = <String>[
          if (connType.isNotEmpty) _capitalizeWorkerText(connType),
          if (userType.isNotEmpty) _capitalizeWorkerText(userType),
          if (isAnycast) 'Anycast',
          if (path.isNotEmpty) path,
        ];

        final lat = _safeStr(loc['latitude']).trim();
        final lng = _safeStr(loc['longitude']).trim();
        final timezone = _safeStr(loc['timezone']).trim();
        final geoParts = <String>[
          if (lat.isNotEmpty && lng.isNotEmpty) '$lat, $lng',
          if (timezone.isNotEmpty) timezone,
        ];

        final isp = _safeStr(loc['isp']).trim();
        final asName = _safeStr(loc['asName']).trim();
        final resolvedIsp = isp.isNotEmpty ? isp : asName;
        final asn = _safeStr(loc['asn']).trim();
        final ispLabel = resolvedIsp.isNotEmpty
            ? (asn.isNotEmpty
                  ? 'ISP: $resolvedIsp (AS$asn)'
                  : 'ISP: $resolvedIsp')
            : '';

        final locIp = _safeStr(loc['ipAddress']).trim();
        preparedLoc = _PreparedLocationData(
          rawId: locId,
          primaryLocation: primaryParts.join(', '),
          subLocation: subParts.join(' • '),
          typeBadges: typeBadges,
          geoMeta: geoParts.join(' • '),
          ispLabel: ispLabel,
          orgName: _safeStr(loc['org']).trim(),
          displayIp: locIp.isNotEmpty ? locIp : ip,
          rawPayload: _safeStr(loc['rawPayload']).trim(),
        );
      }
    }

    preparedActivities.add(
      _PreparedActivityItem(
        id: _safeInt(act['id']),
        statusCode: _safeInt(act['status']) ?? 1,
        activityType: _safeStr(act['activityType']).trim(),
        formattedDate: _safeStr(act['formattedDate']),
        rawNotes: _safeStr(act['notes']).trim(),
        metaLine: metaParts.join(' • '),
        location: preparedLoc,
      ),
    );
  }

  final rawSections = _safeMapList(payload['sections']);
  final sortedSections = [...rawSections]
    ..sort(
      (a, b) => (_safeInt(a['displayOrder']) ?? 0).compareTo(
        _safeInt(b['displayOrder']) ?? 0,
      ),
    );

  final preparedSections = <_PreparedSectionData>[];
  for (final sec in sortedSections) {
    final sectionId = _safeInt(sec['id']);
    final visibility = _safeInt(sec['visibility']) ?? 1;
    final title = _safeStr(sec['title']).trim();
    final showTitle = title.isNotEmpty;

    final rawItems = _safeMapList(sec['items']);
    final sortedItems = [...rawItems]
      ..sort(
        (a, b) => (_safeInt(a['displayOrder']) ?? 0).compareTo(
          _safeInt(b['displayOrder']) ?? 0,
        ),
      );

    final cardType = _resolveSectionCardTypeWorker(
      _safeStr(sec['sectionType'], 'TEXT'),
    );

    final flatItems = <_PreparedSectionItemData>[];
    int flatCounter = 0;
    for (final rawItem in sortedItems) {
      final itemType = _safeStr(
        rawItem['itemType'],
        'PARAGRAPH',
      ).toUpperCase().trim();
      if (itemType == 'ORDERED_LIST') {
        flatCounter++;
      } else {
        flatCounter = 0;
      }
      flatItems.add(
        _PreparedSectionItemData(
          id: _safeInt(rawItem['id']),
          sectionId: sectionId,
          itemType: itemType,
          content: _safeStr(rawItem['content']),
          orderedNumber: flatCounter,
        ),
      );
    }

    final groupedItems = <_PreparedSectionGroup>[];
    int idx = 0;
    int groupCounter = 0;
    while (idx < sortedItems.length) {
      final currentType = _safeStr(
        sortedItems[idx]['itemType'],
        'PARAGRAPH',
      ).toUpperCase().trim();
      if (_isBadgeItemTypeWorker(currentType)) {
        groupCounter = 0;
        final badges = <_PreparedSectionItemData>[];
        while (idx < sortedItems.length) {
          final nextType = _safeStr(
            sortedItems[idx]['itemType'],
            'PARAGRAPH',
          ).toUpperCase().trim();
          if (!_isBadgeItemTypeWorker(nextType)) break;
          badges.add(
            _PreparedSectionItemData(
              id: _safeInt(sortedItems[idx]['id']),
              sectionId: sectionId,
              itemType: nextType,
              content: _safeStr(sortedItems[idx]['content']),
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
                id: _safeInt(sortedItems[idx]['id']),
                sectionId: sectionId,
                itemType: currentType,
                content: _safeStr(sortedItems[idx]['content']),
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
        id: sectionId,
        cardType: cardType,
        isVisible: visibility == 1,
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
  bool _isPreparing = false;

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  void _initialize() {
    final idStr = Utils.toStringSafe(widget.jobApplicationId);
    context.read<JobApplicationFindCubit>().fetch(id: idStr);
    if (widget.jobApplicationId != null) {
      context.read<JobApplicationTailoredCvCubit>().fetch(
        jobApplicationId: widget.jobApplicationId!,
      );
    }
  }

  Future<void> _refreshData() async {
    final cubit = context.read<JobApplicationFindCubit>();
    _initialize();
    await cubit.stream
        .firstWhere((s) => s is! JobApplicationFindInitial)
        .timeout(const Duration(seconds: 4), onTimeout: () => cubit.state);
  }

  int _computeDataSignature(JobApplicationModel data) {
    final activitiesHash = Object.hashAll(
      (data.jobApplicationActivities ?? const []).map(
        (a) => Object.hash(
          a.id,
          a.status,
          a.activityType,
          a.activityDate,
          a.notes,
          a.updatedAt,
          a.jobApplicationActivityLocation?.id,
        ),
      ),
    );

    final sectionsHash = Object.hashAll(
      (data.jobApplicationSections ?? const []).map((s) {
        final itemsHash = Object.hashAll(
          (s.jobApplicationSectionItems ?? const []).map(
            (it) => Object.hash(
              it.id,
              it.itemType,
              it.content,
              it.displayOrder,
              it.updatedAt,
            ),
          ),
        );
        return Object.hash(
          s.id,
          s.title,
          s.sectionType,
          s.visibility,
          s.displayOrder,
          s.updatedAt,
          itemsHash,
        );
      }),
    );

    return Object.hash(
      data.id,
      data.position,
      data.companyId,
      data.status,
      data.salary,
      data.notes,
      data.updatedAt,
      activitiesHash,
      sectionsHash,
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
            'id': item.id,
            'status': item.status ?? 1,
            'activityType': item.activityType ?? '',
            'formattedDate': Utils.formatDateTime(
              item.activityDate,
              withDay: true,
              referenceDate: Utils.parseDateTimeSafe(item.createdAt),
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
                  'id': it.id,
                  'itemType': it.itemType ?? 'PARAGRAPH',
                  'content': it.content ?? '',
                  'displayOrder': it.displayOrder ?? 0,
                },
              )
              .toList(growable: false);

          return <String, dynamic>{
            'id': sec.id,
            'title': sec.title ?? '',
            'sectionType': sec.sectionType ?? 'TEXT',
            'visibility': sec.visibility ?? 1,
            'displayOrder': sec.displayOrder ?? 0,
            'items': items,
          };
        })
        .toList(growable: false);

    return <String, dynamic>{'activities': activities, 'sections': sections};
  }

  Future<void> _scheduleBackgroundPreparation(JobApplicationModel data) async {
    final signature = _computeDataSignature(data);
    if (_preparedDataSignature == signature &&
        (_preparedData != null || _isPreparing)) {
      return;
    }

    _preparedDataSignature = signature;
    _isPreparing = true;
    final generation = ++_prepareGeneration;

    final rawPayload = _extractRawPayload(data);
    final totalWorkload =
        (data.jobApplicationActivities?.length ?? 0) +
        (data.jobApplicationSections?.length ?? 0);

    try {
      final prepared = totalWorkload >= 25
          ? await compute(_prepareActivityPageDataWorker, rawPayload)
          : _prepareActivityPageDataWorker(rawPayload);

      if (!mounted || generation != _prepareGeneration) return;

      final totalActivities = prepared.activities.length;
      final initialCount = totalActivities > _initialActivityBatch
          ? _initialActivityBatch
          : totalActivities;

      setState(() {
        _isPreparing = false;
        _preparedData = prepared;
        _visibleActivityCount = initialCount;
      });

      if (initialCount < totalActivities) {
        _scheduleRemainingActivities(generation, totalActivities);
      }
    } catch (_) {
      if (!mounted || generation != _prepareGeneration) return;
      final fallback = _prepareActivityPageDataWorker(rawPayload);
      final totalActivities = fallback.activities.length;
      setState(() {
        _isPreparing = false;
        _preparedData = fallback;
        _visibleActivityCount = totalActivities > _initialActivityBatch
            ? _initialActivityBatch
            : totalActivities;
      });
    }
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
                    ? SizedBox(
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

  Future<void> _openEditApplication(JobApplicationModel data) async {
    final updated = await Get.to<bool>(
      () => JobApplicationFormPage(jobApplication: data),
    );
    if (updated == true && mounted) {
      await context.read<JobApplicationFindCubit>().reloadCurrent();
    }
  }

  Future<void> _openActivityForm(
    JobApplicationModel appData, [
    JobApplicationActivityModel? activity,
  ]) async {
    final appId = appData.id ?? widget.jobApplicationId;
    if (appId == null) return;

    await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: kWhiteColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(8)),
      ),
      builder: (_) => _ActivityFormSheet(
        jobApplicationId: appId,
        activity: activity,
        onFeedback: _showFeedback,
      ),
    );


  }

  Future<void> _openTrashedActivities(JobApplicationModel appData) async {
    final appId = appData.id ?? widget.jobApplicationId;
    if (appId == null) return;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: kWhiteColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(8)),
      ),
      builder: (_) => _TrashedActivitiesSheet(
        jobApplicationId: appId,
        onFeedback: _showFeedback,
      ),
    );
  }

  Future<void> _openSectionForm(
    JobApplicationModel appData, [
    JobApplicationSectionModel? section,
  ]) async {
    final appId = appData.id ?? widget.jobApplicationId;
    if (appId == null) return;

    final nextOrder = (appData.jobApplicationSections?.length ?? 0) + 1;

    await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: kWhiteColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(8)),
      ),
      builder: (_) => _SectionFormSheet(
        jobApplicationId: appId,
        defaultDisplayOrder: nextOrder,
        section: section,
        onFeedback: _showFeedback,
      ),
    );
  }

  Future<void> _openSectionItemForm(
    JobApplicationSectionModel section, [
    JobApplicationSectionItemModel? item,
  ]) async {
    final sectionId = section.id;
    if (sectionId == null) return;

    final nextOrder = (section.jobApplicationSectionItems?.length ?? 0) + 1;

    await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: kWhiteColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(8)),
      ),
      builder: (_) => _SectionItemFormSheet(
        sectionId: sectionId,
        sectionTitle: section.title ?? 'Section',
        defaultDisplayOrder: nextOrder,
        item: item,
        onFeedback: _showFeedback,
      ),
    );
  }

  Future<void> _openTrashedSections(JobApplicationModel appData) async {
    final appId = appData.id ?? widget.jobApplicationId;
    if (appId == null) return;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: kWhiteColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(8)),
      ),
      builder: (_) => _TrashedSectionsSheet(
        jobApplicationId: appId,
        sections: appData.jobApplicationSections ?? const [],
        onFeedback: _showFeedback,
      ),
    );
  }

  JobApplicationActivityModel? _findActivityById(
    JobApplicationModel data,
    int? id,
  ) {
    if (id == null) return null;
    for (final item in data.jobApplicationActivities ?? const []) {
      if (item.id == id) return item;
    }
    return null;
  }

  JobApplicationSectionModel? _findSectionById(
    JobApplicationModel data,
    int? id,
  ) {
    if (id == null) return null;
    for (final sec in data.jobApplicationSections ?? const []) {
      if (sec.id == id) return sec;
    }
    return null;
  }

  JobApplicationSectionItemModel? _findSectionItemById(
    JobApplicationSectionModel? section,
    int? itemId,
  ) {
    if (section == null || itemId == null) return null;
    for (final item in section.jobApplicationSectionItems ?? const []) {
      if (item.id == itemId) return item;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<JobApplicationFindCubit, JobApplicationFindState>(
      listener: (context, state) {
        if (state is JobApplicationFindSuccess) {
          context.read<JobApplicationCubit>().syncUpdatedItem(state.data);
          _scheduleBackgroundPreparation(state.data);
        } else if (state is JobApplicationFindInitial) {
          _prepareGeneration++;
          _isPreparing = false;
          setState(() {
            _preparedDataSignature = null;
            _preparedData = null;
            _visibleActivityCount = 0;
          });
        }
      },
      builder: (context, state) {
        if (state is JobApplicationFindSuccess &&
            _preparedData == null &&
            !_isPreparing) {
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
            style: textStyle.copyWith(
              fontSize: 16,
              fontWeight: bold,
              color: kBlackColor,
            ),
          ),
          centerTitle: true,
          appBarActions: [
            if (state is JobApplicationFindSuccess)
              IconButton(
                icon: Icon(Icons.edit_outlined, color: kBlackColor, size: 20),
                onPressed: () => _openEditApplication(state.data),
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
                    onAdd: () => _openActivityForm(state.data),
                    onOpenTrash: Config.isDebug
                        ? () => _openTrashedActivities(state.data)
                        : null,
                    onEditActivity: (preparedItem) {
                      final model = _findActivityById(
                        state.data,
                        preparedItem.id,
                      );
                      if (model != null) {
                        _openActivityForm(state.data, model);
                      }
                    },
                    onDeleteActivity: (preparedItem) {
                      final id = preparedItem.id;
                      if (id == null) return;
                      final status = JobApplicationStatus.fromInt(
                        preparedItem.statusCode,
                      );
                      final label = JobStatusHelper.getConfig(status).label;
                      _confirmAction(
                        title: 'Delete Activity',
                        message:
                            'Move "$label" (${preparedItem.formattedDate}) to trash?',
                        confirmLabel: 'Delete',
                        confirmColor: kRedColor,
                        action: () => context
                            .read<JobApplicationFindCubit>()
                            .deleteActivity(id),
                      );
                    },
                  ),
                  const SizedBox(height: 14),
                  _JobApplicationDetail(
                    data: state.data,
                    onFeedback: _showFeedback,
                  ),
                  const SizedBox(height: 14),
                  _JobApplicationTailoredCvCardWidget(
                    application: state.data,
                    onFeedback: _showFeedback,
                  ),
                  const SizedBox(height: 14),
                  _JobApplicationCompanyProfileWidget(data: state.data),
                  const SizedBox(height: 14),
                  _JobApplicationSectionWidget(
                    sections: _preparedData!.sections,
                    onAddSection: () => _openSectionForm(state.data),
                    onOpenTrash: Config.isDebug
                        ? () => _openTrashedSections(state.data)
                        : null,
                    onEditSection: (preparedSec) {
                      final secModel = _findSectionById(
                        state.data,
                        preparedSec.id,
                      );
                      if (secModel != null) {
                        _openSectionForm(state.data, secModel);
                      }
                    },
                    onDeleteSection: (preparedSec) {
                      final id = preparedSec.id;
                      if (id == null) return;
                      _confirmAction(
                        title: 'Delete Section',
                        message:
                            'Move "${preparedSec.title.isNotEmpty ? preparedSec.title : 'this section'}" to trash?',
                        confirmLabel: 'Delete',
                        confirmColor: kRedColor,
                        action: () => context
                            .read<JobApplicationFindCubit>()
                            .deleteSection(id),
                      );
                    },
                    onAddItem: (preparedSec) {
                      final secModel = _findSectionById(
                        state.data,
                        preparedSec.id,
                      );
                      if (secModel != null) {
                        _openSectionItemForm(secModel);
                      }
                    },
                    onTapItem: (preparedSec, preparedItem) {
                      final secModel = _findSectionById(
                        state.data,
                        preparedSec.id,
                      );
                      final itemModel = _findSectionItemById(
                        secModel,
                        preparedItem.id,
                      );
                      if (secModel != null && itemModel != null) {
                        _openSectionItemForm(secModel, itemModel);
                      }
                    },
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
                ],
        );
      },
    );
  }
}

class _JobActivityApplicationWidget extends StatelessWidget {
  final JobApplicationModel? data;
  const _JobActivityApplicationWidget({this.data});

  String _formatPortalLabel(String? raw) {
    final trimmed = (raw ?? '').trim();
    if (trimmed.isEmpty) return '';
    if (trimmed.toLowerCase().startsWith('http://') ||
        trimmed.toLowerCase().startsWith('https://')) {
      final uri = Uri.tryParse(trimmed);
      if (uri != null && uri.host.isNotEmpty) {
        return uri.host.replaceFirst(
          RegExp(r'^www\.', caseSensitive: false),
          '',
        );
      }
    }
    return trimmed;
  }

  @override
  Widget build(BuildContext context) {
    final company = data?.company ?? CompanyModel();
    final locationText = Utils.toStringSafe(data?.location) ?? '';
    final jobTypeText = Utils.toStringSafe(data?.jobType) ?? '';
    final logoUrl = (company.logo ?? '').trim();

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: kWhiteColor,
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
                width: 46,
                height: 46,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: kSurfaceMutedColor,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: kBorderColor, width: 1),
                ),
                clipBehavior: Clip.antiAlias,
                child: logoUrl.isNotEmpty
                    ? Image.network(
                        logoUrl,
                        width: 46,
                        height: 46,
                        cacheWidth: 96,
                        cacheHeight: 96,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Icon(
                          Icons.business_outlined,
                          size: 20,
                          color: kDarkColor,
                        ),
                      )
                    : Icon(
                        Icons.business_outlined,
                        size: 20,
                        color: kDarkColor,
                      ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      data?.position ?? 'Untitled Position',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: textStyle.copyWith(
                        fontWeight: bold,
                        fontSize: 15,
                        color: kBlackColor,
                      ),
                    ),
                    if ((company.name ?? '').isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(
                        company.name!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textStyle.copyWith(
                          color: kGreyColor,
                          fontSize: 13,
                          fontWeight: semiBold,
                        ),
                      ),
                    ],
                    if ((company.industry ?? '').isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        company.industry!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textStyle.copyWith(
                          color: kTextMutedColor,
                          fontSize: 11,
                          fontWeight: medium,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if ((data?.jobIdentity ?? '').isNotEmpty) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: kSurfaceMutedColor,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: kBorderColor, width: 1),
                  ),
                  child: Text(
                    '#${data!.jobIdentity}',
                    style: textStyle.copyWith(
                      color: kBlackColor,
                      fontSize: 11,
                      fontWeight: bold,
                    ),
                  ),
                ),
              ],
            ],
          ),
          if (locationText.isNotEmpty ||
              jobTypeText.isNotEmpty ||
              (Utils.isNotEmpty(data?.salary) &&
                  Utils.toIntSafe(data?.salary) != 0)) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                if (jobTypeText.isNotEmpty)
                  _BadgeWidget(
                    icon: Icons.business_center_outlined,
                    text: jobTypeText,
                    color: kDarkColor,
                    fontSize: 11,
                    fontWeight: semiBold,
                    borderRadius: 4,
                  ),
                if (locationText.isNotEmpty)
                  _BadgeWidget(
                    icon: Icons.location_on_outlined,
                    text: locationText,
                    color: kDarkColor,
                    fontSize: 11,
                    fontWeight: semiBold,
                    borderRadius: 4,
                  ),
                if (Utils.isNotEmpty(data?.salary) &&
                    Utils.toIntSafe(data?.salary) != 0)
                  _BadgeWidget(
                    icon: Icons.payments_outlined,
                    text: data!.salary!.toIdr(),
                    color: kDarkColor,
                    fontSize: 11,
                    fontWeight: semiBold,
                    borderRadius: 4,
                  ),
                if (_formatPortalLabel(data?.sourcePortalKey).isNotEmpty ||
                    _formatPortalLabel(data?.source).isNotEmpty ||
                    (data?.gateScore ?? '').trim().isNotEmpty) ...[
                  if (_formatPortalLabel(data?.sourcePortalKey).isNotEmpty ||
                      _formatPortalLabel(data?.source).isNotEmpty)
                    _BadgeWidget(
                      icon: Icons.public_outlined,
                      text: _formatPortalLabel(data?.sourcePortalKey).isNotEmpty
                          ? _formatPortalLabel(data?.sourcePortalKey)
                          : _formatPortalLabel(data?.source),
                      color: kDarkColor,
                      fontSize: 11,
                      fontWeight: semiBold,
                      borderRadius: 4,
                    ),
                  if ((data?.gateScore ?? '').trim().isNotEmpty)
                    _BadgeWidget(
                      icon: Icons.analytics_outlined,
                      text: 'Score ${data!.gateScore!.trim()}',
                      color: kDarkColor,
                      fontSize: 11,
                      fontWeight: semiBold,
                      borderRadius: 4,
                    ),
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _JobApplicationDetail extends StatefulWidget {
  final JobApplicationModel? data;
  final void Function(String message, {bool isError})? onFeedback;

  const _JobApplicationDetail({this.data, this.onFeedback});

  @override
  State<_JobApplicationDetail> createState() => _JobApplicationDetailState();
}

class _JobApplicationDetailState extends State<_JobApplicationDetail> {
  String? _pendingGateStatus;

  void _copyToClipboard(BuildContext context, String text, String message) {
    Clipboard.setData(ClipboardData(text: text));
    if (widget.onFeedback != null) {
      widget.onFeedback!(message);
      return;
    }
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
          backgroundColor: kDarkColor,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          margin: const EdgeInsets.all(16),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  Future<void> _handleGateTransition(
    BuildContext context,
    JobApplicationModel job,
    String gateStatus,
  ) async {
    final id = job.id;
    if (id == null || _pendingGateStatus != null) return;
    setState(() {
      _pendingGateStatus = gateStatus;
    });
    try {
      final res = await context.read<JobApplicationFindCubit>().markGateStatus(
        id,
        gateStatus: gateStatus,
      );
      if (!mounted) return;
      final isOk = res.status == true;
      final message =
          res.message ??
          (isOk ? 'Status updated.' : 'Failed to update status.');
      if (widget.onFeedback != null) {
        widget.onFeedback!(message, isError: !isOk);
      } else {
        ScaffoldMessenger.of(this.context)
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
              backgroundColor: isOk ? kDarkColor : kRedColor,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              margin: const EdgeInsets.all(16),
              duration: const Duration(seconds: 2),
            ),
          );
      }
    } finally {
      if (mounted) {
        setState(() {
          _pendingGateStatus = null;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.data;
    final onFeedback = widget.onFeedback;
    final isSubmittingGate = _pendingGateStatus != null;
    final isApplyingGate = _pendingGateStatus == 'APPLIED';
    final isSkippingGate = _pendingGateStatus == 'SKIPPED';
    final activities = data?.jobApplicationActivities;
    final latestActivity = (activities != null && activities.isNotEmpty)
        ? activities.first
        : null;
    final cvUrl = (data?.cvUrl ?? '').trim();
    final isDriveCv = UrlLauncherHelper.isGoogleDriveUrl(cvUrl);
    final aiCvUrl = (data?.cvAiUrl ?? '').trim();
    final isDriveAiCv = UrlLauncherHelper.isGoogleDriveUrl(aiCvUrl);
    final hasAnyCv = cvUrl.isNotEmpty || aiCvUrl.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 4,
              height: 16,
              decoration: BoxDecoration(
                color: kBlackColor,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              'APPLICATION DETAILS',
              style: textStyle.copyWith(
                fontWeight: extraBold,
                fontSize: 12,
                letterSpacing: 0.8,
                color: kBlackColor,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            color: kWhiteColor,
            border: Border.all(color: kBorderColor, width: 1),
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
                        content: (data?.source ?? '').isNotEmpty
                            ? data!.source!
                            : '-',
                      ),
                    ),
                    Expanded(
                      child: _BadgeJobApplicationDetailWidget(
                        title: 'SUBMISSION',
                        content: (data?.applyIn ?? '').isNotEmpty
                            ? data!.applyIn!
                            : '-',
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
                        content: Utils.formatDateTime(
                          data?.appliedAt,
                          referenceDate: Utils.parseDateTimeSafe(
                            data?.createdAt,
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: _BadgeJobApplicationDetailWidget(
                        title: 'LATEST ACTIVITY',
                        content: Utils.formatDateTime(
                          latestActivity?.activityDate,
                          referenceDate: Utils.parseDateTimeSafe(
                            latestActivity?.createdAt,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if ((data?.isPendingReview == true || isSubmittingGate) &&
                  data?.id != null) ...[
                const SizedBox(height: 10),
                Row(
                  spacing: 8,
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: isSubmittingGate
                            ? null
                            : () => _handleGateTransition(
                                context,
                                data!,
                                'APPLIED',
                              ),
                        icon: isApplyingGate
                            ? SizedBox(
                                width: 14,
                                height: 14,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: kWhiteColor,
                                ),
                              )
                            : const Icon(Icons.check_outlined, size: 15),
                        label: Text(
                          isApplyingGate ? 'Applying...' : 'Mark as Applied',
                          style: textStyle.copyWith(
                            fontSize: 12,
                            fontWeight: semiBold,
                            color: kWhiteColor,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: kSuccessColor,
                          disabledBackgroundColor: kSuccessColor.withValues(
                            alpha: 0.65,
                          ),
                          foregroundColor: kWhiteColor,
                          disabledForegroundColor: kWhiteColor,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: isSubmittingGate
                            ? null
                            : () => _handleGateTransition(
                                context,
                                data!,
                                'SKIPPED',
                              ),
                        icon: isSkippingGate
                            ? SizedBox(
                                width: 14,
                                height: 14,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: kGreyColor,
                                ),
                              )
                            : const Icon(Icons.close_outlined, size: 15),
                        label: Text(
                          isSkippingGate ? 'Skipping...' : 'Skip',
                          style: textStyle.copyWith(
                            fontSize: 12,
                            fontWeight: semiBold,
                            color: kGreyColor,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: kGreyColor,
                          disabledForegroundColor: kGreyColor.withValues(
                            alpha: 0.7,
                          ),
                          backgroundColor: kSurfaceMutedColor,
                          side: BorderSide(color: kBorderColor, width: 1),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
              if (data?.hasSafeApplyUrl == true) ...[
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () => UrlLauncherHelper.openUrl(
                      context,
                      data!.sourceApplyUrl!.trim(),
                    ),
                    icon: const Icon(Icons.open_in_new, size: 15),
                    label: Text(
                      'Open Apply Link',
                      style: textStyle.copyWith(
                        fontSize: 12,
                        fontWeight: semiBold,
                        color: const Color(0xFF0F766E),
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF0F766E),
                      backgroundColor: const Color(0xFFF0FDFA),
                      side: const BorderSide(
                        color: Color(0xFF99F6E4),
                        width: 1,
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                  ),
                ),
              ],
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
              if (hasAnyCv) ...[
                const SizedBox(height: 14),
                Row(
                  children: [
                    Icon(
                      Icons.folder_open_outlined,
                      size: 13,
                      color: kTextMutedColor,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'CV DOCUMENTS',
                      style: textStyle.copyWith(
                        fontSize: 10,
                        fontWeight: extraBold,
                        letterSpacing: 0.8,
                        color: kTextMutedColor,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(child: Container(height: 1, color: kBorderColor)),
                  ],
                ),
                const SizedBox(height: 10),
                if (cvUrl.isNotEmpty)
                  _ApplicationCvDocumentCard(
                    categoryLabel: 'CV ORIGIN',
                    categoryIcon: Icons.description_outlined,
                    fileName: Utils.generateCvFileName(
                      companyName: data?.company?.name ?? '',
                      jobIdentity: data?.jobIdentity ?? '',
                    ),
                    url: cvUrl,
                    isDrive: isDriveCv,
                    isTailored: false,
                    onOpen: () => UrlLauncherHelper.openUrl(
                      context,
                      cvUrl,
                      onFeedback: onFeedback,
                    ),
                    onCopy: () => _copyToClipboard(
                      context,
                      cvUrl,
                      'CV Origin link copied to clipboard.',
                    ),
                  ),
                if (cvUrl.isNotEmpty && aiCvUrl.isNotEmpty) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Row(
                      children: [
                        Expanded(
                          child: Container(height: 1, color: kBorderColor),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: Text(
                            'AI GENERATED VERSION',
                            style: textStyle.copyWith(
                              fontSize: 9,
                              fontWeight: bold,
                              letterSpacing: 0.7,
                              color: kTextMutedColor,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Container(height: 1, color: kBorderColor),
                        ),
                      ],
                    ),
                  ),
                ],
                if (aiCvUrl.isNotEmpty)
                  _ApplicationCvDocumentCard(
                    categoryLabel: 'CV TAILORED (AI)',
                    categoryIcon: Icons.auto_awesome_outlined,
                    fileName: (data?.cvAiFilename ?? '').trim().isNotEmpty
                        ? data!.cvAiFilename!.trim()
                        : 'Tailored AI CV.pdf',
                    url: aiCvUrl,
                    isDrive: isDriveAiCv,
                    isTailored: true,
                    onOpen: () => UrlLauncherHelper.openUrl(
                      context,
                      aiCvUrl,
                      onFeedback: onFeedback,
                    ),
                    onCopy: () => _copyToClipboard(
                      context,
                      aiCvUrl,
                      'Tailored CV link copied to clipboard.',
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

class _ApplicationCvDocumentCard extends StatelessWidget {
  final String categoryLabel;
  final IconData categoryIcon;
  final String fileName;
  final String url;
  final bool isDrive;
  final bool isTailored;
  final VoidCallback onOpen;
  final VoidCallback onCopy;

  const _ApplicationCvDocumentCard({
    required this.categoryLabel,
    required this.categoryIcon,
    required this.fileName,
    required this.url,
    required this.isDrive,
    required this.isTailored,
    required this.onOpen,
    required this.onCopy,
  });

  @override
  Widget build(BuildContext context) {
    final accentColor = isTailored ? kPrimaryColor : kDarkColor;
    final bgColor = isTailored
        ? kPrimaryColor.withValues(alpha: 0.05)
        : kSurfaceMutedColor;
    final borderColor = isTailored
        ? kPrimaryColor.withValues(alpha: 0.25)
        : kBorderColor;

    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onOpen,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: borderColor, width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2.5,
                  ),
                  decoration: BoxDecoration(
                    color: isTailored ? kPrimaryColor : kDarkColor,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(categoryIcon, size: 11, color: kWhiteColor),
                      const SizedBox(width: 4),
                      Text(
                        categoryLabel,
                        style: textStyle.copyWith(
                          fontSize: 9.5,
                          fontWeight: extraBold,
                          letterSpacing: 0.5,
                          color: kWhiteColor,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2.5,
                  ),
                  decoration: BoxDecoration(
                    color: kWhiteColor,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: kBorderColor, width: 1),
                  ),
                  child: Text(
                    isDrive ? 'Google Drive' : 'External URL',
                    style: textStyle.copyWith(
                      fontSize: 9.5,
                      fontWeight: semiBold,
                      color: kDarkColor,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: kWhiteColor,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: borderColor, width: 1),
                  ),
                  child: Icon(
                    isDrive
                        ? Icons.add_to_drive_outlined
                        : Icons.picture_as_pdf_outlined,
                    color: accentColor,
                    size: 17,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        fileName,
                        style: textStyle.copyWith(
                          fontSize: 11.5,
                          fontWeight: bold,
                          color: kBlackColor,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        url,
                        style: textStyle.copyWith(
                          fontSize: 10,
                          fontWeight: regular,
                          color: kTextMutedColor,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                InkWell(
                  borderRadius: BorderRadius.circular(6),
                  onTap: onOpen,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: accentColor,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          isDrive
                              ? Icons.add_to_drive_outlined
                              : Icons.open_in_new_rounded,
                          color: kWhiteColor,
                          size: 13,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          isDrive ? 'Open Drive' : 'Open',
                          style: textStyle.copyWith(
                            fontSize: 10,
                            fontWeight: semiBold,
                            color: kWhiteColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                InkWell(
                  borderRadius: BorderRadius.circular(6),
                  onTap: onCopy,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: kWhiteColor,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: kBorderColor, width: 1),
                    ),
                    child: Icon(
                      Icons.copy_outlined,
                      color: kDarkColor,
                      size: 14,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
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
        color: kSurfaceMutedColor,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: kBorderColor, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: textStyle.copyWith(
              fontSize: 9,
              fontWeight: bold,
              color: kTextMutedColor,
              letterSpacing: 1.0,
            ),
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
          ),
          const SizedBox(height: 4),
          Text(
            content,
            style: textStyle.copyWith(
              fontSize: 12,
              fontWeight: semiBold,
              color: kBlackColor,
            ),
            overflow: textOverflow,
            maxLines: textMaxLines,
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
    final company = data?.company ?? CompanyModel();
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        color: kWhiteColor,
        border: Border.all(color: kBorderColor, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Icon(Icons.corporate_fare_outlined, size: 16, color: kDarkColor),
              const SizedBox(width: 8),
              Text(
                'COMPANY PROFILE',
                style: textStyle.copyWith(
                  fontSize: 12,
                  color: kBlackColor,
                  fontWeight: extraBold,
                  letterSpacing: 0.6,
                ),
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
            ],
          ),
          Divider(color: kSurfaceMutedColor, thickness: 1, height: 22),
          Row(
            children: [
              Icon(Icons.apartment_outlined, size: 15, color: kTextMutedColor),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if ((company.name ?? '').isNotEmpty)
                      Text(
                        company.name ?? '',
                        style: textStyle.copyWith(
                          fontSize: 13,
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
                          fontSize: 11,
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
          if ((company.address ?? '').isNotEmpty) ...[
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.location_on_outlined,
                  size: 15,
                  color: kTextMutedColor,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    company.address ?? '',
                    style: textStyle.copyWith(fontSize: 12, color: kGreyColor),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 2,
                  ),
                ),
              ],
            ),
          ],
          if ((company.website ?? '').isNotEmpty) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.language_outlined, size: 15, color: kTextMutedColor),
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
          ],
          if ((company.email ?? '').isNotEmpty) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.email_outlined, size: 15, color: kTextMutedColor),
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
        ],
      ),
    );
  }
}

class _JobActivityRecruitmentPipelineWidget extends StatelessWidget {
  final List<_PreparedActivityItem> activities;
  final VoidCallback onAdd;
  final VoidCallback? onOpenTrash;
  final ValueChanged<_PreparedActivityItem> onEditActivity;
  final ValueChanged<_PreparedActivityItem> onDeleteActivity;

  const _JobActivityRecruitmentPipelineWidget({
    required this.activities,
    required this.onAdd,
    this.onOpenTrash,
    required this.onEditActivity,
    required this.onDeleteActivity,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: kWhiteColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: kBorderColor, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'RECRUITMENT PIPELINE',
                      style: textStyle.copyWith(
                        fontSize: 12,
                        fontWeight: extraBold,
                        letterSpacing: 0.6,
                        color: kBlackColor,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Stage updates and activity log',
                      style: textStyle.copyWith(
                        fontSize: 11,
                        fontWeight: regular,
                        color: kTextMutedColor,
                      ),
                    ),
                  ],
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (onOpenTrash != null) ...[
                    _HeaderActionButton(
                      icon: Icons.delete_outline,
                      label: 'Trash',
                      onTap: onOpenTrash!,
                    ),
                    const SizedBox(width: 6),
                  ],
                  _HeaderActionButton(
                    icon: Icons.add,
                    label: 'Add',
                    isPrimary: true,
                    onTap: onAdd,
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (activities.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              decoration: BoxDecoration(
                color: kSurfaceMutedColor,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: kBorderColor, width: 1),
              ),
              child: Text(
                'No recruitment activity recorded yet.',
                textAlign: TextAlign.center,
                style: textStyle.copyWith(fontSize: 12, color: kTextMutedColor),
              ),
            )
          else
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
                  onEdit: () => onEditActivity(item),
                  onDelete: () => onDeleteActivity(item),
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
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _JobApplicationActivityPipelineDetailWidget({
    required this.item,
    required this.status,
    this.isLatest = false,
    this.isNextData = false,
    required this.onEdit,
    required this.onDelete,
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
            child: Container(width: 1.5, color: kBorderColor),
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
                    width: 14,
                    height: 14,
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
                padding: EdgeInsets.only(bottom: isNextData ? 16 : 0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: kSurfaceMutedColor,
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(color: kBorderColor, width: 1),
                          ),
                          child: Text(
                            config.label,
                            style: textStyle.copyWith(
                              fontSize: 10,
                              fontWeight: bold,
                              letterSpacing: 0.3,
                              color: kDarkColor,
                            ),
                          ),
                        ),
                        if (item.activityType.isNotEmpty &&
                            (item.activityType == 'JOB_AUTO' ||
                                item.activityType == 'JOB_CREATED')) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: kWarningBgColor,
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(
                                color: kWarningBorderColor,
                                width: 1,
                              ),
                            ),
                            child: Text(
                              'AUTO',
                              style: textStyle.copyWith(
                                fontSize: 9.5,
                                fontWeight: medium,
                                color: kWarningColor,
                              ),
                            ),
                          ),
                        ],
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            item.formattedDate,
                            textAlign: TextAlign.end,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textStyle.copyWith(
                              fontSize: 10,
                              fontWeight: regular,
                              color: kTextMutedColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (cleanNotes.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        cleanNotes,
                        style: textStyle.copyWith(
                          fontSize: 12,
                          height: 1.45,
                          fontWeight: regular,
                          color: kGreyColor,
                        ),
                      ),
                    ],
                    if (item.metaLine.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: kSurfaceMutedColor,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: kBorderColor, width: 1),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.fingerprint_outlined,
                              size: 13,
                              color: kTextMutedColor,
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
                                  color: kTextMutedColor,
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
                    if (item.id != null) ...[
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          _MiniIconAction(
                            icon: Icons.edit_outlined,
                            label: 'Edit',
                            color: kBlackColor,
                            borderColor: kBorderColor,
                            backgroundColor: kWhiteColor,
                            onTap: onEdit,
                          ),
                          const SizedBox(width: 6),
                          _MiniIconAction(
                            icon: Icons.delete_outline,
                            label: 'Delete',
                            color: kRedColor,
                            borderColor: kRedColor.withValues(alpha: 0.25),
                            backgroundColor: kRedColor.withValues(alpha: 0.06),
                            onTap: onDelete,
                          ),
                        ],
                      ),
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
        borderRadius: BorderRadius.vertical(top: Radius.circular(8)),
      ),
      builder: (sheetContext) {
        return FutureBuilder<String>(
          future: formattedFuture,
          initialData: rawPayload,
          builder: (context, snapshot) {
            final formatted = snapshot.data ?? rawPayload;
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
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
                            fontSize: 12,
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
                              border: Border.all(color: kBorderColor, width: 1),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.copy_outlined,
                                  size: 12,
                                  color: kDarkColor,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  'Copy',
                                  style: textStyle.copyWith(
                                    fontSize: 10,
                                    fontWeight: semiBold,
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
                          color: kSurfaceMutedColor,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: kBorderColor, width: 1),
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
    final showDebugId =
        location.rawId.isNotEmpty &&
        (kDebugMode ||
            Config.isDebug ||
            Config.environment.toUpperCase() != 'PRODUCTION');
    final idPrefix = showDebugId ? '#${location.rawId} ' : '';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: kSurfaceMutedColor,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: kBorderColor, width: 1),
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
                  color: kDarkColor,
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
                                fontSize: 11,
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
                          fontSize: 10,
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
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(color: kBorderColor, width: 1),
                            ),
                            child: Text(
                              label,
                              style: textStyle.copyWith(
                                fontSize: 9,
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
                Icon(Icons.public_outlined, size: 12, color: kTextMutedColor),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    location.geoMeta,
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
          ],
          if (location.ispLabel.isNotEmpty ||
              location.orgName.isNotEmpty ||
              location.displayIp.isNotEmpty ||
              location.rawPayload.isNotEmpty)
            Divider(height: 14, thickness: 1, color: kBorderColor),
          if (location.ispLabel.isNotEmpty || location.orgName.isNotEmpty) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 1),
                  child: Icon(
                    Icons.dns_outlined,
                    size: 12,
                    color: kTextMutedColor,
                  ),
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
                            fontSize: 10,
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
                            fontSize: 10,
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
                Icon(Icons.lan_outlined, size: 12, color: kTextMutedColor),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    location.displayIp.isNotEmpty
                        ? 'IP: ${location.displayIp}'
                        : 'Visitor Payload',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textStyle.copyWith(
                      fontSize: 10,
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
                    borderRadius: BorderRadius.circular(4),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: kWhiteColor,
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: kBorderColor, width: 1),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Raw',
                            style: textStyle.copyWith(
                              fontSize: 9,
                              fontWeight: semiBold,
                              color: kDarkColor,
                            ),
                          ),
                          const SizedBox(width: 2),
                          Icon(
                            Icons.code_outlined,
                            size: 11,
                            color: kDarkColor,
                          ),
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
  final VoidCallback onAddSection;
  final VoidCallback? onOpenTrash;
  final ValueChanged<_PreparedSectionData> onEditSection;
  final ValueChanged<_PreparedSectionData> onDeleteSection;
  final ValueChanged<_PreparedSectionData> onAddItem;
  final void Function(
    _PreparedSectionData section,
    _PreparedSectionItemData item,
  )
  onTapItem;

  const _JobApplicationSectionWidget({
    required this.sections,
    required this.onAddSection,
    this.onOpenTrash,
    required this.onEditSection,
    required this.onDeleteSection,
    required this.onAddItem,
    required this.onTapItem,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 4,
              height: 16,
              decoration: BoxDecoration(
                color: kBlackColor,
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
            if (onOpenTrash != null) ...[
              _HeaderActionButton(
                icon: Icons.delete_outline,
                label: 'Trash',
                onTap: onOpenTrash!,
              ),
              const SizedBox(width: 6),
            ],
            _HeaderActionButton(
              icon: Icons.add,
              label: 'Section',
              isPrimary: true,
              onTap: onAddSection,
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (sections.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            decoration: BoxDecoration(
              color: kWhiteColor,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: kBorderColor, width: 1),
            ),
            child: Column(
              children: [
                Text(
                  'No job details or requirement sections yet.',
                  style: textStyle.copyWith(
                    fontSize: 12,
                    color: kTextMutedColor,
                  ),
                ),
                const SizedBox(height: 10),
                _HeaderActionButton(
                  icon: Icons.add,
                  label: 'Add First Section',
                  isPrimary: true,
                  onTap: onAddSection,
                ),
              ],
            ),
          )
        else
          ...List.generate(sections.length, (index) {
            final section = sections[index];
            final isLast = index == sections.length - 1;

            return Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 12),
              child: _DynamicSectionCardWidget(
                section: section,
                onEditSection: () => onEditSection(section),
                onDeleteSection: () => onDeleteSection(section),
                onAddItem: () => onAddItem(section),
                onTapItem: (item) => onTapItem(section, item),
              ),
            );
          }),
      ],
    );
  }
}

class _DynamicSectionCardWidget extends StatelessWidget {
  final _PreparedSectionData section;
  final VoidCallback onEditSection;
  final VoidCallback onDeleteSection;
  final VoidCallback onAddItem;
  final ValueChanged<_PreparedSectionItemData> onTapItem;

  const _DynamicSectionCardWidget({
    required this.section,
    required this.onEditSection,
    required this.onDeleteSection,
    required this.onAddItem,
    required this.onTapItem,
  });

  @override
  Widget build(BuildContext context) {
    final isCalloutCard = section.cardType == _SectionCardType.callout;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isCalloutCard ? kSurfaceMutedColor : kWhiteColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isCalloutCard ? kDarkColor : kBorderColor,
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionHeader(),
          Divider(height: 20, thickness: 1, color: kSurfaceMutedColor),
          if (section.flatItems.isEmpty)
            Text(
              'No items in this section yet. Tap + Item to add content.',
              style: textStyle.copyWith(fontSize: 12, color: kTextMutedColor),
            )
          else
            _buildItemsContainer(),
        ],
      ),
    );
  }

  Widget _buildSectionHeader() {
    final isCallout = section.cardType == _SectionCardType.callout;
    final isHeading = section.cardType == _SectionCardType.heading;
    final displayTitle = section.showTitle ? section.title : 'Untitled Section';

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        if (isCallout)
          Icon(Icons.campaign_outlined, size: 16, color: kDarkColor)
        else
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
          child: Row(
            children: [
              Flexible(
                child: Text(
                  displayTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textStyle.copyWith(
                    fontSize: isHeading ? 13 : 12,
                    fontWeight: (isHeading || isCallout) ? extraBold : semiBold,
                    letterSpacing: isHeading ? 0.4 : 0,
                    color: kBlackColor,
                  ),
                ),
              ),
              if (!section.isVisible) ...[
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: kSurfaceMutedColor,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: kBorderColor, width: 1),
                  ),
                  child: Text(
                    'Hidden',
                    style: textStyle.copyWith(
                      fontSize: 9,
                      fontWeight: semiBold,
                      color: kTextMutedColor,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(width: 6),
        _MiniIconAction(
          icon: Icons.add,
          label: 'Item',
          color: kBlackColor,
          borderColor: kBorderColor,
          backgroundColor: kSurfaceMutedColor,
          onTap: onAddItem,
        ),
        const SizedBox(width: 4),
        _MiniIconOnlyAction(
          icon: Icons.edit_outlined,
          color: kBlackColor,
          borderColor: kBorderColor,
          backgroundColor: kWhiteColor,
          onTap: onEditSection,
        ),
        const SizedBox(width: 4),
        _MiniIconOnlyAction(
          icon: Icons.delete_outline,
          color: kRedColor,
          borderColor: kRedColor.withValues(alpha: 0.25),
          backgroundColor: kRedColor.withValues(alpha: 0.06),
          onTap: onDeleteSection,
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

            final child = InkWell(
              borderRadius: BorderRadius.circular(6),
              onTap: () => onTapItem(item),
              child: _DynamicSectionItemWidget(item: item, isLast: true),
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
                    (badge) => InkWell(
                      borderRadius: BorderRadius.circular(4),
                      onTap: () => onTapItem(badge),
                      child: _DynamicSectionItemWidget(
                        item: badge,
                        isLast: true,
                      ),
                    ),
                  )
                  .toList(growable: false),
            ),
          );
        }

        final singleItem = group.items.first;
        return InkWell(
          borderRadius: BorderRadius.circular(6),
          onTap: () => onTapItem(singleItem),
          child: _DynamicSectionItemWidget(item: singleItem, isLast: isLast),
        );
      }),
    );
  }
}

class _DynamicSectionItemWidget extends StatelessWidget {
  final _PreparedSectionItemData item;
  final bool isLast;

  const _DynamicSectionItemWidget({required this.item, required this.isLast});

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
          color: kDarkColor,
          borderRadius: 4,
        );

      case 'BADGE_CHECK':
      case 'BADGE_ICON':
        return _BadgeWidget(
          text: item.content,
          fontSize: 11,
          color: kDarkColor,
          borderRadius: 4,
          icon: Icons.check_circle_outline,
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
        style: textStyle.copyWith(
          fontSize: 12,
          height: 1.55,
          fontWeight: regular,
          color: kBlackColor,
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
                margin: const EdgeInsets.only(top: 5),
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: kDarkColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  content,
                  style: textStyle.copyWith(
                    fontSize: 12,
                    height: 1.5,
                    color: kBlackColor,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (!isLast)
          Divider(height: 8, thickness: 1, color: kSurfaceMutedColor),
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
            width: 22,
            child: Text(
              '$number.',
              style: textStyle.copyWith(
                fontSize: 12,
                fontWeight: bold,
                color: kDarkColor,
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
                  Icons.check_circle_outline,
                  size: 16,
                  color: kDarkColor,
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
          Divider(height: 12, thickness: 1, color: kSurfaceMutedColor),
      ],
    );
  }

  Widget _buildQuoteBox(String content) {
    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(bottom: isLast ? 0 : 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: kSurfaceMutedColor,
        borderRadius: const BorderRadius.only(
          topRight: Radius.circular(6),
          bottomRight: Radius.circular(6),
        ),
        border: Border(left: BorderSide(color: kDarkColor, width: 3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.format_quote, size: 16, color: kTextMutedColor),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              content,
              style: textStyle.copyWith(
                fontSize: 12,
                height: 1.5,
                fontStyle: FontStyle.italic,
                color: kGreyColor,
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
        color: kSurfaceMutedColor,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: kBorderColor, width: 1),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline, size: 16, color: kDarkColor),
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

class _HeaderActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isPrimary;
  final VoidCallback onTap;

  const _HeaderActionButton({
    required this.icon,
    required this.label,
    this.isPrimary = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(6),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: isPrimary ? kDarkColor : kSurfaceMutedColor,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: isPrimary ? kDarkColor : kBorderColor,
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 13, color: isPrimary ? kWhiteColor : kBlackColor),
            const SizedBox(width: 4),
            Text(
              label,
              style: textStyle.copyWith(
                fontSize: 11,
                fontWeight: semiBold,
                color: isPrimary ? kWhiteColor : kBlackColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniIconAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final Color borderColor;
  final Color backgroundColor;
  final VoidCallback onTap;

  const _MiniIconAction({
    required this.icon,
    required this.label,
    required this.color,
    required this.borderColor,
    required this.backgroundColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(4),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: borderColor, width: 1),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 12, color: color),
            const SizedBox(width: 4),
            Text(
              label,
              style: textStyle.copyWith(
                fontSize: 10,
                fontWeight: semiBold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniIconOnlyAction extends StatelessWidget {
  final IconData icon;
  final Color color;
  final Color borderColor;
  final Color backgroundColor;
  final VoidCallback onTap;

  const _MiniIconOnlyAction({
    required this.icon,
    required this.color,
    required this.borderColor,
    required this.backgroundColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(4),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: borderColor, width: 1),
        ),
        child: Icon(icon, size: 13, color: color),
      ),
    );
  }
}

class _SearchableDropdownOption<T> {
  final T value;
  final String label;
  final String? subtitle;
  final String? searchKeywords;
  final Widget? leading;

  const _SearchableDropdownOption({
    required this.value,
    required this.label,
    this.subtitle,
    this.searchKeywords,
    this.leading,
  });
}

class _SearchableDropdownField<T> extends StatelessWidget {
  final T? value;
  final List<_SearchableDropdownOption<T>> options;
  final String hintText;
  final String sheetTitle;
  final String searchHint;
  final ValueChanged<T> onChanged;
  final FormFieldValidator<T>? validator;

  const _SearchableDropdownField({
    super.key,
    required this.value,
    required this.options,
    required this.hintText,
    required this.sheetTitle,
    required this.searchHint,
    required this.onChanged,
    this.validator,
  });

  _SearchableDropdownOption<T>? _findSelected(T? currentValue) {
    if (currentValue == null) return null;
    for (final option in options) {
      if (option.value == currentValue) return option;
    }
    return null;
  }

  Future<void> _openPicker(
    BuildContext context,
    FormFieldState<T> fieldState,
  ) async {
    FocusScope.of(context).unfocus();
    final selected = await showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      backgroundColor: kWhiteColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(8)),
      ),
      builder: (_) => _SearchablePickerSheet<T>(
        title: sheetTitle,
        searchHint: searchHint,
        selectedValue: fieldState.value,
        options: options,
      ),
    );

    if (selected != null) {
      fieldState.didChange(selected);
      onChanged(selected);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FormField<T>(
      initialValue: value,
      validator: validator,
      builder: (fieldState) {
        final effectiveValue = fieldState.value ?? value;
        final selectedOption = _findSelected(effectiveValue);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: () => _openPicker(context, fieldState),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: kWhiteColor,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: fieldState.hasError ? kRedColor : kBorderColor,
                    width: 1,
                  ),
                ),
                child: Row(
                  children: [
                    if (selectedOption?.leading != null) ...[
                      selectedOption!.leading!,
                      const SizedBox(width: 8),
                    ],
                    Expanded(
                      child: Text(
                        selectedOption?.label ?? hintText,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textStyle.copyWith(
                          fontSize: 13,
                          fontWeight: medium,
                          color: selectedOption != null
                              ? kBlackColor
                              : kTextMutedColor,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(
                      Icons.keyboard_arrow_down,
                      size: 18,
                      color: kTextMutedColor,
                    ),
                  ],
                ),
              ),
            ),
            if (fieldState.hasError && fieldState.errorText != null) ...[
              const SizedBox(height: 6),
              Padding(
                padding: const EdgeInsets.only(left: 12),
                child: Text(
                  fieldState.errorText!,
                  style: textStyle.copyWith(
                    fontSize: 11,
                    fontWeight: regular,
                    color: kRedColor,
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _SearchablePickerSheet<T> extends StatefulWidget {
  final String title;
  final String searchHint;
  final T? selectedValue;
  final List<_SearchableDropdownOption<T>> options;

  const _SearchablePickerSheet({
    required this.title,
    required this.searchHint,
    required this.selectedValue,
    required this.options,
  });

  @override
  State<_SearchablePickerSheet<T>> createState() =>
      _SearchablePickerSheetState<T>();
}

class _SearchablePickerSheetState<T> extends State<_SearchablePickerSheet<T>> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocus = FocusNode();

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  List<_SearchableDropdownOption<T>> get _filteredOptions {
    final query = _searchController.text.trim().toLowerCase();
    if (query.isEmpty) return widget.options;

    return widget.options
        .where((option) {
          final labelMatch = option.label.toLowerCase().contains(query);
          final subtitleMatch = (option.subtitle ?? '').toLowerCase().contains(
            query,
          );
          final keywordMatch = (option.searchKeywords ?? '')
              .toLowerCase()
              .contains(query);
          return labelMatch || subtitleMatch || keywordMatch;
        })
        .toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredOptions;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 16,
          bottom: MediaQuery.of(context).viewInsets.bottom + 16,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    widget.title,
                    style: textStyle.copyWith(
                      fontSize: 15,
                      fontWeight: bold,
                      color: kBlackColor,
                    ),
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.close, size: 20, color: kBlackColor),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _searchController,
              focusNode: _searchFocus,
              onChanged: (_) => setState(() {}),
              style: textStyle.copyWith(
                fontSize: 13,
                fontWeight: medium,
                color: kBlackColor,
              ),
              decoration: InputDecoration(
                hintText: widget.searchHint,
                hintStyle: textStyle.copyWith(
                  fontSize: 13,
                  color: kTextMutedColor,
                ),
                prefixIcon: Icon(
                  Icons.search,
                  size: 18,
                  color: kTextMutedColor,
                ),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: Icon(
                          Icons.close,
                          size: 16,
                          color: kTextMutedColor,
                        ),
                        onPressed: () {
                          _searchController.clear();
                          setState(() {});
                        },
                      )
                    : null,
                filled: true,
                fillColor: kWhiteColor,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 11,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: kBorderColor, width: 1),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: kDarkColor, width: 1.2),
                ),
              ),
            ),
            const SizedBox(height: 12),
            ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.45,
              ),
              child: filtered.isEmpty
                  ? Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 24,
                      ),
                      decoration: BoxDecoration(
                        color: kSurfaceMutedColor,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: kBorderColor, width: 1),
                      ),
                      child: Text(
                        'No matching options found.',
                        textAlign: TextAlign.center,
                        style: textStyle.copyWith(
                          fontSize: 12,
                          color: kTextMutedColor,
                        ),
                      ),
                    )
                  : ListView.separated(
                      shrinkWrap: true,
                      itemCount: filtered.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 6),
                      itemBuilder: (_, index) {
                        final option = filtered[index];
                        final isSelected = option.value == widget.selectedValue;

                        return InkWell(
                          borderRadius: BorderRadius.circular(8),
                          onTap: () => Navigator.pop(context, option.value),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? kSurfaceMutedColor
                                  : kWhiteColor,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: isSelected ? kDarkColor : kBorderColor,
                                width: 1,
                              ),
                            ),
                            child: Row(
                              children: [
                                if (option.leading != null) ...[
                                  option.leading!,
                                  const SizedBox(width: 10),
                                ],
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        option.label,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: textStyle.copyWith(
                                          fontSize: 13,
                                          fontWeight: isSelected
                                              ? bold
                                              : medium,
                                          color: kBlackColor,
                                        ),
                                      ),
                                      if ((option.subtitle ?? '')
                                          .isNotEmpty) ...[
                                        const SizedBox(height: 2),
                                        Text(
                                          option.subtitle!,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: textStyle.copyWith(
                                            fontSize: 11,
                                            fontWeight: regular,
                                            color: kTextMutedColor,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                                if (isSelected) ...[
                                  const SizedBox(width: 8),
                                  Icon(
                                    Icons.check,
                                    size: 16,
                                    color: kDarkColor,
                                  ),
                                ],
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActivityFormSheet extends StatefulWidget {
  final int jobApplicationId;
  final JobApplicationActivityModel? activity;
  final void Function(String message, {bool isError}) onFeedback;

  const _ActivityFormSheet({
    required this.jobApplicationId,
    this.activity,
    required this.onFeedback,
  });

  @override
  State<_ActivityFormSheet> createState() => _ActivityFormSheetState();
}

class _ActivityFormSheetState extends State<_ActivityFormSheet> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _activityDateController;
  late TextEditingController _notesController;

  late FocusNode _notesFocus;

  late int _selectedStatus;
  bool _isSubmitting = false;

  bool get _isEdit => widget.activity?.id != null;

  List<JobApplicationStatus> get _statusOptions {
    final seen = <int>{};
    final items = <JobApplicationStatus>[];
    for (final st in JobApplicationStatus.values) {
      if (seen.add(st.code)) {
        items.add(st);
      }
    }
    return items;
  }

  List<_SearchableDropdownOption<int>> get _statusDropdownOptions {
    return _statusOptions
        .map((st) {
          final config = JobStatusHelper.getConfig(st);
          return _SearchableDropdownOption<int>(
            value: st.code,
            label: config.label,
            searchKeywords: '${st.code} ${st.name} ${config.label}',
            leading: Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: config.primary,
                shape: BoxShape.circle,
              ),
            ),
          );
        })
        .toList(growable: false);
  }

  @override
  void initState() {
    super.initState();
    final item = widget.activity;
    final options = _statusOptions;
    final availableCodes = options.map((e) => e.code).toSet();
    final rawStatus = item?.status ?? 1;
    _selectedStatus = availableCodes.contains(rawStatus)
        ? rawStatus
        : options.first.code;

    final initialDate = _isEdit
        ? Utils.formatInitialInputDateTime(
            item?.activityDate,
            referenceDate: Utils.parseDateTimeSafe(item?.createdAt),
          )
        : Utils.formatInputDateTime(DateTime.now());

    _activityDateController = TextEditingController(text: initialDate);
    _notesController = TextEditingController(text: item?.notes ?? '');

    _notesFocus = FocusNode();
  }

  @override
  void dispose() {
    _activityDateController.dispose();
    _notesController.dispose();
    _notesFocus.dispose();
    super.dispose();
  }

  Future<void> _pickDateTime() async {
    FocusScope.of(context).unfocus();
    final initial =
        Utils.parseInputDateTime(_activityDateController.text) ??
        DateTime.now();

    final pickedDate = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: kDarkColor,
              onPrimary: kWhiteColor,
              surface: kWhiteColor,
              onSurface: kBlackColor,
            ),
            dialogTheme: DialogThemeData(
              backgroundColor: kWhiteColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
                side: BorderSide(color: kBorderColor, width: 1),
              ),
            ),
          ),
          child: child!,
        );
      },
    );

    if (pickedDate == null || !mounted) return;

    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
      builder: (context, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
          child: Theme(
            data: Theme.of(context).copyWith(
              colorScheme: ColorScheme.light(
                primary: kDarkColor,
                onPrimary: kWhiteColor,
                surface: kWhiteColor,
                onSurface: kBlackColor,
              ),
              dialogTheme: DialogThemeData(
                backgroundColor: kWhiteColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                  side: BorderSide(color: kBorderColor, width: 1),
                ),
              ),
            ),
            child: child!,
          ),
        );
      },
    );

    if (!mounted) return;
    final resolvedTime = pickedTime ?? TimeOfDay.fromDateTime(initial);
    final combined = DateTime(
      pickedDate.year,
      pickedDate.month,
      pickedDate.day,
      resolvedTime.hour,
      resolvedTime.minute,
    );

    setState(() {
      _activityDateController.text = Utils.formatInputDateTime(combined);
    });
  }

  Future<void> _submit() async {
    if (_isSubmitting) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _isSubmitting = true);

    final existingType = (widget.activity?.activityType ?? '').trim();
    final resolvedActivityType = _isEdit
        ? (existingType.isNotEmpty ? existingType : 'JOB_UPDATED')
        : 'JOB_UPDATED';

    final payload = JobApplicationActivityModel(
      id: widget.activity?.id,
      jobApplicationId: widget.jobApplicationId,
      activityType: resolvedActivityType,
      status: _selectedStatus,
      activityDate: _activityDateController.text.trim(),
      notes: _notesController.text.trim(),
      path: widget.activity?.path,
      ipAddress: widget.activity?.ipAddress,
      userAgent: widget.activity?.userAgent,
    );

    try {
      final cubit = context.read<JobApplicationFindCubit>();
      final res = _isEdit
          ? await cubit.updateActivity(widget.activity!.id!, payload)
          : await cubit.createActivity(payload);

      if (!mounted) return;
      setState(() => _isSubmitting = false);

      if (res.status == true) {
        final message =
            res.message ?? (_isEdit ? 'Activity updated.' : 'Activity added.');
        await Navigator.maybePop(context, true);
        widget.onFeedback(message);
      } else {
        widget.onFeedback(
          res.message ?? 'Failed to save activity.',
          isError: true,
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      widget.onFeedback('Failed to save activity: $e', isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 16,
          bottom: MediaQuery.of(context).viewInsets.bottom + 16,
        ),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        _isEdit ? 'Edit Pipeline Stage' : 'Add Pipeline Stage',
                        style: textStyle.copyWith(
                          fontSize: 15,
                          fontWeight: bold,
                          color: kBlackColor,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.close, size: 20, color: kBlackColor),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Activity Date & Time *',
                  style: textStyle.copyWith(
                    fontSize: 12,
                    fontWeight: semiBold,
                    color: kBlackColor,
                  ),
                ),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _activityDateController,
                  readOnly: true,
                  onTap: _pickDateTime,
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) {
                      return 'Activity date is required';
                    }
                    return null;
                  },
                  style: textStyle.copyWith(
                    fontSize: 13,
                    fontWeight: medium,
                    color: kBlackColor,
                  ),
                  decoration: InputDecoration(
                    hintText: 'dd/MM/yyyy HH:mm',
                    prefixIcon: Icon(
                      Icons.calendar_today_outlined,
                      size: 17,
                      color: kDarkColor,
                    ),
                    filled: true,
                    fillColor: kWhiteColor,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 12,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: kBorderColor, width: 1),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: kDarkColor, width: 1.2),
                    ),
                    errorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: kRedColor, width: 1),
                    ),
                    focusedErrorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: kRedColor, width: 1.2),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Status *',
                  style: textStyle.copyWith(
                    fontSize: 12,
                    fontWeight: semiBold,
                    color: kBlackColor,
                  ),
                ),
                const SizedBox(height: 6),
                _SearchableDropdownField<int>(
                  value: _selectedStatus,
                  options: _statusDropdownOptions,
                  hintText: 'Select status',
                  sheetTitle: 'Select Status',
                  searchHint: 'Search status...',
                  onChanged: (val) {
                    setState(() {
                      _selectedStatus = val;
                    });
                  },
                  validator: (val) {
                    if (val == null) {
                      return 'Status is required';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                Text(
                  'Notes',
                  style: textStyle.copyWith(
                    fontSize: 12,
                    fontWeight: semiBold,
                    color: kBlackColor,
                  ),
                ),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _notesController,
                  focusNode: _notesFocus,
                  maxLines: 3,
                  textInputAction: TextInputAction.done,
                  style: textStyle.copyWith(
                    fontSize: 13,
                    fontWeight: medium,
                    color: kBlackColor,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Interview notes, schedule link, or outcome...',
                    hintStyle: textStyle.copyWith(
                      fontSize: 13,
                      color: kTextMutedColor,
                    ),
                    filled: true,
                    fillColor: kWhiteColor,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 12,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: kBorderColor, width: 1),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: kDarkColor, width: 1.2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                ButtonWidget(
                  text: _isEdit ? 'Save Changes' : 'Add Stage',
                  loadingText: _isEdit ? 'Saving...' : 'Adding...',
                  isLoading: _isSubmitting,
                  color: kDarkColor,
                  borderRadius: 8,
                  onPressed: _submit,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionFormSheet extends StatefulWidget {
  final int jobApplicationId;
  final int defaultDisplayOrder;
  final JobApplicationSectionModel? section;
  final void Function(String message, {bool isError}) onFeedback;

  const _SectionFormSheet({
    required this.jobApplicationId,
    required this.defaultDisplayOrder,
    this.section,
    required this.onFeedback,
  });

  @override
  State<_SectionFormSheet> createState() => _SectionFormSheetState();
}

class _SectionFormSheetState extends State<_SectionFormSheet> {
  static const List<String> _sectionTypes = [
    'TEXT',
    'HEADING',
    'CALLOUT',
    'H_SCROLL',
  ];

  static const List<String> _titleSuggestions = [
    'Job Description',
    'Requirements',
    'Tech Stack',
    'Benefits',
    'Notes',
  ];

  final _formKey = GlobalKey<FormState>();

  late TextEditingController _titleController;
  late TextEditingController _orderController;
  late String _selectedType;
  late bool _isVisible;
  bool _isSubmitting = false;

  bool get _isEdit => widget.section?.id != null;

  List<_SearchableDropdownOption<String>> get _sectionTypeOptions {
    return _sectionTypes
        .map((type) {
          switch (type) {
            case 'HEADING':
              return _SearchableDropdownOption<String>(
                value: type,
                label: type,
                subtitle: 'Emphasized section header card',
                leading: Icon(
                  Icons.title_outlined,
                  size: 16,
                  color: kDarkColor,
                ),
              );
            case 'CALLOUT':
              return _SearchableDropdownOption<String>(
                value: type,
                label: type,
                subtitle: 'Highlighted callout card',
                leading: Icon(
                  Icons.campaign_outlined,
                  size: 16,
                  color: kDarkColor,
                ),
              );
            case 'H_SCROLL':
              return _SearchableDropdownOption<String>(
                value: type,
                label: type,
                subtitle: 'Horizontal scrolling item row',
                leading: Icon(
                  Icons.view_carousel_outlined,
                  size: 16,
                  color: kDarkColor,
                ),
              );
            case 'TEXT':
            default:
              return _SearchableDropdownOption<String>(
                value: type,
                label: type,
                subtitle: 'Standard vertical card layout',
                leading: Icon(
                  Icons.notes_outlined,
                  size: 16,
                  color: kDarkColor,
                ),
              );
          }
        })
        .toList(growable: false);
  }

  @override
  void initState() {
    super.initState();
    final sec = widget.section;
    _titleController = TextEditingController(text: sec?.title ?? '');
    _orderController = TextEditingController(
      text: (sec?.displayOrder ?? widget.defaultDisplayOrder).toString(),
    );
    final rawType = (sec?.sectionType ?? 'TEXT').toUpperCase().trim();
    _selectedType = _sectionTypes.contains(rawType) ? rawType : 'TEXT';
    _isVisible = (sec?.visibility ?? 1) == 1;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _orderController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isSubmitting) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    FocusScope.of(context).unfocus();
    setState(() => _isSubmitting = true);

    final order =
        Utils.toIntSafe(_orderController.text.trim()) ??
        widget.defaultDisplayOrder;

    final payload = JobApplicationSectionModel(
      id: widget.section?.id,
      jobApplicationId: widget.jobApplicationId,
      sectionType: _selectedType,
      title: _titleController.text.trim(),
      displayOrder: order,
      visibility: _isVisible ? 1 : 0,
    );

    final cubit = context.read<JobApplicationFindCubit>();
    final res = _isEdit
        ? await cubit.updateSection(widget.section!.id!, payload)
        : await cubit.createSection(payload);

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (res.status == true) {
      Navigator.pop(context, true);
      widget.onFeedback(
        res.message ?? (_isEdit ? 'Section updated.' : 'Section created.'),
      );
    } else {
      widget.onFeedback(
        res.message ?? 'Failed to save section.',
        isError: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 16,
          bottom: MediaQuery.of(context).viewInsets.bottom + 16,
        ),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        _isEdit ? 'Edit Section' : 'New Section',
                        style: textStyle.copyWith(
                          fontSize: 15,
                          fontWeight: bold,
                          color: kBlackColor,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.close, size: 20, color: kBlackColor),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Section Title *',
                  style: textStyle.copyWith(
                    fontSize: 12,
                    fontWeight: semiBold,
                    color: kBlackColor,
                  ),
                ),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _titleController,
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) {
                      return 'Section title is required';
                    }
                    return null;
                  },
                  style: textStyle.copyWith(
                    fontSize: 13,
                    fontWeight: medium,
                    color: kBlackColor,
                  ),
                  decoration: InputDecoration(
                    hintText: 'e.g. Requirements',
                    hintStyle: textStyle.copyWith(
                      fontSize: 13,
                      color: kTextMutedColor,
                    ),
                    filled: true,
                    fillColor: kWhiteColor,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 12,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: kBorderColor, width: 1),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: kDarkColor, width: 1.2),
                    ),
                    errorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: kRedColor, width: 1),
                    ),
                    focusedErrorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: kRedColor, width: 1.2),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: _titleSuggestions.map((title) {
                    return InkWell(
                      borderRadius: BorderRadius.circular(6),
                      onTap: () {
                        setState(() {
                          _titleController.text = title;
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: kSurfaceMutedColor,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: kBorderColor, width: 1),
                        ),
                        child: Text(
                          title,
                          style: textStyle.copyWith(
                            fontSize: 11,
                            fontWeight: semiBold,
                            color: kBlackColor,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 14),
                Text(
                  'Section Layout Type',
                  style: textStyle.copyWith(
                    fontSize: 12,
                    fontWeight: semiBold,
                    color: kBlackColor,
                  ),
                ),
                const SizedBox(height: 6),
                _SearchableDropdownField<String>(
                  value: _selectedType,
                  options: _sectionTypeOptions,
                  hintText: 'Select layout type',
                  sheetTitle: 'Select Section Layout Type',
                  searchHint: 'Search layout type...',
                  onChanged: (type) {
                    setState(() {
                      _selectedType = type;
                    });
                  },
                ),
                const SizedBox(height: 14),
                Text(
                  'Display Order',
                  style: textStyle.copyWith(
                    fontSize: 12,
                    fontWeight: semiBold,
                    color: kBlackColor,
                  ),
                ),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _orderController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  style: textStyle.copyWith(
                    fontSize: 13,
                    fontWeight: medium,
                    color: kBlackColor,
                  ),
                  decoration: InputDecoration(
                    hintText: '1',
                    filled: true,
                    fillColor: kWhiteColor,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 12,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: kBorderColor, width: 1),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: kDarkColor, width: 1.2),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: kSurfaceMutedColor,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: kBorderColor, width: 1),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Visible Title',
                              style: textStyle.copyWith(
                                fontSize: 13,
                                fontWeight: semiBold,
                                color: kBlackColor,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Show/Hide title in the section card',
                              style: textStyle.copyWith(
                                fontSize: 11,
                                color: kTextMutedColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Switch(
                        value: _isVisible,
                        activeColor: kWhiteColor,
                        activeTrackColor: kDarkColor,
                        inactiveThumbColor: kWhiteColor,
                        inactiveTrackColor: kBorderColor,
                        onChanged: (val) => setState(() => _isVisible = val),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                ButtonWidget(
                  text: _isEdit ? 'Save Section' : 'Create Section',
                  loadingText: _isEdit ? 'Saving...' : 'Creating...',
                  isLoading: _isSubmitting,
                  color: kDarkColor,
                  borderRadius: 8,
                  onPressed: _submit,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionItemFormSheet extends StatefulWidget {
  final int sectionId;
  final String sectionTitle;
  final int defaultDisplayOrder;
  final JobApplicationSectionItemModel? item;
  final void Function(String message, {bool isError}) onFeedback;

  const _SectionItemFormSheet({
    required this.sectionId,
    required this.sectionTitle,
    required this.defaultDisplayOrder,
    this.item,
    required this.onFeedback,
  });

  @override
  State<_SectionItemFormSheet> createState() => _SectionItemFormSheetState();
}

class _SectionItemFormSheetState extends State<_SectionItemFormSheet> {
  static const List<String> _itemTypes = [
    'PARAGRAPH',
    'UNORDERED_LIST',
    'ORDERED_LIST',
    'CHECKLIST',
    'BADGE',
    'BADGE_CHECK',
    'QUOTE',
    'CALLOUT',
  ];

  final _formKey = GlobalKey<FormState>();

  late TextEditingController _contentController;
  late TextEditingController _orderController;
  late String _selectedType;
  bool _isSubmitting = false;

  bool get _isEdit => widget.item?.id != null;

  List<_SearchableDropdownOption<String>> get _itemTypeOptions {
    return _itemTypes
        .map((type) {
          switch (type) {
            case 'UNORDERED_LIST':
              return _SearchableDropdownOption<String>(
                value: type,
                label: type,
                subtitle: 'Bulleted list item',
                leading: Icon(
                  Icons.format_list_bulleted_outlined,
                  size: 16,
                  color: kDarkColor,
                ),
              );
            case 'ORDERED_LIST':
              return _SearchableDropdownOption<String>(
                value: type,
                label: type,
                subtitle: 'Numbered list item',
                leading: Icon(
                  Icons.format_list_numbered_outlined,
                  size: 16,
                  color: kDarkColor,
                ),
              );
            case 'CHECKLIST':
              return _SearchableDropdownOption<String>(
                value: type,
                label: type,
                subtitle: 'Checkmark requirement item',
                leading: Icon(
                  Icons.check_circle_outline,
                  size: 16,
                  color: kDarkColor,
                ),
              );
            case 'BADGE':
              return _SearchableDropdownOption<String>(
                value: type,
                label: type,
                subtitle: 'Compact tag badge',
                leading: Icon(Icons.label_outline, size: 16, color: kDarkColor),
              );
            case 'BADGE_CHECK':
              return _SearchableDropdownOption<String>(
                value: type,
                label: type,
                subtitle: 'Tag badge with check icon',
                leading: Icon(
                  Icons.verified_outlined,
                  size: 16,
                  color: kDarkColor,
                ),
              );
            case 'QUOTE':
              return _SearchableDropdownOption<String>(
                value: type,
                label: type,
                subtitle: 'Left-bordered quote block',
                leading: Icon(
                  Icons.format_quote_outlined,
                  size: 16,
                  color: kDarkColor,
                ),
              );
            case 'CALLOUT':
              return _SearchableDropdownOption<String>(
                value: type,
                label: type,
                subtitle: 'Info callout box',
                leading: Icon(Icons.info_outline, size: 16, color: kDarkColor),
              );
            case 'PARAGRAPH':
            default:
              return _SearchableDropdownOption<String>(
                value: type,
                label: type,
                subtitle: 'Plain text block',
                leading: Icon(
                  Icons.subject_outlined,
                  size: 16,
                  color: kDarkColor,
                ),
              );
          }
        })
        .toList(growable: false);
  }

  @override
  void initState() {
    super.initState();
    final it = widget.item;
    _contentController = TextEditingController(text: it?.content ?? '');
    _orderController = TextEditingController(
      text: (it?.displayOrder ?? widget.defaultDisplayOrder).toString(),
    );
    final rawType = (it?.itemType ?? 'UNORDERED_LIST').toUpperCase().trim();
    _selectedType = _itemTypes.contains(rawType) ? rawType : 'PARAGRAPH';
  }

  @override
  void dispose() {
    _contentController.dispose();
    _orderController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isSubmitting) return;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    FocusScope.of(context).unfocus();
    setState(() => _isSubmitting = true);

    final order =
        Utils.toIntSafe(_orderController.text.trim()) ??
        widget.defaultDisplayOrder;

    final payload = JobApplicationSectionItemModel(
      id: widget.item?.id,
      jobApplicationSectionId: widget.sectionId,
      itemType: _selectedType,
      content: _contentController.text.trim(),
      displayOrder: order,
    );

    final cubit = context.read<JobApplicationFindCubit>();
    final res = _isEdit
        ? await cubit.updateSectionItem(widget.item!.id!, payload)
        : await cubit.createSectionItem(payload);

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (res.status == true) {
      Navigator.pop(context, true);
      widget.onFeedback(
        res.message ?? (_isEdit ? 'Item updated.' : 'Item added.'),
      );
    } else {
      widget.onFeedback(res.message ?? 'Failed to save item.', isError: true);
    }
  }

  Future<void> _deleteItem() async {
    final id = widget.item?.id;
    if (id == null || _isSubmitting) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: kWhiteColor,
        surfaceTintColor: kTransparentColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: BorderSide(color: kBorderColor, width: 1),
        ),
        title: Text(
          'Delete Item',
          style: textStyle.copyWith(
            fontSize: 16,
            fontWeight: bold,
            color: kBlackColor,
          ),
        ),
        content: Text(
          'Move this item to trash?',
          style: textStyle.copyWith(
            fontSize: 13,
            color: kGreyColor,
            height: 1.5,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(
              'Cancel',
              style: textStyle.copyWith(
                fontSize: 13,
                fontWeight: semiBold,
                color: kGreyColor,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: kRedColor,
              foregroundColor: kWhiteColor,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6),
              ),
            ),
            child: Text(
              'Delete',
              style: textStyle.copyWith(
                fontSize: 13,
                fontWeight: semiBold,
                color: kWhiteColor,
              ),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;
    setState(() => _isSubmitting = true);

    final res = await context.read<JobApplicationFindCubit>().deleteSectionItem(
      id,
    );

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (res.status == true) {
      Navigator.pop(context, true);
      widget.onFeedback(res.message ?? 'Item moved to trash.');
    } else {
      widget.onFeedback(res.message ?? 'Failed to delete item.', isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 16,
          bottom: MediaQuery.of(context).viewInsets.bottom + 16,
        ),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _isEdit ? 'Edit Section Item' : 'Add Section Item',
                            style: textStyle.copyWith(
                              fontSize: 15,
                              fontWeight: bold,
                              color: kBlackColor,
                            ),
                          ),
                          Text(
                            widget.sectionTitle,
                            style: textStyle.copyWith(
                              fontSize: 11,
                              color: kTextMutedColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.close, size: 20, color: kBlackColor),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  'Item Format Type',
                  style: textStyle.copyWith(
                    fontSize: 12,
                    fontWeight: semiBold,
                    color: kBlackColor,
                  ),
                ),
                const SizedBox(height: 6),
                _SearchableDropdownField<String>(
                  value: _selectedType,
                  options: _itemTypeOptions,
                  hintText: 'Select format type',
                  sheetTitle: 'Select Item Format Type',
                  searchHint: 'Search format type...',
                  onChanged: (type) {
                    setState(() {
                      _selectedType = type;
                    });
                  },
                ),
                const SizedBox(height: 14),
                Text(
                  'Content *',
                  style: textStyle.copyWith(
                    fontSize: 12,
                    fontWeight: semiBold,
                    color: kBlackColor,
                  ),
                ),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _contentController,
                  maxLines: 4,
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) {
                      return 'Content is required';
                    }
                    return null;
                  },
                  style: textStyle.copyWith(
                    fontSize: 13,
                    fontWeight: medium,
                    color: kBlackColor,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Enter item text or badge label...',
                    hintStyle: textStyle.copyWith(
                      fontSize: 13,
                      color: kTextMutedColor,
                    ),
                    filled: true,
                    fillColor: kWhiteColor,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 12,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: kBorderColor, width: 1),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: kDarkColor, width: 1.2),
                    ),
                    errorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: kRedColor, width: 1),
                    ),
                    focusedErrorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: kRedColor, width: 1.2),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Display Order',
                  style: textStyle.copyWith(
                    fontSize: 12,
                    fontWeight: semiBold,
                    color: kBlackColor,
                  ),
                ),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _orderController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  style: textStyle.copyWith(
                    fontSize: 13,
                    fontWeight: medium,
                    color: kBlackColor,
                  ),
                  decoration: InputDecoration(
                    hintText: '1',
                    filled: true,
                    fillColor: kWhiteColor,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 12,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: kBorderColor, width: 1),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: kDarkColor, width: 1.2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                ButtonWidget(
                  text: _isEdit ? 'Save Item' : 'Add Item',
                  loadingText: _isEdit ? 'Saving...' : 'Adding...',
                  isLoading: _isSubmitting,
                  color: kDarkColor,
                  borderRadius: 8,
                  onPressed: _submit,
                ),
                if (_isEdit) ...[
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: _isSubmitting ? null : _deleteItem,
                      icon: Icon(
                        Icons.delete_outline,
                        size: 16,
                        color: kRedColor,
                      ),
                      label: Text(
                        'Delete Item',
                        style: textStyle.copyWith(
                          fontSize: 13,
                          fontWeight: semiBold,
                          color: kRedColor,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(
                          color: kRedColor.withValues(alpha: 0.3),
                          width: 1,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TrashedActivitiesSheet extends StatefulWidget {
  final int jobApplicationId;
  final void Function(String message, {bool isError}) onFeedback;

  const _TrashedActivitiesSheet({
    required this.jobApplicationId,
    required this.onFeedback,
  });

  @override
  State<_TrashedActivitiesSheet> createState() =>
      _TrashedActivitiesSheetState();
}

class _TrashedActivitiesSheetState extends State<_TrashedActivitiesSheet> {
  List<JobApplicationActivityModel> _items = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _isLoading = true);
    final res = await JobApplicationActivityService().list(
      page: '1',
      perPage: '50',
      jobApplicationId: widget.jobApplicationId,
      onlyTrashed: true,
    );
    if (!mounted) return;
    setState(() {
      _isLoading = false;
      _items = res.data ?? [];
    });
  }

  Future<void> _restore(int id) async {
    if (_isLoading) return;
    setState(() => _isLoading = true);
    final res = await context.read<JobApplicationFindCubit>().restoreActivity(
      id,
    );
    if (!mounted) return;
    widget.onFeedback(
      res.message ?? 'Activity restored.',
      isError: res.status != true,
    );
    if (res.status == true) {
      await _load();
    } else {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _forceDelete(int id) async {
    if (_isLoading) return;
    setState(() => _isLoading = true);
    final res = await context
        .read<JobApplicationFindCubit>()
        .forceDeleteActivity(id);
    if (!mounted) return;
    widget.onFeedback(
      res.message ?? 'Activity permanently deleted.',
      isError: res.status != true,
    );
    if (res.status == true) {
      await _load();
    } else {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Trashed Pipeline Activities',
                    style: textStyle.copyWith(
                      fontSize: 15,
                      fontWeight: bold,
                      color: kBlackColor,
                    ),
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.close, size: 20, color: kBlackColor),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (_isLoading)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Center(
                  child: SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: kDarkColor,
                    ),
                  ),
                ),
              )
            else if (_items.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Center(
                  child: Text(
                    'No trashed activities found.',
                    style: textStyle.copyWith(
                      fontSize: 12,
                      color: kTextMutedColor,
                    ),
                  ),
                ),
              )
            else
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.5,
                ),
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: _items.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (_, index) {
                    final item = _items[index];
                    final status = JobApplicationStatus.fromInt(
                      item.status ?? 1,
                    );
                    final label = JobStatusHelper.getConfig(status).label;
                    return Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: kSurfaceMutedColor,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: kBorderColor, width: 1),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                label,
                                style: textStyle.copyWith(
                                  fontSize: 12,
                                  fontWeight: bold,
                                  color: kBlackColor,
                                ),
                              ),
                              Text(
                                Utils.formatDateTime(item.activityDate),
                                style: textStyle.copyWith(
                                  fontSize: 11,
                                  color: kTextMutedColor,
                                ),
                              ),
                            ],
                          ),
                          if ((item.notes ?? '').isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              item.notes!,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: textStyle.copyWith(
                                fontSize: 11,
                                color: kGreyColor,
                              ),
                            ),
                          ],
                          if (item.id != null) ...[
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Expanded(
                                  child: _CardActionButton(
                                    label: 'Restore',
                                    icon: Icons.restore_outlined,
                                    textColor: kSuccessColor,
                                    borderColor: kSuccessColor.withValues(
                                      alpha: 0.3,
                                    ),
                                    backgroundColor: kSuccessColor.withValues(
                                      alpha: 0.08,
                                    ),
                                    onTap: () => _restore(item.id!),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: _CardActionButton(
                                    label: 'Force Delete',
                                    icon: Icons.delete_forever_outlined,
                                    textColor: kRedColor,
                                    borderColor: kRedColor.withValues(
                                      alpha: 0.25,
                                    ),
                                    backgroundColor: kRedColor.withValues(
                                      alpha: 0.07,
                                    ),
                                    onTap: () => _forceDelete(item.id!),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _TrashedSectionsSheet extends StatefulWidget {
  final int jobApplicationId;
  final List<JobApplicationSectionModel> sections;
  final void Function(String message, {bool isError}) onFeedback;

  const _TrashedSectionsSheet({
    required this.jobApplicationId,
    required this.sections,
    required this.onFeedback,
  });

  @override
  State<_TrashedSectionsSheet> createState() => _TrashedSectionsSheetState();
}

class _TrashedSectionsSheetState extends State<_TrashedSectionsSheet> {
  List<JobApplicationSectionModel> _trashedSections = [];
  List<JobApplicationSectionItemModel> _trashedItems = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _isLoading = true);

    final sectionRes = await JobApplicationSectionService().list(
      page: '1',
      perPage: '50',
      jobApplicationId: widget.jobApplicationId,
      onlyTrashed: true,
    );

    final activeSectionIds = widget.sections
        .map((s) => s.id)
        .whereType<int>()
        .toSet();

    final itemRes = await JobApplicationSectionItemService().list(
      page: '1',
      perPage: '100',
      onlyTrashed: true,
    );

    final filteredItems = (itemRes.data ?? [])
        .where(
          (it) =>
              it.jobApplicationSectionId != null &&
              activeSectionIds.contains(it.jobApplicationSectionId),
        )
        .toList();

    if (!mounted) return;
    setState(() {
      _isLoading = false;
      _trashedSections = sectionRes.data ?? [];
      _trashedItems = filteredItems;
    });
  }

  Future<void> _restoreSection(int id) async {
    if (_isLoading) return;
    setState(() => _isLoading = true);
    final res = await context.read<JobApplicationFindCubit>().restoreSection(
      id,
    );
    if (!mounted) return;
    widget.onFeedback(
      res.message ?? 'Section restored.',
      isError: res.status != true,
    );
    if (res.status == true) {
      await _load();
    } else {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _forceDeleteSection(int id) async {
    if (_isLoading) return;
    setState(() => _isLoading = true);
    final res = await context
        .read<JobApplicationFindCubit>()
        .forceDeleteSection(id);
    if (!mounted) return;
    widget.onFeedback(
      res.message ?? 'Section permanently deleted.',
      isError: res.status != true,
    );
    if (res.status == true) {
      await _load();
    } else {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _restoreItem(int id) async {
    if (_isLoading) return;
    setState(() => _isLoading = true);
    final res = await context
        .read<JobApplicationFindCubit>()
        .restoreSectionItem(id);
    if (!mounted) return;
    widget.onFeedback(
      res.message ?? 'Item restored.',
      isError: res.status != true,
    );
    if (res.status == true) {
      await _load();
    } else {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _forceDeleteItem(int id) async {
    if (_isLoading) return;
    setState(() => _isLoading = true);
    final res = await context
        .read<JobApplicationFindCubit>()
        .forceDeleteSectionItem(id);
    if (!mounted) return;
    widget.onFeedback(
      res.message ?? 'Item permanently deleted.',
      isError: res.status != true,
    );
    if (res.status == true) {
      await _load();
    } else {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEmpty = _trashedSections.isEmpty && _trashedItems.isEmpty;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Trashed Sections & Items',
                    style: textStyle.copyWith(
                      fontSize: 15,
                      fontWeight: bold,
                      color: kBlackColor,
                    ),
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.close, size: 20, color: kBlackColor),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (_isLoading)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Center(
                  child: SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: kDarkColor,
                    ),
                  ),
                ),
              )
            else if (isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Center(
                  child: Text(
                    'No trashed sections or items found.',
                    style: textStyle.copyWith(
                      fontSize: 12,
                      color: kTextMutedColor,
                    ),
                  ),
                ),
              )
            else
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height * 0.55,
                ),
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    if (_trashedSections.isNotEmpty) ...[
                      Text(
                        'SECTIONS',
                        style: textStyle.copyWith(
                          fontSize: 11,
                          fontWeight: bold,
                          color: kTextMutedColor,
                        ),
                      ),
                      const SizedBox(height: 6),
                      ..._trashedSections.map((sec) {
                        return Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: kSurfaceMutedColor,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: kBorderColor, width: 1),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                sec.title ?? 'Untitled Section',
                                style: textStyle.copyWith(
                                  fontSize: 13,
                                  fontWeight: bold,
                                  color: kBlackColor,
                                ),
                              ),
                              if (sec.id != null) ...[
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    Expanded(
                                      child: _CardActionButton(
                                        label: 'Restore',
                                        icon: Icons.restore_outlined,
                                        textColor: kSuccessColor,
                                        borderColor: kSuccessColor.withValues(
                                          alpha: 0.3,
                                        ),
                                        backgroundColor: kSuccessColor
                                            .withValues(alpha: 0.08),
                                        onTap: () => _restoreSection(sec.id!),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: _CardActionButton(
                                        label: 'Force Delete',
                                        icon: Icons.delete_forever_outlined,
                                        textColor: kRedColor,
                                        borderColor: kRedColor.withValues(
                                          alpha: 0.25,
                                        ),
                                        backgroundColor: kRedColor.withValues(
                                          alpha: 0.07,
                                        ),
                                        onTap: () =>
                                            _forceDeleteSection(sec.id!),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        );
                      }),
                    ],
                    if (_trashedItems.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        'SECTION ITEMS',
                        style: textStyle.copyWith(
                          fontSize: 11,
                          fontWeight: bold,
                          color: kTextMutedColor,
                        ),
                      ),
                      const SizedBox(height: 6),
                      ..._trashedItems.map((it) {
                        return Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: kSurfaceMutedColor,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: kBorderColor, width: 1),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                it.content ?? '',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: textStyle.copyWith(
                                  fontSize: 12,
                                  color: kBlackColor,
                                ),
                              ),
                              if (it.id != null) ...[
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    Expanded(
                                      child: _CardActionButton(
                                        label: 'Restore',
                                        icon: Icons.restore_outlined,
                                        textColor: kSuccessColor,
                                        borderColor: kSuccessColor.withValues(
                                          alpha: 0.3,
                                        ),
                                        backgroundColor: kSuccessColor
                                            .withValues(alpha: 0.08),
                                        onTap: () => _restoreItem(it.id!),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: _CardActionButton(
                                        label: 'Force Delete',
                                        icon: Icons.delete_forever_outlined,
                                        textColor: kRedColor,
                                        borderColor: kRedColor.withValues(
                                          alpha: 0.25,
                                        ),
                                        backgroundColor: kRedColor.withValues(
                                          alpha: 0.07,
                                        ),
                                        onTap: () => _forceDeleteItem(it.id!),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        );
                      }),
                    ],
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _LoadingCardWidget extends StatelessWidget {
  const _LoadingCardWidget();

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: kSurfaceMutedColor,
      highlightColor: kBorderColor,
      child: Container(
        height: 140,
        decoration: BoxDecoration(
          color: kWhiteColor,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: kBorderColor, width: 1),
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
    this.borderRadius = 4,
    this.fontWeight = FontWeight.w500,
    this.fontSize = 10,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: kSurfaceMutedColor,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: kBorderColor, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: fontSize + 1, color: kTextMutedColor),
            const SizedBox(width: 5),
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

class _JobApplicationTailoredCvCardWidget extends StatelessWidget {
  final JobApplicationModel application;
  final void Function(String message, {bool isError}) onFeedback;

  const _JobApplicationTailoredCvCardWidget({
    required this.application,
    required this.onFeedback,
  });

  bool get _hasReferenceCv => (application.cvUrl ?? '').trim().isNotEmpty;

  Future<void> _openGenerateSheet(BuildContext context) async {
    final appId = application.id;
    if (appId == null) return;

    if (!_hasReferenceCv) {
      onFeedback(
        'Please attach a Google Drive CV URL on this application first.',
        isError: true,
      );
      return;
    }

    final created = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: kWhiteColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(8)),
      ),
      builder: (_) => _TailoredCvGenerateSheet(
        application: application,
        onFeedback: onFeedback,
      ),
    );

    if (created == true && context.mounted) {
      await context.read<JobApplicationFindCubit>().reloadCurrent();
    }
  }

  Future<void> _openDetailSheet(
    BuildContext context,
    JobApplicationTailoredCvModel item,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: kWhiteColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(8)),
      ),
      builder: (_) =>
          _TailoredCvDetailSheet(initialItem: item, onFeedback: onFeedback),
    );

    if (context.mounted) {
      final tailoredCvCubit = context.read<JobApplicationTailoredCvCubit>();
      final findCubit = context.read<JobApplicationFindCubit>();
      await tailoredCvCubit.reloadCurrent();
      await findCubit.reloadCurrent();
    }
  }

  Future<void> _confirmDelete(
    BuildContext context,
    JobApplicationTailoredCvModel item,
  ) async {
    final id = item.id;
    if (id == null) return;

    bool isSubmitting = false;
    final res = await showDialog<ApiReturnValueModel<bool>>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => StatefulBuilder(
        builder: (_, setDialogState) => PopScope(
          canPop: !isSubmitting,
          child: AlertDialog(
            backgroundColor: kWhiteColor,
            surfaceTintColor: kTransparentColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
              side: BorderSide(color: kBorderColor, width: 1),
            ),
            title: Text(
              'Delete Tailored CV',
              style: textStyle.copyWith(
                fontSize: 16,
                fontWeight: bold,
                color: kBlackColor,
              ),
            ),
            content: Text(
              'Delete this Tailored CV record (${item.model?.isNotEmpty == true ? item.model : 'Default Model'})?',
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
                child: Text(
                  'Cancel',
                  style: textStyle.copyWith(
                    fontSize: 13,
                    fontWeight: semiBold,
                    color: kGreyColor,
                  ),
                ),
              ),
              ElevatedButton(
                onPressed: isSubmitting
                    ? null
                    : () async {
                        setDialogState(() => isSubmitting = true);
                        final result = await context
                            .read<JobApplicationTailoredCvCubit>()
                            .delete(id);
                        if (dialogContext.mounted) {
                          Navigator.pop(dialogContext, result);
                        }
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: kRedColor,
                  disabledBackgroundColor: kRedColor.withValues(alpha: 0.7),
                  foregroundColor: kWhiteColor,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                child: isSubmitting
                    ? SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: kWhiteColor,
                        ),
                      )
                    : Text(
                        'Delete',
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

    if (res == null || !context.mounted) return;
    onFeedback(
      res.message ??
          (res.status == true
              ? 'Tailored CV deleted.'
              : 'Failed to delete Tailored CV.'),
      isError: res.status != true,
    );
  }

  Future<void> _confirmRestore(
    BuildContext context,
    JobApplicationTailoredCvModel item,
  ) async {
    final id = item.id;
    if (id == null) return;

    bool isSubmitting = false;
    final res = await showDialog<ApiReturnValueModel<bool>>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => StatefulBuilder(
        builder: (_, setDialogState) => PopScope(
          canPop: !isSubmitting,
          child: AlertDialog(
            backgroundColor: kWhiteColor,
            surfaceTintColor: kTransparentColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
              side: BorderSide(color: kBorderColor, width: 1),
            ),
            title: Text(
              'Restore Tailored CV',
              style: textStyle.copyWith(
                fontSize: 16,
                fontWeight: bold,
                color: kBlackColor,
              ),
            ),
            content: Text(
              'Restore this ${item.moduleLabel} record back to active list?',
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
                child: Text(
                  'Cancel',
                  style: textStyle.copyWith(
                    fontSize: 13,
                    fontWeight: semiBold,
                    color: kGreyColor,
                  ),
                ),
              ),
              ElevatedButton(
                onPressed: isSubmitting
                    ? null
                    : () async {
                        setDialogState(() => isSubmitting = true);
                        final result = await context
                            .read<JobApplicationTailoredCvCubit>()
                            .restore(id);
                        if (dialogContext.mounted) {
                          Navigator.pop(dialogContext, result);
                        }
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: kSuccessColor,
                  disabledBackgroundColor: kSuccessColor.withValues(alpha: 0.7),
                  foregroundColor: kWhiteColor,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                child: isSubmitting
                    ? SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: kWhiteColor,
                        ),
                      )
                    : Text(
                        'Restore',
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

    if (res == null || !context.mounted) return;
    onFeedback(
      res.message ??
          (res.status == true
              ? 'Record restored.'
              : 'Failed to restore record.'),
      isError: res.status != true,
    );
  }

  Future<void> _confirmForceDelete(
    BuildContext context,
    JobApplicationTailoredCvModel item,
  ) async {
    final id = item.id;
    if (id == null) return;

    bool isSubmitting = false;
    final res = await showDialog<ApiReturnValueModel<bool>>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => StatefulBuilder(
        builder: (_, setDialogState) => PopScope(
          canPop: !isSubmitting,
          child: AlertDialog(
            backgroundColor: kWhiteColor,
            surfaceTintColor: kTransparentColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
              side: BorderSide(color: kBorderColor, width: 1),
            ),
            title: Text(
              'Delete Permanently',
              style: textStyle.copyWith(
                fontSize: 15,
                fontWeight: bold,
                color: kBlackColor,
              ),
            ),
            content: Text(
              'This ${item.moduleLabel} record cannot be restored after permanent deletion.',
              style: textStyle.copyWith(fontSize: 12.5, color: kGreyColor),
            ),
            actions: [
              TextButton(
                onPressed: isSubmitting
                    ? null
                    : () => Navigator.pop(dialogContext, null),
                child: Text(
                  'Cancel',
                  style: textStyle.copyWith(color: kTextMutedColor),
                ),
              ),
              TextButton(
                onPressed: isSubmitting
                    ? null
                    : () async {
                        setDialogState(() => isSubmitting = true);
                        final result = await context
                            .read<JobApplicationTailoredCvCubit>()
                            .forceDelete(id);
                        if (dialogContext.mounted) {
                          Navigator.pop(dialogContext, result);
                        }
                      },
                child: isSubmitting
                    ? SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: kRedColor,
                        ),
                      )
                    : Text(
                        'Delete Forever',
                        style: textStyle.copyWith(
                          color: kRedColor,
                          fontWeight: semiBold,
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );

    if (res == null || !context.mounted) return;
    onFeedback(
      res.message ??
          (res.status == true
              ? 'Record deleted permanently.'
              : 'Failed to permanently delete record.'),
      isError: res.status != true,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: kWhiteColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: kBorderColor, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.auto_awesome_outlined,
                          size: 15,
                          color: kPrimaryColor,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'TAILORED CV (AI)',
                          style: textStyle.copyWith(
                            fontSize: 12,
                            fontWeight: extraBold,
                            letterSpacing: 0.6,
                            color: kBlackColor,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'AI-tailored CV, cover letter, & outreach',
                      style: textStyle.copyWith(
                        fontSize: 11,
                        fontWeight: regular,
                        color: kTextMutedColor,
                      ),
                    ),
                  ],
                ),
              ),
              if (application.id != null) ...[
                _MiniIconOnlyAction(
                  icon: Icons.refresh_outlined,
                  color: kBlackColor,
                  borderColor: kBorderColor,
                  backgroundColor: kSurfaceMutedColor,
                  onTap: () => context
                      .read<JobApplicationTailoredCvCubit>()
                      .fetch(jobApplicationId: application.id!),
                ),
                const SizedBox(width: 6),
              ],
              _HeaderActionButton(
                icon: Icons.auto_awesome,
                label: 'Generate',
                isPrimary: true,
                onTap: () => _openGenerateSheet(context),
              ),
            ],
          ),
          const SizedBox(height: 12),
          BlocBuilder<
            JobApplicationTailoredCvCubit,
            JobApplicationTailoredCvState
          >(
            builder: (context, state) {
              if (state is JobApplicationTailoredCvInitial) {
                return Shimmer.fromColors(
                  baseColor: kSurfaceMutedColor,
                  highlightColor: kBorderColor,
                  child: Container(
                    height: 84,
                    decoration: BoxDecoration(
                      color: kWhiteColor,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: kBorderColor, width: 1),
                    ),
                  ),
                );
              }

              if (state is JobApplicationTailoredCvFailed) {
                return Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: kRedColor.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: kRedColor.withValues(alpha: 0.25),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.error_outline, size: 16, color: kRedColor),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          state.message,
                          style: textStyle.copyWith(
                            fontSize: 11,
                            color: kRedColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }

              if (state is JobApplicationTailoredCvSuccess) {
                if (state.data.isEmpty) {
                  return Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 18,
                    ),
                    decoration: BoxDecoration(
                      color: kSurfaceMutedColor,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: kBorderColor, width: 1),
                    ),
                    child: Text(
                      _hasReferenceCv
                          ? 'No Tailored CV generated yet. Tap Generate to tailor your CV for this role.'
                          : 'Attach a Google Drive CV URL on this application to generate a Tailored CV.',
                      textAlign: TextAlign.center,
                      style: textStyle.copyWith(
                        fontSize: 12,
                        color: kTextMutedColor,
                      ),
                    ),
                  );
                }

                return Column(
                  children: List.generate(state.data.length, (index) {
                    final item = state.data[index];
                    final isLast = index == state.data.length - 1;
                    return Padding(
                      padding: EdgeInsets.only(bottom: isLast ? 0 : 10),
                      child: _TailoredCvItemCard(
                        item: item,
                        onOpenDetail: () => _openDetailSheet(context, item),
                        onDelete: () => _confirmDelete(context, item),
                        onRestore: () => _confirmRestore(context, item),
                        onForceDelete: () => _confirmForceDelete(context, item),
                        onFeedback: onFeedback,
                      ),
                    );
                  }),
                );
              }

              return const SizedBox.shrink();
            },
          ),
        ],
      ),
    );
  }
}

class _TailoredCvItemCard extends StatelessWidget {
  final JobApplicationTailoredCvModel item;
  final VoidCallback onOpenDetail;
  final VoidCallback onDelete;
  final VoidCallback onRestore;
  final VoidCallback onForceDelete;
  final void Function(String message, {bool isError}) onFeedback;

  const _TailoredCvItemCard({
    required this.item,
    required this.onOpenDetail,
    required this.onDelete,
    required this.onRestore,
    required this.onForceDelete,
    required this.onFeedback,
  });

  @override
  Widget build(BuildContext context) {
    final modelLabel = (item.model ?? '').trim().isNotEmpty
        ? item.model!.trim()
        : 'Default Model';
    final dateLabel = Utils.formatDateTime(
      item.generatedAt?.isNotEmpty == true ? item.generatedAt : item.createdAt,
    );
    final hasAnyDocument = item.hasCvPdf || item.hasCoverLetterPdf;
    final isProcessing = item.isProcessing;

    return InkWell(
      borderRadius: BorderRadius.circular(6),
      onTap: isProcessing ? null : onOpenDetail,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: kSurfaceMutedColor,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: kBorderColor, width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _TailoredCvStatusBadge(status: item.status),
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: kWhiteColor,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: kBorderColor, width: 1),
                  ),
                  child: Text(
                    item.moduleLabel,
                    style: textStyle.copyWith(
                      fontSize: 10,
                      fontWeight: semiBold,
                      color: kBlackColor,
                    ),
                  ),
                ),
                if (item.matchScore != null) ...[
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: kPrimaryColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(
                        color: kPrimaryColor.withValues(alpha: 0.25),
                        width: 1,
                      ),
                    ),
                    child: Text(
                      'Score ${item.matchScore!.toStringAsFixed(item.matchScore! % 1 == 0 ? 0 : 1)}/5',
                      style: textStyle.copyWith(
                        fontSize: 10,
                        fontWeight: bold,
                        color: kPrimaryColor,
                      ),
                    ),
                  ),
                ],
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    dateLabel,
                    textAlign: TextAlign.end,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textStyle.copyWith(
                      fontSize: 10,
                      color: kTextMutedColor,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(
                  Icons.smart_toy_outlined,
                  size: 13,
                  color: kTextMutedColor,
                ),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    modelLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textStyle.copyWith(
                      fontSize: 11,
                      fontWeight: semiBold,
                      color: kBlackColor,
                    ),
                  ),
                ),
              ],
            ),
            if ((item.fitSummary ?? '').trim().isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                item.fitSummary!.trim(),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: textStyle.copyWith(
                  fontSize: 11.5,
                  height: 1.4,
                  color: kGreyColor,
                ),
              ),
            ] else if (item.isFailed &&
                (item.errorMessage ?? '').trim().isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                item.errorMessage!.trim(),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: textStyle.copyWith(
                  fontSize: 11,
                  height: 1.4,
                  color: kRedColor,
                ),
              ),
            ] else if (isProcessing) ...[
              const SizedBox(height: 6),
              Text(
                'Processing in background queue. Pull to refresh or tap refresh icon to check status.',
                style: textStyle.copyWith(
                  fontSize: 11,
                  fontStyle: FontStyle.italic,
                  color: kWarningColor,
                ),
              ),
            ],
            if (hasAnyDocument) ...[
              Divider(height: 18, thickness: 1, color: kBorderColor),
              Text(
                'GENERATED FILES',
                style: textStyle.copyWith(
                  fontSize: 9,
                  fontWeight: extraBold,
                  letterSpacing: 0.7,
                  color: kTextMutedColor,
                ),
              ),
              const SizedBox(height: 6),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (item.hasCvPdf)
                    _TailoredCvExternalLinkButton(
                      url: item.cvPdfUrl!,
                      documentTag: 'CV',
                      defaultLabel: 'Tailored CV',
                      driveLabel: 'Tailored CV (Drive)',
                      leadingIcon: Icons.description_outlined,
                      isPrimaryStyle: true,
                      onTap: () => UrlLauncherHelper.openUrl(
                        context,
                        item.cvPdfUrl,
                        onFeedback: onFeedback,
                      ),
                    ),
                  if (item.hasCvPdf && item.hasCoverLetterPdf)
                    Container(width: 1, height: 22, color: kBorderColor),
                  if (item.hasCoverLetterPdf)
                    _TailoredCvExternalLinkButton(
                      url: item.coverLetterPdfUrl!,
                      documentTag: 'LETTER',
                      defaultLabel: 'Cover Letter',
                      driveLabel: 'Cover Letter (Drive)',
                      leadingIcon: Icons.article_outlined,
                      isPrimaryStyle: false,
                      onTap: () => UrlLauncherHelper.openUrl(
                        context,
                        item.coverLetterPdfUrl,
                        onFeedback: onFeedback,
                      ),
                    ),
                ],
              ),
            ],
            if (!isProcessing) ...[
              Divider(height: 18, thickness: 1, color: kBorderColor),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  _MiniIconAction(
                    icon: Icons.visibility_outlined,
                    label: 'Detail',
                    color: kBlackColor,
                    borderColor: kBorderColor,
                    backgroundColor: kWhiteColor,
                    onTap: onOpenDetail,
                  ),
                  if (item.id != null && !item.isDeleted) ...[
                    const SizedBox(width: 6),
                    _MiniIconOnlyAction(
                      icon: Icons.delete_outline,
                      color: kRedColor,
                      borderColor: kRedColor.withValues(alpha: 0.25),
                      backgroundColor: kRedColor.withValues(alpha: 0.06),
                      onTap: onDelete,
                    ),
                  ],
                  if (item.id != null && item.isDeleted) ...[
                    const SizedBox(width: 6),
                    _MiniIconAction(
                      icon: Icons.restore_outlined,
                      label: 'Restore',
                      color: kPrimaryColor,
                      borderColor: kPrimaryColor.withValues(alpha: 0.3),
                      backgroundColor: kPrimaryColor.withValues(alpha: 0.08),
                      onTap: onRestore,
                    ),
                    const SizedBox(width: 6),
                    _MiniIconOnlyAction(
                      icon: Icons.delete_forever_outlined,
                      color: kRedColor,
                      borderColor: kRedColor.withValues(alpha: 0.25),
                      backgroundColor: kRedColor.withValues(alpha: 0.06),
                      onTap: onForceDelete,
                    ),
                  ],
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _TailoredCvStatusBadge extends StatelessWidget {
  final String status;

  const _TailoredCvStatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    final normalized = status.trim().toLowerCase();
    Color textColor;
    Color bgColor;
    Color borderColor;
    String label;

    if (normalized == 'completed') {
      label = 'Completed';
      textColor = kSuccessColor;
      bgColor = kSuccessColor.withValues(alpha: 0.1);
      borderColor = kSuccessColor.withValues(alpha: 0.3);
    } else if (normalized == 'failed') {
      label = 'Failed';
      textColor = kRedColor;
      bgColor = kRedColor.withValues(alpha: 0.08);
      borderColor = kRedColor.withValues(alpha: 0.25);
    } else {
      label = 'Processing';
      textColor = kWarningColor;
      bgColor = kWarningBgColor;
      borderColor = kWarningBorderColor;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: borderColor, width: 1),
      ),
      child: Text(
        label,
        style: textStyle.copyWith(
          fontSize: 10,
          fontWeight: bold,
          color: textColor,
        ),
      ),
    );
  }
}

class _TailoredCvExternalLinkButton extends StatelessWidget {
  final String url;
  final String documentTag;
  final String defaultLabel;
  final String driveLabel;
  final IconData leadingIcon;
  final bool isPrimaryStyle;
  final VoidCallback onTap;

  const _TailoredCvExternalLinkButton({
    required this.url,
    required this.documentTag,
    required this.defaultLabel,
    required this.driveLabel,
    required this.leadingIcon,
    required this.isPrimaryStyle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDrive = UrlLauncherHelper.isGoogleDriveUrl(url);
    final backgroundColor = isPrimaryStyle ? kDarkColor : kWhiteColor;
    final foregroundColor = isPrimaryStyle ? kWhiteColor : kDarkColor;

    return InkWell(
      borderRadius: BorderRadius.circular(4),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: kDarkColor, width: 1),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
              decoration: BoxDecoration(
                color: isPrimaryStyle
                    ? kWhiteColor.withValues(alpha: 0.16)
                    : kSurfaceMutedColor,
                borderRadius: BorderRadius.circular(3),
                border: isPrimaryStyle
                    ? null
                    : Border.all(color: kBorderColor, width: 1),
              ),
              child: Text(
                documentTag,
                style: textStyle.copyWith(
                  fontSize: 8.5,
                  fontWeight: extraBold,
                  letterSpacing: 0.4,
                  color: foregroundColor,
                ),
              ),
            ),
            const SizedBox(width: 5),
            Icon(
              isDrive ? Icons.add_to_drive_outlined : leadingIcon,
              size: 12,
              color: foregroundColor,
            ),
            const SizedBox(width: 4),
            Text(
              isDrive ? driveLabel : defaultLabel,
              style: textStyle.copyWith(
                fontSize: 10,
                fontWeight: semiBold,
                color: foregroundColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TailoredCvGenerateSheet extends StatefulWidget {
  final JobApplicationModel application;
  final void Function(String message, {bool isError}) onFeedback;

  const _TailoredCvGenerateSheet({
    required this.application,
    required this.onFeedback,
  });

  @override
  State<_TailoredCvGenerateSheet> createState() =>
      _TailoredCvGenerateSheetState();
}

class _TailoredCvGenerateSheetState extends State<_TailoredCvGenerateSheet> {
  final TextEditingController _modelController = TextEditingController();
  final TextEditingController _templateController = TextEditingController();
  final TextEditingController _toneController = TextEditingController();
  final TextEditingController _maxPagesController = TextEditingController();

  String _mode = 'application_kit';
  String _language = 'en';
  String _format = 'a4';
  bool _generatePdf = true;
  bool _isAsync = true;
  bool _isSubmitting = false;

  final TextEditingController _cvTemplateController = TextEditingController();
  final TextEditingController _cvToneController = TextEditingController();
  final TextEditingController _clTemplateController = TextEditingController();
  final TextEditingController _clToneController = TextEditingController();
  String _cvFormat = '';
  String _clFormat = '';
  String _cvLanguage = '';
  String _clLanguage = '';
  String _cvIngestLanguage = '';
  String _jobEvaluationLanguage = '';
  String _formAnswersLanguage = '';
  final TextEditingController _formQuestionsController =
      TextEditingController();

  final Map<String, bool> _include = {
    'cvIngest': true,
    'tailoredCv': true,
    'coverLetter': true,
    'jobEvaluation': false,
    'formAnswers': false,
  };

  Map<String, dynamic> _buildOverride(
    String template,
    String tone,
    String format,
    String lang,
  ) {
    final Map<String, dynamic> map = {
      'language': lang.trim().isNotEmpty ? lang.trim() : _language,
    };
    if (template.trim().isNotEmpty) map['template'] = template.trim();
    if (tone.trim().isNotEmpty) map['tone'] = tone.trim();
    if (format == 'a4' || format == 'letter') map['format'] = format;
    return map;
  }

  @override
  void dispose() {
    _modelController.dispose();
    _templateController.dispose();
    _toneController.dispose();
    _maxPagesController.dispose();
    _cvTemplateController.dispose();
    _cvToneController.dispose();
    _clTemplateController.dispose();
    _clToneController.dispose();
    _formQuestionsController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final appId = widget.application.id;
    if (appId == null || _isSubmitting) return;

    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _isSubmitting = true);

    final cubit = context.read<JobApplicationTailoredCvCubit>();
    final model = _modelController.text.trim();
    final template = _templateController.text.trim();
    final tone = _toneController.text.trim();
    final maxPages = int.tryParse(_maxPagesController.text.trim());

    ApiReturnValueModel<JobApplicationTailoredCvModel> res;
    if (_mode == 'application_kit') {
      final safeInclude = Map<String, bool>.from(_include)
        ..['applyPrefill'] = false
        ..['cvStudioRewrite'] = false;
      res = await cubit.generateApplicationKit(
        jobApplicationId: appId,
        language: _language,
        generatePdf: _generatePdf,
        format: _format,
        model: model,
        template: template,
        tone: tone,
        include: safeInclude,
        tailoredCv: _buildOverride(
          _cvTemplateController.text,
          _cvToneController.text,
          _cvFormat,
          _cvLanguage,
        ),
        coverLetter: _buildOverride(
          _clTemplateController.text,
          _clToneController.text,
          _clFormat,
          _clLanguage,
        ),
        cvIngestLanguage: _cvIngestLanguage,
        jobEvaluationLanguage: _jobEvaluationLanguage,
        formAnswersLanguage: _formAnswersLanguage,
        applyPrefillLanguage: _language,
        cvStudioRewriteLanguage: _language,
        formQuestions: _formQuestionsController.text
            .split('\n')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList(),
        company: widget.application.company?.name ?? '',
        role: widget.application.position ?? '',
      );
    } else if (_mode == 'tailored_cv') {
      res = await cubit.generateTailoredCv(
        jobApplicationId: appId,
        language: _language,
        generatePdf: _generatePdf,
        isAsync: _isAsync,
        format: _format,
        model: model,
        template: template,
        maxPages: maxPages,
      );
    } else {
      res = await cubit.generateCoverLetter(
        jobApplicationId: appId,
        language: _language,
        generatePdf: _generatePdf,
        isAsync: _isAsync,
        format: _format,
        model: model,
        template: template,
      );
    }

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (res.status == true) {
      Navigator.pop(context, true);
      widget.onFeedback(res.message ?? 'Generation request sent to queue.');
    } else {
      widget.onFeedback(
        res.message ?? 'Failed to start generation.',
        isError: true,
      );
    }
  }

  InputDecoration _fieldDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: textStyle.copyWith(fontSize: 13, color: kTextMutedColor),
      filled: true,
      fillColor: kWhiteColor,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: kBorderColor, width: 1),
      ),
      disabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: kBorderColor, width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: kDarkColor, width: 1.2),
      ),
    );
  }

  Widget _buildFieldLabel(String label) {
    return Text(
      label,
      style: textStyle.copyWith(
        fontSize: 12,
        fontWeight: semiBold,
        color: kBlackColor,
      ),
    );
  }

  Future<void> _openOptionPicker({
    required String title,
    required List<MapEntry<String, String>> options,
    required String selectedValue,
    required ValueChanged<String> onSelected,
  }) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: kWhiteColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(8)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.only(
              left: 16,
              right: 16,
              top: 16,
              bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 16,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: textStyle.copyWith(
                          fontSize: 15,
                          fontWeight: bold,
                          color: kBlackColor,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.close, size: 20, color: kBlackColor),
                      onPressed: () => Navigator.pop(sheetContext),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.of(context).size.height * 0.45,
                  ),
                  child: ListView(
                    shrinkWrap: true,
                    children: options.map((entry) {
                      final isSelected = selectedValue == entry.key;
                      return ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        title: Text(
                          entry.value,
                          style: textStyle.copyWith(
                            fontSize: 13,
                            fontWeight: isSelected ? bold : medium,
                            color: kBlackColor,
                          ),
                        ),
                        trailing: isSelected
                            ? Icon(Icons.check, size: 18, color: kDarkColor)
                            : null,
                        onTap: () {
                          onSelected(entry.key);
                          Navigator.pop(sheetContext);
                        },
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSelectPicker({
    required String label,
    required String value,
    required List<MapEntry<String, String>> options,
    required ValueChanged<String> onSelected,
  }) {
    final matched = options.firstWhere(
      (item) => item.key == value,
      orElse: () => options.first,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildFieldLabel(label),
        const SizedBox(height: 6),
        InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: () => _openOptionPicker(
            title: label,
            options: options,
            selectedValue: value,
            onSelected: onSelected,
          ),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            decoration: BoxDecoration(
              color: kWhiteColor,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: kBorderColor, width: 1),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    matched.value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textStyle.copyWith(
                      fontSize: 13,
                      fontWeight: medium,
                      color: kBlackColor,
                    ),
                  ),
                ),
                Icon(
                  Icons.keyboard_arrow_down_rounded,
                  size: 18,
                  color: kTextMutedColor,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTextInput({
    required TextEditingController controller,
    required String hintText,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      style: textStyle.copyWith(
        fontSize: 13,
        fontWeight: medium,
        color: kBlackColor,
      ),
      decoration: _fieldDecoration(hintText),
    );
  }

  Widget _modeChip(String value, String label) {
    final active = _mode == value;
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(6),
        onTap: () => setState(() => _mode = value),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 9),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: active ? kDarkColor : kSurfaceMutedColor,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: active ? kDarkColor : kBorderColor,
              width: 1,
            ),
          ),
          child: Text(
            label,
            style: textStyle.copyWith(
              fontSize: 11.5,
              fontWeight: semiBold,
              color: active ? kWhiteColor : kBlackColor,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final position = widget.application.position ?? 'Untitled Position';
    final company = widget.application.company?.name ?? '';
    final asyncLocked = _mode == 'application_kit';
    final submitLabel = _mode == 'application_kit'
        ? 'Generate Application Kit'
        : (_mode == 'cover_letter'
              ? 'Generate Cover Letter'
              : 'Generate Tailored CV');

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          top: 16,
          bottom: MediaQuery.of(context).viewInsets.bottom + 16,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Generate Career-Ops',
                          style: textStyle.copyWith(
                            fontSize: 15,
                            fontWeight: bold,
                            color: kBlackColor,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          company.isNotEmpty
                              ? '$position - $company'
                              : position,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textStyle.copyWith(
                            fontSize: 11,
                            color: kTextMutedColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.close, size: 20, color: kBlackColor),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  _modeChip('application_kit', 'App Kit'),
                  const SizedBox(width: 8),
                  _modeChip('tailored_cv', 'Tailored CV'),
                  const SizedBox(width: 8),
                  _modeChip('cover_letter', 'Cover Letter'),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _buildSelectPicker(
                      label: 'Language',
                      value: _language,
                      options: const [
                        MapEntry('en', 'English (en)'),
                        MapEntry('id', 'Indonesia (id)'),
                      ],
                      onSelected: (v) => setState(() => _language = v),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildSelectPicker(
                      label: 'PDF Format',
                      value: _format,
                      options: const [
                        MapEntry('a4', 'A4'),
                        MapEntry('letter', 'Letter'),
                      ],
                      onSelected: (v) => setState(() => _format = v),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'Model (Optional)',
                style: textStyle.copyWith(
                  fontSize: 11.5,
                  fontWeight: semiBold,
                  color: kBlackColor,
                ),
              ),
              const SizedBox(height: 6),
              TextFormField(
                controller: _modelController,
                style: textStyle.copyWith(
                  fontSize: 12.5,
                  fontWeight: medium,
                  color: kBlackColor,
                ),
                decoration: _fieldDecoration('Leave blank for server default'),
              ),
              const SizedBox(height: 12),
              Text(
                'Template (Optional)',
                style: textStyle.copyWith(
                  fontSize: 11.5,
                  fontWeight: semiBold,
                  color: kBlackColor,
                ),
              ),
              const SizedBox(height: 6),
              TextFormField(
                controller: _templateController,
                style: textStyle.copyWith(
                  fontSize: 12.5,
                  fontWeight: medium,
                  color: kBlackColor,
                ),
                decoration: _fieldDecoration('Leave blank for server default'),
              ),
              if (_mode == 'application_kit') ...[
                const SizedBox(height: 12),
                Text(
                  'Tone (Optional)',
                  style: textStyle.copyWith(
                    fontSize: 11.5,
                    fontWeight: semiBold,
                    color: kBlackColor,
                  ),
                ),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _toneController,
                  style: textStyle.copyWith(
                    fontSize: 12.5,
                    fontWeight: medium,
                    color: kBlackColor,
                  ),
                  decoration: _fieldDecoration('e.g. concise professional'),
                ),
                const SizedBox(height: 12),
                _buildFieldLabel('Include Modules'),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: _include.keys.map((key) {
                    final selected = _include[key] == true;
                    return InkWell(
                      borderRadius: BorderRadius.circular(6),
                      onTap: () => setState(() => _include[key] = !selected),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: selected ? kDarkColor : kSurfaceMutedColor,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: selected ? kDarkColor : kBorderColor,
                            width: 1,
                          ),
                        ),
                        child: Text(
                          key,
                          style: textStyle.copyWith(
                            fontSize: 11,
                            fontWeight: semiBold,
                            color: selected ? kWhiteColor : kBlackColor,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                if (_include['tailoredCv'] == true) ...[
                  const SizedBox(height: 12),
                  _buildFieldLabel('Override Tailored CV (Optional)'),
                  const SizedBox(height: 6),
                  _buildTextInput(
                    controller: _cvTemplateController,
                    hintText: 'Template CV (optional)',
                  ),
                  const SizedBox(height: 8),
                  _buildTextInput(
                    controller: _cvToneController,
                    hintText: 'Tone CV (optional)',
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: _buildSelectPicker(
                          label: 'Format CV',
                          value: _cvFormat,
                          options: const [
                            MapEntry('', 'Default'),
                            MapEntry('a4', 'A4'),
                            MapEntry('letter', 'Letter'),
                          ],
                          onSelected: (val) => setState(() => _cvFormat = val),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _buildSelectPicker(
                          label: 'Language CV',
                          value: _cvLanguage,
                          options: const [
                            MapEntry('', 'Follow global'),
                            MapEntry('en', 'English (en)'),
                            MapEntry('id', 'Indonesia (id)'),
                          ],
                          onSelected: (val) =>
                              setState(() => _cvLanguage = val),
                        ),
                      ),
                    ],
                  ),
                ],
                if (_include['coverLetter'] == true) ...[
                  const SizedBox(height: 12),
                  _buildFieldLabel('Override Cover Letter (Optional)'),
                  const SizedBox(height: 6),
                  _buildTextInput(
                    controller: _clTemplateController,
                    hintText: 'Template Cover Letter (optional)',
                  ),
                  const SizedBox(height: 8),
                  _buildTextInput(
                    controller: _clToneController,
                    hintText: 'Tone Cover Letter (optional)',
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: _buildSelectPicker(
                          label: 'Format Cover Letter',
                          value: _clFormat,
                          options: const [
                            MapEntry('', 'Default'),
                            MapEntry('a4', 'A4'),
                            MapEntry('letter', 'Letter'),
                          ],
                          onSelected: (val) => setState(() => _clFormat = val),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _buildSelectPicker(
                          label: 'Language Cover Letter',
                          value: _clLanguage,
                          options: const [
                            MapEntry('', 'Follow global'),
                            MapEntry('en', 'English (en)'),
                            MapEntry('id', 'Indonesia (id)'),
                          ],
                          onSelected: (val) =>
                              setState(() => _clLanguage = val),
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 12),
                _buildSelectPicker(
                  label: 'Language CV Ingest',
                  value: _cvIngestLanguage,
                  options: const [
                    MapEntry('', 'Follow global'),
                    MapEntry('en', 'English (en)'),
                    MapEntry('id', 'Indonesia (id)'),
                  ],
                  onSelected: (val) => setState(() => _cvIngestLanguage = val),
                ),
                const SizedBox(height: 8),
                _buildSelectPicker(
                  label: 'Language Job Evaluation',
                  value: _jobEvaluationLanguage,
                  options: const [
                    MapEntry('', 'Follow global'),
                    MapEntry('en', 'English (en)'),
                    MapEntry('id', 'Indonesia (id)'),
                  ],
                  onSelected: (val) =>
                      setState(() => _jobEvaluationLanguage = val),
                ),
                const SizedBox(height: 8),
                _buildSelectPicker(
                  label: 'Language Form Answers',
                  value: _formAnswersLanguage,
                  options: const [
                    MapEntry('', 'Follow global'),
                    MapEntry('en', 'English (en)'),
                    MapEntry('id', 'Indonesia (id)'),
                  ],
                  onSelected: (val) =>
                      setState(() => _formAnswersLanguage = val),
                ),
                if (_include['formAnswers'] == true) ...[
                  const SizedBox(height: 8),
                  _buildFieldLabel('Form Questions (Optional)'),
                  const SizedBox(height: 6),
                  _buildTextInput(
                    controller: _formQuestionsController,
                    hintText: '1 question per line',
                    maxLines: 3,
                  ),
                ],
              ],
              if (_mode == 'tailored_cv') ...[
                const SizedBox(height: 12),
                Text(
                  'Max Pages (Optional, 1-20)',
                  style: textStyle.copyWith(
                    fontSize: 11.5,
                    fontWeight: semiBold,
                    color: kBlackColor,
                  ),
                ),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _maxPagesController,
                  keyboardType: TextInputType.number,
                  style: textStyle.copyWith(
                    fontSize: 12.5,
                    fontWeight: medium,
                    color: kBlackColor,
                  ),
                  decoration: _fieldDecoration('Leave blank for default'),
                ),
              ],
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                activeThumbColor: kPrimaryColor,
                title: Text(
                  'Generate PDF',
                  style: textStyle.copyWith(fontSize: 12.5, color: kBlackColor),
                ),
                value: _generatePdf,
                onChanged: (v) => setState(() => _generatePdf = v),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                activeThumbColor: kPrimaryColor,
                title: Text(
                  'Async Queue',
                  style: textStyle.copyWith(fontSize: 12.5, color: kBlackColor),
                ),
                subtitle: asyncLocked
                    ? Text(
                        'Always enabled for Application Kit.',
                        style: textStyle.copyWith(
                          fontSize: 11,
                          color: kTextMutedColor,
                        ),
                      )
                    : null,
                value: asyncLocked ? true : _isAsync,
                onChanged: asyncLocked
                    ? null
                    : (v) => setState(() => _isAsync = v),
              ),
              const SizedBox(height: 12),
              ButtonWidget(
                text: submitLabel,
                loadingText: 'Queueing...',
                icon: Icons.auto_awesome,
                iconLeading: true,
                isLoading: _isSubmitting,
                color: kDarkColor,
                borderRadius: 6,
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TailoredCvDetailSheet extends StatefulWidget {
  final JobApplicationTailoredCvModel initialItem;
  final void Function(String message, {bool isError}) onFeedback;

  const _TailoredCvDetailSheet({
    required this.initialItem,
    required this.onFeedback,
  });

  @override
  State<_TailoredCvDetailSheet> createState() => _TailoredCvDetailSheetState();
}

class _TailoredCvDetailSheetState extends State<_TailoredCvDetailSheet> {
  late JobApplicationTailoredCvModel _item;
  bool _isRefreshing = false;
  OverlayEntry? _feedbackOverlay;
  int _feedbackGeneration = 0;

  @override
  void initState() {
    super.initState();
    _item = widget.initialItem;
    if (_item.id != null) {
      _refreshDetail();
    }
  }

  @override
  void dispose() {
    _removeFeedbackOverlay();
    super.dispose();
  }

  void _removeFeedbackOverlay() {
    _feedbackOverlay?.remove();
    _feedbackOverlay = null;
  }

  void _showSheetFeedback(String message, {bool isError = false}) {
    if (!mounted) return;
    _removeFeedbackOverlay();
    final generation = ++_feedbackGeneration;

    final overlay = Overlay.of(context, rootOverlay: true);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    final entry = OverlayEntry(
      builder: (overlayContext) {
        return Positioned(
          left: 16,
          right: 16,
          bottom: (bottomInset > 0 ? bottomInset : bottomPadding) + 16,
          child: IgnorePointer(
            child: Material(
              color: kTransparentColor,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  color: isError ? kRedColor : kDarkColor,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(
                      isError
                          ? Icons.error_outline
                          : Icons.check_circle_outline,
                      size: 16,
                      color: kWhiteColor,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        message,
                        style: textStyle.copyWith(
                          fontSize: 12,
                          fontWeight: medium,
                          color: kWhiteColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );

    _feedbackOverlay = entry;
    overlay.insert(entry);

    Future.delayed(const Duration(seconds: 2), () {
      if (!mounted || generation != _feedbackGeneration) return;
      _removeFeedbackOverlay();
    });
  }

  Future<void> _refreshDetail() async {
    final id = _item.id;
    if (id == null || _isRefreshing) return;

    setState(() => _isRefreshing = true);
    final res = await context.read<JobApplicationTailoredCvCubit>().fetchDetail(
      id,
    );
    if (!mounted) return;
    setState(() {
      _isRefreshing = false;
      if (res.status == true && res.data != null) {
        _item = res.data!;
      }
    });
  }

  void _copyText(String text, String label) {
    Clipboard.setData(ClipboardData(text: text));
    _showSheetFeedback('$label copied to clipboard.');
  }

  @override
  Widget build(BuildContext context) {
    final modelText = (_item.model ?? '').trim().isNotEmpty
        ? _item.model!.trim()
        : 'Default Model';
    final scopeText = (_item.modelScope ?? '').trim();

    return SafeArea(
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.85,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        builder: (context, scrollController) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: kBorderColor,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _item.role?.isNotEmpty == true
                                ? _item.role!
                                : 'Tailored CV Detail',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textStyle.copyWith(
                              fontSize: 15,
                              fontWeight: bold,
                              color: kBlackColor,
                            ),
                          ),
                          if ((_item.company ?? '').isNotEmpty)
                            Text(
                              _item.company!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: textStyle.copyWith(
                                fontSize: 12,
                                color: kGreyColor,
                              ),
                            ),
                        ],
                      ),
                    ),
                    if (_item.id != null)
                      IconButton(
                        icon: _isRefreshing
                            ? SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: kDarkColor,
                                ),
                              )
                            : Icon(
                                Icons.refresh_outlined,
                                size: 20,
                                color: kBlackColor,
                              ),
                        onPressed: _isRefreshing ? null : _refreshDetail,
                      ),
                    IconButton(
                      icon: Icon(Icons.close, size: 20, color: kBlackColor),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    _TailoredCvStatusBadge(status: _item.status),
                    if (_item.matchScore != null)
                      _BadgeWidget(
                        icon: Icons.analytics_outlined,
                        text:
                            'Match Score: ${_item.matchScore!.toStringAsFixed(_item.matchScore! % 1 == 0 ? 0 : 1)}/5',
                        color: kPrimaryColor,
                        fontWeight: bold,
                      ),
                    _BadgeWidget(
                      icon: Icons.smart_toy_outlined,
                      text: scopeText.isNotEmpty
                          ? '$modelText ($scopeText)'
                          : modelText,
                      color: kDarkColor,
                    ),
                  ],
                ),
                if (_item.hasCvPdf || _item.hasCoverLetterPdf) ...[
                  const SizedBox(height: 12),
                  if (_item.hasCvPdf)
                    _TailoredCvDocumentCard(
                      categoryLabel: 'CV TAILORED (AI)',
                      categoryIcon: Icons.description_outlined,
                      isTailoredCv: true,
                      title: _item.cvPdfFileName?.isNotEmpty == true
                          ? _item.cvPdfFileName!
                          : 'Tailored_CV.pdf',
                      url: _item.cvPdfUrl!,
                      onOpen: () => UrlLauncherHelper.openUrl(
                        context,
                        _item.cvPdfUrl,
                        onFeedback: widget.onFeedback,
                      ),
                      onCopy: () =>
                          _copyText(_item.cvPdfUrl!, 'Tailored CV PDF URL'),
                    ),
                  if (_item.hasCvPdf && _item.hasCoverLetterPdf)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Row(
                        children: [
                          Expanded(
                            child: Container(height: 1, color: kBorderColor),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            child: Text(
                              'COVER LETTER ATTACHMENT',
                              style: textStyle.copyWith(
                                fontSize: 9,
                                fontWeight: bold,
                                letterSpacing: 0.7,
                                color: kTextMutedColor,
                              ),
                            ),
                          ),
                          Expanded(
                            child: Container(height: 1, color: kBorderColor),
                          ),
                        ],
                      ),
                    ),
                  if (_item.hasCoverLetterPdf)
                    _TailoredCvDocumentCard(
                      categoryLabel: 'COVER LETTER',
                      categoryIcon: Icons.article_outlined,
                      isTailoredCv: false,
                      title: _item.coverLetterPdfFileName?.isNotEmpty == true
                          ? _item.coverLetterPdfFileName!
                          : 'Cover_Letter.pdf',
                      url: _item.coverLetterPdfUrl!,
                      onOpen: () => UrlLauncherHelper.openUrl(
                        context,
                        _item.coverLetterPdfUrl,
                        onFeedback: widget.onFeedback,
                      ),
                      onCopy: () => _copyText(
                        _item.coverLetterPdfUrl!,
                        'Cover Letter PDF URL',
                      ),
                    ),
                ],
                const SizedBox(height: 12),
                Divider(height: 1, thickness: 1, color: kBorderColor),
                const SizedBox(height: 12),
                Expanded(
                  child: ListView(
                    controller: scrollController,
                    children: [
                      if ((_item.errorMessage ?? '').trim().isNotEmpty) ...[
                        _TailoredCvDetailBlock(
                          title: 'ERROR MESSAGE',
                          borderColor: kRedColor.withValues(alpha: 0.3),
                          backgroundColor: kRedColor.withValues(alpha: 0.05),
                          child: Text(
                            _item.errorMessage!.trim(),
                            style: textStyle.copyWith(
                              fontSize: 12,
                              color: kRedColor,
                              height: 1.45,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                      if (_item.pdfErrors.isNotEmpty) ...[
                        _TailoredCvDetailBlock(
                          title: 'PDF WARNINGS',
                          borderColor: kWarningBorderColor,
                          backgroundColor: kWarningBgColor,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: _item.pdfErrors
                                .map(
                                  (err) => Padding(
                                    padding: const EdgeInsets.only(bottom: 4),
                                    child: Text(
                                      '• $err',
                                      style: textStyle.copyWith(
                                        fontSize: 11.5,
                                        color: kWarningColor,
                                      ),
                                    ),
                                  ),
                                )
                                .toList(),
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                      if ((_item.fitSummary ?? '').trim().isNotEmpty) ...[
                        _TailoredCvDetailBlock(
                          title: 'FIT SUMMARY',
                          onCopy: () => _copyText(
                            _item.fitSummary!.trim(),
                            'Fit Summary',
                          ),
                          child: SelectableText(
                            _item.fitSummary!.trim(),
                            style: textStyle.copyWith(
                              fontSize: 12,
                              height: 1.5,
                              color: kBlackColor,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                      if (_item.gaps.isNotEmpty) ...[
                        _TailoredCvDetailBlock(
                          title: 'SKILL GAPS (${_item.gaps.length})',
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: _item.gaps
                                .map(
                                  (gap) => Padding(
                                    padding: const EdgeInsets.only(bottom: 6),
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Container(
                                          margin: const EdgeInsets.only(top: 6),
                                          width: 5,
                                          height: 5,
                                          decoration: BoxDecoration(
                                            color: kDarkColor,
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            gap,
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
                                )
                                .toList(),
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                      if (_item.answers.isNotEmpty) ...[
                        _TailoredCvDetailBlock(
                          title: 'FORM Q&A (${_item.answers.length})',
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: List.generate(_item.answers.length, (i) {
                              final qa = _item.answers[i];
                              return Container(
                                margin: EdgeInsets.only(
                                  bottom: i == _item.answers.length - 1
                                      ? 0
                                      : 10,
                                ),
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: kWhiteColor,
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(
                                    color: kBorderColor,
                                    width: 1,
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Expanded(
                                          child: Text(
                                            qa.question,
                                            style: textStyle.copyWith(
                                              fontSize: 12,
                                              fontWeight: bold,
                                              color: kBlackColor,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        InkWell(
                                          onTap: () =>
                                              _copyText(qa.answer, 'Answer'),
                                          child: Icon(
                                            Icons.copy_outlined,
                                            size: 14,
                                            color: kDarkColor,
                                          ),
                                        ),
                                      ],
                                    ),
                                    if (qa.needsConfirmation) ...[
                                      const SizedBox(height: 4),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: kWarningBgColor,
                                          borderRadius: BorderRadius.circular(
                                            4,
                                          ),
                                          border: Border.all(
                                            color: kWarningBorderColor,
                                            width: 1,
                                          ),
                                        ),
                                        child: Text(
                                          'Needs Confirmation',
                                          style: textStyle.copyWith(
                                            fontSize: 9.5,
                                            fontWeight: semiBold,
                                            color: kWarningColor,
                                          ),
                                        ),
                                      ),
                                    ],
                                    const SizedBox(height: 6),
                                    SelectableText(
                                      qa.answer,
                                      style: textStyle.copyWith(
                                        fontSize: 12,
                                        height: 1.45,
                                        color: kGreyColor,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }),
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                      if (_item.outreach.isNotEmpty) ...[
                        _TailoredCvDetailBlock(
                          title: 'OUTREACH TEMPLATES',
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: _item.outreach.entries.map((entry) {
                              final label = entry.key
                                  .replaceAllMapped(
                                    RegExp(r'([a-z])([A-Z])'),
                                    (m) => '${m[1]} ${m[2]}',
                                  )
                                  .toUpperCase();
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: kWhiteColor,
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(
                                      color: kBorderColor,
                                      width: 1,
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Expanded(
                                            child: Text(
                                              label,
                                              style: textStyle.copyWith(
                                                fontSize: 9.5,
                                                fontWeight: bold,
                                                letterSpacing: 0.6,
                                                color: kTextMutedColor,
                                              ),
                                            ),
                                          ),
                                          InkWell(
                                            onTap: () =>
                                                _copyText(entry.value, label),
                                            child: Icon(
                                              Icons.copy_outlined,
                                              size: 14,
                                              color: kDarkColor,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 6),
                                      SelectableText(
                                        entry.value,
                                        style: textStyle.copyWith(
                                          fontSize: 12,
                                          height: 1.45,
                                          color: kBlackColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                      if ((_item.coverLetter ?? '').trim().isNotEmpty) ...[
                        _TailoredCvDetailBlock(
                          title: 'COVER LETTER',
                          onCopy: () => _copyText(
                            _item.coverLetter!.trim(),
                            'Cover Letter',
                          ),
                          child: SelectableText(
                            _item.coverLetter!.trim(),
                            style: textStyle.copyWith(
                              fontSize: 12,
                              height: 1.5,
                              color: kBlackColor,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                      if ((_item.tailoredCvMarkdown ?? '')
                          .trim()
                          .isNotEmpty) ...[
                        _TailoredCvDetailBlock(
                          title: 'TAILORED CV MARKDOWN',
                          onCopy: () => _copyText(
                            _item.tailoredCvMarkdown!.trim(),
                            'Tailored CV Markdown',
                          ),
                          child: SelectableText(
                            _item.tailoredCvMarkdown!.trim(),
                            style: textStyle.copyWith(
                              fontFamily: 'monospace',
                              fontSize: 11,
                              height: 1.45,
                              color: kDarkColor,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _TailoredCvDocumentCard extends StatelessWidget {
  final String categoryLabel;
  final IconData categoryIcon;
  final bool isTailoredCv;
  final String title;
  final String url;
  final VoidCallback onOpen;
  final VoidCallback onCopy;

  const _TailoredCvDocumentCard({
    required this.categoryLabel,
    required this.categoryIcon,
    required this.isTailoredCv,
    required this.title,
    required this.url,
    required this.onOpen,
    required this.onCopy,
  });

  @override
  Widget build(BuildContext context) {
    final isDrive = UrlLauncherHelper.isGoogleDriveUrl(url);
    final bgColor = isTailoredCv
        ? kPrimaryColor.withValues(alpha: 0.05)
        : kSurfaceMutedColor;
    final borderColor = isTailoredCv
        ? kPrimaryColor.withValues(alpha: 0.25)
        : kBorderColor;
    final badgeBg = isTailoredCv ? kPrimaryColor : kWhiteColor;
    final badgeFg = isTailoredCv ? kWhiteColor : kDarkColor;

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: borderColor, width: 1),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: kWhiteColor,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: borderColor, width: 1),
            ),
            child: Icon(
              categoryIcon,
              size: 16,
              color: isTailoredCv ? kPrimaryColor : kDarkColor,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: badgeBg,
                    borderRadius: BorderRadius.circular(4),
                    border: isTailoredCv
                        ? null
                        : Border.all(color: kBorderColor, width: 1),
                  ),
                  child: Text(
                    categoryLabel,
                    style: textStyle.copyWith(
                      fontSize: 9,
                      fontWeight: extraBold,
                      letterSpacing: 0.5,
                      color: badgeFg,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textStyle.copyWith(
                    fontSize: 11.5,
                    fontWeight: bold,
                    color: kBlackColor,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          InkWell(
            borderRadius: BorderRadius.circular(6),
            onTap: onOpen,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              decoration: BoxDecoration(
                color: isTailoredCv ? kPrimaryColor : kDarkColor,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isDrive
                        ? Icons.add_to_drive_outlined
                        : Icons.open_in_new_rounded,
                    size: 13,
                    color: kWhiteColor,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    isDrive ? 'Drive' : 'PDF',
                    style: textStyle.copyWith(
                      fontSize: 10.5,
                      fontWeight: semiBold,
                      color: kWhiteColor,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 6),
          InkWell(
            borderRadius: BorderRadius.circular(6),
            onTap: onCopy,
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: kWhiteColor,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: kBorderColor, width: 1),
              ),
              child: Icon(Icons.copy_outlined, size: 14, color: kDarkColor),
            ),
          ),
        ],
      ),
    );
  }
}

class _TailoredCvDetailBlock extends StatelessWidget {
  final String title;
  final Widget child;
  final VoidCallback? onCopy;
  final Color? borderColor;
  final Color? backgroundColor;

  const _TailoredCvDetailBlock({
    required this.title,
    required this.child,
    this.onCopy,
    this.borderColor,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: backgroundColor ?? kSurfaceMutedColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: borderColor ?? kBorderColor, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: textStyle.copyWith(
                  fontSize: 10,
                  fontWeight: extraBold,
                  letterSpacing: 0.7,
                  color: kBlackColor,
                ),
              ),
              if (onCopy != null)
                InkWell(
                  borderRadius: BorderRadius.circular(4),
                  onTap: onCopy,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 2,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.copy_outlined, size: 12, color: kDarkColor),
                        const SizedBox(width: 4),
                        Text(
                          'Copy',
                          style: textStyle.copyWith(
                            fontSize: 10,
                            fontWeight: semiBold,
                            color: kDarkColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }
}
