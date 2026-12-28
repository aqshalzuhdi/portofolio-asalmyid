import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:portofolio_backoffice_asalmyid_flutter/models/model.dart';
import 'package:portofolio_backoffice_asalmyid_flutter/services/service.dart';
import 'package:portofolio_backoffice_asalmyid_flutter/shared/shared.dart';

part 'job_application_tailored_cv_state.dart';

class JobApplicationTailoredCvCubit
    extends Cubit<JobApplicationTailoredCvState> {
  JobApplicationTailoredCvCubit() : super(JobApplicationTailoredCvInitial());

  int? _currentJobApplicationId;
  String? _currentModule;
  String? _currentStatus;
  int _requestId = 0;

  Future<void> fetch({
    required int jobApplicationId,
    String? module,
    String? status,
    bool silent = false,
  }) async {
    _currentJobApplicationId = jobApplicationId;
    _currentModule = module;
    _currentStatus = status;
    final requestId = ++_requestId;

    try {
      if (!silent) {
        emit(JobApplicationTailoredCvInitial());
      }

      final result = await JobApplicationTailoredCvService().list(
        jobApplicationId: jobApplicationId,
        module: module,
        status: status,
      );

      if (isClosed || requestId != _requestId) return;

      if (result.data != null) {
        emit(
          JobApplicationTailoredCvSuccess(
            jobApplicationId: jobApplicationId,
            data: result.data!,
          ),
        );
      } else {
        emit(
          JobApplicationTailoredCvFailed(
            result.message ?? 'Failed to load Tailored CVs.',
            result.exception ?? const {'status': false},
          ),
        );
      }
    } catch (e, stackTrace) {
      if (isClosed || requestId != _requestId) return;
      emit(
        JobApplicationTailoredCvFailed(e.toString(), <String, dynamic>{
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

  Future<void> reloadCurrent({bool silent = true}) async {
    final targetId = _currentJobApplicationId;
    if (targetId != null) {
      await fetch(
        jobApplicationId: targetId,
        module: _currentModule,
        status: _currentStatus,
        silent: silent,
      );
    }
  }

  Future<ApiReturnValueModel<JobApplicationTailoredCvModel>> generate({
    required int jobApplicationId,
    String? model,
    String template = '',
    String language = 'en',
    bool generatePdf = true,
    bool isAsync = true,
    String format = 'a4',
    int? maxPages,
  }) async {
    return generateTailoredCv(
      jobApplicationId: jobApplicationId,
      model: model ?? '',
      template: template,
      language: language,
      generatePdf: generatePdf,
      isAsync: isAsync,
      format: format,
      maxPages: maxPages,
    );
  }

  Future<ApiReturnValueModel<JobApplicationTailoredCvModel>>
  generateApplicationKit({
    required int jobApplicationId,
    String language = 'en',
    bool generatePdf = true,
    String format = 'a4',
    String model = '',
    String template = '',
    String tone = '',
    Map<String, bool>? include,
    Map<String, dynamic>? tailoredCv,
    Map<String, dynamic>? coverLetter,
    String cvIngestLanguage = '',
    String jobEvaluationLanguage = '',
    String formAnswersLanguage = '',
    String applyPrefillLanguage = '',
    String cvStudioRewriteLanguage = '',
    List<String>? formQuestions,
    String company = '',
    String role = '',
  }) async {
    final result = await JobApplicationTailoredCvService()
        .generateApplicationKit(
          jobApplicationId: jobApplicationId,
          language: language,
          generatePdf: generatePdf,
          format: format,
          model: model,
          template: template,
          tone: tone,
          include: include,
          tailoredCv: tailoredCv,
          coverLetter: coverLetter,
          cvIngestLanguage: cvIngestLanguage,
          jobEvaluationLanguage: jobEvaluationLanguage,
          formAnswersLanguage: formAnswersLanguage,
          applyPrefillLanguage: applyPrefillLanguage,
          cvStudioRewriteLanguage: cvStudioRewriteLanguage,
          formQuestions: formQuestions,
          company: company,
          role: role,
        );

    if (result.status == true && !isClosed) {
      await fetch(
        jobApplicationId: jobApplicationId,
        module: _currentModule,
        status: _currentStatus,
        silent: true,
      );
    }

    return result;
  }

  Future<ApiReturnValueModel<JobApplicationTailoredCvModel>>
  generateTailoredCv({
    required int jobApplicationId,
    String language = 'en',
    bool generatePdf = true,
    bool isAsync = true,
    String format = 'a4',
    String model = '',
    String template = '',
    int? maxPages,
  }) async {
    final result = await JobApplicationTailoredCvService().generateTailoredCv(
      jobApplicationId: jobApplicationId,
      language: language,
      generatePdf: generatePdf,
      isAsync: isAsync,
      format: format,
      model: model,
      template: template,
      maxPages: maxPages,
    );

    if (result.status == true && !isClosed) {
      await fetch(
        jobApplicationId: jobApplicationId,
        module: _currentModule,
        status: _currentStatus,
        silent: true,
      );
    }

    return result;
  }

  Future<ApiReturnValueModel<JobApplicationTailoredCvModel>>
  generateCoverLetter({
    required int jobApplicationId,
    String language = 'en',
    bool generatePdf = true,
    bool isAsync = true,
    String format = 'a4',
    String model = '',
    String template = '',
  }) async {
    final result = await JobApplicationTailoredCvService().generateCoverLetter(
      jobApplicationId: jobApplicationId,
      language: language,
      generatePdf: generatePdf,
      isAsync: isAsync,
      format: format,
      model: model,
      template: template,
    );

    if (result.status == true && !isClosed) {
      await fetch(
        jobApplicationId: jobApplicationId,
        module: _currentModule,
        status: _currentStatus,
        silent: true,
      );
    }

    return result;
  }

  Future<ApiReturnValueModel<JobApplicationTailoredCvModel>> fetchDetail(
    int id,
  ) async {
    return JobApplicationTailoredCvService().find(id: id);
  }

  Future<ApiReturnValueModel<bool>> delete(int id) async {
    final result = await JobApplicationTailoredCvService().delete(id);
    if (result.status == true && !isClosed) {
      await reloadCurrent(silent: true);
    }
    return result;
  }

  Future<ApiReturnValueModel<bool>> restore(int id) async {
    final result = await JobApplicationTailoredCvService().restore(id);
    if (result.status == true && !isClosed) {
      await reloadCurrent(silent: true);
    }
    return result;
  }

  Future<ApiReturnValueModel<bool>> forceDelete(int id) async {
    final result = await JobApplicationTailoredCvService().forceDelete(id);
    if (result.status == true && !isClosed) {
      await reloadCurrent(silent: true);
    }
    return result;
  }
}
