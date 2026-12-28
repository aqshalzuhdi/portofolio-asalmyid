import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:portofolio_backoffice_asalmyid_flutter/models/model.dart';
import 'package:portofolio_backoffice_asalmyid_flutter/services/service.dart';
import 'package:portofolio_backoffice_asalmyid_flutter/shared/shared.dart';

part 'company_state.dart';

class CompanyCubit extends Cubit<CompanyState> {
  CompanyCubit() : super(CompanyInitial());

  final CompanyService _service = CompanyService();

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

      emit(CompanyInitial());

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
          CompanySuccess(
            result.data!,
            onlyTrashed: _onlyTrashed,
            search: _search,
          ),
        );
      } else {
        emit(
          CompanyFailed(
            result.message ?? 'Failed to load companies.',
            result.exception ?? {'status': false},
          ),
        );
      }
    } catch (e, stackTrace) {
      if (isClosed || requestId != _requestId) return;
      emit(
        CompanyFailed(e.toString(), <String, dynamic>{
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
    if (_isNextPage || _currentPage >= _lastPage || state is! CompanySuccess) {
      return;
    }

    final requestId = _requestId;
    _isNextPage = true;
    final currentState = state as CompanySuccess;

    emit(
      CompanySuccess(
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
          CompanySuccess(
            [...currentState.data, ...result.data!],
            isNextPage: false,
            onlyTrashed: _onlyTrashed,
            search: _search,
          ),
        );
      } else {
        emit(
          CompanySuccess(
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
          CompanySuccess(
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

  Future<ApiReturnValueModel<CompanyModel>> createCompany(
    CompanyModel company,
  ) async {
    final result = await _service.create(company);
    if (result.status == true) {
      await fetch(
        search: _search,
        onlyTrashed: false,
      );
    }
    return result;
  }

  Future<ApiReturnValueModel<CompanyModel>> updateCompany(
    int id,
    CompanyModel company,
  ) async {
    final result = await _service.update(id, company);
    if (result.status == true && state is CompanySuccess) {
      final currentState = state as CompanySuccess;
      final updatedList = currentState.data.map((item) {
        if (item.id == id) {
          return result.data ?? company.copyWith(id: id);
        }
        return item;
      }).toList();

      emit(
        CompanySuccess(
          updatedList,
          isNextPage: currentState.isNextPage,
          onlyTrashed: currentState.onlyTrashed,
          search: currentState.search,
        ),
      );
    }
    return result;
  }

  Future<ApiReturnValueModel<bool>> deleteCompany(int id) async {
    final previousState = state;
    if (previousState is CompanySuccess) {
      final optimisticList =
          previousState.data.where((item) => item.id != id).toList();
      emit(
        CompanySuccess(
          optimisticList,
          isNextPage: previousState.isNextPage,
          onlyTrashed: previousState.onlyTrashed,
          search: previousState.search,
        ),
      );
    }

    final result = await _service.delete(id);
    if (result.status != true && previousState is CompanySuccess && !isClosed) {
      emit(previousState);
    }
    return result;
  }

  Future<ApiReturnValueModel<bool>> restoreCompany(int id) async {
    final previousState = state;
    if (previousState is CompanySuccess) {
      final optimisticList =
          previousState.data.where((item) => item.id != id).toList();
      emit(
        CompanySuccess(
          optimisticList,
          isNextPage: previousState.isNextPage,
          onlyTrashed: previousState.onlyTrashed,
          search: previousState.search,
        ),
      );
    }

    final result = await _service.restore(id);
    if (result.status != true && previousState is CompanySuccess && !isClosed) {
      emit(previousState);
    }
    return result;
  }

  Future<ApiReturnValueModel<bool>> forceDeleteCompany(int id) async {
    final previousState = state;
    if (previousState is CompanySuccess) {
      final optimisticList =
          previousState.data.where((item) => item.id != id).toList();
      emit(
        CompanySuccess(
          optimisticList,
          isNextPage: previousState.isNextPage,
          onlyTrashed: previousState.onlyTrashed,
          search: previousState.search,
        ),
      );
    }

    final result = await _service.forceDelete(id);
    if (result.status != true && previousState is CompanySuccess && !isClosed) {
      emit(previousState);
    }
    return result;
  }
}