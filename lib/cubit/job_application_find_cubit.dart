import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:portofolio_backoffice_asalmyid_flutter/models/model.dart';
import 'package:portofolio_backoffice_asalmyid_flutter/services/service.dart';
import 'package:portofolio_backoffice_asalmyid_flutter/shared/shared.dart';

part 'job_application_find_state.dart';

class JobApplicationFindCubit extends Cubit<JobApplicationFindState> {
  JobApplicationFindCubit() : super(JobApplicationFindInitial());

  String _currentId = '';
  int _requestId = 0;

  Future<void> fetch({String? id, bool silent = false}) async {
    final targetId = Utils.toStringSafe(id)?.trim() ?? _currentId;
    if (targetId.isEmpty) return;

    _currentId = targetId;
    final requestId = ++_requestId;

    try {
      if (!silent) {
        emit(JobApplicationFindInitial());
      }

      final result = await JobApplicationService().find(id: targetId);

      if (isClosed || requestId != _requestId) return;

      if (result.data != null) {
        emit(JobApplicationFindSuccess(result.data!));
      } else {
        emit(JobApplicationFindFailed(result.message!, result.exception!));
      }
    } catch (e, stackTrace) {
      if (isClosed || requestId != _requestId) return;
      emit(
        JobApplicationFindFailed(e.toString(), <String, dynamic>{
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

      Utils.log('JobApplicationFindCubit catch: $e');
    }
  }

  Future<void> reloadCurrent() async {
    if (_currentId.isNotEmpty) {
      await fetch(id: _currentId, silent: true);
    }
  }

  Future<ApiReturnValueModel<bool>> markGateStatus(
    int id, {
    required String gateStatus,
  }) async {
    final requestId = ++_requestId;
    final previousState = state;
    final isApplied = gateStatus == 'APPLIED';
    final nextStatus = isApplied ? 1 : 17;
    final normalizedGate = isApplied ? 'APPLIED' : 'SKIPPED_PRE_APPLY';
    final defaultNote = isApplied
        ? 'Application submitted and logged.'
        : 'Skipped during candidate review prior to applying.';
    final nowIso = DateTime.now().toIso8601String();
    final todayDate = nowIso.split('T').first;

    if (previousState is JobApplicationFindSuccess && !isClosed) {
      final current = previousState.data;
      final existingActivities =
          current.jobApplicationActivities ??
          const <JobApplicationActivityModel>[];
      final optimisticActivity = JobApplicationActivityModel(
        jobApplicationId: id,
        status: nextStatus,
        activityDate: nowIso,
        createdAt: nowIso,
        notes: defaultNote,
      );
      emit(
        JobApplicationFindSuccess(
          current.copyWith(
            status: nextStatus,
            gateStatus: normalizedGate,
            appliedAt: (isApplied && (current.appliedAt ?? '').isEmpty)
                ? todayDate
                : current.appliedAt,
            jobApplicationActivities: [
              optimisticActivity,
              ...existingActivities,
            ],
          ),
        ),
      );
    }

    try {
      final result = await JobApplicationService().markApplied(
        id,
        gateStatus: gateStatus,
      );
      if (isClosed || requestId != _requestId) return result;
      if (result.status == true) {
        await reloadCurrent();
      } else if (previousState is JobApplicationFindSuccess) {
        emit(previousState);
      }
      return result;
    } catch (e) {
      if (!isClosed &&
          requestId == _requestId &&
          previousState is JobApplicationFindSuccess) {
        emit(previousState);
      }
      Utils.log('JobApplicationFindCubit markGateStatus catch: $e');
      return ApiReturnValueModel<bool>(
        status: false,
        message: Config.isDebug ? 'Failed to update status: $e' : 'Could not update status. Please try again.',
      );
    }
  }

  Future<ApiReturnValueModel<JobApplicationActivityModel>> createActivity(
    JobApplicationActivityModel payload,
  ) async {
    final result = await JobApplicationActivityService().create(payload);
    if (result.status == true && !isClosed) {
      await reloadCurrent();
    }
    return result;
  }

  Future<ApiReturnValueModel<JobApplicationActivityModel>> updateActivity(
    int id,
    JobApplicationActivityModel payload,
  ) async {
    final result = await JobApplicationActivityService().update(id, payload);
    if (result.status == true && !isClosed) {
      await reloadCurrent();
    }
    return result;
  }

  Future<ApiReturnValueModel<bool>> deleteActivity(int id) async {
    final result = await JobApplicationActivityService().delete(id);
    if (result.status == true && !isClosed) {
      await reloadCurrent();
    }
    return result;
  }

  Future<ApiReturnValueModel<bool>> restoreActivity(int id) async {
    final result = await JobApplicationActivityService().restore(id);
    if (result.status == true && !isClosed) {
      await reloadCurrent();
    }
    return result;
  }

  Future<ApiReturnValueModel<bool>> forceDeleteActivity(int id) async {
    final result = await JobApplicationActivityService().forceDelete(id);
    if (result.status == true && !isClosed) {
      await reloadCurrent();
    }
    return result;
  }

  Future<ApiReturnValueModel<JobApplicationSectionModel>> createSection(
    JobApplicationSectionModel payload,
  ) async {
    final result = await JobApplicationSectionService().create(payload);
    if (result.status == true && !isClosed) {
      await reloadCurrent();
    }
    return result;
  }

  Future<ApiReturnValueModel<JobApplicationSectionModel>> updateSection(
    int id,
    JobApplicationSectionModel payload,
  ) async {
    final result = await JobApplicationSectionService().update(id, payload);
    if (result.status == true && !isClosed) {
      await reloadCurrent();
    }
    return result;
  }

  Future<ApiReturnValueModel<bool>> deleteSection(int id) async {
    final result = await JobApplicationSectionService().delete(id);
    if (result.status == true && !isClosed) {
      await reloadCurrent();
    }
    return result;
  }

  Future<ApiReturnValueModel<bool>> restoreSection(int id) async {
    final result = await JobApplicationSectionService().restore(id);
    if (result.status == true && !isClosed) {
      await reloadCurrent();
    }
    return result;
  }

  Future<ApiReturnValueModel<bool>> forceDeleteSection(int id) async {
    final result = await JobApplicationSectionService().forceDelete(id);
    if (result.status == true && !isClosed) {
      await reloadCurrent();
    }
    return result;
  }

  Future<ApiReturnValueModel<JobApplicationSectionItemModel>> createSectionItem(
    JobApplicationSectionItemModel payload,
  ) async {
    final result = await JobApplicationSectionItemService().create(payload);
    if (result.status == true && !isClosed) {
      await reloadCurrent();
    }
    return result;
  }

  Future<ApiReturnValueModel<JobApplicationSectionItemModel>> updateSectionItem(
    int id,
    JobApplicationSectionItemModel payload,
  ) async {
    final result = await JobApplicationSectionItemService().update(id, payload);
    if (result.status == true && !isClosed) {
      await reloadCurrent();
    }
    return result;
  }

  Future<ApiReturnValueModel<bool>> deleteSectionItem(int id) async {
    final result = await JobApplicationSectionItemService().delete(id);
    if (result.status == true && !isClosed) {
      await reloadCurrent();
    }
    return result;
  }

  Future<ApiReturnValueModel<bool>> restoreSectionItem(int id) async {
    final result = await JobApplicationSectionItemService().restore(id);
    if (result.status == true && !isClosed) {
      await reloadCurrent();
    }
    return result;
  }

  Future<ApiReturnValueModel<bool>> forceDeleteSectionItem(int id) async {
    final result = await JobApplicationSectionItemService().forceDelete(id);
    if (result.status == true && !isClosed) {
      await reloadCurrent();
    }
    return result;
  }
}