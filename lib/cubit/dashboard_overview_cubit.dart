import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:portofolio_backoffice_asalmyid_flutter/models/model.dart';
import 'package:portofolio_backoffice_asalmyid_flutter/services/service.dart';
import 'package:portofolio_backoffice_asalmyid_flutter/shared/shared.dart';

part 'dashboard_overview_state.dart';

class DashboardOverviewCubit extends Cubit<DashboardOverviewState> {
  DashboardOverviewCubit() : super(DashboardOverviewInitial());

  Future<void> fetch() async {
    try {
      emit(DashboardOverviewInitial());

      ApiReturnValueModel<DashboardOverviewModel> result = await DashboardService().overview();

      if(isClosed) return;

      if(result.data != null) {
        emit(DashboardOverviewSuccess(result.data!));
      }else{
        emit(DashboardOverviewFailed(result.message!, result.exception!));
      }
    } catch (e) {
        Utils.log('DashboardOverviewCubit catch: $e');
    }
  }
}
