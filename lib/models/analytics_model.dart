part of 'model.dart';

class AnalyticsModel extends Equatable {
  final AnalyticsSummaryModel? summary;
  final AnalyticsFunnelModel? funnel;
  final AnalyticsRejectionInsightsModel? rejectionInsights;
  final AnalyticsApplicationsBreakdownModel? applicationsBreakdown;
  final AnalyticsChannelEffectivenessModel? channelEffectiveness;
  final AnalyticsIndustryDistributionModel? industryDistribution;
  final AnalyticsLocationDistributionModel? locationDistribution;
  final AnalyticsRepeatApplicationsModel? repeatApplications;

  const AnalyticsModel({
    this.summary,
    this.funnel,
    this.rejectionInsights,
    this.applicationsBreakdown,
    this.channelEffectiveness,
    this.industryDistribution,
    this.locationDistribution,
    this.repeatApplications,
  });

  factory AnalyticsModel.fromJson(Map<String, dynamic> data) => AnalyticsModel(
    summary: (data['summary'] is Map<String, dynamic>)
        ? AnalyticsSummaryModel.fromJson(data['summary'])
        : null,
    funnel: (data['funnel'] is Map<String, dynamic>)
        ? AnalyticsFunnelModel.fromJson(data['funnel'])
        : null,
    rejectionInsights: (data['rejection_insights'] is Map<String, dynamic>)
        ? AnalyticsRejectionInsightsModel.fromJson(data['rejection_insights'])
        : null,
    applicationsBreakdown:
        (data['applications_breakdown'] is Map<String, dynamic>)
        ? AnalyticsApplicationsBreakdownModel.fromJson(
            data['applications_breakdown'],
          )
        : null,
    channelEffectiveness:
        (data['channel_effectiveness'] is Map<String, dynamic>)
        ? AnalyticsChannelEffectivenessModel.fromJson(
            data['channel_effectiveness'],
          )
        : null,
    industryDistribution:
        (data['industry_distribution'] is Map<String, dynamic>)
        ? AnalyticsIndustryDistributionModel.fromJson(
            data['industry_distribution'],
          )
        : null,
    locationDistribution:
        (data['location_distribution'] is Map<String, dynamic>)
        ? AnalyticsLocationDistributionModel.fromJson(
            data['location_distribution'],
          )
        : null,
    repeatApplications: (data['repeat_applications'] is Map<String, dynamic>)
        ? AnalyticsRepeatApplicationsModel.fromJson(data['repeat_applications'])
        : null,
  );

  AnalyticsModel copyWith({
    AnalyticsSummaryModel? summary,
    AnalyticsFunnelModel? funnel,
    AnalyticsRejectionInsightsModel? rejectionInsights,
    AnalyticsApplicationsBreakdownModel? applicationsBreakdown,
    AnalyticsChannelEffectivenessModel? channelEffectiveness,
    AnalyticsIndustryDistributionModel? industryDistribution,
    AnalyticsLocationDistributionModel? locationDistribution,
    AnalyticsRepeatApplicationsModel? repeatApplications,
  }) {
    return AnalyticsModel(
      summary: summary ?? this.summary,
      funnel: funnel ?? this.funnel,
      rejectionInsights: rejectionInsights ?? this.rejectionInsights,
      applicationsBreakdown:
          applicationsBreakdown ?? this.applicationsBreakdown,
      channelEffectiveness: channelEffectiveness ?? this.channelEffectiveness,
      industryDistribution: industryDistribution ?? this.industryDistribution,
      locationDistribution: locationDistribution ?? this.locationDistribution,
      repeatApplications: repeatApplications ?? this.repeatApplications,
    );
  }

  @override
  List<Object?> get props => [
    summary,
    funnel,
    rejectionInsights,
    applicationsBreakdown,
    channelEffectiveness,
    industryDistribution,
    locationDistribution,
    repeatApplications,
  ];
}

class AnalyticsSummaryModel extends Equatable {
  final int? totalApplications;
  final AnalyticsResponseRateModel? responseRate;
  final AnalyticsInterviewPassRateModel? interviewPassRate;
  final AnalyticsNoResponseModel? noResponse;

  const AnalyticsSummaryModel({
    this.totalApplications,
    this.responseRate,
    this.interviewPassRate,
    this.noResponse,
  });

  factory AnalyticsSummaryModel.fromJson(Map<String, dynamic> data) =>
      AnalyticsSummaryModel(
        totalApplications: Utils.toIntSafe(data['total_applications']),
        responseRate: (data['response_rate'] is Map<String, dynamic>)
            ? AnalyticsResponseRateModel.fromJson(data['response_rate'])
            : null,
        interviewPassRate: (data['interview_pass_rate'] is Map<String, dynamic>)
            ? AnalyticsInterviewPassRateModel.fromJson(
                data['interview_pass_rate'],
              )
            : null,
        noResponse: (data['no_response'] is Map<String, dynamic>)
            ? AnalyticsNoResponseModel.fromJson(data['no_response'])
            : null,
      );

  AnalyticsSummaryModel copyWith({
    int? totalApplications,
    AnalyticsResponseRateModel? responseRate,
    AnalyticsInterviewPassRateModel? interviewPassRate,
    AnalyticsNoResponseModel? noResponse,
  }) {
    return AnalyticsSummaryModel(
      totalApplications: totalApplications ?? this.totalApplications,
      responseRate: responseRate ?? this.responseRate,
      interviewPassRate: interviewPassRate ?? this.interviewPassRate,
      noResponse: noResponse ?? this.noResponse,
    );
  }

  @override
  List<Object?> get props => [
    totalApplications,
    responseRate,
    interviewPassRate,
    noResponse,
  ];
}

class AnalyticsResponseRateModel extends Equatable {
  final double? percentage;
  final int? respondedCount;
  final int? unrespondedCount;
  final int? totalCount;

  const AnalyticsResponseRateModel({
    this.percentage,
    this.respondedCount,
    this.unrespondedCount,
    this.totalCount,
  });

  factory AnalyticsResponseRateModel.fromJson(Map<String, dynamic> data) =>
      AnalyticsResponseRateModel(
        percentage: Utils.toDoubleSafe(data['percentage']),
        respondedCount: Utils.toIntSafe(data['responded_count']),
        unrespondedCount: Utils.toIntSafe(data['unresponded_count']),
        totalCount: Utils.toIntSafe(data['total_count']),
      );

  AnalyticsResponseRateModel copyWith({
    double? percentage,
    int? respondedCount,
    int? unrespondedCount,
    int? totalCount,
  }) {
    return AnalyticsResponseRateModel(
      percentage: percentage ?? this.percentage,
      respondedCount: respondedCount ?? this.respondedCount,
      unrespondedCount: unrespondedCount ?? this.unrespondedCount,
      totalCount: totalCount ?? this.totalCount,
    );
  }

