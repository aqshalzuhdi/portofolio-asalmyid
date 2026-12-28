import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:portofolio_backoffice_asalmyid_flutter/models/model.dart';
import 'package:portofolio_backoffice_asalmyid_flutter/services/service.dart';
import 'package:portofolio_backoffice_asalmyid_flutter/shared/shared.dart';

part 'notification_state.dart';

class NotificationCubit extends Cubit<NotificationState> {
  NotificationCubit() : super(NotificationInitial());

  int _currentPage = 1;
  int _lastPage = 1;
  bool _isNextPage = false;
  bool _isSilentRefreshing = false;
  String _activeFilter = 'all';
  int _unreadCount = 0;
  int _failedCount = 0;
  int _requestId = 0;
  final Set<int> _retryingIds = <int>{};

  int get unreadCount => _unreadCount;
  int get failedCount => _failedCount;
  int get badgeCount => _unreadCount + _failedCount;
  String get activeFilter => _activeFilter;

  bool _isPending(NotificationModel item) {
    return (item.deliveryStatus ?? 'pending').trim().toLowerCase() == 'pending';
  }

  bool _isSent(NotificationModel item) {
    return (item.deliveryStatus ?? '').trim().toLowerCase() == 'sent';
  }

  bool _isFailed(NotificationModel item) {
    return (item.deliveryStatus ?? '').trim().toLowerCase() == 'failed';
  }

  String? _resolveIsReadFilter(String filter) {
    if (filter == 'unread') return 'false';
    return null;
  }

  String? _resolveDeliveryFilter(String filter) {
    if (filter == 'unread') return 'sent';
    if (filter == 'failed') return 'failed';
    return null;
  }

  List<NotificationModel> _filterItems(
    List<NotificationModel> items,
    String filter,
  ) {
    if (filter == 'unread') {
      return items.where((e) => !e.isRead && _isSent(e)).toList();
    }
    if (filter == 'failed') {
      return items.where((e) => _isFailed(e)).toList();
    }
    return items.where((e) => !_isPending(e)).toList();
  }

  Future<({int? unread, int? failed})> _fetchStatusCounts({
    bool fetchUnread = true,
    bool fetchFailed = true,
  }) async {
    int? unread;
    int? failed;

    final tasks = <Future<void>>[];

    if (fetchUnread) {
      tasks.add(() async {
        final res = await NotificationService().list(
          page: '1',
          perPage: '1',
          isRead: 'false',
          deliveryStatus: 'sent',
        );
        if (res.data != null) {
          unread = res.meta?.total ?? res.data!.items.length;
        }
      }());
    }

    if (fetchFailed) {
      tasks.add(() async {
        final res = await NotificationService().list(
          page: '1',
          perPage: '1',
          deliveryStatus: 'failed',
        );
        if (res.data != null) {
          failed = res.meta?.total ?? res.data!.items.length;
        }
      }());
    }

    if (tasks.isNotEmpty) {
      await Future.wait(tasks);
    }

    return (unread: unread, failed: failed);
  }

  Future<void> fetchUnreadCount() async {
    try {
      final counts = await _fetchStatusCounts(
        fetchUnread: true,
        fetchFailed: true,
      );
      if (isClosed) return;

      if (counts.unread != null) {
        _unreadCount = counts.unread!;
      }
      if (counts.failed != null) {
        _failedCount = counts.failed!;
      }

      final current = state;
      if (current is NotificationSuccess) {
        emit(
          current.copyWith(
            unreadCount: _unreadCount,
            failedCount: _failedCount,
          ),
        );
      } else {
        emit(
          NotificationSuccess(
            const [],
            unreadCount: _unreadCount,
            failedCount: _failedCount,
            activeFilter: _activeFilter,
          ),
        );
      }
    } catch (e) {
      Utils.log('NotificationCubit.fetchUnreadCount catch: $e');
    }
  }

