part of 'widget.dart';

enum JobApplicationStatus {
  rejected(0),
  applied(1),
  underReview(2),
  portfolioReview(3),
  shortlisted(4),
  assesment(5),
  interviewHr(6),
  interviewUser(7),
  offering(8),
  hired(9),
  withdrawn(10),
  onHold(11),
  ghosted(12),
  talentPool(13),
  reOpened(14),
  positionClosed(15),
  jobDiscovered(16),
  skippedPreApply(17);

  final int code;

  const JobApplicationStatus(this.code);

  static JobApplicationStatus fromInt(int code) {
    return JobApplicationStatus.values.firstWhere(
      (status) => status.code == code,
      orElse: () => JobApplicationStatus.applied,
    );
  }

  static String defaultNote(JobApplicationStatus status) {
    return switch (status) {
      JobApplicationStatus.applied => 'Application submitted and logged.',
      JobApplicationStatus.underReview =>
        'Application is currently under review by the recruitment team.',
      JobApplicationStatus.portfolioReview =>
        'Recruiter visited portfolio link; status updated to Portfolio Review.',
      JobApplicationStatus.shortlisted =>
        'Candidate shortlisted for the next selection stage.',
      JobApplicationStatus.assesment =>
        'Technical assessment or test stage assigned.',
      JobApplicationStatus.interviewHr => 'HR interview stage scheduled.',
      JobApplicationStatus.interviewUser => 'User interview stage scheduled.',
      JobApplicationStatus.offering => 'Job offer extended to candidate.',
      JobApplicationStatus.hired => 'Candidate officially hired.',
      JobApplicationStatus.rejected =>
        'Application was not selected to proceed.',
      JobApplicationStatus.withdrawn => 'Application withdrawn by candidate.',
      JobApplicationStatus.onHold =>
        'Recruitment process is temporarily on hold.',
      JobApplicationStatus.ghosted =>
        'No response received after 30+ days since last activity.',
      JobApplicationStatus.talentPool =>
        'Candidate profile saved in company talent pool for future openings.',
      JobApplicationStatus.reOpened =>
        'Previously inactive application re-opened by recruiter.',
      JobApplicationStatus.positionClosed =>
        'Recruitment closed or position frozen by the company.',
      JobApplicationStatus.jobDiscovered =>
        'Job discovered via Career-Ops; awaiting candidate review before applying.',
      JobApplicationStatus.skippedPreApply =>
        'Skipped during candidate review prior to applying.',
    };
  }
}

class JobStatusConfig {
  final String label;
  final Color primary;
  final Color text;
  final IconData icon;

  const JobStatusConfig({
    required this.label,
    required this.primary,
    required this.text,
    required this.icon,
  });
}

class JobStatusHelper {
  static const Map<JobApplicationStatus, JobStatusConfig> properties = {
    JobApplicationStatus.rejected: JobStatusConfig(
      label: 'Rejected',
      primary: Color(0xFFE11D48),
      text: Color(0xFF9F1239),
      icon: Icons.cancel_rounded,
    ),
    JobApplicationStatus.applied: JobStatusConfig(
      label: 'Applied',
      primary: Color(0xFF6366F1),
      text: Color(0xFF3730A3),
      icon: Icons.send_rounded,
    ),
    JobApplicationStatus.underReview: JobStatusConfig(
      label: 'Under Review',
      primary: Color(0xFF8B5CF6),
      text: Color(0xFF5B21B6),
      icon: Icons.manage_search_rounded,
    ),
    JobApplicationStatus.portfolioReview: JobStatusConfig(
      label: 'Portfolio Visit',
      primary: Color(0xFF0284C7),
      text: Color(0xFF075985),
      icon: Icons.folder_special_rounded,
    ),
    JobApplicationStatus.shortlisted: JobStatusConfig(
      label: 'Shortlisted',
      primary: Color(0xFF0284C7),
      text: Color(0xFF075985),
      icon: Icons.bookmark_added_rounded,
    ),
    JobApplicationStatus.assesment: JobStatusConfig(
      label: 'Assesment',
      primary: Color(0xFF0284C7),
      text: Color(0xFF075985),
      icon: Icons.assignment_rounded,
    ),
    JobApplicationStatus.interviewHr: JobStatusConfig(
      label: 'Interview HR',
      primary: Color(0xFF0284C7),
      text: Color(0xFF075985),
      icon: Icons.person_search_rounded,
    ),
    JobApplicationStatus.interviewUser: JobStatusConfig(
      label: 'Interview User',
      primary: Color(0xFF0284C7),
      text: Color(0xFF075985),
      icon: Icons.groups_rounded,
    ),
    JobApplicationStatus.offering: JobStatusConfig(
      label: 'Offering',
      primary: Color(0xFF059669),
      text: Color(0xFF065F46),
      icon: Icons.local_offer_rounded,
    ),
    JobApplicationStatus.hired: JobStatusConfig(
      label: 'Hired',
      primary: Color(0xFF0284C7),
      text: Color(0xFF075985),
      icon: Icons.check_circle_rounded,
    ),
    JobApplicationStatus.withdrawn: JobStatusConfig(
      label: 'Withdrawn',
      primary: Color(0xFF64748B),
      text: Color(0xFF334155),
      icon: Icons.undo_rounded,
    ),
    JobApplicationStatus.onHold: JobStatusConfig(
      label: 'On Hold',
      primary: Color(0xFF64748B),
      text: Color(0xFF334155),
      icon: Icons.pause_circle_rounded,
    ),
    JobApplicationStatus.ghosted: JobStatusConfig(
      label: 'No Response (30D+)',
      primary: Color(0xFF64748B),
      text: Color(0xFF334155),
      icon: Icons.hourglass_disabled_rounded,
    ),
    JobApplicationStatus.talentPool: JobStatusConfig(
      label: 'Talent Pool',
      primary: Color(0xFF15803D),
      text: Color(0xFF14532D),
      icon: Icons.inventory_2_rounded,
    ),
    JobApplicationStatus.reOpened: JobStatusConfig(
      label: 'Re-Opened',
      primary: Color(0xFF1D4ED8),
      text: Color(0xFF1E3A8A),
      icon: Icons.refresh_rounded,
    ),
    JobApplicationStatus.positionClosed: JobStatusConfig(
      label: 'Position Closed',
      primary: Color(0xFF64748B),
      text: Color(0xFF334155),
      icon: Icons.block_rounded,
    ),
    JobApplicationStatus.jobDiscovered: JobStatusConfig(
      label: 'Job Discovered',
      primary: Color(0xFFD97706),
      text: Color(0xFF92400E),
      icon: Icons.explore_rounded,
    ),
    JobApplicationStatus.skippedPreApply: JobStatusConfig(
      label: 'Skipped',
      primary: Color(0xFF71717A),
      text: Color(0xFF3F3F46),
      icon: Icons.skip_next_rounded,
    ),
  };

  static JobStatusConfig getConfig(JobApplicationStatus status) {
    return properties[status] ?? properties[JobApplicationStatus.applied]!;
  }
}

class JobStatusWidget extends StatelessWidget {
  final JobApplicationStatus status;
  const JobStatusWidget({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final config = JobStatusHelper.properties[status];
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: config!.primary.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Text(
        config.label,
        style: textStyle.copyWith(
          fontSize: 10,
          fontWeight: bold,
          color: config.text,
        ),
      ),
    );
  }
}