  @override
  List<Object?> get props => [
    percentage,
    respondedCount,
    unrespondedCount,
    totalCount,
  ];
}

class AnalyticsInterviewPassRateModel extends Equatable {
  final double? percentage;
  final int? passedCount;
  final int? interviewedCount;

  const AnalyticsInterviewPassRateModel({
    this.percentage,
    this.passedCount,
    this.interviewedCount,
  });

  factory AnalyticsInterviewPassRateModel.fromJson(Map<String, dynamic> data) =>
      AnalyticsInterviewPassRateModel(
        percentage: Utils.toDoubleSafe(data['percentage']),
        passedCount: Utils.toIntSafe(data['passed_count']),
        interviewedCount: Utils.toIntSafe(data['interviewed_count']),
      );

  AnalyticsInterviewPassRateModel copyWith({
    double? percentage,
    int? passedCount,
    int? interviewedCount,
  }) {
    return AnalyticsInterviewPassRateModel(
      percentage: percentage ?? this.percentage,
      passedCount: passedCount ?? this.passedCount,
      interviewedCount: interviewedCount ?? this.interviewedCount,
    );
  }

  @override
  List<Object?> get props => [percentage, passedCount, interviewedCount];
}

class AnalyticsNoResponseModel extends Equatable {
  final int? count;
  final double? percentage;
  final AnalyticsNoResponseBreakdownModel? breakdown;

  const AnalyticsNoResponseModel({this.count, this.percentage, this.breakdown});

  factory AnalyticsNoResponseModel.fromJson(Map<String, dynamic> data) =>
      AnalyticsNoResponseModel(
        count: Utils.toIntSafe(data['count']),
        percentage: Utils.toDoubleSafe(data['percentage']),
        breakdown: (data['breakdown'] is Map<String, dynamic>)
            ? AnalyticsNoResponseBreakdownModel.fromJson(data['breakdown'])
            : null,
      );

  AnalyticsNoResponseModel copyWith({
    int? count,
    double? percentage,
    AnalyticsNoResponseBreakdownModel? breakdown,
  }) {
    return AnalyticsNoResponseModel(
      count: count ?? this.count,
      percentage: percentage ?? this.percentage,
      breakdown: breakdown ?? this.breakdown,
    );
  }

  @override
  List<Object?> get props => [count, percentage, breakdown];
}

class AnalyticsNoResponseBreakdownModel extends Equatable {
  final int? applied;
  final int? onHold;
  final int? ghosted;
  final int? talentPool;

  const AnalyticsNoResponseBreakdownModel({
    this.applied,
    this.onHold,
    this.ghosted,
    this.talentPool,
  });

  factory AnalyticsNoResponseBreakdownModel.fromJson(
    Map<String, dynamic> data,
  ) => AnalyticsNoResponseBreakdownModel(
    applied: Utils.toIntSafe(data['applied']),
    onHold: Utils.toIntSafe(data['on_hold']),
    ghosted: Utils.toIntSafe(data['ghosted']),
    talentPool: Utils.toIntSafe(data['talent_pool']),
  );

  AnalyticsNoResponseBreakdownModel copyWith({
    int? applied,
    int? onHold,
    int? ghosted,
    int? talentPool,
  }) {
    return AnalyticsNoResponseBreakdownModel(
      applied: applied ?? this.applied,
      onHold: onHold ?? this.onHold,
      ghosted: ghosted ?? this.ghosted,
      talentPool: talentPool ?? this.talentPool,
    );
  }

  @override
  List<Object?> get props => [applied, onHold, ghosted, talentPool];
}

class AnalyticsFunnelModel extends Equatable {
  final List<AnalyticsFunnelStageModel>? stages;
  final AnalyticsFunnelDropOffModel? dropOff;
  final AnalyticsGhostedExpiredModel? ghostedAndExpired;

  const AnalyticsFunnelModel({
    this.stages,
    this.dropOff,
    this.ghostedAndExpired,
  });

  factory AnalyticsFunnelModel.fromJson(Map<String, dynamic> data) =>
      AnalyticsFunnelModel(
        stages: (data['stages'] is List)
            ? List<AnalyticsFunnelStageModel>.from(
                (data['stages'] as List).map(
                  (e) => AnalyticsFunnelStageModel.fromJson(
                    Map<String, dynamic>.from(e),
                  ),
                ),
              )
            : null,
        dropOff: (data['drop_off'] is Map<String, dynamic>)
            ? AnalyticsFunnelDropOffModel.fromJson(data['drop_off'])
            : null,
        ghostedAndExpired: (data['ghosted_and_expired'] is Map<String, dynamic>)
            ? AnalyticsGhostedExpiredModel.fromJson(data['ghosted_and_expired'])
            : null,
      );

  AnalyticsFunnelModel copyWith({
    List<AnalyticsFunnelStageModel>? stages,
    AnalyticsFunnelDropOffModel? dropOff,
    AnalyticsGhostedExpiredModel? ghostedAndExpired,
  }) {
    return AnalyticsFunnelModel(
      stages: stages ?? this.stages,
      dropOff: dropOff ?? this.dropOff,
      ghostedAndExpired: ghostedAndExpired ?? this.ghostedAndExpired,
    );
  }

  @override
  List<Object?> get props => [stages, dropOff, ghostedAndExpired];
}

class AnalyticsFunnelStageModel extends Equatable {
  final String? key;
  final String? label;
  final List<int>? statuses;
  final int? count;
  final double? percentageOfTotal;
  final double? conversionFromPrevious;

  const AnalyticsFunnelStageModel({
    this.key,
    this.label,
    this.statuses,
    this.count,
    this.percentageOfTotal,
    this.conversionFromPrevious,
  });

  factory AnalyticsFunnelStageModel.fromJson(Map<String, dynamic> data) =>
      AnalyticsFunnelStageModel(
        key: Utils.toStringSafe(data['key']),
        label: Utils.toStringSafe(data['label']),
        statuses: (data['statuses'] is List)
            ? List<int>.from(
                (data['statuses'] as List).map((e) => Utils.toIntSafe(e) ?? 0),
              )
            : null,
        count: Utils.toIntSafe(data['count']),
        percentageOfTotal: Utils.toDoubleSafe(data['percentage_of_total']),
        conversionFromPrevious: Utils.toDoubleSafe(
          data['conversion_from_previous'],
        ),
      );

