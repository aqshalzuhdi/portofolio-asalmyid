part of 'company_cubit.dart';

sealed class CompanyState extends Equatable {
  const CompanyState();

  @override
  List<Object?> get props => [];
}

final class CompanyInitial extends CompanyState {}

class CompanySuccess extends CompanyState {
  final List<CompanyModel> data;
  final bool isNextPage;
  final bool onlyTrashed;
  final String search;

  const CompanySuccess(
    this.data, {
    this.isNextPage = false,
    this.onlyTrashed = false,
    this.search = '',
  });

  @override
  List<Object?> get props => [data, isNextPage, onlyTrashed, search];
}

class CompanyFailed extends CompanyState implements AppFailureState {
  @override
  final String message;
  @override
  final Map<String, dynamic> exception;

  const CompanyFailed(this.message, this.exception);

  @override
  List<Object?> get props => [message, exception];
}