  Future<void> silentRefresh() async {
    if (_isSilentRefreshing) return;
    _isSilentRefreshing = true;

    try {
      final activeFilterSnapshot = _activeFilter;
      final listFuture = NotificationService().list(
        page: '1',
        perPage: '15',
        isRead: _resolveIsReadFilter(activeFilterSnapshot),
        deliveryStatus: _resolveDeliveryFilter(activeFilterSnapshot),
      );
      final countsFuture = _fetchStatusCounts(
        fetchUnread: activeFilterSnapshot != 'unread',
        fetchFailed: activeFilterSnapshot != 'failed',
      );

      final result = await listFuture;
      final counts = await countsFuture;

      if (isClosed) return;

      if (result.data != null) {
        final incomingVisible = _filterItems(
          result.data!.items,
          activeFilterSnapshot,
        ).where((e) => e.id == null || !_retryingIds.contains(e.id)).toList();

        if (activeFilterSnapshot == 'unread') {
          _unreadCount = result.meta?.total ?? incomingVisible.length;
          if (counts.failed != null) _failedCount = counts.failed!;
        } else if (activeFilterSnapshot == 'failed') {
          _failedCount = result.meta?.total ?? incomingVisible.length;
          if (counts.unread != null) _unreadCount = counts.unread!;
        } else {
          if (counts.unread != null) _unreadCount = counts.unread!;
          if (counts.failed != null) _failedCount = counts.failed!;
        }

        final current = state;
        if (current is NotificationSuccess) {
          if (_currentPage <= 1) {
            _currentPage = result.meta?.currentPage ?? 1;
            _lastPage = result.meta?.lastPage ?? 1;
            emit(
              current.copyWith(
                data: incomingVisible,
                unreadCount: _unreadCount,
                failedCount: _failedCount,
                activeFilter: _activeFilter,
              ),
            );
          } else {
            final incomingIds = incomingVisible
                .map((e) => e.id)
                .whereType<int>()
                .toSet();
            final remainingExisting = current.data
                .where((e) => e.id == null || !incomingIds.contains(e.id))
                .toList();
            emit(
              current.copyWith(
                data: [...incomingVisible, ...remainingExisting],
                unreadCount: _unreadCount,
                failedCount: _failedCount,
                activeFilter: _activeFilter,
              ),
            );
          }
        } else {
          _currentPage = result.meta?.currentPage ?? 1;
          _lastPage = result.meta?.lastPage ?? 1;
          emit(
            NotificationSuccess(
              incomingVisible,
              unreadCount: _unreadCount,
              failedCount: _failedCount,
              activeFilter: _activeFilter,
            ),
          );
        }
      }
    } catch (e) {
      Utils.log('NotificationCubit.silentRefresh catch: $e');
    } finally {
      _isSilentRefreshing = false;
    }
  }

  Future<void> fetch({String filter = 'all', String perPage = '15'}) async {
    final requestId = ++_requestId;

    try {
      _currentPage = 1;
      _lastPage = 1;
      _isNextPage = false;
      _activeFilter = filter;

      emit(NotificationInitial());

      final listFuture = NotificationService().list(
        page: '1',
        perPage: perPage,
        isRead: _resolveIsReadFilter(filter),
        deliveryStatus: _resolveDeliveryFilter(filter),
      );
      final countsFuture = _fetchStatusCounts(
        fetchUnread: filter != 'unread',
        fetchFailed: filter != 'failed',
      );

      final result = await listFuture;
      final counts = await countsFuture;

      if (isClosed || requestId != _requestId) return;

      if (result.data != null) {
        _currentPage = result.meta?.currentPage ?? 1;
        _lastPage = result.meta?.lastPage ?? 1;

        final visibleItems = _filterItems(
          result.data!.items,
          filter,
        ).where((e) => e.id == null || !_retryingIds.contains(e.id)).toList();

        if (filter == 'unread') {
          _unreadCount = result.meta?.total ?? visibleItems.length;
          if (counts.failed != null) _failedCount = counts.failed!;
        } else if (filter == 'failed') {
          _failedCount = result.meta?.total ?? visibleItems.length;
          if (counts.unread != null) _unreadCount = counts.unread!;
        } else {
          if (counts.unread != null) _unreadCount = counts.unread!;
          if (counts.failed != null) _failedCount = counts.failed!;
        }

        emit(
          NotificationSuccess(
            visibleItems,
            unreadCount: _unreadCount,
            failedCount: _failedCount,
            activeFilter: _activeFilter,
          ),
        );
      } else {
        emit(
          NotificationFailed(
            result.message ?? 'Failed to load notifications.',
            result.exception ?? {'status': false},
          ),
        );
      }
    } catch (e, stackTrace) {
      if (isClosed) return;
      emit(
        NotificationFailed(e.toString(), <String, dynamic>{
          'status': true,
          'title': Config.isDebug ? 'Cubit Exception' : 'Something went wrong',
          'subTitle': e.runtimeType.toString(),
          'message': e.toString(),
          'stackOffset': stackTrace.toString().split('\n').first,
          'exception': {
            'type': e.runtimeType.toString(),
            'osError': e.toString(),
          },
        }),
      );
    }
  }