  AnalyticsFunnelStageModel copyWith({
    String? key,
    String? label,
    List<int>? statuses,
    int? count,
    double? percentageOfTotal,
    double? conversionFromPrevious,
  }) {
    return AnalyticsFunnelStageModel(
      key: key ?? this.key,
      label: label ?? this.label,
      statuses: statuses ?? this.statuses,
      count: count ?? this.count,
      percentageOfTotal: percentageOfTotal ?? this.percentageOfTotal,
      conversionFromPrevious:
          conversionFromPrevious ?? this.conversionFromPrevious,
    );
  }

  @override
  List<Object?> get props => [
    key,
    label,
    statuses,
    count,
    percentageOfTotal,
    conversionFromPrevious,
  ];
}

class AnalyticsFunnelDropOffModel extends Equatable {
  final AnalyticsDropOffTopStageModel? topStage;
  final AnalyticsRejectedBreakdownModel? rejectedBreakdown;
  final AnalyticsStalledBreakdownModel? stalledBreakdown;

  const AnalyticsFunnelDropOffModel({
    this.topStage,
    this.rejectedBreakdown,
    this.stalledBreakdown,
  });

  factory AnalyticsFunnelDropOffModel.fromJson(Map<String, dynamic> data) =>
      AnalyticsFunnelDropOffModel(
        topStage: (data['top_stage'] is Map<String, dynamic>)
            ? AnalyticsDropOffTopStageModel.fromJson(data['top_stage'])
            : null,
        rejectedBreakdown: (data['rejected_breakdown'] is Map<String, dynamic>)
            ? AnalyticsRejectedBreakdownModel.fromJson(
                data['rejected_breakdown'],
              )
            : null,
        stalledBreakdown: (data['stalled_breakdown'] is Map<String, dynamic>)
            ? AnalyticsStalledBreakdownModel.fromJson(data['stalled_breakdown'])
            : null,
      );

  AnalyticsFunnelDropOffModel copyWith({
    AnalyticsDropOffTopStageModel? topStage,
    AnalyticsRejectedBreakdownModel? rejectedBreakdown,
    AnalyticsStalledBreakdownModel? stalledBreakdown,
  }) {
    return AnalyticsFunnelDropOffModel(
      topStage: topStage ?? this.topStage,
      rejectedBreakdown: rejectedBreakdown ?? this.rejectedBreakdown,
      stalledBreakdown: stalledBreakdown ?? this.stalledBreakdown,
    );
  }

  @override
  List<Object?> get props => [topStage, rejectedBreakdown, stalledBreakdown];
}

class AnalyticsDropOffTopStageModel extends Equatable {
  final String? key;
  final String? label;
  final int? rejectedCount;
  final int? stalledCount;
  final int? totalCount;

  const AnalyticsDropOffTopStageModel({
    this.key,
    this.label,
    this.rejectedCount,
    this.stalledCount,
    this.totalCount,
  });

  factory AnalyticsDropOffTopStageModel.fromJson(Map<String, dynamic> data) =>
      AnalyticsDropOffTopStageModel(
        key: Utils.toStringSafe(data['key']),
        label: Utils.toStringSafe(data['label']),
        rejectedCount: Utils.toIntSafe(data['rejected_count']),
        stalledCount: Utils.toIntSafe(data['stalled_count']),
        totalCount: Utils.toIntSafe(data['total_count']),
      );

  AnalyticsDropOffTopStageModel copyWith({
    String? key,
    String? label,
    int? rejectedCount,
    int? stalledCount,
    int? totalCount,
  }) {
    return AnalyticsDropOffTopStageModel(
      key: key ?? this.key,
      label: label ?? this.label,
      rejectedCount: rejectedCount ?? this.rejectedCount,
      stalledCount: stalledCount ?? this.stalledCount,
      totalCount: totalCount ?? this.totalCount,
    );
  }

  @override
  List<Object?> get props => [
    key,
    label,
    rejectedCount,
    stalledCount,
    totalCount,
  ];
}

class AnalyticsRejectedBreakdownModel extends Equatable {
  final int? cvScreening;
  final int? interview;
  final int? offering;

  const AnalyticsRejectedBreakdownModel({
    this.cvScreening,
    this.interview,
    this.offering,
  });

  factory AnalyticsRejectedBreakdownModel.fromJson(Map<String, dynamic> data) =>
      AnalyticsRejectedBreakdownModel(
        cvScreening: Utils.toIntSafe(data['cv_screening']),
        interview: Utils.toIntSafe(data['interview']),
        offering: Utils.toIntSafe(data['offering']),
      );

  AnalyticsRejectedBreakdownModel copyWith({
    int? cvScreening,
    int? interview,
    int? offering,
  }) {
    return AnalyticsRejectedBreakdownModel(
      cvScreening: cvScreening ?? this.cvScreening,
      interview: interview ?? this.interview,
      offering: offering ?? this.offering,
    );
  }

  @override
  List<Object?> get props => [cvScreening, interview, offering];
}

class AnalyticsStalledBreakdownModel extends Equatable {
  final int? cvScreening;
  final int? interview;

  const AnalyticsStalledBreakdownModel({this.cvScreening, this.interview});

  factory AnalyticsStalledBreakdownModel.fromJson(Map<String, dynamic> data) =>
      AnalyticsStalledBreakdownModel(
        cvScreening: Utils.toIntSafe(data['cv_screening']),
        interview: Utils.toIntSafe(data['interview']),
      );

  AnalyticsStalledBreakdownModel copyWith({int? cvScreening, int? interview}) {
    return AnalyticsStalledBreakdownModel(
      cvScreening: cvScreening ?? this.cvScreening,
      interview: interview ?? this.interview,
    );
  }

  @override
  List<Object?> get props => [cvScreening, interview];
}

class AnalyticsGhostedExpiredModel extends Equatable {
  final int? count;
  final double? percentage;
  final int? explicitGhostedCount;
  final int? expiredOnHold30dCount;
  final int? staleApplied30dCount;

  const AnalyticsGhostedExpiredModel({
    this.count,
    this.percentage,
    this.explicitGhostedCount,
    this.expiredOnHold30dCount,
    this.staleApplied30dCount,
  });

  factory AnalyticsGhostedExpiredModel.fromJson(Map<String, dynamic> data) =>
      AnalyticsGhostedExpiredModel(
        count: Utils.toIntSafe(data['count']),
        percentage: Utils.toDoubleSafe(data['percentage']),
        explicitGhostedCount: Utils.toIntSafe(data['explicit_ghosted_count']),
        expiredOnHold30dCount: Utils.toIntSafe(
          data['expired_on_hold_30d_count'],
        ),
        staleApplied30dCount: Utils.toIntSafe(data['stale_applied_30d_count']),
      );

