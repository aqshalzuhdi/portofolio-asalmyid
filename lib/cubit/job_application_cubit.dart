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
  String _perPage = '6';
  int _requestId = 0;

  Future<void> fetch({
    String page = '1',
    String perPage = '6',
    String search = '',
  }) async {
    final requestId = ++_requestId;
    
    try {
      _currentPage = 1;
      _lastPage = 1;
      _isNextPage = false;
      _search = search;
      _perPage = perPage;

      emit(JobApplicationInitial());

      ApiReturnValueModel<List<JobApplicationModel>> result =
          await JobApplicationService().list(
            page: page,
            perPage: perPage,
            search: search,
          );

      if (isClosed || requestId != _requestId) return;

      if (result.data != null) {
        _currentPage = result.meta?.currentPage ?? 1;
        _lastPage = result.meta?.lastPage ?? 1;

        emit(JobApplicationSuccess(result.data!));
      } else {
        emit(JobApplicationFailed(result.message!, result.exception!));
      }
    } catch (e, stackTrace) {
      emit(
        JobApplicationFailed(e.toString(), <String, dynamic>{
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

      Utils.log('JobApplicationCubit catch: $e');
    }
  }

  Future<void> fetchNextPage() async {
    if (_isNextPage ||
        _currentPage >= _lastPage ||
        state is! JobApplicationSuccess) {
      return;
    }
    
    print('currentPage: $_currentPage lastPage: $_lastPage');

    final requestId = _requestId;
    _isNextPage = true;

    final currentState = state as JobApplicationSuccess;
    emit(JobApplicationSuccess(currentState.data, isNextPage: _isNextPage));

    try {
      final nextPage = _currentPage + 1;

      final result = await JobApplicationService().list(
        page: nextPage.toString(),
        perPage: _perPage,
        search: _search,
      );

      if (isClosed || requestId != _requestId) return;

      if (result.data != null) {
        final data = result.data!;

        _currentPage = result.meta?.currentPage ?? _currentPage;
        _lastPage = result.meta?.lastPage ?? _lastPage;

        emit(JobApplicationSuccess([...currentState.data, ...data]));
      } else {
        emit(JobApplicationSuccess(currentState.data));

        Utils.log(
          'JobApplicationCubit fetchNextPage failed: ${result.message}',
        );
      }
    } catch (e) {
      Utils.log('JobApplicationCubit fetchNextPage catch: $e');

      if (!isClosed) {
        emit(JobApplicationSuccess(currentState.data));
      }
    } finally {
      _isNextPage = false;
    }
  }
}
