import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:portofolio_backoffice_asalmyid_flutter/models/model.dart';
import 'package:portofolio_backoffice_asalmyid_flutter/services/service.dart';
import 'package:portofolio_backoffice_asalmyid_flutter/shared/shared.dart';

part 'experience_state.dart';

class ExperienceCubit extends Cubit<ExperienceState> {
  ExperienceCubit() : super(ExperienceInitial());

  final ExperienceService _service = ExperienceService();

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

      emit(ExperienceInitial());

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
          ExperienceSuccess(
            result.data!,
            onlyTrashed: _onlyTrashed,
            search: _search,
          ),
        );
      } else {
        emit(
          ExperienceFailed(
            result.message ?? 'Failed to load experiences.',
            result.exception ?? {'status': false},
          ),
        );
      }
    } catch (e, stackTrace) {
      if (isClosed || requestId != _requestId) return;
      emit(
        ExperienceFailed(e.toString(), <String, dynamic>{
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
    if (_isNextPage ||
        _currentPage >= _lastPage ||
        state is! ExperienceSuccess) {
      return;
    }

    final requestId = _requestId;
    _isNextPage = true;
    final currentState = state as ExperienceSuccess;

    emit(
      ExperienceSuccess(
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
          ExperienceSuccess(
            [...currentState.data, ...result.data!],
            isNextPage: false,
            onlyTrashed: _onlyTrashed,
            search: _search,
          ),
        );
      } else {
        emit(
          ExperienceSuccess(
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
          ExperienceSuccess(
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

  Future<ApiReturnValueModel<ExperienceModel>> createExperience(
    ExperienceModel experience,
  ) async {
    final result = await _service.create(experience);
    if (result.status == true) {
      await fetch(
        search: _search,
        onlyTrashed: false,
      );
    }
    return result;
  }

  Future<ApiReturnValueModel<ExperienceModel>> updateExperience(
    int id,
    ExperienceModel experience,
  ) async {
    final result = await _service.update(id, experience);
    if (result.status == true && state is ExperienceSuccess) {
      final currentState = state as ExperienceSuccess;
      final updatedList = currentState.data.map((item) {
        if (item.id == id) {
          return result.data ?? experience.copyWith(id: id);
        }
        return item;
      }).toList();

      emit(
        ExperienceSuccess(
          updatedList,
          isNextPage: currentState.isNextPage,
          onlyTrashed: currentState.onlyTrashed,
          search: currentState.search,
        ),
      );
    }
    return result;
  }

  Future<ApiReturnValueModel<bool>> deleteExperience(int id) async {
    final previousState = state;
    if (previousState is ExperienceSuccess) {
      final optimisticList =
          previousState.data.where((item) => item.id != id).toList();
      emit(
        ExperienceSuccess(
          optimisticList,
          isNextPage: previousState.isNextPage,
          onlyTrashed: previousState.onlyTrashed,
          search: previousState.search,
        ),
      );
    }

    final result = await _service.delete(id);
    if (result.status != true &&
        previousState is ExperienceSuccess &&
        !isClosed) {
      emit(previousState);
    }
    return result;
  }

  Future<ApiReturnValueModel<bool>> restoreExperience(int id) async {
    final previousState = state;
    if (previousState is ExperienceSuccess) {
      final optimisticList =
          previousState.data.where((item) => item.id != id).toList();
      emit(
        ExperienceSuccess(
          optimisticList,
          isNextPage: previousState.isNextPage,
          onlyTrashed: previousState.onlyTrashed,
          search: previousState.search,
        ),
      );
    }

    final result = await _service.restore(id);
    if (result.status != true &&
        previousState is ExperienceSuccess &&
        !isClosed) {
      emit(previousState);
    }
    return result;
  }

  Future<ApiReturnValueModel<bool>> forceDeleteExperience(int id) async {
    final previousState = state;
    if (previousState is ExperienceSuccess) {
      final optimisticList =
          previousState.data.where((item) => item.id != id).toList();
      emit(
        ExperienceSuccess(
          optimisticList,
          isNextPage: previousState.isNextPage,
          onlyTrashed: previousState.onlyTrashed,
          search: previousState.search,
        ),
      );
    }

    final result = await _service.forceDelete(id);
    if (result.status != true &&
        previousState is ExperienceSuccess &&
        !isClosed) {
      emit(previousState);
    }
    return result;
  }
}