  AnalyticsGhostedExpiredModel copyWith({
    int? count,
    double? percentage,
    int? explicitGhostedCount,
    int? expiredOnHold30dCount,
    int? staleApplied30dCount,
  }) {
    return AnalyticsGhostedExpiredModel(
      count: count ?? this.count,
      percentage: percentage ?? this.percentage,
      explicitGhostedCount: explicitGhostedCount ?? this.explicitGhostedCount,
      expiredOnHold30dCount:
          expiredOnHold30dCount ?? this.expiredOnHold30dCount,
      staleApplied30dCount: staleApplied30dCount ?? this.staleApplied30dCount,
    );
  }

  @override
  List<Object?> get props => [
    count,
    percentage,
    explicitGhostedCount,
    expiredOnHold30dCount,
    staleApplied30dCount,
  ];
}

class AnalyticsRejectionInsightsModel extends Equatable {
  final int? totalRejected;
  final List<AnalyticsRejectionReasonModel>? reasons;

  const AnalyticsRejectionInsightsModel({this.totalRejected, this.reasons});

  factory AnalyticsRejectionInsightsModel.fromJson(Map<String, dynamic> data) =>
      AnalyticsRejectionInsightsModel(
        totalRejected: Utils.toIntSafe(data['total_rejected']),
        reasons: (data['reasons'] is List)
            ? List<AnalyticsRejectionReasonModel>.from(
                (data['reasons'] as List).map(
                  (e) => AnalyticsRejectionReasonModel.fromJson(
                    Map<String, dynamic>.from(e),
                  ),
                ),
              )
            : null,
      );

  AnalyticsRejectionInsightsModel copyWith({
    int? totalRejected,
    List<AnalyticsRejectionReasonModel>? reasons,
  }) {
    return AnalyticsRejectionInsightsModel(
      totalRejected: totalRejected ?? this.totalRejected,
      reasons: reasons ?? this.reasons,
    );
  }

  @override
  List<Object?> get props => [totalRejected, reasons];
}

class AnalyticsRejectionReasonModel extends Equatable {
  final String? code;
  final String? label;
  final bool? isActionable;
  final int? count;
  final double? percentage;
  final List<AnalyticsApplicationBriefModel>? applications;

  const AnalyticsRejectionReasonModel({
    this.code,
    this.label,
    this.isActionable,
    this.count,
    this.percentage,
    this.applications,
  });

  factory AnalyticsRejectionReasonModel.fromJson(Map<String, dynamic> data) =>
      AnalyticsRejectionReasonModel(
        code: Utils.toStringSafe(data['code']),
        label: Utils.toStringSafe(data['label']),
        isActionable: data['is_actionable'] is bool
            ? data['is_actionable']
            : (data['is_actionable']?.toString().toLowerCase() == 'true' ||
                  data['is_actionable'] == 1),
        count: Utils.toIntSafe(data['count']),
        percentage: Utils.toDoubleSafe(data['percentage']),
        applications: (data['applications'] is List)
            ? List<AnalyticsApplicationBriefModel>.from(
                (data['applications'] as List).map(
                  (e) => AnalyticsApplicationBriefModel.fromJson(
                    Map<String, dynamic>.from(e),
                  ),
                ),
              )
            : null,
      );

  AnalyticsRejectionReasonModel copyWith({
    String? code,
    String? label,
    bool? isActionable,
    int? count,
    double? percentage,
    List<AnalyticsApplicationBriefModel>? applications,
  }) {
    return AnalyticsRejectionReasonModel(
      code: code ?? this.code,
      label: label ?? this.label,
      isActionable: isActionable ?? this.isActionable,
      count: count ?? this.count,
      percentage: percentage ?? this.percentage,
      applications: applications ?? this.applications,
    );
  }

  @override
  List<Object?> get props => [
    code,
    label,
    isActionable,
    count,
    percentage,
    applications,
  ];
}

class AnalyticsChannelEffectivenessModel extends Equatable {
  final int? totalChannels;
  final AnalyticsChannelItemModel? topConvertingChannel;
  final List<AnalyticsChannelItemModel>? channels;

  const AnalyticsChannelEffectivenessModel({
    this.totalChannels,
    this.topConvertingChannel,
    this.channels,
  });

  factory AnalyticsChannelEffectivenessModel.fromJson(
    Map<String, dynamic> data,
  ) => AnalyticsChannelEffectivenessModel(
    totalChannels: Utils.toIntSafe(data['total_channels']),
    topConvertingChannel:
        (data['top_converting_channel'] is Map<String, dynamic>)
        ? AnalyticsChannelItemModel.fromJson(data['top_converting_channel'])
        : null,
    channels: (data['channels'] is List)
        ? List<AnalyticsChannelItemModel>.from(
            (data['channels'] as List).map(
              (e) => AnalyticsChannelItemModel.fromJson(
                Map<String, dynamic>.from(e),
              ),
            ),
          )
        : null,
  );

  AnalyticsChannelEffectivenessModel copyWith({
    int? totalChannels,
    AnalyticsChannelItemModel? topConvertingChannel,
    List<AnalyticsChannelItemModel>? channels,
  }) {
    return AnalyticsChannelEffectivenessModel(
      totalChannels: totalChannels ?? this.totalChannels,
      topConvertingChannel: topConvertingChannel ?? this.topConvertingChannel,
      channels: channels ?? this.channels,
    );
  }

  @override
  List<Object?> get props => [totalChannels, topConvertingChannel, channels];
}

class AnalyticsChannelItemModel extends Equatable {
  final String? channel;
  final int? volume;
  final double? volumeSharePercentage;
  final int? respondedCount;
  final double? responseRate;
  final int? screeningCount;
  final double? screeningConversionRate;
  final int? interviewCount;
  final double? interviewConversionRate;
  final int? rejectedCount;
  final int? passiveCount;
  final double? passiveRate;
  final double? effectivenessScore;

  const AnalyticsChannelItemModel({
    this.channel,
    this.volume,
    this.volumeSharePercentage,
    this.respondedCount,
    this.responseRate,
    this.screeningCount,
    this.screeningConversionRate,
    this.interviewCount,
    this.interviewConversionRate,
    this.rejectedCount,
    this.passiveCount,
    this.passiveRate,
    this.effectivenessScore,
  });

