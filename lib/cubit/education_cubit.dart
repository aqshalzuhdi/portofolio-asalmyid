import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:portofolio_backoffice_asalmyid_flutter/models/model.dart';
import 'package:portofolio_backoffice_asalmyid_flutter/services/service.dart';
import 'package:portofolio_backoffice_asalmyid_flutter/shared/shared.dart';

part 'education_state.dart';

class EducationCubit extends Cubit<EducationState> {
  EducationCubit() : super(EducationInitial());

  final EducationService _service = EducationService();

  int _currentPage = 1;
  int _lastPage = 1;
  bool _isNextPage = false;
  String _search = '';
  String _perPage = '10';
  bool _onlyTrashed = false;
  int _requestId = 0;

  bool get onlyTrashed => _onlyTrashed;
  String get search => _search;

  Future<void> fetch({
    String page = '1',
    String perPage = '10',
    String? search,
    bool? onlyTrashed,
  }) async {
    final requestId = ++_requestId;
    final resolvedSearch = search ?? _search;
    final resolvedTrashed =
        Config.isDebug ? (onlyTrashed ?? _onlyTrashed) : false;

    try {
      _currentPage = 1;
      _lastPage = 1;
      _isNextPage = false;
      _search = resolvedSearch;
      _perPage = perPage;
      _onlyTrashed = resolvedTrashed;

      emit(EducationInitial());

      final result = await _service.list(
        page: page,
        perPage: perPage,
        search: resolvedSearch,
        onlyTrashed: resolvedTrashed,
      );

      if (isClosed || requestId != _requestId) return;

      if (result.status == true && result.data != null) {
        _currentPage = result.meta?.currentPage ?? 1;
        _lastPage = result.meta?.lastPage ?? 1;

        emit(
          EducationSuccess(
            result.data!,
            onlyTrashed: _onlyTrashed,
            search: _search,
          ),
        );
      } else {
        emit(
          EducationFailed(
            result.message ?? 'Failed to load educations.',
            result.exception ?? {'status': false},
          ),
        );
      }
    } catch (e, stackTrace) {
      if (isClosed || requestId != _requestId) return;
      emit(
        EducationFailed(e.toString(), <String, dynamic>{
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

  Future<void> fetchNextPage() async {
    if (_isNextPage || _currentPage >= _lastPage || state is! EducationSuccess) {
      return;
    }

    final requestId = _requestId;
    _isNextPage = true;
    final currentState = state as EducationSuccess;

    emit(
      EducationSuccess(
        currentState.data,
        isNextPage: true,
        onlyTrashed: _onlyTrashed,
        search: _search,
      ),
    );

    try {
      final nextPage = _currentPage + 1;
      final result = await _service.list(
        page: nextPage.toString(),
        perPage: _perPage,
        search: _search,
        onlyTrashed: _onlyTrashed,
      );

      if (isClosed || requestId != _requestId) return;

      if (result.status == true && result.data != null) {
        _currentPage = result.meta?.currentPage ?? nextPage;
        _lastPage = result.meta?.lastPage ?? _lastPage;

        emit(
          EducationSuccess(
            [...currentState.data, ...result.data!],
            isNextPage: false,
            onlyTrashed: _onlyTrashed,
            search: _search,
          ),
        );
      } else {
        emit(
          EducationSuccess(
            currentState.data,
            isNextPage: false,
            onlyTrashed: _onlyTrashed,
            search: _search,
          ),
        );
      }
    } catch (_) {
      if (!isClosed && requestId == _requestId) {
        emit(
          EducationSuccess(
            currentState.data,
            isNextPage: false,
            onlyTrashed: _onlyTrashed,
            search: _search,
          ),
        );
      }
    } finally {
      _isNextPage = false;
    }
  }

  Future<ApiReturnValueModel<EducationModel>> createEducation(
    EducationModel education,
  ) async {
    final result = await _service.create(education);
    if (result.status == true) {
      await fetch(
        search: _search,
        onlyTrashed: false,
      );
    }
    return result;
  }

  Future<ApiReturnValueModel<EducationModel>> updateEducation(
    int id,
    EducationModel education,
  ) async {
    final result = await _service.update(id, education);
    if (result.status == true && state is EducationSuccess) {
      final currentState = state as EducationSuccess;
      final updatedList = currentState.data.map((item) {
        if (item.id == id) {
          return result.data ?? education.copyWith(id: id);
        }
        return item;
      }).toList();

      emit(
        EducationSuccess(
          updatedList,
          isNextPage: currentState.isNextPage,
          onlyTrashed: currentState.onlyTrashed,
          search: currentState.search,
        ),
      );
    }
    return result;
  }

  Future<ApiReturnValueModel<bool>> deleteEducation(int id) async {
    final previousState = state;
    if (previousState is EducationSuccess) {
      final optimisticList =
          previousState.data.where((item) => item.id != id).toList();
      emit(
        EducationSuccess(
          optimisticList,
          isNextPage: previousState.isNextPage,
          onlyTrashed: previousState.onlyTrashed,
          search: previousState.search,
        ),
      );
    }

    final result = await _service.delete(id);
    if (result.status != true && previousState is EducationSuccess && !isClosed) {
      emit(previousState);
    }
    return result;
  }

  Future<ApiReturnValueModel<bool>> restoreEducation(int id) async {
    final previousState = state;
    if (previousState is EducationSuccess) {
      final optimisticList =
          previousState.data.where((item) => item.id != id).toList();
      emit(
        EducationSuccess(
          optimisticList,
          isNextPage: previousState.isNextPage,
          onlyTrashed: previousState.onlyTrashed,
          search: previousState.search,
        ),
      );
    }

    final result = await _service.restore(id);
    if (result.status != true && previousState is EducationSuccess && !isClosed) {
      emit(previousState);
    }
    return result;
  }

  Future<ApiReturnValueModel<bool>> forceDeleteEducation(int id) async {
    final previousState = state;
    if (previousState is EducationSuccess) {
      final optimisticList =
          previousState.data.where((item) => item.id != id).toList();
      emit(
        EducationSuccess(
          optimisticList,
          isNextPage: previousState.isNextPage,
          onlyTrashed: previousState.onlyTrashed,
          search: previousState.search,
        ),
      );
    }

    final result = await _service.forceDelete(id);
    if (result.status != true && previousState is EducationSuccess && !isClosed) {
      emit(previousState);
    }
    return result;
  }
}