part of 'notification_cubit.dart';

abstract class NotificationState extends Equatable {
  const NotificationState();

  @override
  List<Object?> get props => [];
}

class NotificationInitial extends NotificationState {}

class NotificationSuccess extends NotificationState {
  final List<NotificationModel> data;
  final int unreadCount;
  final int failedCount;
  final String activeFilter;
  final bool isNextPage;
  final bool isProcessingAction;

  const NotificationSuccess(
    this.data, {
    this.unreadCount = 0,
    this.failedCount = 0,
    this.activeFilter = 'all',
    this.isNextPage = false,
    this.isProcessingAction = false,
  });

  int get badgeCount => unreadCount + failedCount;

  NotificationSuccess copyWith({
    List<NotificationModel>? data,
    int? unreadCount,
    int? failedCount,
    String? activeFilter,
    bool? isNextPage,
    bool? isProcessingAction,
  }) {
    return NotificationSuccess(
      data ?? this.data,
      unreadCount: unreadCount ?? this.unreadCount,
      failedCount: failedCount ?? this.failedCount,
      activeFilter: activeFilter ?? this.activeFilter,
      isNextPage: isNextPage ?? this.isNextPage,
      isProcessingAction: isProcessingAction ?? this.isProcessingAction,
    );
  }

  @override
  List<Object?> get props => [
    data,
    unreadCount,
    failedCount,
    activeFilter,
    isNextPage,
    isProcessingAction,
  ];
}

class NotificationFailed extends NotificationState {
  final String message;
  final Map<String, dynamic> exception;

  const NotificationFailed(this.message, this.exception);

  @override
  List<Object?> get props => [message, exception];
}