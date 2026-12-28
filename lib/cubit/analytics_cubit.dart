import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:portofolio_backoffice_asalmyid_flutter/models/model.dart';
import 'package:portofolio_backoffice_asalmyid_flutter/services/service.dart';
import 'package:portofolio_backoffice_asalmyid_flutter/shared/shared.dart';

part 'analytics_state.dart';

class AnalyticsCubit extends Cubit<AnalyticsState> {
  AnalyticsCubit() : super(AnalyticsInitial());

  Future<void> fetch() async {
    try {
      emit(AnalyticsInitial());

      ApiReturnValueModel<AnalyticsModel> result =
          await AnalyticsService().fetch();

      if (isClosed) return;

      if (result.data != null) {
        emit(AnalyticsSuccess(result.data!));
      } else {
        emit(
          AnalyticsFailed(
            result.message ?? 'Internal server error',
            result.exception ?? {'status': false},
          ),
        );
      }
    } catch (e, stackTrace) {
      if (isClosed) return;

      emit(
        AnalyticsFailed(e.toString(), <String, dynamic>{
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

      Utils.log('AnalyticsCubit catch: $e');
    }
  }
}