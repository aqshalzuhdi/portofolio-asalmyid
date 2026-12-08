part of 'skill_cubit.dart';

sealed class SkillState extends Equatable {
  const SkillState();

  @override
  List<Object?> get props => [];
}

final class SkillInitial extends SkillState {}

class SkillSuccess extends SkillState {
  final List<SkillModel> data;
  final bool isNextPage;
  final bool onlyTrashed;
  final String search;

  const SkillSuccess(
    this.data, {
    this.isNextPage = false,
    this.onlyTrashed = false,
    this.search = '',
  });

  @override
  List<Object?> get props => [data, isNextPage, onlyTrashed, search];
}

class SkillFailed extends SkillState implements AppFailureState {
  @override
  final String message;
  @override
  final Map<String, dynamic> exception;

  const SkillFailed(this.message, this.exception);

  @override
  List<Object?> get props => [message, exception];
}