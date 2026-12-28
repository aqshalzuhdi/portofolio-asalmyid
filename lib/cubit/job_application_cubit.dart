import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:portofolio_backoffice_asalmyid_flutter/models/model.dart';
import 'package:portofolio_backoffice_asalmyid_flutter/services/service.dart';
import 'package:portofolio_backoffice_asalmyid_flutter/shared/shared.dart';

part 'job_application_state.dart';

class JobApplicationCubit extends Cubit<JobApplicationState> {
  JobApplicationCubit() : super(JobApplicationInitial());

  int _currentPage = 1;
  int _lastPage = 1;
  bool _isNextPage = false;
  String _search = '';
  String _gateStatus = '';
  String _perPage = '10';
  bool _onlyTrashed = false;
  int _requestId = 0;

  bool get onlyTrashed => _onlyTrashed;
  String get search => _search;
  String get gateStatus => _gateStatus;

  Future<void> fetch({
    String page = '1',
    String perPage = '10',
    String search = '',
    String gateStatus = '',
    bool onlyTrashed = false,
    bool silent = false,
  }) async {
    final requestId = ++_requestId;

    try {
      _currentPage = 1;
      _lastPage = 1;
      _isNextPage = false;
      _search = search;
      _gateStatus = gateStatus;
      _perPage = perPage;
      _onlyTrashed = onlyTrashed;

      if (!silent) {
        emit(JobApplicationInitial());
      }

      final result = await JobApplicationService().list(
        page: page,
        perPage: perPage,
        search: search,
        gateStatus: gateStatus,
        onlyTrashed: onlyTrashed,
      );

      if (isClosed || requestId != _requestId) return;

      if (result.data != null) {
        _currentPage = result.meta?.currentPage ?? 1;
        _lastPage = result.meta?.lastPage ?? 1;

        emit(JobApplicationSuccess(result.data!, onlyTrashed: _onlyTrashed));
      } else {
        emit(JobApplicationFailed(result.message!, result.exception!));
      }
    } catch (e, stackTrace) {
      if (isClosed || requestId != _requestId) return;
      emit(
        JobApplicationFailed(e.toString(), <String, dynamic>{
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

      Utils.log('JobApplicationCubit catch: $e');
    }
  }

  Future<void> fetchNextPage() async {
    if (_isNextPage ||
        _currentPage >= _lastPage ||
        state is! JobApplicationSuccess) {
      return;
    }

    final requestId = _requestId;
    _isNextPage = true;

    final currentState = state as JobApplicationSuccess;
    emit(
      JobApplicationSuccess(
        currentState.data,
        isNextPage: true,
        onlyTrashed: _onlyTrashed,
      ),
    );

    try {
      final nextPage = _currentPage + 1;

      final result = await JobApplicationService().list(
        page: nextPage.toString(),
        perPage: _perPage,
        search: _search,
        gateStatus: _gateStatus,
        onlyTrashed: _onlyTrashed,
      );

      if (isClosed || requestId != _requestId) return;

      if (result.data != null) {
        final data = result.data!;

        _currentPage = result.meta?.currentPage ?? _currentPage;
        _lastPage = result.meta?.lastPage ?? _lastPage;

        emit(
          JobApplicationSuccess([
            ...currentState.data,
            ...data,
          ], onlyTrashed: _onlyTrashed),
        );
      } else {
        emit(
          JobApplicationSuccess(currentState.data, onlyTrashed: _onlyTrashed),
        );
        Utils.log('JobApplicationCubit fetchNextPage failed: ${result.message}');
      }
    } catch (e) {
      Utils.log('JobApplicationCubit fetchNextPage catch: $e');
      if (!isClosed && requestId == _requestId) {
        emit(
          JobApplicationSuccess(currentState.data, onlyTrashed: _onlyTrashed),
        );
      }
    } finally {
      _isNextPage = false;
    }
  }

  bool _matchesSearchFilter(JobApplicationModel item) {
    final query = _search.trim().toLowerCase();
    if (query.isEmpty) return true;
    final position = (item.position ?? '').toLowerCase();
    final companyName = (item.company?.name ?? '').toLowerCase();
    final jobIdentity = (item.jobIdentity ?? '').toLowerCase();
    final location = (item.location ?? '').toLowerCase();
    return position.contains(query) ||
        companyName.contains(query) ||
        jobIdentity.contains(query) ||
        location.contains(query);
  }

  Future<ApiReturnValueModel<JobApplicationModel>> createJobApplication(
    JobApplicationModel payload,
  ) async {
    final result = await JobApplicationService().create(payload);
    if (result.status == true && !isClosed) {
      final created = result.data;
      final currentState = state;
      if (created != null && currentState is JobApplicationSuccess) {
        if (!_onlyTrashed &&
            _matchesGateFilter(created) &&
            _matchesSearchFilter(created)) {
          final exists =
              created.id != null &&
              currentState.data.any((item) => item.id == created.id);
          if (!exists) {
            emit(
              JobApplicationSuccess(
                [created, ...currentState.data],
                isNextPage: currentState.isNextPage,
                onlyTrashed: currentState.onlyTrashed,
              ),
            );
          }
        }
      } else {
        await fetch(
          page: '1',
          perPage: _perPage,
          search: _search,
          gateStatus: _gateStatus,
          onlyTrashed: _onlyTrashed,
          silent: true,
        );
      }
    }
    return result;
  }

  Future<ApiReturnValueModel<JobApplicationModel>> updateJobApplication(
    int id,
    JobApplicationModel payload,
  ) async {
    final result = await JobApplicationService().update(id, payload);
    if (result.status == true && !isClosed) {
      final currentState = state;
      final returned = result.data;
      if (currentState is JobApplicationSuccess) {
        JobApplicationModel? existing;
        for (final item in currentState.data) {
          if (item.id == id) {
            existing = item;
            break;
          }
        }
        if (returned != null) {
          final merged = existing == null
              ? returned
              : returned.copyWith(
                  id: returned.id ?? existing.id,
                  company: returned.company ?? existing.company,
                  jobApplicationActivities:
                      (returned.jobApplicationActivities != null &&
                          returned.jobApplicationActivities!.isNotEmpty)
                      ? returned.jobApplicationActivities
                      : existing.jobApplicationActivities,
                  jobApplicationSections:
                      (returned.jobApplicationSections != null &&
                          returned.jobApplicationSections!.isNotEmpty)
                      ? returned.jobApplicationSections
                      : existing.jobApplicationSections,
                );
          syncUpdatedItem(merged);
        } else if (existing != null) {
          final merged = existing.copyWith(
            companyId: payload.companyId ?? existing.companyId,
            position: payload.position ?? existing.position,
            jobType: payload.jobType ?? existing.jobType,
            location: payload.location ?? existing.location,
            source: payload.source ?? existing.source,
            applyIn: payload.applyIn ?? existing.applyIn,
            appliedAt: payload.appliedAt ?? existing.appliedAt,
            salary: payload.salary ?? existing.salary,
            notes: payload.notes ?? existing.notes,
          );
          syncUpdatedItem(merged);
        }
      } else if (returned != null) {
        await fetch(
          page: '1',
          perPage: _perPage,
          search: _search,
          gateStatus: _gateStatus,
          onlyTrashed: _onlyTrashed,
          silent: true,
        );
      }
    }
    return result;
  }

  Future<ApiReturnValueModel<bool>> deleteJobApplication(int id) async {
    final result = await JobApplicationService().delete(id);
    if (result.status == true && !isClosed) {
      _removeFromCurrentList(id);
    }
    return result;
  }

  Future<ApiReturnValueModel<bool>> restoreJobApplication(int id) async {
    final result = await JobApplicationService().restore(id);
    if (result.status == true && !isClosed) {
      _removeFromCurrentList(id);
    }
    return result;
  }

  Future<ApiReturnValueModel<bool>> forceDeleteJobApplication(int id) async {
    final result = await JobApplicationService().forceDelete(id);
    if (result.status == true && !isClosed) {
      _removeFromCurrentList(id);
    }
    return result;
  }

  bool _matchesGateFilter(JobApplicationModel item) {
    final filter = _gateStatus.trim();
    if (filter.isEmpty) return true;
    final filterCode = int.tryParse(filter);
    if (filterCode != null) {
      return item.latestStatus == filterCode;
    }
    return item.normalizedGateStatus.toUpperCase() == filter.toUpperCase();
  }

  Future<ApiReturnValueModel<bool>> markGateStatus(
    int id, {
    required String gateStatus,
  }) async {
    final previousState = state;
    final isApplied = gateStatus == 'APPLIED';
    final nextStatus = isApplied ? 1 : 17;
    final normalizedGate = isApplied ? 'APPLIED' : 'SKIPPED_PRE_APPLY';
    final defaultNote = isApplied
        ? 'Application submitted and logged.'
        : 'Skipped during candidate review prior to applying.';
    final nowIso = DateTime.now().toIso8601String();
    final todayDate = nowIso.split('T').first;

    if (previousState is JobApplicationSuccess && !isClosed) {
      final updatedList = <JobApplicationModel>[];
      for (final item in previousState.data) {
        if (item.id != id) {
          updatedList.add(item);
          continue;
        }
        final existingActivities =
            item.jobApplicationActivities ??
            const <JobApplicationActivityModel>[];
        final optimisticActivity = JobApplicationActivityModel(
          jobApplicationId: id,
          status: nextStatus,
          activityDate: nowIso,
          createdAt: nowIso,
          notes: defaultNote,
        );
        final updatedItem = item.copyWith(
          status: nextStatus,
          gateStatus: normalizedGate,
          appliedAt: (isApplied && (item.appliedAt ?? '').isEmpty)
              ? todayDate
              : item.appliedAt,
          jobApplicationActivities: [
            optimisticActivity,
            ...existingActivities,
          ],
        );
        if (_matchesGateFilter(updatedItem)) {
          updatedList.add(updatedItem);
        }
      }
      emit(
        JobApplicationSuccess(
          updatedList,
          isNextPage: previousState.isNextPage,
          onlyTrashed: previousState.onlyTrashed,
        ),
      );
    }

    try {
      final result = await JobApplicationService().markApplied(
        id,
        gateStatus: gateStatus,
      );
      if (result.status != true &&
          !isClosed &&
          previousState is JobApplicationSuccess) {
        emit(previousState);
      }
      return result;
    } catch (e) {
      if (!isClosed && previousState is JobApplicationSuccess) {
        emit(previousState);
      }
      Utils.log('JobApplicationCubit markGateStatus catch: $e');
      return ApiReturnValueModel<bool>(
        status: false,
        message: Config.isDebug ? 'Failed to update status: $e' : 'Could not update status. Please try again.',
      );
    }
  }

  void syncUpdatedItem(JobApplicationModel updated) {
    final targetId = updated.id;
    final currentState = state;
    if (targetId == null || isClosed || currentState is! JobApplicationSuccess) {
      return;
    }

    bool changed = false;
    final nextList = <JobApplicationModel>[];
    for (final item in currentState.data) {
      if (item.id != targetId) {
        nextList.add(item);
        continue;
      }
      if (!_matchesGateFilter(updated)) {
        changed = true;
        continue;
      }
      if (item != updated) {
        changed = true;
        nextList.add(updated);
      } else {
        nextList.add(item);
      }
    }

    if (!changed) return;

    emit(
      JobApplicationSuccess(
        nextList,
        isNextPage: currentState.isNextPage,
        onlyTrashed: currentState.onlyTrashed,
      ),
    );
  }

  void _removeFromCurrentList(int id) {
    final currentState = state;
    if (currentState is JobApplicationSuccess) {
      final updated = currentState.data.where((item) => item.id != id).toList();
      emit(
        JobApplicationSuccess(
          updated,
          isNextPage: currentState.isNextPage,
          onlyTrashed: currentState.onlyTrashed,
        ),
      );
    }
  }
}