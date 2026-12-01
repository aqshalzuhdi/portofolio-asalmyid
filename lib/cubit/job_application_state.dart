part of 'job_application_cubit.dart';

sealed class JobApplicationState extends Equatable {
  const JobApplicationState();

  @override
  List<Object> get props => [];
}

final class JobApplicationInitial extends JobApplicationState {}

class JobApplicationSuccess extends JobApplicationState {
  final List<JobApplicationModel> data;
  final bool isNextPage;

  const JobApplicationSuccess(this.data, {this.isNextPage = false});

  @override
  List<Object> get props => [data, isNextPage];
}

class JobApplicationFailed extends JobApplicationState implements AppFailureState {
  @override
  final String message;
  @override
  final Map<String, dynamic> exception;

  const JobApplicationFailed(this.message, this.exception);

  @override
  List<Object> get props => [message, exception];
}