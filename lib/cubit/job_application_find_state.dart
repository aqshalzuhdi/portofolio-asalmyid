part of 'job_application_find_cubit.dart';

sealed class JobApplicationFindState extends Equatable {
  const JobApplicationFindState();

  @override
  List<Object> get props => [];
}

final class JobApplicationFindInitial extends JobApplicationFindState {}

class JobApplicationFindSuccess extends JobApplicationFindState {
  final JobApplicationModel data;

  const JobApplicationFindSuccess(this.data);

  @override
  List<Object> get props => [data];
}

class JobApplicationFindFailed extends JobApplicationFindState implements AppFailureState {
  @override
  final String message;
  @override
  final Map<String, dynamic> exception;

  const JobApplicationFindFailed(this.message, this.exception);

  @override
  List<Object> get props => [message, exception];
}
