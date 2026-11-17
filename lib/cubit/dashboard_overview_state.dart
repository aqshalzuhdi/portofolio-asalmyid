part of 'dashboard_overview_cubit.dart';

sealed class DashboardOverviewState extends Equatable {
  const DashboardOverviewState();

  @override
  List<Object> get props => [];
}

final class DashboardOverviewInitial extends DashboardOverviewState {}

class DashboardOverviewSuccess extends DashboardOverviewState {
  final DashboardOverviewModel data;

  const DashboardOverviewSuccess(this.data);

  @override
  List<Object> get props => [data];
}

class DashboardOverviewFailed extends DashboardOverviewState {
  final String message;
  final Map<String, dynamic> exception;

  const DashboardOverviewFailed(this.message, this.exception);

  @override
  List<Object> get props => [message, exception];
}