import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:portofolio_backoffice_asalmyid_flutter/models/model.dart';
import 'package:portofolio_backoffice_asalmyid_flutter/services/service.dart';
import 'package:portofolio_backoffice_asalmyid_flutter/shared/shared.dart';

part 'skill_state.dart';

class SkillCubit extends Cubit<SkillState> {
  SkillCubit() : super(SkillInitial());

  final SkillService _service = SkillService();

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

      emit(SkillInitial());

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
          SkillSuccess(
            result.data!,
            onlyTrashed: _onlyTrashed,
            search: _search,
          ),
        );
      } else {
        emit(
          SkillFailed(
            result.message ?? 'Failed to load skills.',
            result.exception ?? {'status': false},
          ),
        );
      }
    } catch (e, stackTrace) {
      if (isClosed || requestId != _requestId) return;
      emit(
        SkillFailed(e.toString(), <String, dynamic>{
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
    if (_isNextPage || _currentPage >= _lastPage || state is! SkillSuccess) {
      return;
    }

    final requestId = _requestId;
    _isNextPage = true;
    final currentState = state as SkillSuccess;

    emit(
      SkillSuccess(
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
          SkillSuccess(
            [...currentState.data, ...result.data!],
            isNextPage: false,
            onlyTrashed: _onlyTrashed,
            search: _search,
          ),
        );
      } else {
        emit(
          SkillSuccess(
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
          SkillSuccess(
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

  Future<ApiReturnValueModel<SkillModel>> createSkill(SkillModel skill) async {
    final result = await _service.create(skill);
    if (result.status == true) {
      await fetch(
        search: _search,
        onlyTrashed: false,
      );
    }
    return result;
  }

  Future<ApiReturnValueModel<SkillModel>> updateSkill(
    int id,
    SkillModel skill,
  ) async {
    final result = await _service.update(id, skill);
    if (result.status == true && state is SkillSuccess) {
      final currentState = state as SkillSuccess;
      final updatedList = currentState.data.map((item) {
        if (item.id == id) {
          return result.data ?? skill.copyWith(id: id);
        }
        return item;
      }).toList();

      emit(
        SkillSuccess(
          updatedList,
          isNextPage: currentState.isNextPage,
          onlyTrashed: currentState.onlyTrashed,
          search: currentState.search,
        ),
      );
    }
    return result;
  }

  Future<ApiReturnValueModel<bool>> deleteSkill(int id) async {
    final previousState = state;
    if (previousState is SkillSuccess) {
      final optimisticList =
          previousState.data.where((item) => item.id != id).toList();
      emit(
        SkillSuccess(
          optimisticList,
          isNextPage: previousState.isNextPage,
          onlyTrashed: previousState.onlyTrashed,
          search: previousState.search,
        ),
      );
    }

    final result = await _service.delete(id);
    if (result.status != true && previousState is SkillSuccess && !isClosed) {
      emit(previousState);
    }
    return result;
  }

  Future<ApiReturnValueModel<bool>> restoreSkill(int id) async {
    final previousState = state;
    if (previousState is SkillSuccess) {
      final optimisticList =
          previousState.data.where((item) => item.id != id).toList();
      emit(
        SkillSuccess(
          optimisticList,
          isNextPage: previousState.isNextPage,
          onlyTrashed: previousState.onlyTrashed,
          search: previousState.search,
        ),
      );
    }

    final result = await _service.restore(id);
    if (result.status != true && previousState is SkillSuccess && !isClosed) {
      emit(previousState);
    }
    return result;
  }

  Future<ApiReturnValueModel<bool>> forceDeleteSkill(int id) async {
    final previousState = state;
    if (previousState is SkillSuccess) {
      final optimisticList =
          previousState.data.where((item) => item.id != id).toList();
      emit(
        SkillSuccess(
          optimisticList,
          isNextPage: previousState.isNextPage,
          onlyTrashed: previousState.onlyTrashed,
          search: previousState.search,
        ),
      );
    }

    final result = await _service.forceDelete(id);
    if (result.status != true && previousState is SkillSuccess && !isClosed) {
      emit(previousState);
    }
    return result;
  }
}