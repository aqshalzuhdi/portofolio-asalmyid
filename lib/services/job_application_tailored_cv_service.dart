part of 'service.dart';

class JobApplicationTailoredCvService {
  final String action = '/job-application/tailored-cv';

  Future<ApiReturnValueModel<List<JobApplicationTailoredCvModel>>> list({
    int? jobApplicationId,
    String? module,
    String? status,
    String page = '1',
    String perPage = '50',
    String? search,
  }) async {
    final trimmedModule = (module ?? '').trim();
    final trimmedStatus = (status ?? '').trim();

    final result = await ApiService().exec(
      action,
      HttpMethod.GET,
      queryParameter: {
        'session': await Session.getSession(),
        if (jobApplicationId != null)
          'job_application_id': jobApplicationId.toString(),
        if (trimmedModule.isNotEmpty) 'module': trimmedModule,
        if (trimmedStatus.isNotEmpty) 'filter[status]': trimmedStatus,
        'page': page,
        'per_page': perPage,
        'sort': '-id',
        if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
      },
    );

    if (result['status'] == true && result['data'] is Iterable) {
      final data = (result['data'] as Iterable)
          .map(
            (e) => JobApplicationTailoredCvModel.fromJson(
              Map<String, dynamic>.from(e),
            ),
          )
          .toList();

      return ApiReturnValueModel(
        status: true,
        data: data,
        recordsTotal: Utils.toIntSafe(result['recordsTotal']) ?? data.length,
        recordsFiltered:
            Utils.toIntSafe(result['recordsFiltered']) ?? data.length,
        meta: result['meta'] is Map<String, dynamic>
            ? ApiReturnValuePaginateModel.fromJson(result['meta'])
            : null,
      );
    }

    return ApiReturnValueModel(
      message: result['message'] ?? 'Failed to fetch Tailored CVs.',
      exception: result['exception'] ?? {'status': false},
    );
  }

  Future<ApiReturnValueModel<JobApplicationTailoredCvModel>> find({
    required int id,
  }) async {
    final result = await ApiService().exec(
      '$action/$id',
      HttpMethod.GET,
      queryParameter: {'session': await Session.getSession()},
    );

    if (result['status'] == true && result['data'] is Map) {
      final item = JobApplicationTailoredCvModel.fromJson(
        Map<String, dynamic>.from(result['data']),
      );
      return ApiReturnValueModel(status: true, data: item);
    }

    return ApiReturnValueModel(
      message: result['message'] ?? 'Tailored CV not found.',
      exception: result['exception'] ?? {'status': false},
    );
  }

  JobApplicationTailoredCvModel? _extractRecord(Map<String, dynamic> result) {
    final rawData = result['data'];
    if (rawData is! Map) return null;
    final dataMap = Map<String, dynamic>.from(rawData);
    if (dataMap['tailored_cv'] is Map) {
      return JobApplicationTailoredCvModel.fromJson(
        Map<String, dynamic>.from(dataMap['tailored_cv']),
      );
    }
    return JobApplicationTailoredCvModel.fromJson(dataMap);
  }

