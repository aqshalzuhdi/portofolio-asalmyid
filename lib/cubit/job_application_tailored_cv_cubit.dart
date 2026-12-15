import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:portofolio_backoffice_asalmyid_flutter/models/model.dart';
import 'package:portofolio_backoffice_asalmyid_flutter/services/service.dart';
import 'package:portofolio_backoffice_asalmyid_flutter/shared/shared.dart';

part 'job_application_tailored_cv_state.dart';

class JobApplicationTailoredCvCubit
    extends Cubit<JobApplicationTailoredCvState> {
  JobApplicationTailoredCvCubit() : super(JobApplicationTailoredCvInitial());

  int? _currentJobApplicationId;
  int _requestId = 0;

  Future<void> fetch({
    required int jobApplicationId,
    bool silent = false,
  }) async {
    _currentJobApplicationId = jobApplicationId;
    final requestId = ++_requestId;

    try {
      if (!silent) {
        emit(JobApplicationTailoredCvInitial());
      }

      final result = await JobApplicationTailoredCvService().list(
        jobApplicationId: jobApplicationId,
      );

      if (isClosed || requestId != _requestId) return;

      if (result.data != null) {
        emit(
          JobApplicationTailoredCvSuccess(
            jobApplicationId: jobApplicationId,
            data: result.data!,
          ),
        );
      } else {
        emit(
          JobApplicationTailoredCvFailed(
            result.message ?? 'Failed to load Tailored CVs.',
            result.exception ?? const {'status': false},
          ),
        );
      }
    } catch (e, stackTrace) {
      if (isClosed || requestId != _requestId) return;
      emit(
        JobApplicationTailoredCvFailed(e.toString(), <String, dynamic>{
          'status': true,
          'title': 'Cubit Exception',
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

  Future<void> reloadCurrent({bool silent = true}) async {
    final targetId = _currentJobApplicationId;
    if (targetId != null) {
      await fetch(jobApplicationId: targetId, silent: silent);
    }
  }

  Future<ApiReturnValueModel<JobApplicationTailoredCvModel>> generate({
    required int jobApplicationId,
    String? model,
  }) async {
    final result = await JobApplicationTailoredCvService().generate(
      jobApplicationId: jobApplicationId,
      model: model,
    );

    if (result.status == true && !isClosed) {
      await fetch(jobApplicationId: jobApplicationId, silent: true);
    }

    return result;
  }

  Future<ApiReturnValueModel<JobApplicationTailoredCvModel>> fetchDetail(
    int id,
  ) async {
    return JobApplicationTailoredCvService().find(id: id);
  }

  Future<ApiReturnValueModel<bool>> delete(int id) async {
    final result = await JobApplicationTailoredCvService().delete(id);
    if (result.status == true && !isClosed) {
      await reloadCurrent(silent: true);
    }
    return result;
  }
}
