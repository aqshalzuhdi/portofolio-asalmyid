part of 'user_cubit.dart';

sealed class UserState extends Equatable {
  const UserState();

  @override
  List<Object?> get props => [];
}

final class UserInitial extends UserState {}

class UserSuccess extends UserState {
  final List<UserModel> data;
  final bool isNextPage;
  final bool onlyTrashed;
  final String search;

  const UserSuccess(
    this.data, {
    this.isNextPage = false,
    this.onlyTrashed = false,
    this.search = '',
  });

  @override
  List<Object?> get props => [data, isNextPage, onlyTrashed, search];
}

class UserFailed extends UserState implements AppFailureState {
  @override
  final String message;
  @override
  final Map<String, dynamic> exception;

  const UserFailed(this.message, this.exception);

  @override
  List<Object?> get props => [message, exception];
}