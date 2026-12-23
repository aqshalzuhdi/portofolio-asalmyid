part of 'model.dart';

class TailoredCvAnswerModel extends Equatable {
  final String question;
  final String answer;
  final bool needsConfirmation;

  const TailoredCvAnswerModel({
    required this.question,
    required this.answer,
    this.needsConfirmation = false,
  });

  factory TailoredCvAnswerModel.fromJson(Map<String, dynamic> data) {
    final rawConfirm = data['needsConfirmation'] ?? data['needs_confirmation'];
    final needsConfirm = rawConfirm is bool
        ? rawConfirm
        : (rawConfirm?.toString().toLowerCase() == 'true' ||
              rawConfirm?.toString() == '1');

    return TailoredCvAnswerModel(
      question: Utils.toStringSafe(data['question'])?.trim() ?? '',
      answer: Utils.toStringSafe(data['answer'])?.trim() ?? '',
      needsConfirmation: needsConfirm,
    );
  }

  @override
  List<Object?> get props => [question, answer, needsConfirmation];
}

class JobApplicationTailoredCvModel extends Equatable {
  final int? id;
  final int? jobApplicationId;
  final String? requestId;
  final String? module;
  final bool? isAsync;
  final bool? generatePdf;
  final String? username;
  final String status;
  final String? referenceFormat;
  final String? model;
  final String? modelScope;
  final String? company;
  final String? role;
  final String? fitSummary;
  final double? matchScore;
  final List<String> gaps;
  final List<TailoredCvAnswerModel> answers;
  final String? coverLetter;
  final Map<String, String> outreach;
  final Map<String, dynamic> cvPayload;
  final String? tailoredCvMarkdown;
  final String? cvPdfFileName;
  final String? cvPdfFileId;
  final String? cvPdfUrl;
  final String? coverLetterPdfFileName;
  final String? coverLetterPdfFileId;
  final String? coverLetterPdfUrl;
  final String? errorMessage;
  final List<String> pdfErrors;
  final String? generatedAt;
  final String? createdAt;
  final String? updatedAt;
  final String? deletedAt;

  const JobApplicationTailoredCvModel({
    this.id,
    this.jobApplicationId,
    this.requestId,
    this.module,
    this.isAsync,
    this.generatePdf,
    this.username,
    this.status = 'processing',
    this.referenceFormat,
    this.model,
    this.modelScope,
    this.company,
    this.role,
    this.fitSummary,
    this.matchScore,
    this.gaps = const [],
    this.answers = const [],
    this.coverLetter,
    this.outreach = const {},
    this.cvPayload = const {},
    this.tailoredCvMarkdown,
    this.cvPdfFileName,
    this.cvPdfFileId,
    this.cvPdfUrl,
    this.coverLetterPdfFileName,
    this.coverLetterPdfFileId,
    this.coverLetterPdfUrl,
    this.errorMessage,
    this.pdfErrors = const [],
    this.generatedAt,
    this.createdAt,
    this.updatedAt,
    this.deletedAt,
  });

  String get moduleLabel {
    final normalized = (module ?? '').trim().toLowerCase();
    if (normalized == 'application_kit') return 'Application Kit';
    if (normalized == 'cover_letter') return 'Cover Letter';
    return 'Tailored CV';
  }

  String get normalizedStatus => status.trim().toLowerCase();
  bool get isDeleted => (deletedAt ?? '').trim().isNotEmpty;
  bool get isProcessing =>
      normalizedStatus == 'processing' || normalizedStatus == 'queued';
  bool get isCompleted => normalizedStatus == 'completed';
  bool get isFailed => normalizedStatus == 'failed';

  bool get hasCvPdf => (cvPdfUrl ?? '').trim().isNotEmpty;
  bool get hasCoverLetterPdf => (coverLetterPdfUrl ?? '').trim().isNotEmpty;

  String get linkedinRecruiterNote =>
      (outreach['linkedinRecruiterNote'] ?? '').trim();

  String get hiringManagerColdEmailSubject =>
      (outreach['hiringManagerColdEmailSubject'] ?? '').trim();

  static dynamic _decodeIfJsonString(dynamic raw) {
    if (raw is String) {
      final trimmed = raw.trim();
      if (trimmed.isEmpty) return null;
      try {
        return jsonDecode(trimmed);
      } catch (_) {
        return null;
      }
    }
    return raw;
  }

  static List<String> _parseStringList(dynamic raw) {
    final decoded = _decodeIfJsonString(raw);
    if (decoded is! Iterable) return const [];
    return decoded
        .map((e) {
          if (e is Map) {
            return (e['skill'] ?? e['gap'] ?? e['title'] ?? e['message'] ?? e)
                .toString()
                .trim();
          }
          return e?.toString().trim() ?? '';
        })
        .where((s) => s.isNotEmpty)
        .toList(growable: false);
  }