  factory AnalyticsChannelItemModel.fromJson(Map<String, dynamic> data) =>
      AnalyticsChannelItemModel(
        channel: Utils.toStringSafe(data['channel']),
        volume: Utils.toIntSafe(data['volume']),
        volumeSharePercentage: Utils.toDoubleSafe(
          data['volume_share_percentage'],
        ),
        respondedCount: Utils.toIntSafe(data['responded_count']),
        responseRate: Utils.toDoubleSafe(data['response_rate']),
        screeningCount: Utils.toIntSafe(data['screening_count']),
        screeningConversionRate: Utils.toDoubleSafe(
          data['screening_conversion_rate'],
        ),
        interviewCount: Utils.toIntSafe(data['interview_count']),
        interviewConversionRate: Utils.toDoubleSafe(
          data['interview_conversion_rate'],
        ),
        rejectedCount: Utils.toIntSafe(data['rejected_count']),
        passiveCount: Utils.toIntSafe(data['passive_count']),
        passiveRate: Utils.toDoubleSafe(data['passive_rate']),
        effectivenessScore: Utils.toDoubleSafe(data['effectiveness_score']),
      );

  AnalyticsChannelItemModel copyWith({
    String? channel,
    int? volume,
    double? volumeSharePercentage,
    int? respondedCount,
    double? responseRate,
    int? screeningCount,
    double? screeningConversionRate,
    int? interviewCount,
    double? interviewConversionRate,
    int? rejectedCount,
    int? passiveCount,
    double? passiveRate,
    double? effectivenessScore,
  }) {
    return AnalyticsChannelItemModel(
      channel: channel ?? this.channel,
      volume: volume ?? this.volume,
      volumeSharePercentage:
          volumeSharePercentage ?? this.volumeSharePercentage,
      respondedCount: respondedCount ?? this.respondedCount,
      responseRate: responseRate ?? this.responseRate,
      screeningCount: screeningCount ?? this.screeningCount,
      screeningConversionRate:
          screeningConversionRate ?? this.screeningConversionRate,
      interviewCount: interviewCount ?? this.interviewCount,
      interviewConversionRate:
          interviewConversionRate ?? this.interviewConversionRate,
      rejectedCount: rejectedCount ?? this.rejectedCount,
      passiveCount: passiveCount ?? this.passiveCount,
      passiveRate: passiveRate ?? this.passiveRate,
      effectivenessScore: effectivenessScore ?? this.effectivenessScore,
    );
  }

  @override
  List<Object?> get props => [
    channel,
    volume,
    volumeSharePercentage,
    respondedCount,
    responseRate,
    screeningCount,
    screeningConversionRate,
    interviewCount,
    interviewConversionRate,
    rejectedCount,
    passiveCount,
    passiveRate,
    effectivenessScore,
  ];
}

class AnalyticsIndustryDistributionModel extends Equatable {
  final int? totalIndustries;
  final int? totalCompanies;
  final int? totalApplications;
  final List<AnalyticsIndustryDistributionItemModel>? industries;

  const AnalyticsIndustryDistributionModel({
    this.totalIndustries,
    this.totalCompanies,
    this.totalApplications,
    this.industries,
  });

  factory AnalyticsIndustryDistributionModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return AnalyticsIndustryDistributionModel(
      totalIndustries: Utils.toIntSafe(json['total_industries']),
      totalCompanies: Utils.toIntSafe(json['total_companies']),
      totalApplications: Utils.toIntSafe(json['total_applications']),
      industries: (json['industries'] is List)
          ? List<AnalyticsIndustryDistributionItemModel>.from(
              (json['industries'] as List).map(
                (e) => AnalyticsIndustryDistributionItemModel.fromJson(
                  Map<String, dynamic>.from(e),
                ),
              ),
            )
          : null,
    );
  }

  AnalyticsIndustryDistributionModel copyWith({
    int? totalIndustries,
    int? totalCompanies,
    int? totalApplications,
    List<AnalyticsIndustryDistributionItemModel>? industries,
  }) {
    return AnalyticsIndustryDistributionModel(
      totalIndustries: totalIndustries ?? this.totalIndustries,
      totalCompanies: totalCompanies ?? this.totalCompanies,
      totalApplications: totalApplications ?? this.totalApplications,
      industries: industries ?? this.industries,
    );
  }

  @override
  List<Object?> get props => [
    totalIndustries,
    totalCompanies,
    totalApplications,
    industries,
  ];
}

class AnalyticsIndustryDistributionItemModel extends Equatable {
  final String? industry;
  final int? companyCount;
  final int? applicationCount;
  final double? sharePercentage;

  const AnalyticsIndustryDistributionItemModel({
    this.industry,
    this.companyCount,
    this.applicationCount,
    this.sharePercentage,
  });

  factory AnalyticsIndustryDistributionItemModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return AnalyticsIndustryDistributionItemModel(
      industry: Utils.toStringSafe(json['industry']),
      companyCount: Utils.toIntSafe(json['company_count']),
      applicationCount: Utils.toIntSafe(json['application_count']),
      sharePercentage: Utils.toDoubleSafe(json['share_percentage']),
    );
  }

  AnalyticsIndustryDistributionItemModel copyWith({
    String? industry,
    int? companyCount,
    int? applicationCount,
    double? sharePercentage,
  }) {
    return AnalyticsIndustryDistributionItemModel(
      industry: industry ?? this.industry,
      companyCount: companyCount ?? this.companyCount,
      applicationCount: applicationCount ?? this.applicationCount,
      sharePercentage: sharePercentage ?? this.sharePercentage,
    );
  }

  @override
  List<Object?> get props => [
    industry,
    companyCount,
    applicationCount,
    sharePercentage,
  ];
}

class AnalyticsLocationDistributionModel extends Equatable {
  final int? totalLocations;
  final int? totalRegions;
  final int? totalCompanies;
  final int? totalApplications;
  final int? remoteApplicationsCount;
  final List<AnalyticsLocationItemModel>? locations;
  final List<AnalyticsRegionItemModel>? regions;

  const AnalyticsLocationDistributionModel({
    this.totalLocations,
    this.totalRegions,
    this.totalCompanies,
    this.totalApplications,
    this.remoteApplicationsCount,
    this.locations,
    this.regions,
  });

  factory AnalyticsLocationDistributionModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return AnalyticsLocationDistributionModel(
      totalLocations: Utils.toIntSafe(json['total_locations']),
      totalRegions: Utils.toIntSafe(json['total_regions']),
      totalCompanies: Utils.toIntSafe(json['total_companies']),
      totalApplications: Utils.toIntSafe(json['total_applications']),
      remoteApplicationsCount: Utils.toIntSafe(
        json['remote_applications_count'],
      ),
      locations: (json['locations'] is List)
          ? List<AnalyticsLocationItemModel>.from(
              (json['locations'] as List).map(
                (e) => AnalyticsLocationItemModel.fromJson(
                  Map<String, dynamic>.from(e),
                ),
              ),
            )
          : null,
      regions: (json['regions'] is List)
          ? List<AnalyticsRegionItemModel>.from(
              (json['regions'] as List).map(
                (e) => AnalyticsRegionItemModel.fromJson(
                  Map<String, dynamic>.from(e),
                ),
              ),
            )
          : null,
    );
  }

  AnalyticsLocationDistributionModel copyWith({
    int? totalLocations,
    int? totalRegions,
    int? totalCompanies,
    int? totalApplications,
    int? remoteApplicationsCount,
    List<AnalyticsLocationItemModel>? locations,
    List<AnalyticsRegionItemModel>? regions,
  }) {
    return AnalyticsLocationDistributionModel(
      totalLocations: totalLocations ?? this.totalLocations,
      totalRegions: totalRegions ?? this.totalRegions,
      totalCompanies: totalCompanies ?? this.totalCompanies,
      totalApplications: totalApplications ?? this.totalApplications,
      remoteApplicationsCount:
          remoteApplicationsCount ?? this.remoteApplicationsCount,
      locations: locations ?? this.locations,
      regions: regions ?? this.regions,
    );
  }

  @override
  List<Object?> get props => [
    totalLocations,
    totalRegions,
    totalCompanies,
    totalApplications,
    remoteApplicationsCount,
    locations,
    regions,
  ];
}

class AnalyticsLocationItemModel extends Equatable {
  final String? location;
  final String? region;
  final int? companyCount;
  final int? applicationCount;
  final int? remoteCount;
  final double? sharePercentage;

  const AnalyticsLocationItemModel({
    this.location,
    this.region,
    this.companyCount,
    this.applicationCount,
    this.remoteCount,
    this.sharePercentage,
  });

  factory AnalyticsLocationItemModel.fromJson(Map<String, dynamic> json) {
    return AnalyticsLocationItemModel(
      location: Utils.toStringSafe(json['location']),
      region: Utils.toStringSafe(json['region']),
      companyCount: Utils.toIntSafe(json['company_count']),
      applicationCount: Utils.toIntSafe(json['application_count']),
      remoteCount: Utils.toIntSafe(json['remote_count']),
      sharePercentage: Utils.toDoubleSafe(json['share_percentage']),
    );
  }

  AnalyticsLocationItemModel copyWith({
    String? location,
    String? region,
    int? companyCount,
    int? applicationCount,
    int? remoteCount,
    double? sharePercentage,
  }) {
    return AnalyticsLocationItemModel(
      location: location ?? this.location,
      region: region ?? this.region,
      companyCount: companyCount ?? this.companyCount,
      applicationCount: applicationCount ?? this.applicationCount,
      remoteCount: remoteCount ?? this.remoteCount,
      sharePercentage: sharePercentage ?? this.sharePercentage,
    );
  }

  @override
  List<Object?> get props => [
    location,
    region,
    companyCount,
    applicationCount,
    remoteCount,
    sharePercentage,
  ];
}

class AnalyticsRegionItemModel extends Equatable {
  final String? region;
  final int? cityCount;
  final int? companyCount;
  final int? applicationCount;
  final double? sharePercentage;

  const AnalyticsRegionItemModel({
    this.region,
    this.cityCount,
    this.companyCount,
    this.applicationCount,
    this.sharePercentage,
  });

  factory AnalyticsRegionItemModel.fromJson(Map<String, dynamic> json) {
    return AnalyticsRegionItemModel(
      region: Utils.toStringSafe(json['region']),
      cityCount: Utils.toIntSafe(json['city_count']),
      companyCount: Utils.toIntSafe(json['company_count']),
      applicationCount: Utils.toIntSafe(json['application_count']),
      sharePercentage: Utils.toDoubleSafe(json['share_percentage']),
    );
  }

  AnalyticsRegionItemModel copyWith({
    String? region,
    int? cityCount,
    int? companyCount,
    int? applicationCount,
    double? sharePercentage,
  }) {
    return AnalyticsRegionItemModel(
      region: region ?? this.region,
      cityCount: cityCount ?? this.cityCount,
      companyCount: companyCount ?? this.companyCount,
      applicationCount: applicationCount ?? this.applicationCount,
      sharePercentage: sharePercentage ?? this.sharePercentage,
    );
  }

  @override
  List<Object?> get props => [
    region,
    cityCount,
    companyCount,
    applicationCount,
    sharePercentage,
  ];
}

class AnalyticsRepeatApplicationsModel extends Equatable {
  final int? totalRepeatCompanies;
  final int? totalRepeatApplications;
  final int? progressedFurtherCount;
  final int? sameOutcomeCount;
  final int? pendingOrEarlierCount;
  final List<AnalyticsRepeatCompanyModel>? companies;

  const AnalyticsRepeatApplicationsModel({
    this.totalRepeatCompanies,
    this.totalRepeatApplications,
    this.progressedFurtherCount,
    this.sameOutcomeCount,
    this.pendingOrEarlierCount,
    this.companies,
  });

  factory AnalyticsRepeatApplicationsModel.fromJson(
    Map<String, dynamic> data,
  ) => AnalyticsRepeatApplicationsModel(
    totalRepeatCompanies: Utils.toIntSafe(data['total_repeat_companies']),
    totalRepeatApplications: Utils.toIntSafe(data['total_repeat_applications']),
    progressedFurtherCount: Utils.toIntSafe(data['progressed_further_count']),
    sameOutcomeCount: Utils.toIntSafe(data['same_outcome_count']),
    pendingOrEarlierCount: Utils.toIntSafe(data['pending_or_earlier_count']),
    companies: (data['companies'] is List)
        ? List<AnalyticsRepeatCompanyModel>.from(
            (data['companies'] as List).map(
              (e) => AnalyticsRepeatCompanyModel.fromJson(
                Map<String, dynamic>.from(e),
              ),
            ),
          )
        : null,
  );

  AnalyticsRepeatApplicationsModel copyWith({
    int? totalRepeatCompanies,
    int? totalRepeatApplications,
    int? progressedFurtherCount,
    int? sameOutcomeCount,
    int? pendingOrEarlierCount,
    List<AnalyticsRepeatCompanyModel>? companies,
  }) {
    return AnalyticsRepeatApplicationsModel(
      totalRepeatCompanies: totalRepeatCompanies ?? this.totalRepeatCompanies,
      totalRepeatApplications:
          totalRepeatApplications ?? this.totalRepeatApplications,
      progressedFurtherCount:
          progressedFurtherCount ?? this.progressedFurtherCount,
      sameOutcomeCount: sameOutcomeCount ?? this.sameOutcomeCount,
      pendingOrEarlierCount:
          pendingOrEarlierCount ?? this.pendingOrEarlierCount,
      companies: companies ?? this.companies,
    );
  }

