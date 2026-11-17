part of 'model.dart';

class DashboardOverviewModel extends Equatable {
  final int? totalApplications;
  final int? totalCompanies;
  final DashboardApplicationStatusModel? applicationStatus;
  final int? totalCvAccess;
  final int? totalCvViews;
  final int? uniqueVisitors;
  final int? activeCvLinks;
  final String? lastCvAccess;

  const DashboardOverviewModel({
    this.totalApplications,
    this.totalCompanies,
    this.applicationStatus,
    this.totalCvAccess,
    this.totalCvViews,
    this.uniqueVisitors,
    this.activeCvLinks,
    this.lastCvAccess,
  });

  factory DashboardOverviewModel.fromJson(Map<String, dynamic> data) =>
      DashboardOverviewModel(
        totalApplications: Utils.toIntSafe(data['total_applications']),
        totalCompanies: Utils.toIntSafe(data['total_companies']),
        applicationStatus: (data['application_status'] != null)
            ? DashboardApplicationStatusModel.fromJson(
                data['application_status'],
              )
            : null,
        totalCvAccess: Utils.toIntSafe(data['total_cv_access']),
        totalCvViews: Utils.toIntSafe(data['total_cv_views']),
        uniqueVisitors: Utils.toIntSafe(data['unique_visitors']),
        activeCvLinks: Utils.toIntSafe(data['active_cv_links']),
        lastCvAccess: Utils.toStringSafe(data['last_cv_access']),
      );

  DashboardOverviewModel copyWith({
    int? totalApplications,
    int? totalCompanies,
    DashboardApplicationStatusModel? applicationStatus,
    int? totalCvAccess,
    int? totalCvViews,
    int? uniqueVisitors,
    int? activeCvLinks,
    String? lastCvAccess,
  }) {
    return DashboardOverviewModel(
      totalApplications: totalApplications ?? this.totalApplications,
      totalCompanies: totalCompanies ?? this.totalCompanies,
      applicationStatus: applicationStatus ?? this.applicationStatus,
      totalCvAccess: totalCvAccess ?? this.totalCvAccess,
      totalCvViews: totalCvViews ?? this.totalCvViews,
      uniqueVisitors: uniqueVisitors ?? this.uniqueVisitors,
      activeCvLinks: activeCvLinks ?? this.activeCvLinks,
      lastCvAccess: lastCvAccess ?? this.lastCvAccess,
    );
  }

  @override
  List<Object?> get props => [
    totalApplications,
    totalCompanies,
    applicationStatus,
    totalCvAccess,
    totalCvViews,
    uniqueVisitors,
    activeCvLinks,
    lastCvAccess,
  ];
}

class DashboardApplicationStatusModel {
  final int? rejected;
  final int? applied;
  final int? underReview;
  final int? portfolioReview;
  final int? shortlisted;
  final int? assessment;
  final int? interviewHr;
  final int? interviewUser;
  final int? offering;
  final int? hired;
  final int? withdrawn;
  final int? onHold;

  final int? screening;
  final int? interview;

  DashboardApplicationStatusModel({
    this.rejected,
    this.applied,
    this.underReview,
    this.portfolioReview,
    this.shortlisted,
    this.assessment,
    this.interviewHr,
    this.interviewUser,
    this.offering,
    this.hired,
    this.withdrawn,
    this.onHold,
    this.screening = 0,
    this.interview = 0,
  });

  factory DashboardApplicationStatusModel.fromJson(Map<String, dynamic> data) {
    int interviewHr = Utils.toIntSafe(data['interview_hr']) ?? 0;
    int interviewUser = Utils.toIntSafe(data['interview_user']) ?? 0;
    int underReview = Utils.toIntSafe(data['under_review']) ?? 0;
    int portfolioReview = Utils.toIntSafe(data['portfolio_review']) ?? 0;
    int shortlisted = Utils.toIntSafe(data['shortlisted']) ?? 0;
    int assessment = Utils.toIntSafe(data['assessment']) ?? 0;

    return DashboardApplicationStatusModel(
      rejected: Utils.toIntSafe(data['rejected']),
      applied: Utils.toIntSafe(data['applied']),
      underReview: underReview,
      portfolioReview: portfolioReview,
      shortlisted: shortlisted,
      assessment: assessment,
      interviewHr: interviewHr,
      interviewUser: interviewUser,
      offering: Utils.toIntSafe(data['offering']),
      hired: Utils.toIntSafe(data['hired']),
      withdrawn: Utils.toIntSafe(data['withdrawn']),
      onHold: Utils.toIntSafe(data['on_hold']),
      screening: underReview + portfolioReview + shortlisted + assessment,
      interview: interviewHr + interviewUser,
    );
  }

  DashboardApplicationStatusModel copyWith({
    int? rejected,
    int? applied,
    int? underReview,
    int? portfolioReview,
    int? shortlisted,
    int? assessment,
    int? interviewHr,
    int? interviewUser,
    int? offering,
    int? hired,
    int? withdrawn,
    int? onHold,
    int? screening,
    int? interview,
  }) {
    return DashboardApplicationStatusModel(
      rejected: rejected ?? this.rejected,
      applied: applied ?? this.applied,
      underReview: underReview ?? this.underReview,
      portfolioReview: portfolioReview ?? this.portfolioReview,
      shortlisted: shortlisted ?? this.shortlisted,
      assessment: assessment ?? this.assessment,
      interviewHr: interviewHr ?? this.interviewHr,
      interviewUser: interviewUser ?? this.interviewUser,
      offering: offering ?? this.offering,
      hired: hired ?? this.hired,
      withdrawn: withdrawn ?? this.withdrawn,
      onHold: onHold ?? this.onHold,
      screening: screening ?? this.screening,
      interview: interview ?? this.interview,
    );
  }

  List<Object?> get props => [
    rejected,
    applied,
    underReview,
    portfolioReview,
    shortlisted,
    assessment,
    interviewHr,
    interviewUser,
    offering,
    hired,
    withdrawn,
    onHold,
    screening,
    interview,
  ];
}