  static List<TailoredCvAnswerModel> _parseAnswers(dynamic raw) {
    final decoded = _decodeIfJsonString(raw);
    if (decoded is! Iterable) return const [];
    return decoded
        .whereType()
        .map(
          (e) => TailoredCvAnswerModel.fromJson(Map<String, dynamic>.from(e)),
        )
        .toList(growable: false);
  }

  static Map<String, String> _parseOutreach(dynamic raw) {
    final decoded = _decodeIfJsonString(raw);
    if (decoded is! Map) return const {};
    final map = <String, String>{};
    decoded.forEach((key, value) {
      final k = key.toString().trim();
      final v = value?.toString().trim() ?? '';
      if (k.isNotEmpty && v.isNotEmpty) {
        map[k] = v;
      }
    });
    return map;
  }

  static bool? _toBoolSafe(dynamic value) {
    if (value == null) return null;
    if (value is bool) return value;
    final text = value.toString().trim().toLowerCase();
    if (text == 'true' || text == '1') return true;
    if (text == 'false' || text == '0') return false;
    return null;
  }

  static Map<String, dynamic> _parseMap(dynamic raw) {
    final decoded = _decodeIfJsonString(raw);
    if (decoded is Map) {
      return Map<String, dynamic>.from(decoded);
    }
    return const {};
  }

  factory JobApplicationTailoredCvModel.fromJson(Map<String, dynamic> data) {
    return JobApplicationTailoredCvModel(
      id: Utils.toIntSafe(data['id']),
      jobApplicationId: Utils.toIntSafe(data['job_application_id']),
      requestId: Utils.toStringSafe(data['request_id']),
      module: Utils.toStringSafe(data['module']),
      isAsync: _toBoolSafe(data['is_async']),
      generatePdf: _toBoolSafe(data['generate_pdf']),
      username: Utils.toStringSafe(data['username']),
      status: Utils.toStringSafe(data['status'])?.trim() ?? 'processing',
      referenceFormat: Utils.toStringSafe(data['reference_format']),
      model: Utils.toStringSafe(data['model']),
      modelScope: Utils.toStringSafe(data['model_scope']),
      company: Utils.toStringSafe(data['company']),
      role: Utils.toStringSafe(data['role']),
      fitSummary: Utils.toStringSafe(data['fit_summary']),
      matchScore: Utils.toDoubleSafe(data['match_score']),
      gaps: _parseStringList(data['gaps']),
      answers: _parseAnswers(data['answers']),
      coverLetter: Utils.toStringSafe(data['cover_letter']),
      outreach: _parseOutreach(data['outreach']),
      cvPayload: _parseMap(data['cv_payload']),
      tailoredCvMarkdown: Utils.toStringSafe(data['tailored_cv_markdown']),
      cvPdfFileName: Utils.toStringSafe(data['cv_pdf_file_name']),
      cvPdfFileId: Utils.toStringSafe(data['cv_pdf_file_id']),
      cvPdfUrl: Utils.toStringSafe(data['cv_pdf_url']),
      coverLetterPdfFileName: Utils.toStringSafe(
        data['cover_letter_pdf_file_name'],
      ),
      coverLetterPdfFileId: Utils.toStringSafe(
        data['cover_letter_pdf_file_id'],
      ),
      coverLetterPdfUrl: Utils.toStringSafe(data['cover_letter_pdf_url']),
      errorMessage: Utils.toStringSafe(data['error_message']),
      pdfErrors: _parseStringList(data['pdf_errors']),
      generatedAt: Utils.toStringSafe(data['generated_at']),
      createdAt: Utils.toStringSafe(data['created_at']),
      updatedAt: Utils.toStringSafe(data['updated_at']),
      deletedAt: Utils.toStringSafe(data['deleted_at']),
    );
  }

  @override
  List<Object?> get props => [
    id,
    jobApplicationId,
    requestId,
    module,
    isAsync,
    generatePdf,
    username,
    status,
    referenceFormat,
    model,
    modelScope,
    company,
    role,
    fitSummary,
    matchScore,
    gaps,
    answers,
    coverLetter,
    outreach,
    cvPayload,
    tailoredCvMarkdown,
    cvPdfFileName,
    cvPdfFileId,
    cvPdfUrl,
    coverLetterPdfFileName,
    coverLetterPdfFileId,
    coverLetterPdfUrl,
    errorMessage,
    pdfErrors,
    generatedAt,
    createdAt,
    updatedAt,
    deletedAt,
  ];
}
