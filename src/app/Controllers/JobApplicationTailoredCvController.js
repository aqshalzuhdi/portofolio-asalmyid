class JobApplicationTailoredCvController extends Controller {
    index(request) {
        var query = JobApplicationTailoredCv.query();
        var reqQuery = (request && request.query && typeof request.query === "object") ? request.query : {};
        var reqParams = (request && request.params && typeof request.params === "object") ? request.params : {};
        var reqAll = (request && typeof request.all === "function") ? request.all() : {};

        var rawJobAppId = this._pickField(reqQuery, ["job_application_id", "jobApplicationId"]);
        if (rawJobAppId === undefined) {
            rawJobAppId = this._pickField(reqParams, ["job_application_id", "jobApplicationId"]);
        }
        if (rawJobAppId === undefined) {
            rawJobAppId = this._pickField(reqAll, ["job_application_id", "jobApplicationId"]);
        }

        var jobApplicationId = (rawJobAppId !== undefined && rawJobAppId !== null && String(rawJobAppId).trim() !== "")
            ? Number(rawJobAppId)
            : null;

        if (jobApplicationId !== null && !isNaN(jobApplicationId)) {
            query = query.where("job_application_id", jobApplicationId);
        }

        var result = query.datatable(request);
        if (result && Array.isArray(result.data)) {
            var self = this;
            result.data = result.data.map(function (item) {
                return self._formatRecord(item);
            });
        }

        return result;
    }

    store(request) {
        var data = request.all();
        var validation = Validator.make(data, {
            job_application_id: "required|int|exists:job_applications,id",
            model: "nullable|string"
        });
        if (validation.fails()) {
            return failResponse("Validation failed.", 422, { errors: validation.errors() });
        }

        var jobApplicationId = Number(data.job_application_id);
        var jobApplication = JobApplication.with([
            "company",
            "job_application_sections.job_application_section_items"
        ]).find(jobApplicationId);
        if (!jobApplication) {
            return failResponse("Job application not found.", 404);
        }

        var rawCvUrl = jobApplication.cv_url ? String(jobApplication.cv_url).trim() : "";
        if (!rawCvUrl) {
            return failResponse("CV tidak tersedia.", 422);
        }

        var driveFileId = this._extractDriveFileId(rawCvUrl);
        if (!driveFileId) {
            return failResponse("CV tidak tersedia.", 422);
        }

        var hasNodeProcess = typeof process !== "undefined" &&
            process !== null &&
            typeof process.versions === "object" &&
            Boolean(process.versions.node);

        var missingGasDocApis = typeof DriveApp === "undefined" || typeof DocumentApp === "undefined";
        var isLocalNodeRuntime = hasNodeProcess || missingGasDocApis;

        var referenceCvBase64 = "";
        if (!isLocalNodeRuntime) {
            try {
                var file = DriveApp.getFileById(driveFileId);
                var blob = file.getBlob();
                var bytes = blob.getBytes();
                if (!bytes || bytes.length === 0) {
                    return failResponse("CV tidak tersedia.", 422);
                }
                referenceCvBase64 = Utilities.base64Encode(bytes);
            } catch (err) {
                return failResponse("CV tidak tersedia.", 422);
            }
        }

        var prompts = this._buildApplicationPrompts(jobApplication);
        var jobDescription = prompts.jobDescription;
        var formQuestions = prompts.formQuestions;

        if (!jobDescription) {
            return failResponse("Deskripsi pekerjaan tidak tersedia untuk diproses.", 422);
        }

        var apiUrl = CONFIG.getOptional("CAREER_OPS_API_URL", "https://career.asal.my.id/api/v1/tailored-cv");
        var apiToken = CONFIG.getOptional("CAREER_OPS_API_TOKEN", "");
        var callbackToken = CONFIG.getOptional("CAREER_OPS_CALLBACK_TOKEN", "");
        var callbackUrl = this._resolveCallbackUrl(callbackToken);

        if (!apiToken) {
            return failResponse("CAREER_OPS_API_TOKEN belum dikonfigurasi.", 500);
        }

        if (!callbackUrl) {
            return failResponse("WEBHOOK_TAILORED_CV_URL belum dikonfigurasi.", 500);
        }

        var requestedModel = (data.model !== undefined && data.model !== null) ? String(data.model).trim() : "";
        var configuredDefaultModel = CONFIG.getOptional("CAREER_OPS_DEFAULT_MODEL", "");
        if (!configuredDefaultModel) {
            configuredDefaultModel = CONFIG.getOptional("CAREER_OPS_MODEL", "");
        }
        var initialModel = requestedModel || configuredDefaultModel;

        var requestId = "req-" + jobApplication.id + "-" + Utilities.getUuid();
        var companyName = this._resolveCompanyName(jobApplication);

        var result = JobApplicationTailoredCv.create({
            job_application_id: Number(jobApplication.id),
            request_id: requestId,
            username: "",
            status: "processing",
            reference_format: "pdf",
            model: initialModel,
            model_scope: "",
            company: companyName,
            role: jobApplication.position ? String(jobApplication.position) : "",
            fit_summary: "",
            match_score: null,
            gaps: "[]",
            answers: "[]",
            cover_letter: "",
            linkedin_recruiter_note: "",
            hiring_manager_cold_email_subject: "",
            outreach: JSON.stringify(this._normalizeOutreach({})),
            cv_payload: "{}",
            tailored_cv_markdown: "",
            cv_pdf_file_name: "",
            cv_pdf_file_id: "",
            cv_pdf_url: "",
            cover_letter_pdf_file_name: "",
            cover_letter_pdf_file_id: "",
            cover_letter_pdf_url: "",
            error_message: "",
            pdf_errors: "[]",
            generated_at: ""
        });
        if (!result || !result.status) {
            return result;
        }

        var insertedData = (result.data && typeof result.data === "object") ? result.data : {};
        var insertedId = insertedData.id !== undefined ? insertedData.id : null;

        var payload = {
            async: true,
            language: "en",
            requestId: requestId,
            jobDescription: jobDescription,
            referenceCv: referenceCvBase64,
            callbackUrl: callbackUrl
        };

        if (formQuestions) {
            payload.formQuestions = formQuestions;
        }

        if (callbackToken) {
            payload.callbackToken = callbackToken;
        }

        if (requestedModel) {
            payload.model = requestedModel;
        }

        try {
            var response = UrlFetchApp.fetch(apiUrl, {
                method: "post",
                contentType: "application/json",
                headers: {
                    Authorization: "Bearer " + apiToken
                },
                payload: JSON.stringify(payload),
                muteHttpExceptions: true
            });

            var statusCode = response.getResponseCode();
            var responseText = response.getContentText();
            var parsedResponse = {};

            try {
                parsedResponse = JSON.parse(responseText);
            } catch (parseErr) {
                parsedResponse = { raw: responseText };
            }

            if (statusCode < 200 || statusCode >= 300 || parsedResponse.ok === false) {
                var errorMsg = parsedResponse.error || parsedResponse.message || ("HTTP " + statusCode);
                if (insertedId !== null) {
                    var failedRecord = JobApplicationTailoredCv.find(insertedId);
                    if (failedRecord) {
                        failedRecord.update({
                            status: "failed",
                            error_message: String(errorMsg)
                        });
                    }
                }
                return failResponse(
                    "Gagal mengirim request ke career-ops: " + errorMsg,
                    statusCode >= 400 ? statusCode : 502
                );
            }

            var responseModelInfo = this._extractModelFromResponse(parsedResponse);
            var finalModel = responseModelInfo.model || requestedModel || configuredDefaultModel;
            var finalModelScope = responseModelInfo.modelScope;

            if (!finalModel) {
                var fetchedDefaultInfo = this._fetchDefaultModelFromCareerOps(apiUrl, apiToken);
                if (fetchedDefaultInfo.model) {
                    finalModel = fetchedDefaultInfo.model;
                }
                if (!finalModelScope && fetchedDefaultInfo.modelScope) {
                    finalModelScope = fetchedDefaultInfo.modelScope;
                }
            }

            if (insertedId !== null && (finalModel || finalModelScope)) {
                var updatedRecord = JobApplicationTailoredCv.find(insertedId);
                if (updatedRecord) {
                    var updateData = {};
                    if (finalModel) {
                        updateData.model = String(finalModel);
                    }
                    if (finalModelScope) {
                        updateData.model_scope = String(finalModelScope);
                    }
                    updatedRecord.update(updateData);
                }
            }

            var latestRecord = insertedId !== null ? JobApplicationTailoredCv.find(insertedId) : null;

            return {
                status: true,
                code: 202,
                message: "Permintaan Tailored CV berhasil dikirim ke antrean.",
                data: {
                    tailored_cv: this._formatRecord(latestRecord || insertedData),
                    worker_response: parsedResponse
                }
            };
        } catch (fetchErr) {
            var errMessage = fetchErr && fetchErr.message ? fetchErr.message : String(fetchErr);
            if (insertedId !== null) {
                var errorRecord = JobApplicationTailoredCv.find(insertedId);
                if (errorRecord) {
                    errorRecord.update({
                        status: "failed",
                        error_message: errMessage
                    });
                }
            }
            return failResponse("Koneksi ke career-ops gagal: " + errMessage, 502);
        }
    }

    show(request, id) {
        var item = JobApplicationTailoredCv.find(id);
        if (!item) {
            return failResponse("Tailored CV not found.", 404);
        }

        return { status: true, code: 200, data: this._formatRecord(item) };
    }

    destroy(request, id) {
        var item = JobApplicationTailoredCv.find(id);
        if (!item) {
            return failResponse("Tailored CV not found.", 404);
        }

        return item.delete();
    }

    restore(request, id) {
        var tailoredCv = JobApplicationTailoredCv.onlyTrashed().find(id);
        if (!tailoredCv) {
            return failResponse("Trashed tailored CV not found.", 404);
        }

        return JobApplicationTailoredCv.restore(tailoredCv.id);
    }

    forceDelete(request, id) {
        var tailoredCv = JobApplicationTailoredCv.withTrashed().find(id);
        if (!id || !tailoredCv) {
            return failResponse("Tailored CV not found.", 404);
        }

        return JobApplicationTailoredCv.forceDelete(tailoredCv.id);
    }

    webhook(request) {
        var expectedToken = CONFIG.getOptional("CAREER_OPS_CALLBACK_TOKEN", "");
        var extracted = this._extractWebhookPayload(request);
        var body = extracted.payload;
        var incomingToken = extracted.callbackToken;

        if (expectedToken && !this._constantTimeEquals(incomingToken, expectedToken)) {
            return failResponse("Invalid callback token.", 401);
        }

        var rawRequestId = this._pickField(body, ["requestId", "request_id"]);
        var requestId = rawRequestId !== undefined && rawRequestId !== null ? String(rawRequestId).trim() : "";
        if (!requestId) {
            return failResponse("requestId wajib ada pada payload webhook.", 400);
        }

        var lock = null;
        if (typeof LockService !== "undefined" && LockService && typeof LockService.getScriptLock === "function") {
            try {
                lock = LockService.getScriptLock();
                lock.waitLock(15000);
            } catch (lockErr) {
                lock = null;
            }
        }

        try {
            var record = JobApplicationTailoredCv.where("request_id", requestId).first();
            if (!record) {
                return failResponse("Record dengan requestId " + requestId + " tidak ditemukan.", 404);
            }

            var currentStatus = record.status ? String(record.status).trim().toLowerCase() : "";
            if (currentStatus === "completed" || currentStatus === "failed") {
                return {
                    status: true,
                    code: 200,
                    message: "Webhook Tailored CV sudah pernah diproses sebelumnya.",
                    data: {
                        ok: true,
                        duplicate: true,
                        requestId: requestId,
                        status: currentStatus,
                        cv_pdf_url: record.cv_pdf_url ? String(record.cv_pdf_url) : "",
                        cover_letter_pdf_url: record.cover_letter_pdf_url ? String(record.cover_letter_pdf_url) : "",
                        tailored_cv: this._formatRecord(record),
                        notification: {
                            status: true,
                            skipped: true,
                            message: "Notification already dispatched."
                        }
                    }
                };
            }

            var jobApplication = null;
            if (record.job_application_id) {
                jobApplication = JobApplication.with(["company"]).find(Number(record.job_application_id));
            }

            var rawStatus = this._pickField(body, ["status"]);
            var rawEvent = this._pickField(body, ["event"]);
            var status = rawStatus !== undefined && rawStatus !== null ? String(rawStatus).trim().toLowerCase() : "";
            var event = rawEvent !== undefined && rawEvent !== null ? String(rawEvent).trim().toLowerCase() : "";

            if (status === "processing" || status === "queued" || event === "tailored_cv.processing" || event === "tailored_cv.queued") {
                return {
                    status: true,
                    code: 200,
                    message: "Webhook intermediate status acknowledged.",
                    data: {
                        ok: true,
                        requestId: requestId,
                        status: status || "processing",
                        tailored_cv: this._formatRecord(record),
                        notification: {
                            status: true,
                            skipped: true,
                            message: "Intermediate status does not trigger notification."
                        }
                    }
                };
            }

            if (status === "failed" || event === "tailored_cv.failed") {
                var rawError = this._pickField(body, ["error", "errorMessage", "error_message"]);
                var resolvedErrorMessage = rawError !== undefined && rawError !== null && String(rawError).trim() !== ""
                    ? String(rawError)
                    : "Proses Tailored CV gagal pada worker";

                record.update({
                    status: "failed",
                    error_message: resolvedErrorMessage
                });

                var failedUpdated = JobApplicationTailoredCv.find(record.id) || record;
                var failedNotifMeta = this._dispatchTailoredCvNotification(failedUpdated, {
                    status: "failed",
                    errorMessage: resolvedErrorMessage,
                    jobApplication: jobApplication
                });

                return {
                    status: true,
                    code: 200,
                    message: "Webhook failure status recorded.",
                    data: {
                        ok: true,
                        requestId: requestId,
                        status: "failed",
                        tailored_cv: this._formatRecord(failedUpdated),
                        notification: failedNotifMeta
                    }
                };
            }

            var rawCompany = this._pickField(body, ["company"]);
            var resolvedCompany = (rawCompany !== undefined && rawCompany !== null && String(rawCompany).trim() !== "")
                ? String(rawCompany).trim()
                : (record.company ? String(record.company).trim() : "");
            if (!resolvedCompany && jobApplication) {
                resolvedCompany = this._resolveCompanyName(jobApplication);
            }

            var jobIdentity = (jobApplication && jobApplication.job_identity)
                ? String(jobApplication.job_identity).trim()
                : "";
            var sanitizedCompany = this._sanitizeFileSegment(resolvedCompany);
            var cleanIdentity = this._sanitizeFileSegment(jobIdentity);
            if (!sanitizedCompany) {
                sanitizedCompany = cleanIdentity || "Tailored";
                cleanIdentity = "";
            }
            var identityGenerate = cleanIdentity ? ("_" + cleanIdentity) : "";
            var pdfFileName = "CV_" + sanitizedCompany + identityGenerate + ".pdf";
            var coverLetterPdfFileName = "Cover_Letter_" + sanitizedCompany + identityGenerate + ".pdf";

            var rawPdfErrors = this._pickField(body, ["pdfErrors", "pdf_errors"]);
            var parsedPdfErrors = this._parseJsonSafe(rawPdfErrors, []);
            var uploadErrors = Array.isArray(parsedPdfErrors) ? parsedPdfErrors.slice() : [];

            var rawCvBase64 = this._pickField(body, ["cvPdfBase64", "cv_pdf_base64"]);
            var rawCvFileName = this._pickField(body, ["cvPdfFileName", "cv_pdf_file_name"]);
            var rawCoverLetterBase64 = this._pickField(body, ["coverLetterPdfBase64", "cover_letter_pdf_base64"]);
            var rawCoverLetterFileName = this._pickField(body, ["coverLetterPdfFileName", "cover_letter_pdf_file_name"]);

            var hasCvBase64 = typeof rawCvBase64 === "string" && rawCvBase64.trim() !== "";
            var hasCoverLetterBase64 = typeof rawCoverLetterBase64 === "string" && rawCoverLetterBase64.trim() !== "";

            var targetFolder = (hasCvBase64 || hasCoverLetterBase64) ? this._getOrCreateTailoredCvFolder() : null;
            var cvDriveFile = {
                id: record.cv_pdf_file_id ? String(record.cv_pdf_file_id) : "",
                url: record.cv_pdf_url ? String(record.cv_pdf_url) : ""
            };
            var coverLetterDriveFile = {
                id: record.cover_letter_pdf_file_id ? String(record.cover_letter_pdf_file_id) : "",
                url: record.cover_letter_pdf_url ? String(record.cover_letter_pdf_url) : ""
            };
            var resolvedCvFileName = record.cv_pdf_file_name ? String(record.cv_pdf_file_name) : "";
            var resolvedCoverLetterFileName = record.cover_letter_pdf_file_name ? String(record.cover_letter_pdf_file_name) : "";
            var cvDecodeUploadSuccess = false;

            if (hasCvBase64) {
                resolvedCvFileName = pdfFileName;
                try {
                    cvDriveFile = this._saveBase64PdfToDrive(targetFolder, rawCvBase64, pdfFileName);
                    cvDecodeUploadSuccess = Boolean(cvDriveFile && cvDriveFile.url);
                } catch (cvErr) {
                    uploadErrors.push("Drive CV upload error: " + (cvErr && cvErr.message ? cvErr.message : String(cvErr)));
                }
            } else if (rawCvFileName !== undefined && rawCvFileName !== null && String(rawCvFileName).trim() !== "") {
                resolvedCvFileName = String(rawCvFileName).trim();
            }

            if (cvDecodeUploadSuccess && record.job_application_id) {
                var targetJobApplication = JobApplication.find(Number(record.job_application_id));
                if (targetJobApplication && typeof targetJobApplication.update === "function") {
                    targetJobApplication.update({
                        cv_ai_filename: resolvedCvFileName,
                        cv_ai_url: cvDriveFile.url
                    });
                    jobApplication = JobApplication.with(["company"]).find(Number(record.job_application_id)) || targetJobApplication;
                }
            }

            if (hasCoverLetterBase64) {
                resolvedCoverLetterFileName = coverLetterPdfFileName;
                try {
                    coverLetterDriveFile = this._saveBase64PdfToDrive(targetFolder, rawCoverLetterBase64, coverLetterPdfFileName);
                } catch (clErr) {
                    uploadErrors.push("Drive Cover Letter upload error: " + (clErr && clErr.message ? clErr.message : String(clErr)));
                }
            } else if (rawCoverLetterFileName !== undefined && rawCoverLetterFileName !== null && String(rawCoverLetterFileName).trim() !== "") {
                resolvedCoverLetterFileName = String(rawCoverLetterFileName).trim();
            }

            var rawOutreach = this._pickField(body, ["outreach"]);
            var outreachObj = this._normalizeOutreach(rawOutreach, record);

            var rawGaps = this._pickField(body, ["gaps"]);
            var parsedGaps = this._parseJsonSafe(rawGaps, []);
            var gapsArr = Array.isArray(parsedGaps) ? parsedGaps : [];

            var rawAnswers = this._pickField(body, ["answers"]);
            var answersArr = this._normalizeAnswers(rawAnswers);

            var rawCvPayload = this._pickField(body, ["cvPayload", "cv_payload"]);
            var cvPayloadStr = "{}";
            if (rawCvPayload !== undefined && rawCvPayload !== null) {
                cvPayloadStr = typeof rawCvPayload === "string"
                    ? rawCvPayload
                    : JSON.stringify(rawCvPayload);
            } else if (record.cv_payload) {
                cvPayloadStr = typeof record.cv_payload === "string"
                    ? record.cv_payload
                    : JSON.stringify(record.cv_payload);
            }

            var rawUsername = this._pickField(body, ["username"]);
            var rawReferenceFormat = this._pickField(body, ["referenceFormat", "reference_format"]);
            var rawModel = this._pickField(body, ["model"]);
            var rawModelScope = this._pickField(body, ["modelScope", "model_scope"]);
            var rawRole = this._pickField(body, ["role"]);
            var rawFitSummary = this._pickField(body, ["fitSummary", "fit_summary"]);
            var rawMatchScore = this._pickField(body, ["matchScore", "match_score"]);
            var rawCoverLetter = this._pickField(body, ["coverLetter", "cover_letter"]);
            var rawTailoredCvMarkdown = this._pickField(body, ["tailoredCvMarkdown", "tailored_cv_markdown"]);
            var rawGeneratedAt = this._pickField(body, ["generatedAt", "generated_at"]);

            var parsedMatchScore = null;
            if (rawMatchScore !== undefined && rawMatchScore !== null && String(rawMatchScore).trim() !== "") {
                var numericScore = Number(rawMatchScore);
                if (!isNaN(numericScore)) {
                    parsedMatchScore = numericScore;
                }
            }

            var resolvedRole = (rawRole !== undefined && rawRole !== null && String(rawRole).trim() !== "")
                ? String(rawRole).trim()
                : (record.role || "");

            record.update({
                status: "completed",
                username: (rawUsername !== undefined && rawUsername !== null && String(rawUsername).trim() !== "")
                    ? String(rawUsername).trim()
                    : (record.username || ""),
                reference_format: (rawReferenceFormat !== undefined && rawReferenceFormat !== null && String(rawReferenceFormat).trim() !== "")
                    ? String(rawReferenceFormat).trim()
                    : (record.reference_format || "pdf"),
                model: (rawModel !== undefined && rawModel !== null && String(rawModel).trim() !== "")
                    ? String(rawModel).trim()
                    : (record.model || ""),
                model_scope: (rawModelScope !== undefined && rawModelScope !== null && String(rawModelScope).trim() !== "")
                    ? String(rawModelScope).trim()
                    : (record.model_scope || ""),
                company: resolvedCompany,
                role: resolvedRole,
                fit_summary: (rawFitSummary !== undefined && rawFitSummary !== null) ? String(rawFitSummary) : "",
                match_score: parsedMatchScore,
                gaps: JSON.stringify(gapsArr),
                answers: JSON.stringify(answersArr),
                cover_letter: (rawCoverLetter !== undefined && rawCoverLetter !== null) ? String(rawCoverLetter) : "",
                linkedin_recruiter_note: outreachObj.linkedinRecruiterNote || "",
                hiring_manager_cold_email_subject: outreachObj.hiringManagerColdEmailSubject || "",
                outreach: JSON.stringify(outreachObj),
                cv_payload: cvPayloadStr,
                tailored_cv_markdown: (rawTailoredCvMarkdown !== undefined && rawTailoredCvMarkdown !== null)
                    ? String(rawTailoredCvMarkdown)
                    : "",
                cv_pdf_file_name: resolvedCvFileName,
                cv_pdf_file_id: cvDriveFile.id,
                cv_pdf_url: cvDriveFile.url,
                cover_letter_pdf_file_name: resolvedCoverLetterFileName,
                cover_letter_pdf_file_id: coverLetterDriveFile.id,
                cover_letter_pdf_url: coverLetterDriveFile.url,
                error_message: "",
                pdf_errors: JSON.stringify(uploadErrors),
                generated_at: (rawGeneratedAt !== undefined && rawGeneratedAt !== null && String(rawGeneratedAt).trim() !== "")
                    ? String(rawGeneratedAt).trim()
                    : new Date().toISOString()
            });

            var latestRecord = JobApplicationTailoredCv.find(record.id) || record;
            var completedNotifMeta = this._dispatchTailoredCvNotification(latestRecord, {
                status: "completed",
                company: resolvedCompany,
                role: resolvedRole,
                matchScore: parsedMatchScore,
                cvPdfUrl: cvDriveFile.url,
                coverLetterPdfUrl: coverLetterDriveFile.url,
                jobApplication: jobApplication
            });

            return {
                status: true,
                code: 200,
                message: "Webhook Tailored CV berhasil diproses.",
                data: {
                    ok: true,
                    requestId: requestId,
                    status: "completed",
                    cv_pdf_url: cvDriveFile.url,
                    cover_letter_pdf_url: coverLetterDriveFile.url,
                    tailored_cv: this._formatRecord(latestRecord),
                    notification: completedNotifMeta
                }
            };
        } finally {
            if (lock) {
                try {
                    lock.releaseLock();
                } catch (releaseErr) {}
            }
        }
    }

    _extractModelFromResponse(parsedResponse) {
        var result = {
            model: "",
            modelScope: ""
        };
        if (!parsedResponse || typeof parsedResponse !== "object") {
            return result;
        }

        var candidates = [
            parsedResponse,
            parsedResponse.data,
            parsedResponse.job,
            parsedResponse.result
        ];

        for (var i = 0; i < candidates.length; i++) {
            var candidate = candidates[i];
            if (!candidate || typeof candidate !== "object") {
                continue;
            }
            if (!result.model) {
                var rawModel = this._pickField(candidate, ["model", "defaultModel", "default_model"]);
                if (rawModel !== undefined && rawModel !== null && String(rawModel).trim() !== "") {
                    result.model = String(rawModel).trim();
                }
            }
            if (!result.modelScope) {
                var rawScope = this._pickField(candidate, ["modelScope", "model_scope", "scope"]);
                if (rawScope !== undefined && rawScope !== null && String(rawScope).trim() !== "") {
                    result.modelScope = String(rawScope).trim();
                }
            }
            if (result.model && result.modelScope) {
                break;
            }
        }

        return result;
    }

    _fetchDefaultModelFromCareerOps(apiUrl, apiToken) {
        var result = {
            model: "",
            modelScope: ""
        };
        if (!apiUrl || !apiToken) {
            return result;
        }

        var modelsUrl = String(apiUrl).replace(/\/tailored-cv\/?$/i, "/models");
        if (modelsUrl === String(apiUrl)) {
            return result;
        }

        try {
            var response = UrlFetchApp.fetch(modelsUrl, {
                method: "get",
                headers: {
                    Authorization: "Bearer " + apiToken
                },
                muteHttpExceptions: true
            });

            var statusCode = response.getResponseCode();
            if (statusCode < 200 || statusCode >= 300) {
                return result;
            }

            var parsed = JSON.parse(response.getContentText());
            var extracted = this._extractModelFromResponse(parsed);
            if (extracted.model) {
                return extracted;
            }

            var list = null;
            if (Array.isArray(parsed)) {
                list = parsed;
            } else if (parsed && Array.isArray(parsed.models)) {
                list = parsed.models;
            } else if (parsed && parsed.data && Array.isArray(parsed.data.models)) {
                list = parsed.data.models;
            } else if (parsed && Array.isArray(parsed.data)) {
                list = parsed.data;
            }

            if (list && list.length > 0) {
                var chosen = null;
                for (var i = 0; i < list.length; i++) {
                    var entry = list[i];
                    if (entry && typeof entry === "object" && (entry.isDefault === true || entry.default === true || entry.is_default === true)) {
                        chosen = entry;
                        break;
                    }
                }
                if (!chosen) {
                    chosen = list[0];
                }

                if (typeof chosen === "string" && chosen.trim() !== "") {
                    result.model = chosen.trim();
                } else if (chosen && typeof chosen === "object") {
                    var modelId = this._pickField(chosen, ["id", "model", "name", "slug"]);
                    if (modelId !== undefined && modelId !== null && String(modelId).trim() !== "") {
                        result.model = String(modelId).trim();
                    }
                    var scopeVal = this._pickField(chosen, ["modelScope", "model_scope", "scope"]);
                    if (scopeVal !== undefined && scopeVal !== null && String(scopeVal).trim() !== "") {
                        result.modelScope = String(scopeVal).trim();
                    }
                }
            }
        } catch (err) {}

        return result;
    }

    _findExistingTailoredCvNotification(record) {
        if (typeof Notification === "undefined" || !record) {
            return null;
        }

        var targetRequestId = record.request_id ? String(record.request_id).trim() : "";
        var targetTailoredCvId = (record.id !== undefined && record.id !== null) ? String(record.id).trim() : "";
        if (!targetRequestId && !targetTailoredCvId) {
            return null;
        }

        try {
            var rawNotifications = [];
            if (record.job_application_id !== undefined && record.job_application_id !== null && String(record.job_application_id).trim() !== "") {
                rawNotifications = Notification.where("job_application_id", record.job_application_id).get();
            } else {
                rawNotifications = Notification.where("type", "tailored_cv_completed").get();
            }

            var list = Array.isArray(rawNotifications)
                ? rawNotifications
                : (rawNotifications && Array.isArray(rawNotifications.data) ? rawNotifications.data : []);

            for (var i = 0; i < list.length; i++) {
                var item = list[i];
                if (!item || typeof item !== "object") {
                    continue;
                }
                var itemType = item.type ? String(item.type).trim() : "";
                if (itemType !== "tailored_cv_completed" && itemType !== "tailored_cv_failed") {
                    continue;
                }

                var payload = this._parseJsonSafe(item.data_payload, {});
                var payloadRequestId = payload.request_id ? String(payload.request_id).trim() : "";
                var payloadTailoredCvId = (payload.tailored_cv_id !== undefined && payload.tailored_cv_id !== null)
                    ? String(payload.tailored_cv_id).trim()
                    : "";

                if (targetRequestId && payloadRequestId && payloadRequestId === targetRequestId) {
                    return item;
                }
                if (targetTailoredCvId && payloadTailoredCvId && payloadTailoredCvId === targetTailoredCvId) {
                    return item;
                }
            }
        } catch (err) {
            return null;
        }

        return null;
    }

    _dispatchTailoredCvNotification(record, options) {
        try {
            var existingNotif = this._findExistingTailoredCvNotification(record);
            if (existingNotif) {
                return {
                    status: true,
                    skipped: true,
                    notification_id: existingNotif.id || null,
                    message: "Notification already created for this tailored CV request."
                };
            }

            var opts = options || {};
            var isFailed = String(opts.status || (record && record.status) || "").trim().toLowerCase() === "failed";
            var jobApplication = opts.jobApplication || null;

            if (!jobApplication && record && record.job_application_id) {
                jobApplication = JobApplication.with(["company"]).find(Number(record.job_application_id));
            }

            var companyName = (opts.company !== undefined && opts.company !== null && String(opts.company).trim() !== "")
                ? String(opts.company).trim()
                : (record && record.company ? String(record.company).trim() : "");
            if (!companyName && jobApplication) {
                companyName = this._resolveCompanyName(jobApplication);
            }

            var jobIdentity = (jobApplication && jobApplication.job_identity)
                ? String(jobApplication.job_identity).trim()
                : "";
            var position = (opts.role !== undefined && opts.role !== null && String(opts.role).trim() !== "")
                ? String(opts.role).trim()
                : ((record && record.role)
                    ? String(record.role).trim()
                    : ((jobApplication && jobApplication.position) ? String(jobApplication.position).trim() : ""));

            var fallbackId = (record && record.job_application_id)
                ? ("#" + record.job_application_id)
                : ((record && record.request_id) ? String(record.request_id) : "");
            var targetLabel = position || jobIdentity || fallbackId;
            var companySuffix = companyName ? (" di " + companyName) : "";
            var identitySuffix = jobIdentity ? (" (" + jobIdentity + ")") : "";
            var subjectLabel = companyName || jobIdentity || ((record && record.job_application_id) ? ("Job #" + record.job_application_id) : (record && record.request_id ? String(record.request_id) : "Tailored CV"));

            var notifType = isFailed ? "tailored_cv_failed" : "tailored_cv_completed";
            var title = "";
            var body = "";

            if (isFailed) {
                var errDetail = (opts.errorMessage !== undefined && opts.errorMessage !== null && String(opts.errorMessage).trim() !== "")
                    ? String(opts.errorMessage).trim()
                    : ((record && record.error_message) ? String(record.error_message).trim() : "");
                title = "Tailored CV Gagal: " + subjectLabel;
                body = "Proses Tailored CV untuk " + targetLabel + companySuffix + identitySuffix +
                    " gagal diproses" + (errDetail ? (": " + errDetail) : ".");
            } else {
                var scoreVal = (opts.matchScore !== undefined && opts.matchScore !== null && String(opts.matchScore).trim() !== "")
                    ? Number(opts.matchScore)
                    : ((record && record.match_score !== undefined && record.match_score !== null && String(record.match_score).trim() !== "")
                        ? Number(record.match_score)
                        : null);
                var scoreSuffix = (scoreVal !== null && !isNaN(scoreVal))
                    ? (" (Match Score: " + scoreVal + "/5)")
                    : "";
                title = "Tailored CV Selesai: " + subjectLabel;
                body = "Tailored CV untuk " + targetLabel + companySuffix + identitySuffix +
                    " telah selesai dibuat" + scoreSuffix + ".";
            }

            var jobAppIdValue = (record && record.job_application_id !== undefined && record.job_application_id !== null)
                ? record.job_application_id
                : "";
            var dataPayload = {
                route: "/job-application/detail",
                job_identity: jobIdentity,
                job_application_id: jobAppIdValue,
                tailored_cv_id: (record && record.id !== undefined) ? record.id : "",
                request_id: (record && record.request_id) ? String(record.request_id) : "",
                status: isFailed ? "failed" : "completed"
            };

            if (isFailed) {
                if (opts.errorMessage) {
                    dataPayload.error_message = String(opts.errorMessage);
                }
            } else {
                if (opts.matchScore !== undefined && opts.matchScore !== null && !isNaN(Number(opts.matchScore))) {
                    dataPayload.match_score = Number(opts.matchScore);
                }
                if (opts.cvPdfUrl) {
                    dataPayload.cv_pdf_url = String(opts.cvPdfUrl);
                }
                if (opts.coverLetterPdfUrl) {
                    dataPayload.cover_letter_pdf_url = String(opts.coverLetterPdfUrl);
                }
            }

            var notifRes = Notification.create({
                job_application_id: jobAppIdValue,
                type: notifType,
                title: title,
                body: body,
                data_payload: dataPayload,
                is_read: 0,
                read_at: "",
                delivery_status: "pending",
                retry_count: 0,
                last_error: "",
                sent_at: ""
            });

            if (!notifRes || !notifRes.status || !notifRes.data || !notifRes.data.id) {
                return {
                    status: false,
                    message: notifRes ? notifRes.message : "Failed to create notification record."
                };
            }

            var dispatchRes = QueueDispatcherService.dispatch(
                "SendFcmNotificationJob",
                { notification_id: notifRes.data.id },
                { queue: "notifications" }
            );

            if (!dispatchRes || !dispatchRes.status) {
                return {
                    status: false,
                    notification_id: notifRes.data.id,
                    message: dispatchRes ? dispatchRes.message : "Failed to dispatch FCM notification job."
                };
            }

            var workerRes = null;
            if (typeof QueueWorkerService !== "undefined" && typeof QueueWorkerService.work === "function") {
                try {
                    workerRes = QueueWorkerService.work({ queue: "notifications", batchSize: 1 });
                } catch (workerErr) {
                    workerRes = {
                        status: false,
                        message: workerErr && workerErr.message ? workerErr.message : String(workerErr)
                    };
                }
            }

            return {
                status: true,
                notification_id: notifRes.data.id,
                job_id: dispatchRes.job ? dispatchRes.job.id : null,
                worker: workerRes
            };
        } catch (err) {
            return {
                status: false,
                message: err && err.message ? err.message : String(err)
            };
        }
    }

    _extractWebhookPayload(request) {
        var allData = (request && typeof request.all === "function") ? request.all() : {};
        var query = (request && request.query && typeof request.query === "object") ? request.query : {};
        var params = (request && request.params && typeof request.params === "object") ? request.params : {};
        var rawEvent = (request && request.e && typeof request.e === "object")
            ? request.e
            : ((request && request.raw && typeof request.raw === "object") ? request.raw : null);
        var eventParams = (rawEvent && rawEvent.parameter && typeof rawEvent.parameter === "object") ? rawEvent.parameter : {};

        var rawBodyCandidates = [];
        if (rawEvent && rawEvent.postData) {
            if (typeof rawEvent.postData.getDataAsString === "function") {
                try {
                    rawBodyCandidates.push(rawEvent.postData.getDataAsString());
                } catch (e) {}
            }
            if (rawEvent.postData.contents !== undefined) {
                rawBodyCandidates.push(rawEvent.postData.contents);
            }
        }
        if (request) {
            if (request.rawBody !== undefined) {
                rawBodyCandidates.push(request.rawBody);
            }
            if (request.content !== undefined) {
                rawBodyCandidates.push(request.content);
            }
            if (request.payload !== undefined) {
                rawBodyCandidates.push(request.payload);
            }
            if (typeof request.body === "function") {
                rawBodyCandidates.push(request.body());
            } else if (request.body !== undefined) {
                rawBodyCandidates.push(request.body);
            }
        }

        var mergedPayload = {};
        this._mergeObjectInto(mergedPayload, allData);
        this._mergeObjectInto(mergedPayload, query);
        this._mergeObjectInto(mergedPayload, params);
        this._mergeObjectInto(mergedPayload, eventParams);

        for (var i = 0; i < rawBodyCandidates.length; i++) {
            var parsedCandidate = this._parseJsonObject(rawBodyCandidates[i]);
            if (parsedCandidate) {
                this._mergeObjectInto(mergedPayload, parsedCandidate);
            }
        }

        if (mergedPayload.requestId === undefined && mergedPayload.request_id === undefined) {
            var nestedData = this._parseJsonObject(mergedPayload.data);
            if (nestedData && (nestedData.requestId !== undefined || nestedData.request_id !== undefined)) {
                this._mergeObjectInto(mergedPayload, nestedData);
            }
            var nestedPayload = this._parseJsonObject(mergedPayload.payload);
            if (nestedPayload && (nestedPayload.requestId !== undefined || nestedPayload.request_id !== undefined)) {
                this._mergeObjectInto(mergedPayload, nestedPayload);
            }
        }

        var embeddedQueryToken = "";
        var rawPathValue = String(allData.path || query.path || params.path || eventParams.path || "");
        var embeddedMatch = rawPathValue.match(/[?&](?:callbackToken|callback_token)=([^&]+)/i);
        if (embeddedMatch && embeddedMatch[1]) {
            try {
                embeddedQueryToken = decodeURIComponent(embeddedMatch[1]);
            } catch (e) {
                embeddedQueryToken = embeddedMatch[1];
            }
        }

        var inputToken = (request && typeof request.input === "function")
            ? (request.input("callbackToken") || request.input("callback_token") || "")
            : "";

        var rawToken = this._pickField(query, ["callbackToken", "callback_token"]);
        if (rawToken === undefined) {
            rawToken = this._pickField(params, ["callbackToken", "callback_token"]);
        }
        if (rawToken === undefined) {
            rawToken = this._pickField(eventParams, ["callbackToken", "callback_token"]);
        }
        if (rawToken === undefined && embeddedQueryToken) {
            rawToken = embeddedQueryToken;
        }
        if (rawToken === undefined) {
            rawToken = this._pickField(mergedPayload, ["callbackToken", "callback_token"]);
        }
        if (rawToken === undefined && inputToken) {
            rawToken = inputToken;
        }

        var callbackToken = (rawToken !== undefined && rawToken !== null) ? String(rawToken).trim() : "";

        return {
            payload: mergedPayload,
            callbackToken: callbackToken
        };
    }

    _parseJsonObject(value) {
        var current = value;
        for (var depth = 0; depth < 2; depth++) {
            if (!current) {
                return null;
            }
            if (typeof current === "object" && !Array.isArray(current)) {
                return current;
            }
            if (typeof current === "string") {
                var trimmed = current.trim().replace(/^\uFEFF/, "");
                if (!trimmed) {
                    return null;
                }
                try {
                    current = JSON.parse(trimmed);
                } catch (e) {
                    return null;
                }
            } else {
                return null;
            }
        }
        return (current && typeof current === "object" && !Array.isArray(current)) ? current : null;
    }

    _mergeObjectInto(target, source) {
        if (!source || typeof source !== "object" || Array.isArray(source)) {
            return;
        }
        var keys = Object.keys(source);
        for (var i = 0; i < keys.length; i++) {
            var key = keys[i];
            if (source[key] !== undefined) {
                target[key] = source[key];
            }
        }
    }

    _pickField(obj, keys) {
        if (!obj || typeof obj !== "object") {
            return undefined;
        }
        for (var i = 0; i < keys.length; i++) {
            var key = keys[i];
            if (Object.prototype.hasOwnProperty.call(obj, key) && obj[key] !== undefined && obj[key] !== null) {
                return obj[key];
            }
        }
        return undefined;
    }

    _buildApplicationPrompts(jobApplication) {
        var headerLines = [];
        var companyName = this._resolveCompanyName(jobApplication);

        if (jobApplication.position) {
            headerLines.push("Position: " + String(jobApplication.position).trim());
        }
        if (companyName) {
            headerLines.push("Company: " + companyName);
        }
        if (jobApplication.job_type) {
            headerLines.push("Job Type: " + String(jobApplication.job_type).trim());
        }
        if (jobApplication.location) {
            headerLines.push("Location: " + String(jobApplication.location).trim());
        }

        var sections = this._loadApplicationSections(jobApplication);
        var jobDescriptionBlocks = [];
        var formQuestionBlocks = [];

        if (headerLines.length > 0) {
            jobDescriptionBlocks.push(headerLines.join("\n"));
        }

        for (var i = 0; i < sections.length; i++) {
            var section = sections[i];
            var rawTitle = section.title ? String(section.title).trim() : "";
            var isTitleVisible = this._isVisibilityEnabled(section.visibility);
            var isQuestionSection = this._isQuestionTitle(rawTitle);

            var items = this._loadSectionItems(section);
            var itemLines = [];

            for (var j = 0; j < items.length; j++) {
                var item = items[j];
                var line = this._formatSectionItemLine(item);
                if (line) {
                    itemLines.push(line);
                }
            }

            if (itemLines.length === 0 && (!isTitleVisible || !rawTitle)) {
                continue;
            }

            var blockLines = [];
            if (isTitleVisible && rawTitle) {
                blockLines.push(rawTitle);
            }
            for (var k = 0; k < itemLines.length; k++) {
                blockLines.push(itemLines[k]);
            }

            var blockText = blockLines.join("\n").trim();
            if (!blockText) {
                continue;
            }

            if (isQuestionSection) {
                formQuestionBlocks.push(blockText);
            } else {
                jobDescriptionBlocks.push(blockText);
            }
        }

        return {
            jobDescription: jobDescriptionBlocks.join("\n\n").trim(),
            formQuestions: formQuestionBlocks.join("\n\n").trim()
        };
    }

    _loadApplicationSections(jobApplication) {
        var sections = [];

        if (Array.isArray(jobApplication.job_application_sections)) {
            sections = jobApplication.job_application_sections.slice();
        } else if (Array.isArray(jobApplication.sections)) {
            sections = jobApplication.sections.slice();
        } else if (typeof JobApplicationSection !== "undefined") {
            var rawSections = JobApplicationSection.where("job_application_id", Number(jobApplication.id)).get();
            sections = Array.isArray(rawSections)
                ? rawSections.slice()
                : (rawSections && Array.isArray(rawSections.data) ? rawSections.data.slice() : []);
        }

        sections.sort(function (a, b) {
            var orderA = (a.sort_order !== undefined && a.sort_order !== null) ? Number(a.sort_order) : Number(a.id || 0);
            var orderB = (b.sort_order !== undefined && b.sort_order !== null) ? Number(b.sort_order) : Number(b.id || 0);
            return orderA - orderB;
        });

        return sections;
    }

    _loadSectionItems(section) {
        var items = [];

        if (Array.isArray(section.job_application_section_items)) {
            items = section.job_application_section_items.slice();
        } else if (Array.isArray(section.items)) {
            items = section.items.slice();
        } else if (typeof JobApplicationSectionItem !== "undefined") {
            var rawItems = JobApplicationSectionItem.where("job_application_section_id", Number(section.id)).get();
            items = Array.isArray(rawItems)
                ? rawItems.slice()
                : (rawItems && Array.isArray(rawItems.data) ? rawItems.data.slice() : []);
        }

        items.sort(function (a, b) {
            var orderA = (a.sort_order !== undefined && a.sort_order !== null) ? Number(a.sort_order) : Number(a.id || 0);
            var orderB = (b.sort_order !== undefined && b.sort_order !== null) ? Number(b.sort_order) : Number(b.id || 0);
            return orderA - orderB;
        });

        return items;
    }

    _formatSectionItemLine(item) {
        var content = (item.content !== undefined && item.content !== null) ? String(item.content).trim() : "";
        var rawTitle = (item.title !== undefined && item.title !== null) ? String(item.title).trim() : "";
        var showTitle = (item.visibility === undefined || item.visibility === null)
            ? true
            : this._isVisibilityEnabled(item.visibility);

        if (showTitle && rawTitle && content) {
            return "- " + rawTitle + ": " + content;
        }
        if (content) {
            return "- " + content;
        }
        if (showTitle && rawTitle) {
            return "- " + rawTitle;
        }
        return "";
    }

    _isVisibilityEnabled(value) {
        if (value === false || value === 0 || value === "0" || value === "false") {
            return false;
        }
        return true;
    }

    _isQuestionTitle(title) {
        if (!title) {
            return false;
        }

        var normalized = String(title)
            .toLowerCase()
            .replace(/[:?.!]+$/g, "")
            .replace(/\s+/g, " ")
            .trim();

        var exactMatches = [
            "pertanyaan",
            "pertanyaan tambahan",
            "pertanyaan formulir",
            "pertanyaan lamaran",
            "pertanyaan seleksi",
            "pertanyaan screening",
            "pertanyaan wawancara",
            "daftar pertanyaan",
            "form pertanyaan",
            "kuesioner",
            "question",
            "questions",
            "form question",
            "form questions",
            "application question",
            "application questions",
            "additional question",
            "additional questions",
            "screening question",
            "screening questions",
            "interview question",
            "interview questions",
            "questionnaire",
            "q&a"
        ];

        if (exactMatches.indexOf(normalized) !== -1) {
            return true;
        }

        return /\b(pertanyaan|question|questions|questionnaire|kuesioner)\b/.test(normalized);
    }

    _resolveCompanyName(jobApplication) {
        var companyName = "";
        if (jobApplication && jobApplication.company && typeof jobApplication.company === "object" && jobApplication.company.name) {
            companyName = String(jobApplication.company.name).trim();
        } else if (jobApplication && jobApplication.company_id) {
            var company = Company.find(jobApplication.company_id);
            if (company && company.name) {
                companyName = String(company.name).trim();
            }
        }
        return companyName;
    }

    _sanitizeFileSegment(value) {
        return String(value || "")
            .trim()
            .replace(/[^a-zA-Z0-9]+/g, "_")
            .replace(/^_+|_+$/g, "");
    }

    _extractDriveFileId(urlOrId) {
        var clean = String(urlOrId || "").trim();
        if (!clean) {
            return "";
        }

        var filePathMatch = clean.match(/\/file\/d\/([a-zA-Z0-9_-]+)/);
        if (filePathMatch && filePathMatch[1]) {
            return filePathMatch[1];
        }

        var genericDMatch = clean.match(/\/d\/([a-zA-Z0-9_-]+)/);
        if (genericDMatch && genericDMatch[1]) {
            return genericDMatch[1];
        }

        var idParamMatch = clean.match(/[?&]id=([a-zA-Z0-9_-]+)/);
        if (idParamMatch && idParamMatch[1]) {
            return idParamMatch[1];
        }

        if (/^[a-zA-Z0-9_-]{15,}$/.test(clean)) {
            return clean;
        }

        return "";
    }

    _resolveCallbackUrl(callbackToken) {
        var resolvedUrl = "";
        var explicitWebhookUrl = CONFIG.getOptional("WEBHOOK_TAILORED_CV_URL", "");
        if (explicitWebhookUrl) {
            resolvedUrl = explicitWebhookUrl;
        } else {
            var apiPrefix = CONFIG.API_PREFIX;
            var webhookPath = apiPrefix ? (apiPrefix + "/webhook/tailored-cv") : "webhook/tailored-cv";

            var appBaseUrl = CONFIG.getOptional("APP_BASE_URL", "");
            if (appBaseUrl) {
                resolvedUrl = String(appBaseUrl).replace(/\/+$/, "") + "/" + webhookPath;
            } else {
                try {
                    var baseUrl = CONFIG.BASE_URL;
                    if (baseUrl) {
                        if (baseUrl.indexOf("/exec") !== -1) {
                            resolvedUrl = baseUrl + "?path=" + webhookPath;
                        } else {
                            resolvedUrl = String(baseUrl).replace(/\/+$/, "") + "/" + webhookPath;
                        }
                    }
                } catch (err) {}

                if (!resolvedUrl) {
                    try {
                        var serviceUrl = ScriptApp.getService().getUrl();
                        if (serviceUrl) {
                            resolvedUrl = serviceUrl + "?path=" + webhookPath;
                        }
                    } catch (err) {
                        return "";
                    }
                }
            }
        }

        if (!resolvedUrl) {
            return "";
        }

        if (callbackToken && !/[?&](?:callbackToken|callback_token)=/i.test(resolvedUrl)) {
            var separator = resolvedUrl.indexOf("?") === -1 ? "?" : "&";
            resolvedUrl += separator + "callbackToken=" + encodeURIComponent(callbackToken);
        }

        return resolvedUrl;
    }

    _getOrCreateTailoredCvFolder() {
        var rootFolderId = CONFIG.get("DRIVE_FOLDER_ID");
        var parentFolder = DriveApp.getFolderById(rootFolderId);
        var existingFolders = parentFolder.getFoldersByName("TAILORED_CV");

        if (existingFolders.hasNext()) {
            return existingFolders.next();
        }

        return parentFolder.createFolder("TAILORED_CV");
    }

    _saveBase64PdfToDrive(folder, base64Data, fileName) {
        var cleanBase64 = String(base64Data)
            .replace(/^data:application\/pdf(?:;[^;,]+)*;base64,/i, "")
            .replace(/\s+/g, "")
            .trim();
        var decodedBytes = Utilities.base64Decode(cleanBase64);
        var blob = Utilities.newBlob(decodedBytes, "application/pdf", fileName);
        var file = folder.createFile(blob);

        try {
            file.setSharing(DriveApp.Access.ANYONE_WITH_LINK, DriveApp.Permission.VIEW);
        } catch (shareErr) {}

        return {
            id: file.getId(),
            url: file.getUrl()
        };
    }

    _constantTimeEquals(a, b) {
        var strA = String(a || "");
        var strB = String(b || "");
        if (strA.length !== strB.length) {
            return false;
        }

        var mismatch = 0;
        for (var i = 0; i < strA.length; i++) {
            mismatch |= strA.charCodeAt(i) ^ strB.charCodeAt(i);
        }
        return mismatch === 0;
    }

    _parseJsonSafe(value, fallback) {
        if (value === undefined || value === null || value === "") {
            return fallback;
        }
        if (typeof value === "object") {
            return value;
        }
        var current = value;
        for (var depth = 0; depth < 2; depth++) {
            if (typeof current === "object" && current !== null) {
                return current;
            }
            if (typeof current === "string") {
                var trimmed = current.trim().replace(/^\uFEFF/, "");
                if (!trimmed) {
                    return fallback;
                }
                try {
                    current = JSON.parse(trimmed);
                } catch (err) {
                    return fallback;
                }
            } else {
                return fallback;
            }
        }
        return (typeof current === "object" && current !== null) ? current : fallback;
    }

    _normalizeOutreach(rawOutreach, item) {
        var parsed = this._parseJsonSafe(rawOutreach, {});
        if (!parsed || typeof parsed !== "object" || Array.isArray(parsed)) {
            parsed = {};
        }
        var fallbackItem = item && typeof item === "object" ? item : {};
        var result = {};

        var keys = Object.keys(parsed);
        for (var i = 0; i < keys.length; i++) {
            var key = keys[i];
            if (parsed[key] !== undefined && parsed[key] !== null) {
                result[key] = String(parsed[key]);
            }
        }

        if (!result.linkedinRecruiterNote && fallbackItem.linkedin_recruiter_note) {
            result.linkedinRecruiterNote = String(fallbackItem.linkedin_recruiter_note);
        } else if (result.linkedinRecruiterNote === undefined) {
            result.linkedinRecruiterNote = "";
        }

        if (!result.hiringManagerColdEmailSubject && fallbackItem.hiring_manager_cold_email_subject) {
            result.hiringManagerColdEmailSubject = String(fallbackItem.hiring_manager_cold_email_subject);
        } else if (result.hiringManagerColdEmailSubject === undefined) {
            result.hiringManagerColdEmailSubject = "";
        }

        return result;
    }

    _normalizeAnswers(rawAnswers) {
        var list = this._parseJsonSafe(rawAnswers, []);
        if (!Array.isArray(list)) {
            return [];
        }
        var normalized = [];
        for (var i = 0; i < list.length; i++) {
            var entry = list[i];
            if (!entry || typeof entry !== "object") {
                continue;
            }
            normalized.push({
                question: entry.question !== undefined && entry.question !== null ? String(entry.question) : "",
                answer: entry.answer !== undefined && entry.answer !== null ? String(entry.answer) : "",
                needsConfirmation: Boolean(entry.needsConfirmation)
            });
        }
        return normalized;
    }

    _formatRecord(item) {
        return {
            id: item.id,
            job_application_id: item.job_application_id,
            request_id: item.request_id,
            username: item.username || "",
            status: item.status,
            reference_format: item.reference_format,
            model: item.model,
            model_scope: item.model_scope,
            company: item.company,
            role: item.role,
            fit_summary: item.fit_summary,
            match_score: item.match_score,
            gaps: this._parseJsonSafe(item.gaps, []),
            answers: this._normalizeAnswers(item.answers),
            cover_letter: item.cover_letter,
            outreach: this._normalizeOutreach(item.outreach, item),
            cv_payload: this._parseJsonSafe(item.cv_payload, {}),
            tailored_cv_markdown: item.tailored_cv_markdown,
            cv_pdf_file_name: item.cv_pdf_file_name,
            cv_pdf_file_id: item.cv_pdf_file_id,
            cv_pdf_url: item.cv_pdf_url,
            cover_letter_pdf_file_name: item.cover_letter_pdf_file_name,
            cover_letter_pdf_file_id: item.cover_letter_pdf_file_id,
            cover_letter_pdf_url: item.cover_letter_pdf_url,
            error_message: item.error_message,
            pdf_errors: this._parseJsonSafe(item.pdf_errors, []),
            generated_at: item.generated_at,
            created_at: item.created_at,
            updated_at: item.updated_at
        };
    }
}
