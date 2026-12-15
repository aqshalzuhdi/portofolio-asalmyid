part of 'job_application_tailored_cv_cubit.dart';

sealed class JobApplicationTailoredCvState extends Equatable {
  const JobApplicationTailoredCvState();

  @override
  List<Object> get props => [];
}

final class JobApplicationTailoredCvInitial
    extends JobApplicationTailoredCvState {}

class JobApplicationTailoredCvSuccess extends JobApplicationTailoredCvState {
  final int jobApplicationId;
  final List<JobApplicationTailoredCvModel> data;

  const JobApplicationTailoredCvSuccess({
    required this.jobApplicationId,
    required this.data,
  });

  @override
  List<Object> get props => [jobApplicationId, data];
}

class JobApplicationTailoredCvFailed extends JobApplicationTailoredCvState
    implements AppFailureState {
  @override
  final String message;
  @override
  final Map<String, dynamic> exception;

  const JobApplicationTailoredCvFailed(this.message, this.exception);

  @override
  List<Object> get props => [message, exception];
}
