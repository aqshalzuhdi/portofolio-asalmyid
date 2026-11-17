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
  onHold(11);

  final int code;

  const JobApplicationStatus(this.code);

  static JobApplicationStatus fromInt(int code) {
    return JobApplicationStatus.values.firstWhere(
      (status) => status.code == code,
      orElse: () => JobApplicationStatus.applied,
    );
  }
}

class JobStatusConfig {
  final String label;
  final Color primary;
  final Color text;

  const JobStatusConfig({
    required this.label,
    required this.primary,
    required this.text,
  });
}

class JobStatusHelper {
  static const Map<JobApplicationStatus, JobStatusConfig> properties = {
    JobApplicationStatus.rejected: JobStatusConfig(
      label: 'Rejected',
      primary: Color(0xFFE11D48),
      text: Color(0xFF9F1239),
    ),
    JobApplicationStatus.applied: JobStatusConfig(
      label: 'Applied',
      primary: Color(0xFF6366F1),
      text: Color(0xFF3730A3),
    ),
    JobApplicationStatus.underReview: JobStatusConfig(
      label: 'Under Review',
      primary: Color(0xFF8B5CF6),
      text: Color(0xFF5B21B6),
    ),
    JobApplicationStatus.portfolioReview: JobStatusConfig(
      label: 'Portfolio Review',
      primary: Color(0xFF0284C7),
      text: Color(0xFF075985),
    ),
    JobApplicationStatus.shortlisted: JobStatusConfig(
      label: 'Shortlisted',
      primary: Color(0xFF0284C7),
      text: Color(0xFF075985),
    ),
    JobApplicationStatus.assesment: JobStatusConfig(
      label: 'Assesment',
      primary: Color(0xFF0284C7), // warning
      text: Color(0xFF075985), // warning
    ),
    JobApplicationStatus.interviewHr: JobStatusConfig(
      label: 'Interview HR',
      primary: Color(0xFF0284C7), // warning
      text: Color(0xFF075985), // warning
    ),
    JobApplicationStatus.interviewUser: JobStatusConfig(
      label: 'Interview User',
      primary: Color(0xFF0284C7), // warning
      text: Color(0xFF075985), // warning
    ),
    JobApplicationStatus.offering: JobStatusConfig(
      label: 'Offering',
      primary: Color(0xFF059669),
      text: Color(0xFF065F46),
    ),
    JobApplicationStatus.hired: JobStatusConfig(
      label: 'Hired',
      primary: Color(0xFF0284C7), // success
      text: Color(0xFF075985), // success
    ),
    JobApplicationStatus.withdrawn: JobStatusConfig(
      label: 'Withdrawn',
      primary: Color(0xFF64748B),
      text: Color(0xFF334155),
    ),
    JobApplicationStatus.onHold: JobStatusConfig(
      label: 'On Hold',
      primary: Color(0xFF64748B),
      text: Color(0xFF334155),
    ),
  };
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
