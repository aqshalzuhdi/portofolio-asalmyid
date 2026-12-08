part of 'experience_cubit.dart';

sealed class ExperienceState extends Equatable {
  const ExperienceState();

  @override
  List<Object?> get props => [];
}

final class ExperienceInitial extends ExperienceState {}

class ExperienceSuccess extends ExperienceState {
  final List<ExperienceModel> data;
  final bool isNextPage;
  final bool onlyTrashed;
  final String search;

  const ExperienceSuccess(
    this.data, {
    this.isNextPage = false,
    this.onlyTrashed = false,
    this.search = '',
  });

  @override
  List<Object?> get props => [data, isNextPage, onlyTrashed, search];
}

class ExperienceFailed extends ExperienceState implements AppFailureState {
  @override
  final String message;
  @override
  final Map<String, dynamic> exception;

  const ExperienceFailed(this.message, this.exception);

  @override
  List<Object?> get props => [message, exception];
}