import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:portofolio_backoffice_asalmyid_flutter/models/model.dart';
import 'package:portofolio_backoffice_asalmyid_flutter/services/service.dart';

part 'auth_login_state.dart';

class AuthLoginCubit extends Cubit<AuthLoginState> {
  AuthLoginCubit() : super(AuthLoginInitial());

  Future<void> login({
    required String username,
    required String password,
  }) async {
    ApiReturnValueModel<UserModel> result = await AuthService().login(
      username,
      password,
    );

    if (result.data != null) {
      emit(AuthLoginSuccess(result.data!));
    } else {
      emit(AuthLoginFailed(result.message ?? '', result.exception!));
    }
  }
}