  @override
  List<Object?> get props => [
    totalRepeatCompanies,
    totalRepeatApplications,
    progressedFurtherCount,
    sameOutcomeCount,
    pendingOrEarlierCount,
    companies,
  ];
}

class AnalyticsRepeatCompanyModel extends Equatable {
  final int? companyId;
  final String? companyName;
  final String? industry;
  final int? applicationCount;
  final String? comparisonOutcome;
  final String? comparisonLabel;
  final AnalyticsRepeatAttemptModel? firstApplication;
  final AnalyticsRepeatAttemptModel? latestApplication;
  final List<AnalyticsRepeatAttemptModel>? applications;

  const AnalyticsRepeatCompanyModel({
    this.companyId,
    this.companyName,
    this.industry,
    this.applicationCount,
    this.comparisonOutcome,
    this.comparisonLabel,
    this.firstApplication,
    this.latestApplication,
    this.applications,
  });

  factory AnalyticsRepeatCompanyModel.fromJson(Map<String, dynamic> data) =>
      AnalyticsRepeatCompanyModel(
        companyId: Utils.toIntSafe(data['company_id']),
        companyName: Utils.toStringSafe(data['company_name']),
        industry: Utils.toStringSafe(data['industry']),
        applicationCount: Utils.toIntSafe(data['application_count']),
        comparisonOutcome: Utils.toStringSafe(data['comparison_outcome']),
        comparisonLabel: Utils.toStringSafe(data['comparison_label']),
        firstApplication: (data['first_application'] is Map<String, dynamic>)
            ? AnalyticsRepeatAttemptModel.fromJson(data['first_application'])
            : null,
        latestApplication: (data['latest_application'] is Map<String, dynamic>)
            ? AnalyticsRepeatAttemptModel.fromJson(data['latest_application'])
            : null,
        applications: (data['applications'] is List)
            ? List<AnalyticsRepeatAttemptModel>.from(
                (data['applications'] as List).map(
                  (e) => AnalyticsRepeatAttemptModel.fromJson(
                    Map<String, dynamic>.from(e),
                  ),
                ),
              )
            : null,
      );

  AnalyticsRepeatCompanyModel copyWith({
    int? companyId,
    String? companyName,
    String? industry,
    int? applicationCount,
    String? comparisonOutcome,
    String? comparisonLabel,
    AnalyticsRepeatAttemptModel? firstApplication,
    AnalyticsRepeatAttemptModel? latestApplication,
    List<AnalyticsRepeatAttemptModel>? applications,
  }) {
    return AnalyticsRepeatCompanyModel(
      companyId: companyId ?? this.companyId,
      companyName: companyName ?? this.companyName,
      industry: industry ?? this.industry,
      applicationCount: applicationCount ?? this.applicationCount,
      comparisonOutcome: comparisonOutcome ?? this.comparisonOutcome,
      comparisonLabel: comparisonLabel ?? this.comparisonLabel,
      firstApplication: firstApplication ?? this.firstApplication,
      latestApplication: latestApplication ?? this.latestApplication,
      applications: applications ?? this.applications,
    );
  }

  @override
  List<Object?> get props => [
    companyId,
    companyName,
    industry,
    applicationCount,
    comparisonOutcome,
    comparisonLabel,
    firstApplication,
    latestApplication,
    applications,
  ];
}

class AnalyticsRepeatAttemptModel extends Equatable {
  final int? attempt;
  final int? id;
  final String? jobIdentity;
  final String? position;
  final String? channel;
  final String? appliedAt;
  final int? latestStatus;
  final String? latestStatusLabel;
  final int? highestStageStatus;
  final String? highestStageLabel;
  final List<int>? statusHistory;

  const AnalyticsRepeatAttemptModel({
    this.attempt,
    this.id,
    this.jobIdentity,
    this.position,
    this.channel,
    this.appliedAt,
    this.latestStatus,
    this.latestStatusLabel,
    this.highestStageStatus,
    this.highestStageLabel,
    this.statusHistory,
  });

  factory AnalyticsRepeatAttemptModel.fromJson(Map<String, dynamic> data) =>
      AnalyticsRepeatAttemptModel(
        attempt: Utils.toIntSafe(data['attempt']),
        id: Utils.toIntSafe(data['id']),
        jobIdentity: Utils.toStringSafe(data['job_identity']),
        position: Utils.toStringSafe(data['position']),
        channel: Utils.toStringSafe(data['channel']),
        appliedAt: Utils.toStringSafe(data['applied_at']),
        latestStatus: Utils.toIntSafe(data['latest_status']),
        latestStatusLabel: Utils.toStringSafe(data['latest_status_label']),
        highestStageStatus: Utils.toIntSafe(data['highest_stage_status']),
        highestStageLabel: Utils.toStringSafe(data['highest_stage_label']),
        statusHistory: (data['status_history'] is List)
            ? List<int>.from(
                (data['status_history'] as List).map(
                  (e) => Utils.toIntSafe(e) ?? 0,
                ),
              )
            : null,
      );

  AnalyticsRepeatAttemptModel copyWith({
    int? attempt,
    int? id,
    String? jobIdentity,
    String? position,
    String? channel,
    String? appliedAt,
    int? latestStatus,
    String? latestStatusLabel,
    int? highestStageStatus,
    String? highestStageLabel,
    List<int>? statusHistory,
  }) {
    return AnalyticsRepeatAttemptModel(
      attempt: attempt ?? this.attempt,
      id: id ?? this.id,
      jobIdentity: jobIdentity ?? this.jobIdentity,
      position: position ?? this.position,
      channel: channel ?? this.channel,
      appliedAt: appliedAt ?? this.appliedAt,
      latestStatus: latestStatus ?? this.latestStatus,
      latestStatusLabel: latestStatusLabel ?? this.latestStatusLabel,
      highestStageStatus: highestStageStatus ?? this.highestStageStatus,
      highestStageLabel: highestStageLabel ?? this.highestStageLabel,
      statusHistory: statusHistory ?? this.statusHistory,
    );
  }

  @override
  List<Object?> get props => [
    attempt,
    id,
    jobIdentity,
    position,
    channel,
    appliedAt,
    latestStatus,
    latestStatusLabel,
    highestStageStatus,
    highestStageLabel,
    statusHistory,
  ];
}

class AnalyticsApplicationBriefModel extends Equatable {
  final int? id;
  final String? jobIdentity;
  final String? companyName;
  final String? position;
  final int? latestStatus;
  final String? latestStatusLabel;
  final String? appliedAt;
  final String? notes;

