part of 'education_cubit.dart';

sealed class EducationState extends Equatable {
  const EducationState();

  @override
  List<Object?> get props => [];
}

final class EducationInitial extends EducationState {}

class EducationSuccess extends EducationState {
  final List<EducationModel> data;
  final bool isNextPage;
  final bool onlyTrashed;
  final String search;

  const EducationSuccess(
    this.data, {
    this.isNextPage = false,
    this.onlyTrashed = false,
    this.search = '',
  });

  @override
  List<Object?> get props => [data, isNextPage, onlyTrashed, search];
}

class EducationFailed extends EducationState implements AppFailureState {
  @override
  final String message;
  @override
  final Map<String, dynamic> exception;

  const EducationFailed(this.message, this.exception);

  @override
  List<Object?> get props => [message, exception];
}