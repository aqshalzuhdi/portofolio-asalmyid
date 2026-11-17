part of 'dashboard_latest_activity_cubit.dart';

sealed class DashboardLatestActivityState extends Equatable {
  const DashboardLatestActivityState();

  @override
  List<Object> get props => [];
}

final class DashboardLatestActivityInitial extends DashboardLatestActivityState {}

class DashboardLatestActivitySuccess extends DashboardLatestActivityState {
  final List<DashboardLatestActivityModel> data;

  const DashboardLatestActivitySuccess(this.data);

  @override
  List<Object> get props => [data];
}

class DashboardLatestActivityFailed extends DashboardLatestActivityState {
  final String message;
  final Map<String, dynamic> exception;

  const DashboardLatestActivityFailed(this.message, this.exception);

  @override
  List<Object> get props => [message, exception];
}