  const AnalyticsApplicationBriefModel({
    this.id,
    this.jobIdentity,
    this.companyName,
    this.position,
    this.latestStatus,
    this.latestStatusLabel,
    this.appliedAt,
    this.notes,
  });

  factory AnalyticsApplicationBriefModel.fromJson(Map<String, dynamic> data) =>
      AnalyticsApplicationBriefModel(
        id: Utils.toIntSafe(data['id']),
        jobIdentity: Utils.toStringSafe(data['job_identity']),
        companyName: Utils.toStringSafe(data['company_name']),
        position: Utils.toStringSafe(data['position']),
        latestStatus: Utils.toIntSafe(data['latest_status']),
        latestStatusLabel: Utils.toStringSafe(data['latest_status_label']),
        appliedAt: Utils.toStringSafe(data['applied_at']),
        notes: Utils.toStringSafe(data['notes']),
      );

  AnalyticsApplicationBriefModel copyWith({
    int? id,
    String? jobIdentity,
    String? companyName,
    String? position,
    int? latestStatus,
    String? latestStatusLabel,
    String? appliedAt,
    String? notes,
  }) {
    return AnalyticsApplicationBriefModel(
      id: id ?? this.id,
      jobIdentity: jobIdentity ?? this.jobIdentity,
      companyName: companyName ?? this.companyName,
      position: position ?? this.position,
      latestStatus: latestStatus ?? this.latestStatus,
      latestStatusLabel: latestStatusLabel ?? this.latestStatusLabel,
      appliedAt: appliedAt ?? this.appliedAt,
      notes: notes ?? this.notes,
    );
  }

  @override
  List<Object?> get props => [
    id,
    jobIdentity,
    companyName,
    position,
    latestStatus,
    latestStatusLabel,
    appliedAt,
    notes,
  ];
}

class AnalyticsApplicationsBreakdownModel extends Equatable {
  final int? totalApplications;
  final int? totalRejected;
  final int? nonRejectedCount;
  final int? totalReasonMentions;
  final int? activePipelineCount;
  final int? rejectedAndClosedCount;
  final List<AnalyticsApplicationBreakdownItemModel>? items;

  const AnalyticsApplicationsBreakdownModel({
    this.totalApplications,
    this.totalRejected,
    this.nonRejectedCount,
    this.totalReasonMentions,
    this.activePipelineCount,
    this.rejectedAndClosedCount,
    this.items,
  });

  factory AnalyticsApplicationsBreakdownModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return AnalyticsApplicationsBreakdownModel(
      totalApplications: Utils.toIntSafe(json['total_applications']),
      totalRejected: Utils.toIntSafe(json['total_rejected']),
      nonRejectedCount: Utils.toIntSafe(json['non_rejected_count']),
      totalReasonMentions: Utils.toIntSafe(json['total_reason_mentions']),
      activePipelineCount: Utils.toIntSafe(json['active_pipeline_count']),
      rejectedAndClosedCount: Utils.toIntSafe(
        json['rejected_and_closed_count'],
      ),
      items: (json['items'] is List)
          ? List<AnalyticsApplicationBreakdownItemModel>.from(
              (json['items'] as List).map(
                (e) => AnalyticsApplicationBreakdownItemModel.fromJson(
                  Map<String, dynamic>.from(e),
                ),
              ),
            )
          : null,
    );
  }

  AnalyticsApplicationsBreakdownModel copyWith({
    int? totalApplications,
    int? totalRejected,
    int? nonRejectedCount,
    int? totalReasonMentions,
    int? activePipelineCount,
    int? rejectedAndClosedCount,
    List<AnalyticsApplicationBreakdownItemModel>? items,
  }) {
    return AnalyticsApplicationsBreakdownModel(
      totalApplications: totalApplications ?? this.totalApplications,
      totalRejected: totalRejected ?? this.totalRejected,
      nonRejectedCount: nonRejectedCount ?? this.nonRejectedCount,
      totalReasonMentions: totalReasonMentions ?? this.totalReasonMentions,
      activePipelineCount: activePipelineCount ?? this.activePipelineCount,
      rejectedAndClosedCount:
          rejectedAndClosedCount ?? this.rejectedAndClosedCount,
      items: items ?? this.items,
    );
  }

  @override
  List<Object?> get props => [
    totalApplications,
    totalRejected,
    nonRejectedCount,
    totalReasonMentions,
    activePipelineCount,
    rejectedAndClosedCount,
    items,
  ];
}

class AnalyticsApplicationBreakdownItemModel extends Equatable {
  final String? key;
  final String? source;
  final String? code;
  final int? statusId;
  final String? label;
  final bool? isActionable;
  final int? count;
  final double? percentage;
  final List<AnalyticsApplicationBriefModel>? applications;

  const AnalyticsApplicationBreakdownItemModel({
    this.key,
    this.source,
    this.code,
    this.statusId,
    this.label,
    this.isActionable,
    this.count,
    this.percentage,
    this.applications,
  });

  factory AnalyticsApplicationBreakdownItemModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return AnalyticsApplicationBreakdownItemModel(
      key: Utils.toStringSafe(json['key']),
      source: Utils.toStringSafe(json['source']),
      code: Utils.toStringSafe(json['code']),
      statusId: Utils.toIntSafe(json['status_id']),
      label: Utils.toStringSafe(json['label']),
      isActionable: json['is_actionable'] is bool
          ? json['is_actionable']
          : (json['is_actionable']?.toString().toLowerCase() == 'true' ||
                json['is_actionable'] == 1),
      count: Utils.toIntSafe(json['count']),
      percentage: Utils.toDoubleSafe(json['percentage']),
      applications: (json['applications'] is List)
          ? List<AnalyticsApplicationBriefModel>.from(
              (json['applications'] as List).map(
                (e) => AnalyticsApplicationBriefModel.fromJson(
                  Map<String, dynamic>.from(e),
                ),
              ),
            )
          : null,
    );
  }

  AnalyticsApplicationBreakdownItemModel copyWith({
    String? key,
    String? source,
    String? code,
    int? statusId,
    String? label,
    bool? isActionable,
    int? count,
    double? percentage,
    List<AnalyticsApplicationBriefModel>? applications,
  }) {
    return AnalyticsApplicationBreakdownItemModel(
      key: key ?? this.key,
      source: source ?? this.source,
      code: code ?? this.code,
      statusId: statusId ?? this.statusId,
      label: label ?? this.label,
      isActionable: isActionable ?? this.isActionable,
      count: count ?? this.count,
      percentage: percentage ?? this.percentage,
      applications: applications ?? this.applications,
    );
  }

  @override
  List<Object?> get props => [
    key,
    source,
    code,
    statusId,
    label,
    isActionable,
    count,
    percentage,
    applications,
  ];
}