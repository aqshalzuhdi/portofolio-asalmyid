part of 'analytics_cubit.dart';

sealed class AnalyticsState extends Equatable {
  const AnalyticsState();

  @override
  List<Object> get props => [];
}

final class AnalyticsInitial extends AnalyticsState {}

class AnalyticsSuccess extends AnalyticsState {
  final AnalyticsModel data;

  const AnalyticsSuccess(this.data);

  @override
  List<Object> get props => [data];
}

class AnalyticsFailed extends AnalyticsState implements AppFailureState {
  @override
  final String message;
  @override
  final Map<String, dynamic> exception;

  const AnalyticsFailed(this.message, this.exception);

  @override
  List<Object> get props => [message, exception];
}