  Future<ApiReturnValueModel<JobApplicationTailoredCvModel>> generate({
    required int jobApplicationId,
    String model = '',
    String template = '',
    String language = 'en',
    bool generatePdf = true,
    bool isAsync = true,
    String format = 'a4',
    int? maxPages,
  }) async {
    return generateTailoredCv(
      jobApplicationId: jobApplicationId,
      model: model,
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
    final String defaultLang = language.trim().isNotEmpty
        ? language.trim()
        : 'en';
    final Map<String, bool> safeInclude = {
      'cvIngest': include?['cvIngest'] ?? true,
      'tailoredCv': include?['tailoredCv'] ?? true,
      'coverLetter': include?['coverLetter'] ?? true,
      'jobEvaluation': include?['jobEvaluation'] ?? false,
      'formAnswers': include?['formAnswers'] ?? false,
      'applyPrefill': false,
      'cvStudioRewrite': false,
    };
    final Map<String, dynamic> body = {
      'session': await Session.getSession(),
      'language': defaultLang,
      'generate_pdf': generatePdf,
      'format': format == 'letter' ? 'letter' : 'a4',
      'model': model.trim(),
      'template': template.trim(),
      'company': company.trim(),
      'role': role.trim(),
      'include': safeInclude,
      'cvIngest': {
        'language': cvIngestLanguage.trim().isNotEmpty
            ? cvIngestLanguage.trim()
            : defaultLang,
      },
      'jobEvaluation': {
        'language': jobEvaluationLanguage.trim().isNotEmpty
            ? jobEvaluationLanguage.trim()
            : defaultLang,
      },
      'formAnswers': {
        'language': formAnswersLanguage.trim().isNotEmpty
            ? formAnswersLanguage.trim()
            : defaultLang,
      },
      'applyPrefill': {
        'language': applyPrefillLanguage.trim().isNotEmpty
            ? applyPrefillLanguage.trim()
            : defaultLang,
      },
      'cvStudioRewrite': {
        'language': cvStudioRewriteLanguage.trim().isNotEmpty
            ? cvStudioRewriteLanguage.trim()
            : defaultLang,
      },
    };
    if (tone.trim().isNotEmpty) {
      body['tone'] = tone.trim();
    }
    if (formQuestions != null) {
      final cleanedQuestions = formQuestions
          .map((q) => q.trim())
          .where((q) => q.isNotEmpty)
          .toList();
      if (cleanedQuestions.isNotEmpty) {
        body['formQuestions'] = cleanedQuestions;
      }
    }
    final Map<String, dynamic> cvPayload = {
      ...(tailoredCv ?? const <String, dynamic>{}),
    };
    if ((cvPayload['language']?.toString().trim() ?? '').isEmpty) {
      cvPayload['language'] = defaultLang;
    }
    body['tailoredCv'] = cvPayload;
    final Map<String, dynamic> clPayload = {
      ...(coverLetter ?? const <String, dynamic>{}),
    };
    if ((clPayload['language']?.toString().trim() ?? '').isEmpty) {
      clPayload['language'] = defaultLang;
    }
    body['coverLetter'] = clPayload;

    final result = await ApiService().exec(
      '/job-application/$jobApplicationId/application-kit',
      HttpMethod.POST,
      param: jsonEncode(body),
    );

    if (result['status'] == true) {
      return ApiReturnValueModel(
        status: true,
        data: _extractRecord(result),
        message:
            result['message'] ??
            'Application Kit generation request queued successfully.',
      );
    }

    return ApiReturnValueModel(
      status: false,
      message: ApiService()._extractErrorMessage(
        result,
        fallback: 'Failed to queue Application Kit generation.',
      ),
      exception: result['exception'] ?? {'status': false},
    );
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
    final Map<String, dynamic> body = {
      'session': await Session.getSession(),
      'language': language.trim().isNotEmpty ? language.trim() : 'en',
      'generate_pdf': generatePdf,
      'async': isAsync,
      'format': format == 'letter' ? 'letter' : 'a4',
      'model': model.trim(),
      'template': template.trim(),
    };
    if (maxPages != null && maxPages >= 1 && maxPages <= 20) {
      body['maxPages'] = maxPages;
    }

    final result = await ApiService().exec(
      '/job-application/$jobApplicationId/tailored-cv',
      HttpMethod.POST,
      param: jsonEncode(body),
    );

    if (result['status'] == true) {
      return ApiReturnValueModel(
        status: true,
        data: _extractRecord(result),
        message:
            result['message'] ??
            'Tailored CV generation request queued successfully.',
      );
    }

    return ApiReturnValueModel(
      status: false,
      message: ApiService()._extractErrorMessage(
        result,
        fallback: 'Failed to queue Tailored CV generation.',
      ),
      exception: result['exception'] ?? {'status': false},
    );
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
    final Map<String, dynamic> body = {
      'session': await Session.getSession(),
      'language': language.trim().isNotEmpty ? language.trim() : 'en',
      'generate_pdf': generatePdf,
      'async': isAsync,
      'format': format == 'letter' ? 'letter' : 'a4',
      'model': model.trim(),
      'template': template.trim(),
    };

    final result = await ApiService().exec(
      '/job-application/$jobApplicationId/cover-letter',
      HttpMethod.POST,
      param: jsonEncode(body),
    );

    if (result['status'] == true) {
      return ApiReturnValueModel(
        status: true,
        data: _extractRecord(result),
        message:
            result['message'] ??
            'Cover Letter generation request queued successfully.',
      );
    }

    return ApiReturnValueModel(
      status: false,
      message: ApiService()._extractErrorMessage(
        result,
        fallback: 'Failed to queue Cover Letter generation.',
      ),
      exception: result['exception'] ?? {'status': false},
    );
  }

  Future<ApiReturnValueModel<bool>> delete(int id) async {
    final result = await ApiService().exec(
      '$action/$id',
      HttpMethod.POST,
      param: jsonEncode({
        'action': 'delete',
        'session': await Session.getSession(),
      }),
    );

    if (result['status'] == true) {
      return ApiReturnValueModel(
        status: true,
        data: true,
        message: result['message'] ?? 'Tailored CV deleted.',
      );
    }

    return ApiReturnValueModel(
      status: false,
      data: false,
      message: ApiService()._extractErrorMessage(
        result,
        fallback: 'Failed to delete Tailored CV.',
      ),
      exception: result['exception'] ?? {'status': false},
    );
  }

  Future<ApiReturnValueModel<bool>> restore(int id) async {
    final result = await ApiService().exec(
      '$action/$id/restore',
      HttpMethod.POST,
      param: jsonEncode({'session': await Session.getSession()}),
    );

    if (result['status'] == true) {
      return ApiReturnValueModel(
        status: true,
        data: true,
        message: result['message'] ?? 'Tailored CV restored.',
      );
    }

    return ApiReturnValueModel(
      status: false,
      data: false,
      message: ApiService()._extractErrorMessage(
        result,
        fallback: 'Failed to restore Tailored CV.',
      ),
      exception: result['exception'] ?? {'status': false},
    );
  }

  Future<ApiReturnValueModel<bool>> forceDelete(int id) async {
    final result = await ApiService().exec(
      '$action/$id/force-delete',
      HttpMethod.POST,
      param: jsonEncode({'session': await Session.getSession()}),
    );

    if (result['status'] == true) {
      return ApiReturnValueModel(
        status: true,
        data: true,
        message: result['message'] ?? 'Tailored CV permanently deleted.',
      );
    }

    return ApiReturnValueModel(
      status: false,
      data: false,
      message: ApiService()._extractErrorMessage(
        result,
        fallback: 'Failed to permanently delete Tailored CV.',
      ),
      exception: result['exception'] ?? {'status': false},
    );
  }
}
