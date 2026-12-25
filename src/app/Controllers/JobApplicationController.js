class JobApplicationController extends Controller {
    index(request) {
        var params = {};
        var rawAll = (request && typeof request.all === "function") ? request.all() : (request || {});
        for (var k in rawAll) {
            if (Object.prototype.hasOwnProperty.call(rawAll, k)) {
                params[k] = rawAll[k];
            }
        }

        // Extract filter[activity_status] (or legacy gate_status) before passing to datatable
        var rawStatusFilter = null;
        if (params["filter[activity_status]"] !== undefined && params["filter[activity_status]"] !== "") {
            rawStatusFilter = params["filter[activity_status]"];
            delete params["filter[activity_status]"];
        } else if (params["filter[gate_status]"] !== undefined && params["filter[gate_status]"] !== "") {
            rawStatusFilter = params["filter[gate_status]"];
            delete params["filter[gate_status]"];
        }

        if (params.filter && typeof params.filter === "object") {
            var cleanFilter = {};
            for (var fk in params.filter) {
                if (!Object.prototype.hasOwnProperty.call(params.filter, fk)) continue;
                if (fk === "activity_status" || fk === "gate_status") {
                    if (rawStatusFilter === null && params.filter[fk] !== undefined && params.filter[fk] !== "") {
                        rawStatusFilter = params.filter[fk];
                    }
                    continue;
                }
                cleanFilter[fk] = params.filter[fk];
            }
            params.filter = cleanFilter;
        }

        var query = JobApplication.with([
            "company",
            "job_application_sections.job_application_section_items",
            "job_application_activities.job_application_activity_location"
        ]);

        if (rawStatusFilter !== null && String(rawStatusFilter).trim() !== "") {
            var targetStatusId = this._resolveActivityStatusFilter(rawStatusFilter);
            if (targetStatusId !== null) {
                var matchedIds = this._getJobApplicationIdsByLatestActivityStatus(targetStatusId);
                if (matchedIds.length === 0) {
                    var drawVal = parseInt(params.draw, 10) || 0;
                    var pageVal = Math.max(1, parseInt(params.page, 10) || 1);
                    var perPageVal = Math.max(1, parseInt(params.per_page || params.length, 10) || 10);
                    return {
                        status: true,
                        code: 200,
                        draw: drawVal,
                        recordsTotal: 0,
                        recordsFiltered: 0,
                        data: [],
                        meta: { total: 0, page: pageVal, per_page: perPageVal, last_page: 1 }
                    };
                }
                query = query.whereIn("id", matchedIds);
            }
        }

        return query.datatable(params);
    }

    _resolveActivityStatusFilter(rawValue) {
        if (typeof JobApplicationConstants !== "undefined" && typeof JobApplicationConstants.resolveStatusId === "function") {
            return JobApplicationConstants.resolveStatusId(rawValue);
        }
        var str = String(rawValue === undefined || rawValue === null ? "" : rawValue).trim().toUpperCase();
        if (str === "") return null;
        if (str === "JOB_DISCOVERED" || str === "PENDING_REVIEW") return 16;
        if (str === "SKIPPED_PRE_APPLY" || str === "SKIPPED") return 17;
        if (str === "UNDER_REVIEW") return 2;
        if (str === "APPLIED") return 1;
        if (str === "WITHDRAWN") return 10;
        if (str === "REJECTED") return 0;
        var parsed = parseInt(str, 10);
        return isNaN(parsed) ? null : parsed;
    }

    _getJobApplicationIdsByLatestActivityStatus(targetStatusId) {
        var activities = [];
        try {
            activities = JobApplicationActivity.get();
        } catch (err) {
            activities = [];
        }
        if (!Array.isArray(activities)) activities = [];

        var latestByJob = {};
        for (var i = 0; i < activities.length; i++) {
            var act = activities[i];
            if (!act || act.deleted_at) continue;
            var jobId = act.job_application_id;
            if (jobId === undefined || jobId === null || jobId === "") continue;
            var key = String(jobId);

            var tsRaw = act.updated_at || act.activity_date || act.created_at || "";
            var ts = tsRaw ? new Date(tsRaw).getTime() : 0;
            if (isNaN(ts)) ts = 0;
            var actId = Number(act.id) || 0;

            var prev = latestByJob[key];
            if (!prev || ts > prev.ts || (ts === prev.ts && actId >= prev.actId)) {
                latestByJob[key] = {
                    jobId: jobId,
                    status: Number(act.status),
                    ts: ts,
                    actId: actId
                };
            }
        }

        var matched = [];
        for (var jk in latestByJob) {
            if (!Object.prototype.hasOwnProperty.call(latestByJob, jk)) continue;
            if (latestByJob[jk].status === targetStatusId) {
                matched.push(latestByJob[jk].jobId);
                var numId = Number(latestByJob[jk].jobId);
                if (!isNaN(numId) && String(numId) === jk) {
                    matched.push(numId);
                }
            }
        }

        var unique = [];
        var seen = {};
        for (var u = 0; u < matched.length; u++) {
            var uk = typeof matched[u] + ":" + String(matched[u]);
            if (!seen[uk]) {
                seen[uk] = true;
                unique.push(matched[u]);
            }
        }
        return unique;
    }

    store(request) {
        var data = request.all();
        var validation = Validator.make(data, {
            job_identity: "required|string|unique:job_applications,job_identity",
            cv_url: "nullable|string",
            company_id: "required|int|exists:companies,id",
            position: "required|string",
            job_type: "required|string",
            location: "required|string",
            source: "required|string",
            apply_in: "required|string",
            applied_at: "required|string",
            salary: "required|num",
            notes: "nullable|string",
        });
        if (validation.fails()) {
            return failResponse("Validation failed.", 422, { errors: validation.errors() });
        }

        var jobIdentity = String(data.job_identity || "").trim();
        var companyName = data.company_name ? String(data.company_name).trim() : "";

        if (!companyName && data.company_id) {
            var company = Company.find(data.company_id);
            if (company && company.name) {
                companyName = String(company.name).trim();
            }
        }

        var hasNodeProcess = typeof process !== "undefined" &&
            process !== null &&
            typeof process.versions === "object" &&
            Boolean(process.versions.node);

        var missingGasDocApis = typeof DriveApp === "undefined" || typeof DocumentApp === "undefined";
        var isLocalNodeRuntime = hasNodeProcess || missingGasDocApis;

        if (!isLocalNodeRuntime) {
            var generateCVPdf = CvGeneratorService.generate(jobIdentity, companyName);
            if (!generateCVPdf || !generateCVPdf.status) {
                var message = (generateCVPdf && generateCVPdf.message !== undefined)
                    ? "Generate CV PDF Error: " + generateCVPdf.message
                    : "Generate CV PDF Error: unknown error";
                return failResponse(message, 500);
            }

            if (!generateCVPdf.output) {
                return failResponse("Generate CV PDF Error: output pdf URL does not exist!", 500);
            }

            data.cv_url = generateCVPdf.output;
            data.cv_origin_filename = generateCVPdf.fileName;
        }

        var result = JobApplication.create(data);
        if (!result || !result.status) {
            return result;
        }

        var insertedData = (result.data && typeof result.data === "object") ? result.data : {};
        var insertedId = insertedData.id !== undefined ? insertedData.id : null;

        if (insertedId !== null) {
            JobApplicationActivity.create({
                job_application_id: insertedId,
                activity_type: "JOB_CREATED",
                notes: "First activity",
                activity_date: new Date().toISOString(),
                status: 1,
            });
        }

        return result;
    }

    show(request, id) {
        var item = JobApplication.with([
            "company",
            "job_application_sections.job_application_section_items",
            "job_application_activities.job_application_activity_location"
        ]).find(id);
        if (!item) {
            return failResponse("Job application not found.", 404);
        }

        return { status: true, code: 200, data: item };
    }

    update(request, id) {
        var item = JobApplication.find(id);
        if (!item) {
            return failResponse("Job application not found.", 404);
        }

        var data = request.except(['job_identity']);
        var validation = Validator.make(data, {
            cv_url: "nullable|string",
            company_id: "required|int|exists:companies,id",
            position: "required|string",
            job_type: "required|string",
            location: "required|string",
            source: "required|string",
            apply_in: "required|string",
            applied_at: "required|string",
            salary: "required|num",
            notes: "nullable|string",
        });
        if (validation.fails()) {
            return failResponse("Validation failed.", 422, { errors: validation.errors() });
        }

        return item.update(data);
    }

    destroy(request, id) {
        var item = JobApplication.find(id);
        if (!item) {
            return failResponse("Job application not found.", 404);
        }

        return item.delete();
    }

    restore(request, id) {
        const jobApplication = JobApplication.onlyTrashed().find(id);
        if (!jobApplication) {
            return failResponse("Trashed job application not found.", 404);
        }

        return JobApplication.restore(jobApplication.id);
    }

    forceDelete(request, id) {
        const jobApplication = JobApplication.withTrashed().find(id);
        if (!id || !jobApplication) {
            return failResponse("Job application not found.", 404);
        }

        return JobApplication.forceDelete(jobApplication.id);
    }

    _dispatchGhostedNotification(jobApplication, activityRecord, previousStatus, daysInactive) {
        try {
            var companyName = "";
            if (jobApplication.company && jobApplication.company.name) {
                companyName = String(jobApplication.company.name).trim();
            } else if (jobApplication.company_id) {
                var company = Company.find(jobApplication.company_id);
                if (company && company.name) {
                    companyName = String(company.name).trim();
                }
            }

            var jobIdentity = String(jobApplication.job_identity || "").trim();
            var position = String(jobApplication.position || "").trim();
            var targetLabel = position || jobIdentity || ("#" + jobApplication.id);
            var companySuffix = companyName ? (" di " + companyName) : "";
            var identitySuffix = jobIdentity ? (" (" + jobIdentity + ")") : "";

            var title = "Ghosted: " + (companyName || jobIdentity || ("Job #" + jobApplication.id));
            var body = "Lamaran " + targetLabel + companySuffix + identitySuffix +
                " ditandai tidak ada response selama " + daysInactive + " hari terakhir.";

            var activityId = (activityRecord && activityRecord.id !== undefined) ? activityRecord.id : "";
            var dataPayload = {
                route: "/job-application/detail",
                job_identity: jobIdentity,
                job_application_id: jobApplication.id,
                activity_id: activityId,
                previous_status: previousStatus,
                status: 12,
                days_inactive: daysInactive
            };

            var notifRes = Notification.create({
                type: "job_ghosted",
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

            return {
                status: true,
                notification_id: notifRes.data.id,
                job_id: dispatchRes.job ? dispatchRes.job.id : null
            };
        } catch (err) {
            return {
                status: false,
                message: err && err.message ? err.message : String(err)
            };
        }
    }

    markGhostedApplications(request) {
        var excludedStatuses = [0, 9, 10, 11, 12, 13, 15];
        var thresholdDays = 30;
        var thresholdMs = thresholdDays * 24 * 60 * 60 * 1000;
        var now = new Date();
        var nowMs = now.getTime();
        var self = this;

        var rawApplications = JobApplication.with(["company", "job_application_activities"]).get();
        var applications = Array.isArray(rawApplications)
            ? rawApplications
            : (rawApplications && Array.isArray(rawApplications.data) ? rawApplications.data : []);

        var checkedCount = 0;
        var updatedIds = [];
        var notifications = [];

        for (var i = 0; i < applications.length; i++) {
            var app = applications[i];
            if (!app || app.id === undefined || app.id === null || app.deleted_at) {
                continue;
            }

            var currentAppStatus = Number(app.status);
            if (!isNaN(currentAppStatus) && excludedStatuses.indexOf(currentAppStatus) !== -1) {
                continue;
            }

            checkedCount++;

            var activities = Array.isArray(app.job_application_activities)
                ? app.job_application_activities.filter(function (act) {
                    return act && !act.deleted_at;
                })
                : [];

            if (activities.length === 0) {
                continue;
            }

            activities.sort(function (a, b) {
                var dateA = self._parseActivityDate(a.activity_date, a.created_at);
                var dateB = self._parseActivityDate(b.activity_date, b.created_at);
                var timeA = dateA ? dateA.getTime() : 0;
                var timeB = dateB ? dateB.getTime() : 0;
                if (timeB !== timeA) {
                    return timeB - timeA;
                }
                return (Number(b.id) || 0) - (Number(a.id) || 0);
            });

            var latestActivity = activities[0];
            var latestStatus = Number(latestActivity.status);
            if (isNaN(latestStatus) || excludedStatuses.indexOf(latestStatus) !== -1) {
                continue;
            }

            var latestActivityDate = this._parseActivityDate(
                latestActivity.activity_date,
                latestActivity.created_at
            );
            if (!latestActivityDate) {
                continue;
            }

            var diffMs = nowMs - latestActivityDate.getTime();
            if (diffMs >= thresholdMs) {
                var record = JobApplication.find(app.id);
                if (record) {
                    record.update({ status: 12 });
                }

                var activityRes = JobApplicationActivity.create({
                    job_application_id: app.id,
                    activity_type: "JOB_AUTO",
                    notes: "Automatically marked as Ghosted / No Response after 30 days of inactivity.",
                    activity_date: now.toISOString(),
                    status: 12,
                });

                var createdActivity = (activityRes && activityRes.data && typeof activityRes.data === "object")
                    ? activityRes.data
                    : null;
                var daysInactive = Math.floor(diffMs / (24 * 60 * 60 * 1000));
                var notifMeta = this._dispatchGhostedNotification(
                    app,
                    createdActivity,
                    latestStatus,
                    daysInactive
                );

                updatedIds.push(app.id);
                notifications.push({
                    job_application_id: app.id,
                    job_identity: app.job_identity || "",
                    notification: notifMeta
                });
            }
        }

        return {
            status: true,
            code: 200,
            message: updatedIds.length + " job application(s) marked as Ghosted / No Response.",
            data: {
                checked: checkedCount,
                updated_count: updatedIds.length,
                updated_ids: updatedIds,
                notifications: notifications,
            },
        };
    }

    _isSheetUsLocale() {
        try {
            if (typeof SpreadsheetApp !== "undefined" && SpreadsheetApp.getActiveSpreadsheet) {
                var ss = SpreadsheetApp.getActiveSpreadsheet();
                if (ss && ss.getSpreadsheetLocale) {
                    var locale = String(ss.getSpreadsheetLocale() || "").toLowerCase();
                    if (locale.indexOf("en_us") === 0 || locale === "en") {
                        return true;
                    }
                    if (locale) {
                        return false;
                    }
                }
            }
        } catch (e) {}
        return true;
    }

    _parseActivityDate(value, referenceCreatedAt) {
        if (!value) {
            return null;
        }
        if (value instanceof Date) {
            return isNaN(value.getTime()) ? null : value;
        }
        if (typeof value === "number") {
            var fromNumber = new Date(value);
            return isNaN(fromNumber.getTime()) ? null : fromNumber;
        }

        var raw = String(value).trim();
        if (!raw) {
            return null;
        }

        var slashMatch = raw.match(/^(\d{1,2})\/(\d{1,2})\/(\d{4})(?:[ T](\d{1,2}):(\d{2})(?::(\d{2}))?)?$/);
        if (slashMatch) {
            var part1 = parseInt(slashMatch[1], 10);
            var part2 = parseInt(slashMatch[2], 10);
            var year = parseInt(slashMatch[3], 10);
            var hour = slashMatch[4] ? parseInt(slashMatch[4], 10) : 0;
            var minute = slashMatch[5] ? parseInt(slashMatch[5], 10) : 0;
            var second = slashMatch[6] ? parseInt(slashMatch[6], 10) : 0;

            var asDayFirst = (part2 >= 1 && part2 <= 12 && part1 >= 1 && part1 <= 31)
                ? new Date(year, part2 - 1, part1, hour, minute, second)
                : null;
            var asMonthFirst = (part1 >= 1 && part1 <= 12 && part2 >= 1 && part2 <= 31)
                ? new Date(year, part1 - 1, part2, hour, minute, second)
                : null;

            if (asDayFirst && !asMonthFirst) {
                return asDayFirst;
            }
            if (asMonthFirst && !asDayFirst) {
                return asMonthFirst;
            }
            if (asDayFirst && asMonthFirst) {
                if (referenceCreatedAt) {
                    var refDate = new Date(referenceCreatedAt);
                    if (!isNaN(refDate.getTime())) {
                        var diffDayFirst = Math.abs(asDayFirst.getTime() - refDate.getTime());
                        var diffMonthFirst = Math.abs(asMonthFirst.getTime() - refDate.getTime());
                        return diffMonthFirst <= diffDayFirst ? asMonthFirst : asDayFirst;
                    }
                }
                return this._isSheetUsLocale() ? asMonthFirst : asDayFirst;
            }
            return null;
        }

        var textMonthMatch = raw.match(/^(\d{1,2})[-\s]([a-zA-Z]{3,})[-\s](\d{4})(?:[ T](\d{1,2}):(\d{2})(?::(\d{2}))?)?/);
        if (textMonthMatch) {
            var monthMap = {
                jan: 0, january: 0, januari: 0,
                feb: 1, february: 1, februari: 1,
                mar: 2, march: 2, maret: 2,
                apr: 3, april: 3,
                may: 4, mei: 4,
                jun: 5, june: 5, juni: 5,
                jul: 6, july: 6, juli: 6,
                aug: 7, august: 7, agt: 7, agustus: 7,
                sep: 8, sept: 8, september: 8,
                oct: 9, october: 9, okt: 9, oktober: 9,
                nov: 10, november: 10,
                dec: 11, december: 11, des: 11, desember: 11
            };
            var mKey = textMonthMatch[2].toLowerCase();
            if (monthMap[mKey] !== undefined) {
                var d = parseInt(textMonthMatch[1], 10);
                var y = parseInt(textMonthMatch[3], 10);
                var h = textMonthMatch[4] ? parseInt(textMonthMatch[4], 10) : 0;
                var min = textMonthMatch[5] ? parseInt(textMonthMatch[5], 10) : 0;
                var sec = textMonthMatch[6] ? parseInt(textMonthMatch[6], 10) : 0;
                var parsedTextMonth = new Date(y, monthMap[mKey], d, h, min, sec);
                return isNaN(parsedTextMonth.getTime()) ? null : parsedTextMonth;
            }
        }

        var normalized = raw.indexOf(" ") !== -1 && raw.indexOf("T") === -1
            ? raw.replace(" ", "T")
            : raw;
        var parsed = new Date(normalized);
        return isNaN(parsed.getTime()) ? null : parsed;
    }
}

function triggerMarkGhostedApplications() {
    var controller = new JobApplicationController();
    var result = controller.markGhostedApplications();

    if (
        result &&
        result.status &&
        result.data &&
        Number(result.data.updated_count) > 0 &&
        typeof QueueWorkerService !== "undefined" &&
        typeof QueueWorkerService.work === "function"
    ) {
        var batchSize = Math.min(20, Math.max(5, Number(result.data.updated_count)));
        result.data.worker = QueueWorkerService.work({ batchSize: batchSize });
    }

    return result;
}
