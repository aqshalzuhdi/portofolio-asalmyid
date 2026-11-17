import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:portofolio_backoffice_asalmyid_flutter/models/model.dart';
import 'package:portofolio_backoffice_asalmyid_flutter/services/service.dart';
import 'package:portofolio_backoffice_asalmyid_flutter/shared/shared.dart';

part 'dashboard_latest_activity_state.dart';

class DashboardLatestActivityCubit extends Cubit<DashboardLatestActivityState> {
  DashboardLatestActivityCubit() : super(DashboardLatestActivityInitial());

  Future<void> fetch() async {
    try {
      emit(DashboardLatestActivityInitial());

      ApiReturnValueModel result = await DashboardService().latestActivity();

      if(isClosed) return;

      if (result.data != null) {
        emit(DashboardLatestActivitySuccess(result.data!));
      } else {
        emit(DashboardLatestActivityFailed(result.message!, result.exception!));
      }
    } catch (e) {
      Utils.log('DashboardLatestActivityCubit catch: $e');
    }
  }
}
