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

        var rawModule = this._pickField(reqQuery, ["module"]);
        if (rawModule === undefined) {
            rawModule = this._pickField(reqAll, ["module"]);
        }
        if (rawModule !== undefined && rawModule !== null && String(rawModule).trim() !== "") {
            query = query.where("module", String(rawModule).trim());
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

    applicationKit(request, id) {
        return this._handleGeneration(request, id, {
            module: "application_kit",
            endpointPath: "/v2/application-kit",
            forceAsync: true,
            validateModules: true
        });
    }

    tailoredCv(request, id) {
        return this._handleGeneration(request, id, {
            module: "tailored_cv",
            endpointPath: "/v2/tailored-cv",
            forceAsync: false,
            validateModules: false
        });
    }

    coverLetter(request, id) {
        return this._handleGeneration(request, id, {
            module: "cover_letter",
            endpointPath: "/v1/cover-letter",
            forceAsync: false,
            validateModules: false
        });
    }

    show(request, id) {
        var item = JobApplicationTailoredCv.find(id);
        if (!item) {
            return failResponse("Tailored CV record not found.", 404);
        }

        return { status: true, code: 200, data: this._formatRecord(item) };
    }

    destroy(request, id) {
        var item = JobApplicationTailoredCv.find(id);
        if (!item) {
            return failResponse("Tailored CV record not found.", 404);
        }

        return item.delete();
    }

    restore(request, id) {
        var tailoredCv = JobApplicationTailoredCv.onlyTrashed().find(id);
        if (!tailoredCv) {
            return failResponse("Trashed tailored CV record not found.", 404);
        }

        return JobApplicationTailoredCv.restore(tailoredCv.id);
    }

    forceDelete(request, id) {
        var tailoredCv = JobApplicationTailoredCv.withTrashed().find(id);
        if (!id || !tailoredCv) {
            return failResponse("Tailored CV record not found.", 404);
        }

        return JobApplicationTailoredCv.forceDelete(tailoredCv.id);
    }

    webhook(request) {
        var expectedToken = CONFIG.getOptional("CAREER_OPS_CALLBACK_TOKEN", "");
        var extracted = this._extractWebhookPayload(request);
        var body = extracted.payload;
        var incomingToken = extracted.callbackToken;

        if (!expectedToken) {
            return failResponse("Callback service is not configured yet.", 500);
        }

        if (!this._constantTimeEquals(incomingToken, expectedToken)) {
            return failResponse("Unauthorized callback request.", 401);
        }

        var rawEvent = this._pickField(body, ["event"]);
        var eventName = rawEvent !== undefined && rawEvent !== null ? String(rawEvent).trim().toLowerCase() : "";
        if (eventName === "job_discovered" || eventName === "scheduled_scan.job_matched" || eventName === "scheduled_scan.jobs_matched") {
            var forceSync = body && (body.sync === true || String(body.sync || "").toLowerCase() === "true");
            if (!forceSync && typeof QueueDispatcherService !== "undefined" && QueueDispatcherService && typeof QueueDispatcherService.dispatch === "function") {
                var queued = QueueDispatcherService.dispatch(
                    "ProcessCareerOpsWebhookJob",
                    { event: eventName, body: body },
                    { queue: "webhooks", maxAttempts: 3 }
                );
                if (queued && queued.status && queued.job) {
                    return {
                        status: true,
                        code: 202,
                        message: "Update received and queued for processing.",
                        data: {
                            ok: true,
                            queued: true,
                            job_id: queued.job.id,
                            queue: "webhooks",
                            event: eventName
                        }
                    };
                }
            }
            if (eventName === "job_discovered") {
                return this._handleJobDiscovered(body);
            }
            if (eventName === "scheduled_scan.job_matched") {
                var singleJob = body && body.job && typeof body.job === "object" ? body.job : body;
                var singlePayload = {};
                var sKeys = Object.keys(singleJob || {});
                for (var si = 0; si < sKeys.length; si++) {
                    singlePayload[sKeys[si]] = singleJob[sKeys[si]];
                }
                if (!singlePayload.portalKey && !singlePayload.portal_key) {
                    singlePayload.portalKey = String(this._pickField(body, ["portalKey", "portal_key", "jobId"]) || "career-ops").trim();
                }
                return this._handleJobDiscovered(singlePayload);
            }
            return this._handleScheduledScanJobsMatched(body);
        }
        if (eventName === "scheduled_scan.completed") {
            return this._handleScheduledScanCompleted(body);
        }
        if (eventName === "automation_error" || eventName === "portal_health_alert") {
            return this._handleAutomationError(eventName, body);
        }

        var rawRequestId = this._pickField(body, ["requestId", "request_id"]);
        var requestId = rawRequestId !== undefined && rawRequestId !== null ? String(rawRequestId).trim() : "";
        if (!requestId) {
            return failResponse("Missing request reference in callback.", 400);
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
                return failResponse("No matching document request was found.", 404);
            }

            var currentStatus = record.status ? String(record.status).trim().toLowerCase() : "";
            if (currentStatus === "completed" || currentStatus === "failed") {
                return {
                    status: true,
                    code: 200,
                    message: "This update has already been processed.",
                    data: {
                        ok: true,
                        duplicate: true,
                        requestId: requestId,
                        module: record.module || "",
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
            var resolvedModule = this._resolveModuleName(this._pickField(body, ["module"]), record.module);

            if (status === "processing" || status === "queued" || /\.processing$/.test(event) || /\.queued$/.test(event)) {
                return {
                    status: true,
                    code: 200,
                    message: "Webhook intermediate status acknowledged.",
                    data: {
                        ok: true,
                        requestId: requestId,
                        module: resolvedModule,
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

            if (status === "failed" || /\.failed$/.test(event)) {
                var rawError = this._pickField(body, ["error", "errorMessage", "error_message"]);
                var resolvedErrorMessage = rawError !== undefined && rawError !== null && String(rawError).trim() !== ""
                    ? String(rawError)
                    : ("Proses " + this._getModuleLabel(resolvedModule) + " gagal pada worker");

                record.update({
                    status: "failed",
                    error_message: resolvedErrorMessage
                });

                var failedUpdated = JobApplicationTailoredCv.find(record.id) || record;
                var failedNotifMeta = this._dispatchTailoredCvNotification(failedUpdated, {
                    status: "failed",
                    module: resolvedModule,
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
                        module: resolvedModule,
                        status: "failed",
                        tailored_cv: this._formatRecord(failedUpdated),
                        notification: failedNotifMeta
                    }
                };
            }

            var applied = this._applyResultAndUploadPdf(record, jobApplication, body, resolvedModule);
            var latestRecord = JobApplicationTailoredCv.find(record.id) || record;
            var completedNotifMeta = this._dispatchTailoredCvNotification(latestRecord, {
                status: "completed",
                module: resolvedModule,
                company: applied.company,
                role: applied.role,
                matchScore: applied.matchScore,
                cvPdfUrl: applied.cvPdfUrl,
                coverLetterPdfUrl: applied.coverLetterPdfUrl,
                jobApplication: applied.jobApplication
            });

            return {
                status: true,
                code: 200,
                message: "Update processed successfully.",
                data: {
                    ok: true,
                    requestId: requestId,
                    module: resolvedModule,
                    status: "completed",
                    cv_pdf_url: applied.cvPdfUrl,
                    cover_letter_pdf_url: applied.coverLetterPdfUrl,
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

    _handleGeneration(request, routeId, options) {
        var opts = options || {};
        var moduleName = opts.module;
        var endpointPath = opts.endpointPath;
        var forceAsync = Boolean(opts.forceAsync);
        var data = (request && typeof request.all === "function") ? request.all() : {};

        var jobApplicationId = Number(routeId);
        if (!routeId || isNaN(jobApplicationId)) {
            return failResponse("Invalid job application selection.", 422);
        }

        var rawLanguage = this._pickField(data, ["language"]);
        if (rawLanguage === undefined || rawLanguage === null || String(rawLanguage).trim() === "") {
            return failResponse("Please select a language.", 422);
        }
        var language = String(rawLanguage).trim();

        var rawGeneratePdf = this._pickField(data, ["generatePdf", "generate_pdf"]);
        if (rawGeneratePdf === undefined || rawGeneratePdf === null || String(rawGeneratePdf).trim() === "") {
            return failResponse("Please choose whether to generate a PDF.", 422);
        }
        var generatePdf = this._parseBooleanStrict(rawGeneratePdf);
        if (generatePdf === null) {
            return failResponse("Invalid PDF generation option.", 422);
        }

        var isAsync = true;
        if (!forceAsync) {
            var rawAsync = this._pickField(data, ["is_async", "async"]);
            if (rawAsync !== undefined && rawAsync !== null && String(rawAsync).trim() !== "") {
                var parsedAsync = this._parseBooleanStrict(rawAsync);
                if (parsedAsync === null) {
                    return failResponse("Invalid processing mode option.", 422);
                }
                isAsync = parsedAsync;
            }
        }

        var requestedModules = null;
        if (opts.validateModules) {
            var rawModules = this._pickField(data, ["modules"]);
            if (rawModules !== undefined && rawModules !== null) {
                var parsedModules = this._parseJsonSafe(rawModules, rawModules);
                if (!Array.isArray(parsedModules) || parsedModules.length === 0) {
                    return failResponse("Please select at least one document to generate (Tailored CV or Cover Letter).", 422);
                }
                var allowedModules = ["tailoredCv", "coverLetter"];
                var cleanedModules = [];
                for (var m = 0; m < parsedModules.length; m++) {
                    var modName = String(parsedModules[m] || "").trim();
                    if (allowedModules.indexOf(modName) === -1) {
                        return failResponse("Unsupported document type selected. Choose Tailored CV or Cover Letter.", 422);
                    }
                    if (cleanedModules.indexOf(modName) === -1) {
                        cleanedModules.push(modName);
                    }
                }
                requestedModules = cleanedModules;
            }
        }

        var cfg;
        try {
            cfg = this._resolveCareerOpsConfig(endpointPath, isAsync);
        } catch (cfgErr) {
            return failResponse(cfgErr && cfgErr.message ? cfgErr.message : String(cfgErr), 500);
        }

        var context = this._prepareApplicationContext(jobApplicationId);
        if (!context.ok) {
            return failResponse(context.message, context.code || 422);
        }

        var jobApplication = context.jobApplication;
        var requestedModel = this._pickField(data, ["model"]);
        var cleanRequestedModel = (requestedModel !== undefined && requestedModel !== null) ? String(requestedModel).trim() : "";
        var configuredDefaultModel = CONFIG.getOptional("CAREER_OPS_DEFAULT_MODEL", "") || CONFIG.getOptional("CAREER_OPS_MODEL", "");
        var initialModel = cleanRequestedModel || configuredDefaultModel;

        var rawFormat = this._pickField(data, ["format"]);
        var format = (rawFormat !== undefined && rawFormat !== null && String(rawFormat).trim() !== "")
            ? String(rawFormat).trim().toLowerCase()
            : "";

        var rawTemplate = this._pickField(data, ["template", "coverTemplate", "cover_template", "cvTemplate", "cv_template"]);
        var template = (rawTemplate !== undefined && rawTemplate !== null && String(rawTemplate).trim() !== "")
            ? String(rawTemplate).trim()
            : "";

        var rawTone = this._pickField(data, ["tone"]);
        var tone = (rawTone !== undefined && rawTone !== null && String(rawTone).trim() !== "")
            ? String(rawTone).trim()
            : "";

        var rawAiProvider = this._pickField(data, ["aiProvider", "ai_provider"]);
        var aiProvider = (rawAiProvider !== undefined && rawAiProvider !== null && String(rawAiProvider).trim() !== "")
            ? String(rawAiProvider).trim()
            : "";

        var rawPresetId = this._pickField(data, ["presetId", "preset_id"]);
        var presetId = (rawPresetId !== undefined && rawPresetId !== null && String(rawPresetId).trim() !== "")
            ? String(rawPresetId).trim()
            : "";

        var rawPromptId = this._pickField(data, ["promptId", "prompt_id"]);
        var promptId = (rawPromptId !== undefined && rawPromptId !== null && String(rawPromptId).trim() !== "")
            ? String(rawPromptId).trim()
            : "";

        var maxPages = null;
        if (moduleName === "tailored_cv") {
            var rawMaxPages = this._pickField(data, ["maxPages", "max_pages"]);
            if (rawMaxPages !== undefined && rawMaxPages !== null && String(rawMaxPages).trim() !== "") {
                var parsedMaxPages = Number(rawMaxPages);
                if (!isNaN(parsedMaxPages) && Math.floor(parsedMaxPages) === parsedMaxPages && parsedMaxPages >= 1 && parsedMaxPages <= 20) {
                    maxPages = parsedMaxPages;
                } else {
                    return failResponse("Maximum pages must be a number between 1 and 20.", 422);
                }
            }
        }

        var requestId = "req-" + jobApplication.id + "-" + Utilities.getUuid();
        var companyName = this._resolveCompanyName(jobApplication);

        var result = JobApplicationTailoredCv.create({
            job_application_id: Number(jobApplication.id),
            request_id: requestId,
            module: moduleName,
            is_async: isAsync,
            generate_pdf: generatePdf,
            username: "",
            status: "processing",
            reference_format: format || "pdf",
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
            async: isAsync,
            language: language,
            requestId: requestId,
            jobDescription: context.jobDescription,
            referenceCv: context.referenceCvBase64
        };

        if (isAsync) {
            payload.callbackUrl = cfg.callbackUrl;
            if (cfg.callbackToken) {
                payload.callbackToken = cfg.callbackToken;
            }
        }

        if (cleanRequestedModel) {
            payload.model = cleanRequestedModel;
        }

        if (aiProvider) {
            payload.aiProvider = aiProvider;
        }

        if (presetId) {
            payload.presetId = presetId;
        }

        if (promptId) {
            payload.promptId = promptId;
        }

        if (moduleName === "application_kit") {
            if (tone) {
                payload.tone = tone;
            }

            var rawReqCompany = this._pickField(data, ["company"]);
            var kitCompany = (rawReqCompany !== undefined && rawReqCompany !== null && String(rawReqCompany).trim() !== "")
                ? String(rawReqCompany).trim()
                : companyName;
            payload.company = kitCompany || "";

            var rawReqRole = this._pickField(data, ["role"]);
            var kitRole = (rawReqRole !== undefined && rawReqRole !== null && String(rawReqRole).trim() !== "")
                ? String(rawReqRole).trim()
                : (jobApplication.job_title || jobApplication.position || "");
            payload.role = String(kitRole || "").trim();

            var rawFormQuestionsInput = this._pickField(data, ["formQuestions", "form_questions"]);
            var parsedFormQuestions = (rawFormQuestionsInput !== undefined && rawFormQuestionsInput !== null)
                ? this._parseJsonSafe(rawFormQuestionsInput, rawFormQuestionsInput)
                : context.formQuestions;
            var normalizedFormQuestions = [];
            if (Array.isArray(parsedFormQuestions)) {
                for (var fq = 0; fq < parsedFormQuestions.length; fq++) {
                    var qLine = String(parsedFormQuestions[fq] || "").trim();
                    if (qLine) normalizedFormQuestions.push(qLine);
                }
            } else if (typeof parsedFormQuestions === "string" && parsedFormQuestions.trim() !== "") {
                var qLines = parsedFormQuestions.split(/\r?\n/);
                for (var ql = 0; ql < qLines.length; ql++) {
                    var cleanLine = String(qLines[ql] || "").replace(/^[-*\d.)\s]+/, "").trim();
                    if (cleanLine) normalizedFormQuestions.push(cleanLine);
                }
            }
            if (normalizedFormQuestions.length > 0) {
                payload.formQuestions = normalizedFormQuestions;
            }

            var selfKit = this;
            var resolveModuleLang = function (modKey) {
                var rawModObj = selfKit._pickField(data, [modKey]);
                var parsedModObj = (rawModObj !== undefined && rawModObj !== null)
                    ? selfKit._parseJsonSafe(rawModObj, null)
                    : null;
                if (parsedModObj && typeof parsedModObj === "object" && !Array.isArray(parsedModObj)) {
                    if (parsedModObj.language !== undefined && parsedModObj.language !== null && String(parsedModObj.language).trim() !== "") {
                        return String(parsedModObj.language).trim();
                    }
                }
                return language;
            };

            payload.cvIngest = { language: resolveModuleLang("cvIngest") };
            payload.jobEvaluation = { language: resolveModuleLang("jobEvaluation") };
            payload.formAnswers = { language: resolveModuleLang("formAnswers") };
            payload.applyPrefill = { language: resolveModuleLang("applyPrefill") };
            payload.cvStudioRewrite = { language: resolveModuleLang("cvStudioRewrite") };

            var activeModules = requestedModules || ["tailoredCv", "coverLetter"];
            var includeTailoredCv = activeModules.indexOf("tailoredCv") !== -1;
            var includeCoverLetter = activeModules.indexOf("coverLetter") !== -1;

            var rawInclude = this._pickField(data, ["include"]);
            var parsedInclude = (rawInclude !== undefined && rawInclude !== null) ? this._parseJsonSafe(rawInclude, rawInclude) : null;
            var includeCvIngest = true;
            var includeJobEvaluation = false;
            var includeFormAnswers = normalizedFormQuestions.length > 0;

            if (parsedInclude && typeof parsedInclude === "object" && !Array.isArray(parsedInclude)) {
                if (parsedInclude.tailoredCv !== undefined) {
                    includeTailoredCv = parsedInclude.tailoredCv !== false;
                }
                if (parsedInclude.coverLetter !== undefined) {
                    includeCoverLetter = parsedInclude.coverLetter !== false;
                }
                if (parsedInclude.cvIngest !== undefined) {
                    includeCvIngest = parsedInclude.cvIngest !== false;
                }
                if (parsedInclude.jobEvaluation !== undefined) {
                    includeJobEvaluation = parsedInclude.jobEvaluation === true;
                }
                if (parsedInclude.formAnswers !== undefined) {
                    includeFormAnswers = parsedInclude.formAnswers === true && normalizedFormQuestions.length > 0;
                }
            }

            if (!includeTailoredCv && !includeCoverLetter) {
                return failResponse("Please enable at least one document (Tailored CV or Cover Letter).", 422);
            }

            payload.include = {
                cvIngest: includeCvIngest,
                tailoredCv: includeTailoredCv,
                coverLetter: includeCoverLetter,
                jobEvaluation: includeJobEvaluation,
                formAnswers: includeFormAnswers,
                applyPrefill: false,
                cvStudioRewrite: false
            };

            if (includeTailoredCv) {
                var rawCvOpts = this._pickField(data, ["tailoredCv"]);
                var parsedCvOpts = (rawCvOpts !== undefined && rawCvOpts !== null) ? this._parseJsonSafe(rawCvOpts, null) : null;
                var cvOverride = (parsedCvOpts && typeof parsedCvOpts === "object" && !Array.isArray(parsedCvOpts)) ? parsedCvOpts : {};
                var cvGenPdf = this._parseBooleanStrict(cvOverride.generatePdf);
                var cvModuleOpts = {
                    generatePdf: cvGenPdf !== null ? cvGenPdf : generatePdf,
                    language: (cvOverride.language !== undefined && cvOverride.language !== null && String(cvOverride.language).trim() !== "")
                        ? String(cvOverride.language).trim()
                        : language
                };
                var cvFormat = (cvOverride.format !== undefined && cvOverride.format !== null && String(cvOverride.format).trim() !== "")
                    ? String(cvOverride.format).trim().toLowerCase()
                    : format;
                var cvTemplate = (cvOverride.template !== undefined && cvOverride.template !== null && String(cvOverride.template).trim() !== "")
                    ? String(cvOverride.template).trim()
                    : template;
                var cvTone = (cvOverride.tone !== undefined && cvOverride.tone !== null && String(cvOverride.tone).trim() !== "")
                    ? String(cvOverride.tone).trim()
                    : tone;
                var cvPresetId = (cvOverride.presetId !== undefined && cvOverride.presetId !== null && String(cvOverride.presetId).trim() !== "")
                    ? String(cvOverride.presetId).trim()
                    : presetId;
                var cvPromptId = (cvOverride.promptId !== undefined && cvOverride.promptId !== null && String(cvOverride.promptId).trim() !== "")
                    ? String(cvOverride.promptId).trim()
                    : promptId;
                if (cvFormat) cvModuleOpts.format = cvFormat;
                if (cvTemplate) cvModuleOpts.template = cvTemplate;
                if (cvTone) cvModuleOpts.tone = cvTone;
                if (cvPresetId) cvModuleOpts.presetId = cvPresetId;
                if (cvPromptId) cvModuleOpts.promptId = cvPromptId;
                payload.tailoredCv = cvModuleOpts;
            }

            if (includeCoverLetter) {
                var rawClOpts = this._pickField(data, ["coverLetter"]);
                var parsedClOpts = (rawClOpts !== undefined && rawClOpts !== null) ? this._parseJsonSafe(rawClOpts, null) : null;
                var clOverride = (parsedClOpts && typeof parsedClOpts === "object" && !Array.isArray(parsedClOpts)) ? parsedClOpts : {};
                var clGenPdf = this._parseBooleanStrict(clOverride.generatePdf);
                var clModuleOpts = {
                    generatePdf: clGenPdf !== null ? clGenPdf : generatePdf,
                    language: (clOverride.language !== undefined && clOverride.language !== null && String(clOverride.language).trim() !== "")
                        ? String(clOverride.language).trim()
                        : language
                };
                var clFormat = (clOverride.format !== undefined && clOverride.format !== null && String(clOverride.format).trim() !== "")
                    ? String(clOverride.format).trim().toLowerCase()
                    : format;
                var clTemplate = (clOverride.template !== undefined && clOverride.template !== null && String(clOverride.template).trim() !== "")
                    ? String(clOverride.template).trim()
                    : template;
                var clTone = (clOverride.tone !== undefined && clOverride.tone !== null && String(clOverride.tone).trim() !== "")
                    ? String(clOverride.tone).trim()
                    : tone;
                var clPresetId = (clOverride.presetId !== undefined && clOverride.presetId !== null && String(clOverride.presetId).trim() !== "")
                    ? String(clOverride.presetId).trim()
                    : presetId;
                var clPromptId = (clOverride.promptId !== undefined && clOverride.promptId !== null && String(clOverride.promptId).trim() !== "")
                    ? String(clOverride.promptId).trim()
                    : promptId;
                if (clFormat) clModuleOpts.format = clFormat;
                if (clTemplate) clModuleOpts.template = clTemplate;
                if (clTone) clModuleOpts.tone = clTone;
                if (clPresetId) clModuleOpts.presetId = clPresetId;
                if (clPromptId) clModuleOpts.promptId = clPromptId;
                payload.coverLetter = clModuleOpts;
            }
        } else {
            payload.generatePdf = generatePdf;

            if (format) {
                payload.format = format;
            }

            if (template) {
                payload.template = template;
            }

            if (moduleName === "tailored_cv" && maxPages !== null) {
                payload.maxPages = maxPages;
            }

            if (moduleName === "cover_letter") {
                if (companyName) payload.company = companyName;
                var roleName = jobApplication.job_title || jobApplication.position || "";
                if (roleName) payload.role = String(roleName).trim();
            }
        }

        try {
            var dispatched = this._dispatchCareerOpsRequest(cfg.apiUrl, cfg.apiToken, payload);
            var statusCode = dispatched.statusCode;
            var parsedResponse = dispatched.body;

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
            var finalModel = responseModelInfo.model || cleanRequestedModel || configuredDefaultModel;
            var finalModelScope = responseModelInfo.modelScope;

            if (!finalModel) {
                var fetchedDefaultInfo = this._fetchDefaultModelFromCareerOps(cfg.baseUrl, cfg.apiToken);
                if (fetchedDefaultInfo.model) {
                    finalModel = fetchedDefaultInfo.model;
                }
                if (!finalModelScope && fetchedDefaultInfo.modelScope) {
                    finalModelScope = fetchedDefaultInfo.modelScope;
                }
            }

            var activeRecord = insertedId !== null ? JobApplicationTailoredCv.find(insertedId) : null;
            if (activeRecord && (finalModel || finalModelScope)) {
                var modelUpdate = {};
                if (finalModel) {
                    modelUpdate.model = String(finalModel);
                }
                if (finalModelScope) {
                    modelUpdate.model_scope = String(finalModelScope);
                }
                activeRecord.update(modelUpdate);
                activeRecord = JobApplicationTailoredCv.find(insertedId) || activeRecord;
            }

            if (!isAsync) {
                var syncBody = (parsedResponse && typeof parsedResponse.data === "object" && parsedResponse.data !== null)
                    ? Object.assign({}, parsedResponse, parsedResponse.data)
                    : parsedResponse;
                if (activeRecord) {
                    this._applyResultAndUploadPdf(activeRecord, jobApplication, syncBody, moduleName);
                    activeRecord = JobApplicationTailoredCv.find(insertedId) || activeRecord;
                }

                return {
                    status: true,
                    code: 200,
                    message: this._getModuleLabel(moduleName) + " created successfully.",
                    data: {
                        tailored_cv: this._formatRecord(activeRecord || insertedData),
                        worker_response: parsedResponse
                    }
                };
            }

            return {
                status: true,
                code: 202,
                message: this._getModuleLabel(moduleName) + " request has been queued.",
                data: {
                    tailored_cv: this._formatRecord(activeRecord || insertedData),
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
            return failResponse("Could not connect to the AI service. Please try again shortly.", 502);
        }
    }

    _resolveCareerOpsConfig(endpointPath, isAsync) {
        var rawBaseUrl = CONFIG.get("CAREER_OPS_API_URL");
        var baseUrl = String(rawBaseUrl).replace(/\/+$/, "");
        var apiToken = CONFIG.get("CAREER_OPS_API_TOKEN");
        var callbackToken = CONFIG.getOptional("CAREER_OPS_CALLBACK_TOKEN", "");
        var callbackUrl = isAsync ? this._resolveCallbackUrl(callbackToken) : "";

        if (isAsync && !callbackUrl) {
            throw new Error("Missing required configuration: APP_BASE_URL or BASE_URL for webhook/career-ops.");
        }

        return {
            baseUrl: baseUrl,
            apiUrl: baseUrl + endpointPath,
            apiToken: apiToken,
            callbackToken: callbackToken,
            callbackUrl: callbackUrl
        };
    }

    _prepareApplicationContext(jobApplicationId) {
        var jobApplication = JobApplication.with([
            "company",
            "job_application_sections.job_application_section_items"
        ]).find(jobApplicationId);
        if (!jobApplication) {
            return { ok: false, code: 404, message: "Job application not found." };
        }

        var rawCvUrl = jobApplication.cv_url ? String(jobApplication.cv_url).trim() : "";
        var driveFileId = this._extractDriveFileId(rawCvUrl);
        if (!driveFileId) {
            driveFileId = this._extractDriveFileId(CONFIG.getOptional("REFERENCE_CV_FILE_ID", ""));
        }
        if (!driveFileId) {
            return { ok: false, code: 422, message: "Please upload or attach a base CV first." };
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
                    return { ok: false, code: 422, message: "The attached base CV file appears to be empty." };
                }
                referenceCvBase64 = Utilities.base64Encode(bytes);
            } catch (err) {
                return { ok: false, code: 422, message: "Could not read the base CV from Google Drive. Please check file access." };
            }
        }

        var prompts = this._buildApplicationPrompts(jobApplication);
        if (!prompts.jobDescription) {
            return { ok: false, code: 422, message: "Job description is empty. Please add one before generating." };
        }

        return {
            ok: true,
            jobApplication: jobApplication,
            referenceCvBase64: referenceCvBase64,
            jobDescription: prompts.jobDescription,
            formQuestions: prompts.formQuestions
        };
    }

    _dispatchCareerOpsRequest(apiUrl, apiToken, payload) {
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

        return {
            statusCode: statusCode,
            body: parsedResponse
        };
    }

    _applyResultAndUploadPdf(record, jobApplication, body, moduleName) {
        var isCvModule = moduleName === "tailored_cv" || moduleName === "application_kit";
        var isCoverLetterModule = moduleName === "cover_letter" || moduleName === "application_kit";

        var normalizedBody = {};
        this._mergeObjectInto(normalizedBody, body);
        var rawResults = this._parseJsonObject(this._pickField(body, ["results"]));
        if (rawResults) {
            var resCv = this._parseJsonObject(rawResults.tailoredCv);
            if (resCv) {
                if (!normalizedBody.tailoredCvMarkdown && resCv.tailoredCvMarkdown) {
                    normalizedBody.tailoredCvMarkdown = resCv.tailoredCvMarkdown;
                }
                if (!normalizedBody.cvPayload && resCv.cvPayload) {
                    normalizedBody.cvPayload = resCv.cvPayload;
                }
                var resCvPdf = this._parseJsonObject(resCv.pdf);
                if (resCvPdf && typeof resCvPdf.base64 === "string" && resCvPdf.base64.trim() !== "") {
                    if (!normalizedBody.cvPdfBase64) normalizedBody.cvPdfBase64 = resCvPdf.base64;
                    if (!normalizedBody.cvPdfFileName && resCvPdf.filename) normalizedBody.cvPdfFileName = resCvPdf.filename;
                }
            }
            var resCl = this._parseJsonObject(rawResults.coverLetter);
            if (resCl) {
                if (!normalizedBody.coverLetter && resCl.coverLetter) {
                    normalizedBody.coverLetter = resCl.coverLetter;
                }
                if (!normalizedBody.outreach && resCl.outreach) {
                    normalizedBody.outreach = resCl.outreach;
                }
                var resClPdf = this._parseJsonObject(resCl.pdf);
                if (resClPdf && typeof resClPdf.base64 === "string" && resClPdf.base64.trim() !== "") {
                    if (!normalizedBody.coverLetterPdfBase64) normalizedBody.coverLetterPdfBase64 = resClPdf.base64;
                    if (!normalizedBody.coverLetterPdfFileName && resClPdf.filename) normalizedBody.coverLetterPdfFileName = resClPdf.filename;
                }
            }
            var resEval = this._parseJsonObject(rawResults.jobEvaluation);
            if (resEval) {
                if (normalizedBody.matchScore === undefined && resEval.matchScore !== undefined) normalizedBody.matchScore = resEval.matchScore;
                if (!normalizedBody.fitSummary && resEval.fitSummary) normalizedBody.fitSummary = resEval.fitSummary;
                if (!normalizedBody.gaps && resEval.gaps) normalizedBody.gaps = resEval.gaps;
            }
            var resForm = this._parseJsonObject(rawResults.formAnswers);
            if (resForm && !normalizedBody.answers && resForm.answers) {
                normalizedBody.answers = resForm.answers;
            }
        }
        body = normalizedBody;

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
        var defaultCvFileName = "CV_" + sanitizedCompany + identityGenerate + ".pdf";
        var defaultCoverLetterFileName = "Cover_Letter_" + sanitizedCompany + identityGenerate + ".pdf";

        var rawPdfErrors = this._pickField(body, ["pdfErrors", "pdf_errors"]);
        var parsedPdfErrors = this._parseJsonSafe(rawPdfErrors, []);
        var uploadErrors = Array.isArray(parsedPdfErrors) ? parsedPdfErrors.slice() : [];
        var pdfWarning = this._pickField(body, ["pdfWarning", "pdf_warning"]);
        if (pdfWarning) {
            uploadErrors.push(String(pdfWarning));
        }
        var rawWarnings = this._pickField(body, ["warnings"]);
        var parsedWarnings = this._parseJsonSafe(rawWarnings, []);
        if (Array.isArray(parsedWarnings)) {
            for (var w = 0; w < parsedWarnings.length; w++) {
                var wItem = parsedWarnings[w];
                if (wItem && typeof wItem === "object") {
                    uploadErrors.push(String(wItem.module || "warning") + ": " + String(wItem.error || wItem.message || JSON.stringify(wItem)));
                } else if (wItem) {
                    uploadErrors.push(String(wItem));
                }
            }
        }

        var uniformPdf = this._parseJsonObject(this._pickField(body, ["pdf"]));
        var rawCvBase64 = this._pickField(body, ["cvPdfBase64", "cv_pdf_base64"]);
        var rawCvFileName = this._pickField(body, ["cvPdfFileName", "cv_pdf_file_name"]);
        var rawCoverLetterBase64 = this._pickField(body, ["coverLetterPdfBase64", "cover_letter_pdf_base64"]);
        var rawCoverLetterFileName = this._pickField(body, ["coverLetterPdfFileName", "cover_letter_pdf_file_name"]);

        if (uniformPdf && typeof uniformPdf.base64 === "string" && uniformPdf.base64.trim() !== "") {
            if (moduleName === "cover_letter" && !rawCoverLetterBase64) {
                rawCoverLetterBase64 = uniformPdf.base64;
                rawCoverLetterFileName = uniformPdf.filename || rawCoverLetterFileName;
            } else if (moduleName === "tailored_cv" && !rawCvBase64) {
                rawCvBase64 = uniformPdf.base64;
                rawCvFileName = uniformPdf.filename || rawCvFileName;
            }
        }

        var hasCvBase64 = isCvModule && typeof rawCvBase64 === "string" && rawCvBase64.trim() !== "";
        var hasCoverLetterBase64 = isCoverLetterModule && typeof rawCoverLetterBase64 === "string" && rawCoverLetterBase64.trim() !== "";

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

        var jobAppUpdate = {};

        if (isCvModule) {
            if (hasCvBase64) {
                resolvedCvFileName = defaultCvFileName;
                try {
                    cvDriveFile = this._saveBase64PdfToDrive(targetFolder, rawCvBase64, defaultCvFileName);
                    if (cvDriveFile && cvDriveFile.url) {
                        jobAppUpdate.cv_ai_filename = resolvedCvFileName;
                        jobAppUpdate.cv_ai_url = cvDriveFile.url;
                    }
                } catch (cvErr) {
                    uploadErrors.push("Drive CV upload error: " + (cvErr && cvErr.message ? cvErr.message : String(cvErr)));
                }
            } else if (rawCvFileName !== undefined && rawCvFileName !== null && String(rawCvFileName).trim() !== "") {
                resolvedCvFileName = String(rawCvFileName).trim();
            }
        }

        if (isCoverLetterModule) {
            if (hasCoverLetterBase64) {
                resolvedCoverLetterFileName = defaultCoverLetterFileName;
                try {
                    coverLetterDriveFile = this._saveBase64PdfToDrive(targetFolder, rawCoverLetterBase64, defaultCoverLetterFileName);
                    if (coverLetterDriveFile && coverLetterDriveFile.url) {
                        jobAppUpdate.cover_letter_ai_filename = resolvedCoverLetterFileName;
                        jobAppUpdate.cover_letter_ai_url = coverLetterDriveFile.url;
                    }
                } catch (clErr) {
                    uploadErrors.push("Drive Cover Letter upload error: " + (clErr && clErr.message ? clErr.message : String(clErr)));
                }
            } else if (rawCoverLetterFileName !== undefined && rawCoverLetterFileName !== null && String(rawCoverLetterFileName).trim() !== "") {
                resolvedCoverLetterFileName = String(rawCoverLetterFileName).trim();
            }
        }

        if (Object.keys(jobAppUpdate).length > 0 && record.job_application_id) {
            var targetJobApplication = JobApplication.find(Number(record.job_application_id));
            if (targetJobApplication && typeof targetJobApplication.update === "function") {
                targetJobApplication.update(jobAppUpdate);
                jobApplication = JobApplication.with(["company"]).find(Number(record.job_application_id)) || targetJobApplication;
            }
        }

        var rawUsername = this._pickField(body, ["username"]);
        var rawReferenceFormat = this._pickField(body, ["referenceFormat", "reference_format"]);
        var rawModel = this._pickField(body, ["model"]);
        var rawModelScope = this._pickField(body, ["modelScope", "model_scope"]);
        var rawRole = this._pickField(body, ["role"]);
        var rawGeneratedAt = this._pickField(body, ["generatedAt", "generated_at"]);

        var resolvedRole = (rawRole !== undefined && rawRole !== null && String(rawRole).trim() !== "")
            ? String(rawRole).trim()
            : (record.role || "");

        var updatePayload = {
            status: "completed",
            module: moduleName,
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
            error_message: "",
            pdf_errors: JSON.stringify(uploadErrors),
            generated_at: (rawGeneratedAt !== undefined && rawGeneratedAt !== null && String(rawGeneratedAt).trim() !== "")
                ? String(rawGeneratedAt).trim()
                : new Date().toISOString()
        };

        var parsedMatchScore = null;
        if (isCvModule) {
            var rawFitSummary = this._pickField(body, ["fitSummary", "fit_summary"]);
            var rawMatchScore = this._pickField(body, ["matchScore", "match_score"]);
            var rawGaps = this._pickField(body, ["gaps"]);
            var rawAnswers = this._pickField(body, ["answers"]);
            var rawOutreach = this._pickField(body, ["outreach"]);
            var rawCvPayload = this._pickField(body, ["cvPayload", "cv_payload"]);
            var rawTailoredCvMarkdown = this._pickField(body, ["tailoredCvMarkdown", "tailored_cv_markdown", "markdown"]);

            if (rawMatchScore !== undefined && rawMatchScore !== null && String(rawMatchScore).trim() !== "") {
                var numericScore = Number(rawMatchScore);
                if (!isNaN(numericScore)) {
                    parsedMatchScore = numericScore;
                }
            }

            var outreachObj = this._normalizeOutreach(rawOutreach, record);
            var parsedGaps = this._parseJsonSafe(rawGaps, []);
            var gapsArr = Array.isArray(parsedGaps) ? parsedGaps : [];
            var answersArr = this._normalizeAnswers(rawAnswers);

            var cvPayloadStr = "{}";
            if (rawCvPayload !== undefined && rawCvPayload !== null) {
                cvPayloadStr = typeof rawCvPayload === "string" ? rawCvPayload : JSON.stringify(rawCvPayload);
            } else if (record.cv_payload) {
                cvPayloadStr = typeof record.cv_payload === "string" ? record.cv_payload : JSON.stringify(record.cv_payload);
            }

            updatePayload.fit_summary = (rawFitSummary !== undefined && rawFitSummary !== null) ? String(rawFitSummary) : "";
            updatePayload.match_score = parsedMatchScore;
            updatePayload.gaps = JSON.stringify(gapsArr);
            updatePayload.answers = JSON.stringify(answersArr);
            updatePayload.linkedin_recruiter_note = outreachObj.linkedinRecruiterNote || "";
            updatePayload.hiring_manager_cold_email_subject = outreachObj.hiringManagerColdEmailSubject || "";
            updatePayload.outreach = JSON.stringify(outreachObj);
            updatePayload.cv_payload = cvPayloadStr;
            updatePayload.tailored_cv_markdown = (rawTailoredCvMarkdown !== undefined && rawTailoredCvMarkdown !== null)
                ? String(rawTailoredCvMarkdown)
                : "";
            updatePayload.cv_pdf_file_name = resolvedCvFileName;
            updatePayload.cv_pdf_file_id = cvDriveFile.id;
            updatePayload.cv_pdf_url = cvDriveFile.url;
        }

        if (isCoverLetterModule) {
            var rawCoverLetter = this._pickField(body, ["coverLetter", "cover_letter"]);
            if (rawCoverLetter === undefined && moduleName === "cover_letter") {
                rawCoverLetter = this._pickField(body, ["markdown", "text", "content"]);
            }
            updatePayload.cover_letter = (rawCoverLetter !== undefined && rawCoverLetter !== null) ? String(rawCoverLetter) : "";
            updatePayload.cover_letter_pdf_file_name = resolvedCoverLetterFileName;
            updatePayload.cover_letter_pdf_file_id = coverLetterDriveFile.id;
            updatePayload.cover_letter_pdf_url = coverLetterDriveFile.url;
        }

        record.update(updatePayload);

        return {
            company: resolvedCompany,
            role: resolvedRole,
            matchScore: parsedMatchScore,
            cvPdfUrl: cvDriveFile.url,
            coverLetterPdfUrl: coverLetterDriveFile.url,
            jobApplication: jobApplication
        };
    }

    _resolveModuleName(incomingModule, recordModule) {
        var raw = String(incomingModule || recordModule || "tailored_cv").trim().toLowerCase().replace(/-/g, "_");
        if (raw === "applicationkit" || raw === "application_kit") {
            return "application_kit";
        }
        if (raw === "coverletter" || raw === "cover_letter") {
            return "cover_letter";
        }
        return "tailored_cv";
    }

    _getModuleLabel(moduleName) {
        if (moduleName === "application_kit") {
            return "Application Kit";
        }
        if (moduleName === "cover_letter") {
            return "Cover Letter";
        }
        return "Tailored CV";
    }

    _parseBooleanStrict(value) {
        if (typeof value === "boolean") {
            return value;
        }
        if (typeof value === "number") {
            if (value === 1) return true;
            if (value === 0) return false;
            return null;
        }
        var lower = String(value).trim().toLowerCase();
        if (lower === "true" || lower === "1") return true;
        if (lower === "false" || lower === "0") return false;
        return null;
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

    _fetchDefaultModelFromCareerOps(baseUrl, apiToken) {
        var result = {
            model: "",
            modelScope: ""
        };
        if (!baseUrl || !apiToken) {
            return result;
        }

        var modelsUrl = String(baseUrl).replace(/\/+$/, "") + "/v1/models";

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
                    message: "Notification already created for this Career-Ops request."
                };
            }

            var opts = options || {};
            var isFailed = String(opts.status || (record && record.status) || "").trim().toLowerCase() === "failed";
            var moduleName = this._resolveModuleName(opts.module, record && record.module);
            var moduleLabel = this._getModuleLabel(moduleName);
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
            var subjectLabel = companyName || jobIdentity || ((record && record.job_application_id) ? ("Job #" + record.job_application_id) : (record && record.request_id ? String(record.request_id) : moduleLabel));

            var notifType = isFailed ? "tailored_cv_failed" : "tailored_cv_completed";
            var title = "";
            var body = "";

            if (isFailed) {
                var errDetail = (opts.errorMessage !== undefined && opts.errorMessage !== null && String(opts.errorMessage).trim() !== "")
                    ? String(opts.errorMessage).trim()
                    : ((record && record.error_message) ? String(record.error_message).trim() : "");
                title = moduleLabel + " Gagal: " + subjectLabel;
                body = "Proses " + moduleLabel + " untuk " + targetLabel + companySuffix + identitySuffix +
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
                title = moduleLabel + " Selesai: " + subjectLabel;
                body = moduleLabel + " untuk " + targetLabel + companySuffix + identitySuffix +
                    " telah selesai dibuat" + scoreSuffix + ".";
            }

            var jobAppIdValue = (record && record.job_application_id !== undefined && record.job_application_id !== null)
                ? record.job_application_id
                : "";
            var dataPayload = {
                route: "/job-application/detail",
                module: moduleName,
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
        var headers = (request && request.headers && typeof request.headers === "object") ? request.headers : {};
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

        var headerToken = this._pickField(headers, ["x-callback-token", "X-Callback-Token", "X-CALLBACK-TOKEN"]);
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
        if (rawToken === undefined && headerToken !== undefined) {
            rawToken = headerToken;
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
        var apiPrefix = CONFIG.API_PREFIX;
        var webhookPath = apiPrefix ? (apiPrefix + "/webhook/career-ops") : "webhook/career-ops";

        var explicitWebhookUrl = CONFIG.getOptional("WEBHOOK_TAILORED_CV_URL", "");
        if (explicitWebhookUrl) {
            resolvedUrl = String(explicitWebhookUrl).trim().replace(/\/+$/, "");
        }

        var appBaseUrl = resolvedUrl ? "" : CONFIG.getOptional("APP_BASE_URL", "");
        if (resolvedUrl) {
        } else if (appBaseUrl) {
            resolvedUrl = String(appBaseUrl).replace(/\/+$/, "") + "/" + webhookPath;
        } else {
            try {
                var baseUrl = CONFIG.BASE_URL;
                if (baseUrl) {
                    if (baseUrl.indexOf("/exec") !== -1) {
                        resolvedUrl = baseUrl + "?route=" + webhookPath;
                    } else {
                        resolvedUrl = String(baseUrl).replace(/\/+$/, "") + "/" + webhookPath;
                    }
                }
            } catch (err) {}

            if (!resolvedUrl) {
                try {
                    var serviceUrl = ScriptApp.getService().getUrl();
                    if (serviceUrl) {
                        resolvedUrl = serviceUrl + "?route=" + webhookPath;
                    }
                } catch (err) {
                    return "";
                }
            }
        }

        if (!resolvedUrl) {
            return "";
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
            module: item.module || "",
            is_async: item.is_async === undefined || item.is_async === null ? null : Boolean(item.is_async),
            generate_pdf: item.generate_pdf === undefined || item.generate_pdf === null ? null : Boolean(item.generate_pdf),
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

    _normalizeJobUrl(rawUrl) {
        var s = rawUrl !== undefined && rawUrl !== null ? String(rawUrl).trim() : "";
        if (!s) return "";
        var hashIdx = s.indexOf("#");
        if (hashIdx >= 0) s = s.slice(0, hashIdx);
        var qIdx = s.indexOf("?");
        var base = qIdx >= 0 ? s.slice(0, qIdx) : s;
        var query = qIdx >= 0 ? s.slice(qIdx + 1) : "";
        base = base.toLowerCase();
        while (base.length > 8 && base.charAt(base.length - 1) === "/") {
            base = base.slice(0, -1);
        }
        if (!query) return base;
        var trackingKeys = {
            ref: true,
            ref_src: true,
            referrer: true,
            source: true,
            src: true,
            trk: true,
            trkinfo: true,
            fbclid: true,
            gclid: true,
            mc_cid: true,
            mc_eid: true,
            li_fat_id: true,
            gh_src: true,
            "lever-source": true,
            token: true,
            sid: true,
            _ga: true,
            _gl: true
        };
        var parts = query.split("&");
        var kept = [];
        for (var i = 0; i < parts.length; i++) {
            var seg = parts[i];
            if (!seg) continue;
            var eqIdx = seg.indexOf("=");
            var k = (eqIdx >= 0 ? seg.slice(0, eqIdx) : seg).toLowerCase().trim();
            if (!k || k.indexOf("utm_") === 0 || trackingKeys[k]) continue;
            kept.push(eqIdx >= 0 ? (k + "=" + seg.slice(eqIdx + 1)) : k);
        }
        if (kept.length === 0) return base;
        kept.sort();
        return base + "?" + kept.join("&");
    }

    _dispatchGateFcm(jobAppId, type, title, bodyText, dataPayload) {
        try {
            var notifRes = Notification.create({
                job_application_id: jobAppId || "",
                type: type,
                title: String(title || "Career-Ops Update").slice(0, 180),
                body: String(bodyText || "").slice(0, 500),
                data_payload: dataPayload || {},
                is_read: 0,
                read_at: "",
                delivery_status: "pending",
                retry_count: 0,
                last_error: "",
                sent_at: ""
            });
            if (!notifRes || !notifRes.status || !notifRes.data || !notifRes.data.id) {
                return { dispatched: false, reason: "notification_create_failed" };
            }
            var dispatchRes = QueueDispatcherService.dispatch(
                "SendFcmNotificationJob",
                { notification_id: notifRes.data.id },
                { queue: "notifications" }
            );
            if (typeof QueueWorkerService !== "undefined" && typeof QueueWorkerService.work === "function") {
                try {
                    QueueWorkerService.work({ queue: "notifications", limit: 1 });
                } catch (workerErr) {
                }
            }
            return {
                dispatched: Boolean(dispatchRes && dispatchRes.status),
                notification_id: notifRes.data.id
            };
        } catch (err) {
            return {
                dispatched: false,
                error: err && err.message ? err.message : String(err)
            };
        }
    }

    _normalizeComparableText(value) {
        return String(value || "")
            .toLowerCase()
            .replace(/[^a-z0-9\s]/g, " ")
            .replace(/\s+/g, " ")
            .trim();
    }

    _normalizeCompanyCanonical(value) {
        var base = this._normalizeComparableText(value);
        if (!base) return "";
        var legalSuffixes = {
            pt: true, cv: true, ud: true, tbk: true, persero: true,
            inc: true, incorporated: true, ltd: true, limited: true,
            llc: true, llp: true, corp: true, corporation: true,
            co: true, company: true, gmbh: true, pte: true
        };
        var tokens = base.split(" ");
        while (tokens.length > 0 && legalSuffixes[tokens[0]]) {
            tokens.shift();
        }
        while (tokens.length > 0 && legalSuffixes[tokens[tokens.length - 1]]) {
            tokens.pop();
        }
        var cleaned = tokens.join(" ").trim();
        return cleaned || base;
    }

    _extractCompanySearchToken(canonicalName) {
        var norm = String(canonicalName || "").trim();
        if (!norm) return "";
        var parts = norm.split(" ").filter(function (w) { return w.length > 0; });
        if (parts.length <= 1) return norm;
        var best = parts[0];
        for (var i = 1; i < parts.length; i++) {
            if (parts[i].length > best.length) best = parts[i];
        }
        return best.length >= 3 ? best : norm;
    }

    _normalizePositionKey(value) {
        var base = this._normalizeComparableText(value);
        if (!base) return "";
        var noiseWords = {
            full: true,
            time: true,
            fulltime: true,
            part: true,
            parttime: true,
            contract: true,
            kontrak: true,
            freelance: true,
            internship: true,
            intern: true,
            magang: true,
            remote: true,
            hybrid: true,
            onsite: true,
            wfh: true,
            wfo: true
        };
        var parts = base.split(" ");
        var filtered = [];
        var seen = {};
        for (var i = 0; i < parts.length; i++) {
            var w = parts[i];
            if (!w || noiseWords[w] || seen[w]) continue;
            seen[w] = true;
            filtered.push(w);
        }
        var chosen = filtered.length > 0 ? filtered : parts;
        chosen.sort();
        return chosen.join(" ");
    }

    _computeDeterministicJobHash(companyName, title, applyUrl) {
        var normCompany = String(companyName || "").trim().toLowerCase().replace(/\s+/g, " ");
        var normTitle = String(title || "").trim().toLowerCase().replace(/\s+/g, " ");
        var normUrl = this._normalizeJobUrl(applyUrl);
        var raw = normUrl ? ("url:" + normUrl) : ("meta:" + normCompany + "|" + normTitle);
        if (typeof Utilities !== "undefined" && Utilities && typeof Utilities.computeDigest === "function") {
            var digest = Utilities.computeDigest(Utilities.DigestAlgorithm.SHA_256, raw);
            var hex = "";
            for (var i = 0; i < digest.length; i++) {
                var byteVal = digest[i] < 0 ? digest[i] + 256 : digest[i];
                var h = byteVal.toString(16);
                hex += (h.length === 1 ? "0" + h : h);
            }
            return hex;
        }
        // Pure-JS deterministic FNV-1a 64-bit style fallback for non-GAS test contexts
        var h1 = 0x811c9dc5;
        var h2 = 0x01000193;
        for (var j = 0; j < raw.length; j++) {
            var ch = raw.charCodeAt(j);
            h1 ^= ch;
            h1 = (h1 * 0x01000193) >>> 0;
            h2 ^= (ch + j);
            h2 = (h2 * 0x85ebca6b) >>> 0;
        }
        return ("00000000" + h1.toString(16)).slice(-8) + ("00000000" + h2.toString(16)).slice(-8);
    }

    _extractUrlSearchToken(normUrl) {
        var raw = String(normUrl || "").trim();
        if (!raw) return "";
        var stripped = raw.replace(/^https?:\/\//i, "").replace(/\/+$/, "");
        var qIdx = stripped.indexOf("?");
        if (qIdx !== -1) stripped = stripped.slice(0, qIdx);
        var hIdx = stripped.indexOf("#");
        if (hIdx !== -1) stripped = stripped.slice(0, hIdx);
        return stripped;
    }

    _buildCompanyNameMap(companyName) {
        var map = {};
        var targetCanonical = this._normalizeCompanyCanonical(companyName || "");
        var searchToken = this._extractCompanySearchToken(targetCanonical);
        if (!searchToken) {
            return map;
        }
        var rows = [];
        var res = Company.where("name", "LIKE", "%" + searchToken + "%").get();
        if (Array.isArray(res)) {
            rows = res;
        } else if (res && Array.isArray(res.data)) {
            rows = res.data;
        }
        for (var i = 0; i < rows.length; i++) {
            var c = rows[i];
            if (c && c.id !== undefined && c.id !== null && String(c.id) !== "") {
                map[String(c.id)] = this._normalizeComparableText(c.name || "");
            }
        }
        return map;
    }

    _findExistingJobApplicationDetail(jobHash, applyUrl, companyName, title) {
        var normHash = jobHash ? String(jobHash).trim() : "";
        if (normHash) {
            var byHash = JobApplication.where("external_job_hash", normHash).first();
            if (byHash) {
                return { record: byHash, matchedBy: "hash" };
            }
        }

        var normUrl = this._normalizeJobUrl(applyUrl);
        if (normUrl) {
            var urlToken = this._extractUrlSearchToken(normUrl);
            var urlRows = urlToken
                ? JobApplication.where("source_apply_url", "LIKE", "%" + urlToken + "%").get()
                : JobApplication.where("source_apply_url", normUrl).get();
            if (Array.isArray(urlRows)) {
                for (var u = 0; u < urlRows.length; u++) {
                    var urlRow = urlRows[u];
                    if (urlRow && urlRow.source_apply_url && this._normalizeJobUrl(urlRow.source_apply_url) === normUrl) {
                        return { record: urlRow, matchedBy: "url" };
                    }
                }
            }
        }

        var normCompany = this._normalizeComparableText(companyName);
        var normTitle = this._normalizeComparableText(title);
        if (normCompany && normTitle) {
            var targetCanonical = this._normalizeCompanyCanonical(companyName);
            var companyMap = this._buildCompanyNameMap(companyName);
            var matchingCompanyIds = [];
            for (var cid in companyMap) {
                if (!Object.prototype.hasOwnProperty.call(companyMap, cid)) continue;
                var candidateNorm = companyMap[cid];
                if (
                    candidateNorm === normCompany ||
                    (targetCanonical && this._normalizeCompanyCanonical(candidateNorm) === targetCanonical)
                ) {
                    matchingCompanyIds.push(cid);
                }
            }
            for (var ci = 0; ci < matchingCompanyIds.length; ci++) {
                var targetCompanyId = matchingCompanyIds[ci];
                var appRows = JobApplication.where("company_id", targetCompanyId).get();
                if (!Array.isArray(appRows)) continue;
                for (var ai = 0; ai < appRows.length; ai++) {
                    var appRow = appRows[ai];
                    if (!appRow) continue;
                    var rawRowTitle = appRow.position || appRow.title || "";
                    var rowTitle = this._normalizeComparableText(rawRowTitle);
                    var rowTitleKey = this._normalizePositionKey(rawRowTitle);
                    var targetTitleKey = this._normalizePositionKey(title);
                    if (
                        (rowTitle && rowTitle === normTitle) ||
                        (rowTitleKey && targetTitleKey && rowTitleKey === targetTitleKey)
                    ) {
                        return { record: appRow, matchedBy: "company_position" };
                    }
                }
            }
        }
        return null;
    }

    _findExistingJobApplication(jobHash, applyUrl, companyName, title) {
        var detail = this._findExistingJobApplicationDetail(jobHash, applyUrl, companyName, title);
        return detail ? detail.record : null;
    }

    _extractCompanyInitials(companyName) {
        var raw = String(companyName || "").trim();
        if (!raw) return "CO";
        var cleaned = raw.replace(/[^a-zA-Z0-9\s]/g, " ").replace(/\s+/g, " ").trim();
        if (!cleaned) return "CO";
        var stopWords = {
            "pt": true,
            "cv": true,
            "ud": true,
            "pd": true,
            "tbk": true,
            "persero": true,
            "perum": true,
            "yayasan": true,
            "koperasi": true,
            "ltd": true,
            "inc": true,
            "corp": true,
            "co": true,
            "llc": true,
            "gmbh": true,
            "group": true
        };
        var parts = cleaned.split(" ").filter(function (w) {
            return w.length > 0;
        });
        var filtered = [];
        for (var i = 0; i < parts.length; i++) {
            if (!stopWords[parts[i].toLowerCase()]) {
                filtered.push(parts[i]);
            }
        }
        var chosen = filtered.length > 0 ? filtered : parts;
        if (chosen.length === 1) {
            return chosen[0].slice(0, 2).toUpperCase();
        }
        return (chosen[0].charAt(0) + chosen[1].charAt(0)).toUpperCase();
    }

    _buildCompanyLogoUrl(companyName) {
        var initials = this._extractCompanyInitials(companyName);
        return "https://ui-avatars.com/api/?name=" + encodeURIComponent(initials) + "&background=18181b&color=ffffff&bold=true&size=128";
    }

    _parseJobLinks(rawUrlField) {
        var candidates = [];
        if (Array.isArray(rawUrlField)) {
            for (var i = 0; i < rawUrlField.length; i++) {
                if (rawUrlField[i] !== undefined && rawUrlField[i] !== null) {
                    candidates.push(String(rawUrlField[i]).trim());
                }
            }
        } else if (typeof rawUrlField === "string" && rawUrlField.trim() !== "") {
            var rawStr = rawUrlField.trim();
            if (rawStr.indexOf("mailto:") !== -1 && rawStr.indexOf(",http") !== -1) {
                var splitParts = rawStr.split(",");
                for (var j = 0; j < splitParts.length; j++) {
                    candidates.push(splitParts[j].trim());
                }
            } else {
                candidates.push(rawStr);
            }
        }

        var email = "";
        var applyUrl = "";
        for (var k = 0; k < candidates.length; k++) {
            var c = candidates[k];
            if (!c) continue;
            if (!email && /^mailto:/i.test(c)) {
                email = c.replace(/^mailto:/i, "").split("?")[0].trim();
            } else if (!applyUrl && /^https?:\/\//i.test(c)) {
                applyUrl = c;
            }
        }
        if (!applyUrl && candidates.length > 0 && !/^mailto:/i.test(candidates[0])) {
            applyUrl = candidates[0];
        }
        return { email: email, applyUrl: applyUrl };
    }

    _resolveOrCreateCompanyId(companyName, portalKey, applyUrl, location, extras, companyCache) {
        var extra = extras && typeof extras === "object" ? extras : {};
        var cache = companyCache && typeof companyCache === "object" ? companyCache : null;
        var targetName = String(companyName || "").trim();
        if (!targetName) {
            targetName = portalKey ? "Career-Ops (" + portalKey + ")" : "Unknown Company";
        }
        var targetCanonical = this._normalizeCompanyCanonical(targetName);
        if (cache && targetCanonical && cache[targetCanonical]) {
            var cached = cache[targetCanonical];
            return { companyId: cached.companyId, companyName: cached.companyName, created: false };
        }

        var searchToken = this._extractCompanySearchToken(targetCanonical);
        var existingRows = [];
        if (searchToken) {
            var res = Company.where("name", "LIKE", "%" + searchToken + "%").get();
            if (Array.isArray(res)) {
                existingRows = res;
            } else if (res && Array.isArray(res.data)) {
                existingRows = res.data;
            }
        }
        for (var i = 0; i < existingRows.length; i++) {
            var row = existingRows[i];
            if (
                row &&
                row.name &&
                row.id !== undefined &&
                row.id !== null &&
                String(row.id) !== "" &&
                this._normalizeCompanyCanonical(row.name) === targetCanonical
            ) {
                var found = { companyId: row.id, companyName: String(row.name).trim(), created: false };
                if (cache && targetCanonical) cache[targetCanonical] = found;
                return found;
            }
        }
        var website = "";
        if (applyUrl) {
            var m = String(applyUrl).match(/^https?:\/\/[^/]+/i);
            if (m) website = m[0];
        }
        var rawLogo = String(extra.logo || "").trim();
        var logoUrl = /^https?:\/\/\S+$/i.test(rawLogo) ? rawLogo : this._buildCompanyLogoUrl(targetName);
        var industryVal = String(extra.industry || "").trim() || "Unknown";
        var emailVal = String(extra.email || "").trim();
        var created = Company.create({
            logo: logoUrl,
            name: targetName,
            email: emailVal,
            phone: "",
            website: website,
            industry: industryVal,
            address: String(location || "").trim(),
            description: "Auto-created from Career-Ops job discovery."
        });
        if (created && created.status && created.data && created.data.id !== undefined && created.data.id !== null) {
            var createdEntry = { companyId: created.data.id, companyName: targetName, created: true };
            if (cache && targetCanonical) cache[targetCanonical] = createdEntry;
            return createdEntry;
        }
        return { companyId: "", companyName: targetName, created: false, error: created && created.message ? created.message : "Could not create company." };
    }

    _handleJobDiscovered(body, options) {
        var opts = options && typeof options === "object" ? options : {};
        var suppressFcm = Boolean(opts.suppressFcm);
        var data = body && body.data && typeof body.data === "object" ? body.data : body;
        var title = String(this._pickField(data, ["title", "position"]) || "").trim();
        var company = String(this._pickField(data, ["company", "company_name"]) || "").trim();
        var location = String(this._pickField(data, ["location"]) || "").trim();
        var rawUrlField = this._pickField(data, ["applyUrl", "apply_url", "url"]);
        var parsedLinks = this._parseJobLinks(rawUrlField);
        var applyUrl = parsedLinks.applyUrl;
        var companyEmail = String(this._pickField(data, ["email", "contactEmail", "contact_email"]) || parsedLinks.email || "").trim();
        var customObj = (data && data._custom && typeof data._custom === "object" && !Array.isArray(data._custom)) ? data._custom : {};
        var category = String(this._pickField(data, ["category", "industry"]) || customObj.category || customObj.industry || "").trim();
        var rawCompanyLogo = String(this._pickField(data, ["company_logo", "companyLogo", "logo"]) || customObj.company_logo || customObj.logo || "").trim();
        var companyLogo = /^https?:\/\/\S+$/i.test(rawCompanyLogo) ? rawCompanyLogo : "";
        var employmentType = String(this._pickField(data, ["employmentType", "employment_type", "job_type", "jobType"]) || customObj.employmentType || customObj.employment_type || "").trim();
        var description = String(this._pickField(data, ["description", "summary"]) || "").trim();
        var postedAt = String(this._pickField(data, ["postedAt", "posted_at"]) || "").trim();
        var rawPortalKey = String(this._pickField(data, ["portalName", "portal_name", "portalKey", "portal_key", "portal", "source"]) || "").trim();
        if (/^https?:\/\//i.test(rawPortalKey)) {
            var hostMatch = rawPortalKey.match(/^https?:\/\/(?:www\.)?([^\/:?#]+)/i);
            if (hostMatch && hostMatch[1]) {
                rawPortalKey = hostMatch[1].toLowerCase();
            }
        }
        var isGenericPortal = !rawPortalKey || /^(generic([_-]web([_-]api)?)?|scheduled([_-]?\s*scans?)?|unknown|default|career-ops)$/i.test(rawPortalKey);
        var portalKey = isGenericPortal ? String(company || rawPortalKey || "career-ops").trim() : rawPortalKey;
        var rawScore = this._pickField(data, ["score", "gateScore", "gate_score"]);
        var gateScore = rawScore !== undefined && rawScore !== null ? String(rawScore).trim() : "";
        var jobHash = String(this._pickField(data, ["jobHash", "job_hash"]) || "").trim();

        if (!title || (!jobHash && !applyUrl && !company)) {
            var badMsg = "Payload lowongan wajib memiliki title dan minimal salah satu dari jobHash, applyUrl, atau company.";
            if (!suppressFcm) {
                this._dispatchGateFcm("", "career_ops_job_invalid", "Career-Ops Payload Invalid", badMsg, {
                    event: "job_discovered",
                    portal_key: portalKey,
                    error_type: "INVALID_PAYLOAD"
                });
            }
            return failResponse(badMsg, 400);
        }

        if (!jobHash) {
            jobHash = this._computeDeterministicJobHash(company, title, applyUrl);
        }

        var lock = null;
        if (!opts.skipLock && typeof LockService !== "undefined" && LockService && typeof LockService.getScriptLock === "function") {
            try {
                lock = LockService.getScriptLock();
                lock.waitLock(15000);
            } catch (lockErr) {
                lock = null;
            }
        }

        try {
            var existingDetail = this._findExistingJobApplicationDetail(jobHash, applyUrl, company, title);
            if (existingDetail && existingDetail.record) {
                var existing = existingDetail.record;
                var dupNote = "Duplikat terdeteksi via " + existingDetail.matchedBy + " (ID: " + existing.id + ").";
                var dupFcm = null;
                if (!suppressFcm) {
                    dupFcm = this._dispatchGateFcm(
                        existing.id,
                        "career_ops_job_duplicate",
                        "Lowongan Duplikat Dilewati",
                        title + (company ? " di " + company : "") + " · " + dupNote,
                        {
                            event: "job_discovered",
                            outcome: "duplicate",
                            matched_by: existingDetail.matchedBy,
                            job_application_id: String(existing.id),
                            portal_key: portalKey
                        }
                    );
                }
                return {
                    status: true,
                    code: 200,
                    message: "This job opportunity has already been saved.",
                    data: {
                        ok: true,
                        duplicate: true,
                        matched_by: existingDetail.matchedBy,
                        id: existing.id,
                        title: title,
                        company: company,
                        notes: dupNote,
                        activity_status: 16, activity_label: "JOB_DISCOVERED",
                        ...(dupFcm ? { fcm: dupFcm } : {})
                    }
                };
            }

            var compRes = null;
            try {
                compRes = this._resolveOrCreateCompanyId(company, portalKey, applyUrl, location, { email: companyEmail, industry: category, logo: companyLogo }, opts.companyCache);
            } catch (compErr) {
                var compErrMsg = "Could not prepare company details. Please try again.";
                var compErrFcm = !suppressFcm
                    ? this._dispatchGateFcm("", "career_ops_company_error", "Error Buat Company: " + (company || portalKey), title + " · " + compErrMsg, {
                        event: "job_discovered",
                        outcome: "error_create_company",
                        company: company,
                        title: title,
                        portal_key: portalKey,
                        error: compErrMsg.slice(0, 300)
                    })
                    : null;
                return {
                    status: false,
                    code: 500,
                    message: compErrMsg,
                    data: { ok: false, stage: "company", title: title, company: company, ...(compErrFcm ? { fcm: compErrFcm } : {}) }
                };
            }

            if (!compRes || compRes.companyId === "" || compRes.companyId === null || compRes.companyId === undefined) {
                var compCreateMsg = (compRes && compRes.error) ? compRes.error : "Gagal membuat atau menemukan company_id di sheets companies.";
                var compCreateFcm = !suppressFcm
                    ? this._dispatchGateFcm("", "career_ops_company_error", "Error Buat Company: " + (company || portalKey), title + " · " + compCreateMsg, {
                        event: "job_discovered",
                        outcome: "error_create_company",
                        company: company,
                        title: title,
                        portal_key: portalKey,
                        error: compCreateMsg.slice(0, 300)
                    })
                    : null;
                return {
                    status: false,
                    code: 500,
                    message: compCreateMsg,
                    data: { ok: false, stage: "company", title: title, company: company, ...(compCreateFcm ? { fcm: compCreateFcm } : {}) }
                };
            }

            var companyId = compRes.companyId;
            var companyCreated = Boolean(compRes.created);
            var resolvedCompanyName = compRes.companyName || company;

            var notesParts = ["Auto-generated by Career-Ops via automated scheduled scans."];
            if (portalKey) notesParts.push("Portal: " + portalKey);
            if (resolvedCompanyName) notesParts.push("Company: " + resolvedCompanyName + (companyCreated ? " (baru dibuat)" : " (sudah ada)"));
            if (applyUrl) notesParts.push("Apply URL: " + applyUrl);
            if (companyEmail) notesParts.push("Email: " + companyEmail);
            if (postedAt) notesParts.push("Posted: " + postedAt);
            if (category) notesParts.push("Category: " + category);
            if (gateScore) notesParts.push("Score: " + gateScore);

            var createRes = JobApplication.create({
                job_identity: jobHash ? "co_" + jobHash.slice(0, 16) : "",
                company_id: companyId,
                position: title,
                job_type: employmentType,
                location: location,
                source: portalKey || resolvedCompanyName || "career-ops",
                apply_in: "",
                applied_at: "",
                salary: 0,
                notes: notesParts.join(" | "),
                external_job_hash: jobHash,
                source_portal_key: portalKey,
                source_apply_url: applyUrl,
                gate_score: gateScore,
                discovered_at: new Date().toISOString()
            });

            if (!createRes || !createRes.status || !createRes.data) {
                var jobErrMsg = createRes && createRes.message ? createRes.message : "Could not save the job application. Please try again.";
                var jobErrFcm = !suppressFcm
                    ? this._dispatchGateFcm("", "career_ops_job_create_error", "Error Simpan Lowongan: " + title, (resolvedCompanyName ? resolvedCompanyName + " · " : "") + jobErrMsg, {
                        event: "job_discovered",
                        outcome: "error_create_job_application",
                        company_id: String(companyId),
                        company: resolvedCompanyName,
                        title: title,
                        portal_key: portalKey,
                        error: jobErrMsg.slice(0, 300)
                    })
                    : null;
                return {
                    status: false,
                    code: 500,
                    message: jobErrMsg,
                    data: { ok: false, stage: "job_application", company_id: companyId, company_created: companyCreated, title: title, company: resolvedCompanyName, ...(jobErrFcm ? { fcm: jobErrFcm } : {}) }
                };
            }

            var appId = createRes.data.id;
            var defaultDiscoveredNote = (typeof JobApplicationConstants !== "undefined" && typeof JobApplicationConstants.getDefaultNote === "function")
                ? JobApplicationConstants.getDefaultNote(16)
                : "Job discovered via Career-Ops; awaiting candidate review before applying.";
            var activityTypeCareerOps = (typeof JobApplicationConstants !== "undefined" && JobApplicationConstants.ACTIVITY_TYPES)
                ? JobApplicationConstants.ACTIVITY_TYPES.JOB_CAREER_OPS
                : "JOB_CAREER-OPS";
            var activityRes = this._createActivityStatus(
                appId,
                16,
                defaultDiscoveredNote + (portalKey ? " (Portal: " + portalKey + ")" : ""),
                "",
                activityTypeCareerOps,
                "CareerOpsWebhook/1.0 (compatible; PortfolioAsalMyID/1.0)"
            );
            var rawSections = Array.isArray(body && body.sections) ? body.sections : [];
            var sectionStats = rawSections.length > 0
                ? this._persistJobApplicationSections(appId, rawSections)
                : { sectionsCreated: 0, itemsCreated: 0, errors: [] };

            var outcomeNotes = [
                companyCreated ? "New company created (" + resolvedCompanyName + ")" : "Existing company linked (" + resolvedCompanyName + ")",
                "Status: Discovered",
                portalKey ? "Portal: " + portalKey : ""
            ].filter(Boolean);
            if (gateScore) outcomeNotes.push("Score: " + gateScore);
            if (rawSections.length > 0) {
                outcomeNotes.push("Sections: " + sectionStats.sectionsCreated + ", Items: " + sectionStats.itemsCreated);
                if (sectionStats.errors.length > 0) {
                    outcomeNotes.push("SectionErr: " + sectionStats.errors.slice(0, 2).join("; ").slice(0, 160));
                }
            }

            var notifTitle = "Lowongan Baru Siap Review";
            var notifBody = title + (resolvedCompanyName ? " di " + resolvedCompanyName : "") + " · " + outcomeNotes.join(" | ");
            var fcm = !suppressFcm
                ? this._dispatchGateFcm(appId, "career_ops_job_discovered", notifTitle, notifBody, {
                    event: "job_discovered",
                    outcome: "created",
                    company_created: String(companyCreated),
                    job_application_id: String(appId),
                    company_id: String(companyId),
                    job_hash: jobHash,
                    portal_key: portalKey,
                    activity_status: "16",
                    activity_label: "JOB_DISCOVERED",
                    apply_url: applyUrl,
                    sections_created: String(sectionStats.sectionsCreated),
                    items_created: String(sectionStats.itemsCreated),
                    section_errors: String(sectionStats.errors.length)
                })
                : null;

            return {
                status: true,
                code: 201,
                message: "New job opportunity saved for review.",
                data: {
                    ok: true,
                    duplicate: false,
                    id: appId,
                    company_id: companyId,
                    company_name: resolvedCompanyName,
                    company_created: companyCreated,
                    title: title,
                    notes: outcomeNotes.join(" | "),
                    activity_status: "16",
                    activity_label: "JOB_DISCOVERED",
                    sections_created: sectionStats.sectionsCreated,
                    items_created: sectionStats.itemsCreated,
                    ...(sectionStats.errors.length > 0 ? { section_errors: sectionStats.errors.slice(0, 5) } : {}),
                    ...(fcm ? { fcm: fcm } : {})
                }
            };
        } finally {
            if (lock && typeof lock.releaseLock === "function") {
                try {
                    lock.releaseLock();
                } catch (relErr) {
                }
            }
        }
    }

    _createActivityStatus(jobAppId, statusId, noteText, pathText, activityType, userAgent) {
        if (!jobAppId) return { ok: false, error: "Job application reference is missing." };
        if (typeof JobApplicationActivity === "undefined" || !JobApplicationActivity || typeof JobApplicationActivity.create !== "function") {
            return { ok: false, error: "Activity service is unavailable." };
        }
        var fallbackType = (typeof JobApplicationConstants !== "undefined" && JobApplicationConstants.ACTIVITY_TYPES)
            ? JobApplicationConstants.ACTIVITY_TYPES.JOB_UPDATED
            : "JOB_UPDATED";
        try {
            var res = JobApplicationActivity.create({
                job_application_id: jobAppId,
                ip_address: "",
                activity_type: String(activityType || fallbackType).trim() || fallbackType,
                path: pathText !== undefined && pathText !== null ? String(pathText).trim() : "",
                user_agent: userAgent !== undefined && userAgent !== null ? String(userAgent).trim() : "",
                notes: String(noteText || "").trim().slice(0, 500),
                activity_date: new Date().toISOString(),
                status: Number(statusId)
            });
            if (res && res.status) return { ok: true, id: res.data && res.data.id };
            return { ok: false, error: String((res && res.message) || "Could not record activity status.") };
        } catch (err) {
            return { ok: false, error: String((err && err.message) || err).slice(0, 200) };
        }
    }

    _persistJobApplicationSections(jobAppId, rawSections) {
        var result = { sectionsCreated: 0, itemsCreated: 0, errors: [] };
        if (!jobAppId || !Array.isArray(rawSections) || rawSections.length === 0) {
            return result;
        }
        if (typeof JobApplicationSection === "undefined" || !JobApplicationSection || typeof JobApplicationSection.create !== "function") {
            result.errors.push("Model JobApplicationSection tidak tersedia.");
            return result;
        }
        var canCreateItems = typeof JobApplicationSectionItem !== "undefined" && JobApplicationSectionItem && typeof JobApplicationSectionItem.create === "function";
        var maxSections = Math.min(rawSections.length, 20);
        for (var i = 0; i < maxSections; i++) {
            try {
                var sec = rawSections[i];
                if (!sec || typeof sec !== "object") continue;
                var sectionType = String(sec.section_type || sec.sectionType || "TEXT").trim().slice(0, 255) || "TEXT";
                var title = String(sec.title || sectionType).trim().slice(0, 255) || "Deskripsi Pekerjaan";
                var visibility = Number(sec.visibility);
                if (!Number.isFinite(visibility)) visibility = 1;
                var displayOrder = Number(sec.display_order || sec.displayOrder);
                if (!Number.isFinite(displayOrder) || displayOrder < 1) displayOrder = i + 1;

                var secRes = JobApplicationSection.create({
                    job_application_id: jobAppId,
                    section_type: sectionType,
                    title: title,
                    visibility: visibility,
                    display_order: displayOrder
                });
                if (!secRes || !secRes.status || !secRes.data || secRes.data.id === undefined || secRes.data.id === null || secRes.data.id === "") {
                    result.errors.push("Section[" + i + "] (" + sectionType + "): " + String((secRes && secRes.message) || "gagal dibuat"));
                    continue;
                }
                var sectionId = secRes.data.id;
                result.sectionsCreated += 1;

                var items = Array.isArray(sec.items) ? sec.items : [];
                if (items.length > 0 && !canCreateItems) {
                    result.errors.push("Model JobApplicationSectionItem tidak tersedia untuk section " + sectionType);
                    continue;
                }
                var maxItems = Math.min(items.length, 50);
                for (var j = 0; j < maxItems; j++) {
                    try {
                        var item = items[j];
                        if (!item || typeof item !== "object") continue;
                        var content = String(item.content || "").trim();
                        if (!content) continue;
                        var itemType = String(item.item_type || item.itemType || "PARAGRAPH").trim() || "PARAGRAPH";
                        var itemOrder = Number(item.display_order || item.displayOrder);
                        if (!Number.isFinite(itemOrder) || itemOrder < 1) itemOrder = j + 1;

                        var itemRes = JobApplicationSectionItem.create({
                            job_application_section_id: sectionId,
                            item_type: itemType,
                            content: content.slice(0, 4000),
                            display_order: itemOrder
                        });
                        if (itemRes && itemRes.status) {
                            result.itemsCreated += 1;
                        } else {
                            result.errors.push("Item[" + i + "." + j + "]: " + String((itemRes && itemRes.message) || "gagal dibuat"));
                        }
                    } catch (itemErr) {
                        result.errors.push("Item[" + i + "." + j + "]: " + String((itemErr && itemErr.message) || itemErr).slice(0, 120));
                    }
                }
            } catch (secErr) {
                result.errors.push("Section[" + i + "]: " + String((secErr && secErr.message) || secErr).slice(0, 120));
            }
        }
        return result;
    }

    _handleScheduledScanJobsMatched(body) {
        var jobs = Array.isArray(body && body.jobs) ? body.jobs : [];
        var jobId = String(this._pickField(body, ["jobId", "job_id"]) || "scheduled-scan").trim();
        var runId = String(this._pickField(body, ["runId", "run_id"]) || "").trim();
        var portalKeyFallback = String(this._pickField(body, ["portalKey", "portal_key"]) || jobId).trim();

        var createdCount = 0;
        var duplicateCount = 0;
        var companiesCreatedCount = 0;
        var errorCompanyCount = 0;
        var errorJobCount = 0;
        var errorSamples = [];
        var itemResults = [];

        var lock = null;
        if (typeof LockService !== "undefined" && LockService && typeof LockService.getScriptLock === "function") {
            try {
                lock = LockService.getScriptLock();
                lock.waitLock(25000);
            } catch (lockErr) {
                lock = null;
            }
        }

        try {
            var companyCache = {};
            for (var i = 0; i < jobs.length; i++) {
                var item = jobs[i];
                if (!item || typeof item !== "object") continue;
                var itemPayload = {};
                var keys = Object.keys(item);
                for (var k = 0; k < keys.length; k++) {
                    itemPayload[keys[k]] = item[keys[k]];
                }
                if (!itemPayload.portalKey && !itemPayload.portal_key) {
                    itemPayload.portalKey = portalKeyFallback;
                }
                var res = this._handleJobDiscovered(itemPayload, { suppressFcm: true, skipLock: true, companyCache: companyCache });
                var resData = (res && res.data) || {};
                itemResults.push({
                    title: String(itemPayload.title || ""),
                    company: String(itemPayload.company || ""),
                    status: Boolean(res && res.status),
                    code: res && res.code ? res.code : 500,
                    duplicate: Boolean(resData.duplicate),
                    company_created: Boolean(resData.company_created),
                    id: resData.id || null,
                    stage: resData.stage || null,
                    message: res && res.message ? res.message : ""
                });

                if (res && res.status) {
                    if (resData.duplicate) {
                        duplicateCount += 1;
                    } else {
                        createdCount += 1;
                        if (resData.company_created) companiesCreatedCount += 1;
                    }
                } else {
                    if (resData.stage === "company") errorCompanyCount += 1;
                    else errorJobCount += 1;
                    if (errorSamples.length < 3) {
                        errorSamples.push(String(res && res.message ? res.message : "Unknown error").slice(0, 120));
                    }
                }
            }
        } finally {
            if (lock && typeof lock.releaseLock === "function") {
                try {
                    lock.releaseLock();
                } catch (relErr) {
                }
            }
        }

        var totalErrors = errorCompanyCount + errorJobCount;
        var summaryNotes = [
            createdCount + " lowongan baru masuk JOB_DISCOVERED (16)",
            companiesCreatedCount + " company baru dibuat",
            duplicateCount + " duplikat dilewati"
        ];
        if (errorCompanyCount > 0) summaryNotes.push(errorCompanyCount + " error create company");
        if (errorJobCount > 0) summaryNotes.push(errorJobCount + " error create job_application");
        if (errorSamples.length > 0) summaryNotes.push("Detail: " + errorSamples.join("; "));

        var notifTitle = totalErrors > 0
            ? "Career-Ops Scan Selesai (Ada Error)"
            : "Career-Ops Scan Selesai (" + createdCount + " Baru)";
        var fcm = this._dispatchGateFcm(
            "",
            totalErrors > 0 ? "career_ops_scan_partial_error" : "career_ops_scan_synced",
            notifTitle,
            summaryNotes.join(" | "),
            {
                event: "scheduled_scan.jobs_matched",
                job_id: jobId,
                run_id: runId,
                total_received: String(jobs.length),
                created: String(createdCount),
                companies_created: String(companiesCreatedCount),
                duplicates: String(duplicateCount),
                error_company: String(errorCompanyCount),
                error_job: String(errorJobCount)
            }
        );

        return {
            status: true,
            code: 200,
            message: summaryNotes.join(" | "),
            data: {
                ok: true,
                event: "scheduled_scan.jobs_matched",
                job_id: jobId,
                run_id: runId,
                total: jobs.length,
                created: createdCount,
                companies_created: companiesCreatedCount,
                duplicates: duplicateCount,
                error_company: errorCompanyCount,
                error_job: errorJobCount,
                results: itemResults,
                fcm: fcm
            }
        };
    }

    _handleScheduledScanCompleted(body) {
        var jobId = String(this._pickField(body, ["jobId", "job_id"]) || "scheduled-scan").trim();
        var runId = String(this._pickField(body, ["runId", "run_id"]) || "").trim();
        var summary = (body && body.summary && typeof body.summary === "object") ? body.summary : {};
        var found = Number(summary.jobsFound || 0);
        var msg = "Scan " + jobId + " selesai: " + found + " ditemukan, 0 lowongan baru cocok.";
        var fcm = this._dispatchGateFcm(
            "",
            "career_ops_scan_completed",
            "Career-Ops Scan Selesai (0 Baru)",
            msg,
            {
                event: "scheduled_scan.completed",
                job_id: jobId,
                run_id: runId,
                jobs_found: String(found)
            }
        );
        return {
            status: true,
            code: 200,
            message: msg,
            data: {
                ok: true,
                event: "scheduled_scan.completed",
                job_id: jobId,
                run_id: runId,
                fcm: fcm
            }
        };
    }

    _handleAutomationError(eventName, body) {
        var data = body && body.data && typeof body.data === "object" ? body.data : body;
        var portalKey = String(this._pickField(data, ["portalKey", "portal_key"]) || "career-ops").trim();
        var errorType = String(this._pickField(data, ["errorType", "error_type"]) || "UNKNOWN").trim();
        var message = String(this._pickField(data, ["message", "error"]) || "Automation error reported").trim();

        var fcm = this._dispatchGateFcm(
            "",
            "career_ops_" + eventName,
            "Career-Ops Error: " + portalKey,
            errorType + ": " + message.slice(0, 220),
            {
                event: eventName,
                portal_key: portalKey,
                error_type: errorType,
                message: message.slice(0, 400)
            }
        );

        return {
            status: true,
            code: 200,
            message: "Automation alert received and notification sent.",
            data: {
                ok: true,
                event: eventName,
                portal_key: portalKey,
                error_type: errorType,
                fcm: fcm
            }
        };
    }

    exists(request) {
        var params = (request && request.query) || {};
        var jobHash = String(params.jobHash || params.job_hash || "").trim();
        var applyUrl = String(params.applyUrl || params.apply_url || params.url || "").trim();
        var companyName = String(params.company || params.company_name || "").trim();
        var title = String(params.title || params.position || "").trim();

        var expectedToken = CONFIG.getOptional("CAREER_OPS_CALLBACK_TOKEN", "");
        var extracted = this._extractWebhookPayload(request);
        var incomingToken = extracted.callbackToken;

        if (!expectedToken) {
            return failResponse("Callback service is not configured yet.", 500);
        }

        if (!this._constantTimeEquals(incomingToken, expectedToken)) {
            return failResponse("Unauthorized callback request.", 401);
        }

        if (!jobHash && !applyUrl && !(companyName && title)) {
            return failResponse("Please provide a job link, hash, or both company and job title.", 400);
        }

        var existingDetail = this._findExistingJobApplicationDetail(jobHash, applyUrl, companyName, title);
        if (existingDetail && existingDetail.record) {
            var existing = existingDetail.record;
            return {
                status: true,
                code: 200,
                exists: true,
                found: true,
                matched_by: existingDetail.matchedBy,
                data: {
                    exists: true,
                    found: true,
                    matched_by: existingDetail.matchedBy,
                    id: existing.id,
                    position: existing.position || "",
                    company_id: existing.company_id || "",
                    activity_status: 16
                }
            };
        }

        return {
            status: true,
            code: 200,
            exists: false,
            found: false,
            matched_by: null,
            data: {
                exists: false,
                found: false,
                matched_by: null,
                id: null
            }
        };
    }

    markApplied(request) {
        var id = request && request.params ? request.params.id : null;
        if (!id) {
            return failResponse("Please specify which job application to update.", 400);
        }
        var record = JobApplication.find(id);
        if (!record) {
            return failResponse("Job application not found.", 404);
        }

        var body = (request && request.body) || {};
        var requested = String(body.gateStatus || body.gate_status || body.status || "APPLIED").trim().toUpperCase();
        var statusId = (typeof JobApplicationConstants !== "undefined" && typeof JobApplicationConstants.resolveStatusId === "function")
            ? (JobApplicationConstants.resolveStatusId(requested) !== null ? JobApplicationConstants.resolveStatusId(requested) : 1)
            : (requested === "SKIPPED" || requested === "SKIPPED_PRE_APPLY" || requested === "17" ? 17 : requested === "WITHDRAWN" || requested === "10" ? 10 : requested === "REJECTED" || requested === "0" ? 0 : requested === "JOB_DISCOVERED" || requested === "16" ? 16 : requested === "UNDER_REVIEW" || requested === "2" ? 2 : 1);
        var defaultNote = (typeof JobApplicationConstants !== "undefined" && typeof JobApplicationConstants.getDefaultNote === "function")
            ? JobApplicationConstants.getDefaultNote(statusId)
            : (statusId === 1
                ? "Application submitted and logged."
                : statusId === 16
                    ? "Job discovered via Career-Ops; awaiting candidate review before applying."
                    : statusId === 17
                        ? "Skipped during candidate review prior to applying."
                        : statusId === 10
                            ? "Application withdrawn by candidate."
                            : statusId === 0
                                ? "Application was not selected to proceed."
                                : "Application is currently under review by the recruitment team.");
        var updatePayload = {};
        if (statusId === 1) {
            var hasCvUrl = record.cv_url && String(record.cv_url).trim() !== "";
            if (!hasCvUrl) {
                var hasNodeProcess = typeof process !== "undefined" &&
                    process !== null &&
                    typeof process.versions === "object" &&
                    Boolean(process.versions.node);
                var missingGasDocApis = typeof DriveApp === "undefined" || typeof DocumentApp === "undefined";
                var isLocalNodeRuntime = hasNodeProcess || missingGasDocApis;

                if (!isLocalNodeRuntime) {
                    var jobIdentity = String(record.job_identity || body.job_identity || "").trim();
                    var companyName = String(record.company_name || body.company_name || "").trim();
                    if (!companyName && record.company_id && typeof Company !== "undefined") {
                        var company = Company.find(record.company_id);
                        if (company && company.name) {
                            companyName = String(company.name).trim();
                        }
                    }

                    var generateCVPdf = CvGeneratorService.generate(jobIdentity, companyName);
                    if (!generateCVPdf || !generateCVPdf.status) {
                        var genMessage = (generateCVPdf && generateCVPdf.message !== undefined)
                            ? "Generate CV PDF Error: " + generateCVPdf.message
                            : "Generate CV PDF Error: unknown error";
                        return failResponse(genMessage, 500);
                    }
                    if (!generateCVPdf.output) {
                        return failResponse("Could not generate the CV PDF right now. Please try again.", 500);
                    }

                    updatePayload.cv_url = generateCVPdf.output;
                    updatePayload.cv_origin_filename = generateCVPdf.fileName;
                }
            }

            if (!record.applied_at || String(record.applied_at).trim() === "") {
                updatePayload.applied_at = new Date().toISOString().slice(0, 10);
            }
        }

        var manualActivityType = (typeof JobApplicationConstants !== "undefined" && JobApplicationConstants.ACTIVITY_TYPES)
            ? JobApplicationConstants.ACTIVITY_TYPES.JOB_UPDATED
            : "JOB_UPDATED";
        var actRes = this._createActivityStatus(id, statusId, body.notes || defaultNote, "", manualActivityType, "");
        if (!actRes.ok) {
            return failResponse(actRes.error || "Could not update job status. Please try again.", 500);
        }

        if (Object.keys(updatePayload).length > 0) {
            JobApplication.update(id, updatePayload);
        }

        return {
            status: true,
            code: 200,
            message: "Job status updated to " + ((typeof JobApplicationConstants !== "undefined" && typeof JobApplicationConstants.getStatusLabel === "function") ? JobApplicationConstants.getStatusLabel(statusId) : (statusId === 1 ? "Applied" : statusId === 17 ? "Skipped" : "Updated")) + ".",
            data: {
                id: id,
                status: statusId,
                activity_id: actRes.id || null,
                cv_url: updatePayload.cv_url || record.cv_url || null,
                cv_origin_filename: updatePayload.cv_origin_filename || record.cv_origin_filename || null
            }
        };
    }

    skip(request) {
        var req = request || {};
        var body = Object.assign({}, req.body || {}, { status: 17, gateStatus: "SKIPPED_PRE_APPLY" });
        return this.markApplied({ params: req.params || {}, body: body });
    }
}
