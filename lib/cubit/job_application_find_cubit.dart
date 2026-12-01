import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:portofolio_backoffice_asalmyid_flutter/models/model.dart';
import 'package:portofolio_backoffice_asalmyid_flutter/services/service.dart';
import 'package:portofolio_backoffice_asalmyid_flutter/shared/shared.dart';

part 'job_application_find_state.dart';

class JobApplicationFindCubit extends Cubit<JobApplicationFindState> {
  JobApplicationFindCubit() : super(JobApplicationFindInitial());

  Future<void> fetch({String? id}) async {
    try {
      emit(JobApplicationFindInitial());

      ApiReturnValueModel<JobApplicationModel> result =
          await JobApplicationService().find(id: Utils.toStringSafe(id) ?? '');

      if (isClosed) return;

      if (result.data != null) {
        emit(JobApplicationFindSuccess(result.data!));
      } else {
        emit(JobApplicationFindFailed(result.message!, result.exception!));
      }
    } catch (e, stackTrace) {
      emit(
        JobApplicationFindFailed(e.toString(), <String, dynamic>{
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
      
      Utils.log('JobApplicationFindCubit catch: $e');
    }
  }
}