  Future<void> fetchNextPage({String perPage = '15'}) async {
    if (_isNextPage ||
        _currentPage >= _lastPage ||
        state is! NotificationSuccess) {
      return;
    }

    final requestId = _requestId;
    _isNextPage = true;

    final currentState = state as NotificationSuccess;
    emit(currentState.copyWith(isNextPage: true));

    try {
      final nextPage = _currentPage + 1;
      final result = await NotificationService().list(
        page: nextPage.toString(),
        perPage: perPage,
        isRead: _resolveIsReadFilter(_activeFilter),
        deliveryStatus: _resolveDeliveryFilter(_activeFilter),
      );

      if (isClosed || requestId != _requestId) return;

      if (result.data != null) {
        _currentPage = result.meta?.currentPage ?? _currentPage;
        _lastPage = result.meta?.lastPage ?? _lastPage;

        final visibleItems = _filterItems(
          result.data!.items,
          _activeFilter,
        ).where((e) => e.id == null || !_retryingIds.contains(e.id)).toList();

        emit(
          NotificationSuccess(
            [...currentState.data, ...visibleItems],
            unreadCount: _unreadCount,
            failedCount: _failedCount,
            activeFilter: _activeFilter,
          ),
        );
      } else {
        emit(currentState.copyWith(isNextPage: false));
      }
    } catch (e) {
      Utils.log('NotificationCubit.fetchNextPage catch: $e');
      if (!isClosed) {
        emit(currentState.copyWith(isNextPage: false));
      }
    } finally {
      _isNextPage = false;
    }
  }

  void markAsRead(int id) {
    NotificationModel? targetItem;
    final current = state;
    if (current is NotificationSuccess) {
      final targetIndex = current.data.indexWhere((e) => e.id == id);
      if (targetIndex != -1) {
        targetItem = current.data[targetIndex];
        if (!targetItem.isRead) {
          final updatedList = [...current.data];
          updatedList[targetIndex] = targetItem.copyWith(
            isRead: true,
            readAt: DateTime.now().toIso8601String(),
          );
          if (_isSent(targetItem) && _unreadCount > 0) {
            _unreadCount--;
          }

          emit(
            current.copyWith(
              data: _activeFilter == 'unread'
                  ? updatedList.where((e) => !e.isRead).toList()
                  : updatedList,
              unreadCount: _unreadCount,
              failedCount: _failedCount,
            ),
          );
        }
      }
    }

    unawaited(_syncMarkAsReadInBackground(id, targetItem));
  }

  Future<void> _syncMarkAsReadInBackground(
    int id,
    NotificationModel? targetItem,
  ) async {
    try {
      await PushNotificationService.instance.dismissSystemNotification(
        notificationId: id,
        title: targetItem?.title,
        body: targetItem?.body,
      );
      await NotificationService().markAsRead(id);
    } catch (e) {
      Utils.log('NotificationCubit._syncMarkAsReadInBackground catch: $e');
    }
  }

  Future<bool> markAllAsRead() async {
    final current = state;
    if (current is! NotificationSuccess) return false;

    final previousData = current.data;
    final previousUnreadCount = _unreadCount;
    final nowIso = DateTime.now().toIso8601String();

    _unreadCount = 0;
    final updatedList = previousData
        .map((e) => e.copyWith(isRead: true, readAt: e.readAt ?? nowIso))
        .toList();

    emit(
      current.copyWith(
        data: _activeFilter == 'unread' ? const [] : updatedList,
        unreadCount: 0,
        failedCount: _failedCount,
        isProcessingAction: false,
      ),
    );

    unawaited(PushNotificationService.instance.dismissAllSystemNotifications());

    try {
      final res = await NotificationService().markAllAsRead();
      if (isClosed) return res.status == true;

      if (res.status != true) {
        _unreadCount = previousUnreadCount;
        final latestState = state;
        if (latestState is NotificationSuccess) {
          emit(
            latestState.copyWith(
              data: previousData,
              unreadCount: previousUnreadCount,
              failedCount: _failedCount,
            ),
          );
        }
        return false;
      }
      return true;
    } catch (e) {
      Utils.log('NotificationCubit.markAllAsRead catch: $e');
      if (!isClosed) {
        _unreadCount = previousUnreadCount;
        final latestState = state;
        if (latestState is NotificationSuccess) {
          emit(
            latestState.copyWith(
              data: previousData,
              unreadCount: previousUnreadCount,
              failedCount: _failedCount,
            ),
          );
        }
      }
      return false;
    }
  }

