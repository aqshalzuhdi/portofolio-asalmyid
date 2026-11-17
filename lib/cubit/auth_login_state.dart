part of 'auth_login_cubit.dart';

sealed class AuthLoginState extends Equatable {
  const AuthLoginState();

  @override
  List<Object> get props => [];
}

final class AuthLoginInitial extends AuthLoginState {}

class AuthLoginSuccess extends AuthLoginState {
  final UserModel user;

  const AuthLoginSuccess(this.user);

  @override
  List<Object> get props => [user];
}

class AuthLoginFailed extends AuthLoginState {
  final String message;
  final Map<String, dynamic> exception;

  const AuthLoginFailed(this.message, this.exception);

  @override
  List<Object> get props => [message, exception];
}