  void retryNotification(
    int id, {
    void Function(String message)? onError,
  }) {
    if (_retryingIds.contains(id)) return;

    final current = state;
    if (current is! NotificationSuccess) return;

    final targetIndex = current.data.indexWhere((e) => e.id == id);
    if (targetIndex == -1) return;

    final targetItem = current.data[targetIndex];
    final previousFailedCount = _failedCount;

    _retryingIds.add(id);

    if (_isFailed(targetItem) && _failedCount > 0) {
      _failedCount--;
    }

    final updatedList = [...current.data]..removeAt(targetIndex);

    emit(
      current.copyWith(
        data: updatedList,
        unreadCount: _unreadCount,
        failedCount: _failedCount,
        isProcessingAction: false,
      ),
    );

    unawaited(
      _syncRetryInBackground(
        id: id,
        targetItem: targetItem,
        targetIndex: targetIndex,
        previousFailedCount: previousFailedCount,
        onError: onError,
      ),
    );
  }

  Future<void> _syncRetryInBackground({
    required int id,
    required NotificationModel targetItem,
    required int targetIndex,
    required int previousFailedCount,
    void Function(String message)? onError,
  }) async {
    try {
      final res = await NotificationService().retry(id);
      if (isClosed) return;

      if (res.status != true) {
        _failedCount = previousFailedCount;
        final latestState = state;
        if (latestState is NotificationSuccess) {
          final alreadyExists = latestState.data.any((e) => e.id == id);
          final restoredList = [...latestState.data];
          if (!alreadyExists) {
            final insertIndex = targetIndex.clamp(0, restoredList.length);
            restoredList.insert(insertIndex, targetItem);
          }
          emit(
            latestState.copyWith(
              data: restoredList,
              unreadCount: _unreadCount,
              failedCount: _failedCount,
            ),
          );
        }
        onError?.call(res.message ?? 'Failed to queue retry.');
      }
    } catch (e) {
      Utils.log('NotificationCubit._syncRetryInBackground catch: $e');
      if (!isClosed) {
        _failedCount = previousFailedCount;
        final latestState = state;
        if (latestState is NotificationSuccess) {
          final alreadyExists = latestState.data.any((e) => e.id == id);
          final restoredList = [...latestState.data];
          if (!alreadyExists) {
            final insertIndex = targetIndex.clamp(0, restoredList.length);
            restoredList.insert(insertIndex, targetItem);
          }
          emit(
            latestState.copyWith(
              data: restoredList,
              unreadCount: _unreadCount,
              failedCount: _failedCount,
            ),
          );
        }
        onError?.call('Failed to queue retry.');
      }
    } finally {
      _retryingIds.remove(id);
    }
  }

  void deleteNotification(int id) {
    NotificationModel? targetItem;
    final current = state;
    if (current is NotificationSuccess) {
      targetItem = current.data.where((e) => e.id == id).firstOrNull;
      if (targetItem != null) {
        if (!targetItem.isRead && _isSent(targetItem) && _unreadCount > 0) {
          _unreadCount--;
        }
        if (_isFailed(targetItem) && _failedCount > 0) {
          _failedCount--;
        }
      }
      final remaining = current.data.where((e) => e.id != id).toList();
      emit(
        current.copyWith(
          data: remaining,
          unreadCount: _unreadCount,
          failedCount: _failedCount,
        ),
      );
    }

    unawaited(_syncDeleteInBackground(id, targetItem));
  }

  Future<void> _syncDeleteInBackground(
    int id,
    NotificationModel? targetItem,
  ) async {
    try {
      await PushNotificationService.instance.dismissSystemNotification(
        notificationId: id,
        title: targetItem?.title,
        body: targetItem?.body,
      );
      await NotificationService().delete(id);
    } catch (e) {
      Utils.log('NotificationCubit._syncDeleteInBackground catch: $e');
    }
  }
}