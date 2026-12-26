class DashboardController extends Controller {
    overview(request) {
        var applications = JobApplication.get();
        var companies = Company.get();
        var activities = JobApplicationActivity.get();

        var companyById = {};
        var validCompaniesCount = 0;
        for (var k = 0; k < companies.length; k++) {
            var comp = companies[k];
            if (!comp || comp.deleted_at) continue;
            if (comp.id !== null && comp.id !== undefined && comp.id !== "") {
                companyById[String(comp.id).trim()] = comp;
            }
            if (!this._isGuestCompany(comp)) {
                validCompaniesCount++;
            }
        }

        var validApplications = [];
        for (var v = 0; v < applications.length; v++) {
            var candidate = applications[v];
            if (!candidate || candidate.deleted_at) continue;
            var matchedCompany = candidate.company || companyById[String(candidate.company_id || "").trim()] || null;
            if (this._isGuestApplication(candidate, matchedCompany)) {
                continue;
            }
            validApplications.push(candidate);
        }

        var applicationStatus = {
            rejected: 0,
            applied: 0,
            under_review: 0,
            portfolio_review: 0,
            shortlisted: 0,
            assessment: 0,
            interview_hr: 0,
            interview_user: 0,
            offering: 0,
            hired: 0,
            withdrawn: 0,
            on_hold: 0
        };

        var appStatusHistory = {};
        for (var i = 0; i < activities.length; i++) {
            var activity = activities[i];
            if (!activity || activity.deleted_at) continue;
            if (this._isCvActivity(activity)) continue;

            var appId = activity.job_application_id;
            var statusVal = activity.status;
            if (appId === null || appId === undefined || appId === "") continue;
            if (statusVal === null || statusVal === undefined || statusVal === "") continue;

            var key = String(appId).trim();
            var statusNum = Number(statusVal);
            if (isNaN(statusNum)) continue;

            if (!appStatusHistory[key]) {
                appStatusHistory[key] = {};
            }
            appStatusHistory[key][statusNum] = true;
        }

        for (var a = 0; a < validApplications.length; a++) {
            var statuses = appStatusHistory[String(validApplications[a].id).trim()];
            if (!statuses) continue;

            var statusCodes = Object.keys(statuses);
            for (var s = 0; s < statusCodes.length; s++) {
                var statusKey = DashboardController.STATUS_KEY_MAP[Number(statusCodes[s])];
                if (statusKey && Object.prototype.hasOwnProperty.call(applicationStatus, statusKey)) {
                    applicationStatus[statusKey]++;
                }
            }
        }

        var uniqueIps = {};
        var lastCvAccessDate = null;
        var totalCvViews = 0;

        for (var j = 0; j < activities.length; j++) {
            var act = activities[j];
            if (!act || act.deleted_at) continue;
            if (!this._isCvActivity(act)) continue;
            totalCvViews++;

            if (act.ip_address) {
                uniqueIps[act.ip_address] = true;
            }

            var actDate = DateHelper.toDate(act.activity_date);
            if (actDate && (!lastCvAccessDate || actDate > lastCvAccessDate)) {
                lastCvAccessDate = actDate;
            }
        }

        var activeCvLinks = 0;
        for (var c = 0; c < validApplications.length; c++) {
            if (validApplications[c].cv_url && String(validApplications[c].cv_url).trim() !== "") {
                activeCvLinks++;
            }
        }

        return {
            status: true,
            data: {
                total_applications: validApplications.length,
                total_companies: validCompaniesCount,
                application_status: applicationStatus,
                total_cv_access: totalCvViews,
                total_cv_views: totalCvViews,
                unique_visitors: Object.keys(uniqueIps).length,
                active_cv_links: activeCvLinks,
                last_cv_access: lastCvAccessDate ? lastCvAccessDate.toISOString() : null
            }
        };
    }

    latestActivity(request) {
        var params = this._extractParams(request);
        var page = PaginationHelper.parsePage(params);
        var perPage = PaginationHelper.parsePerPage(
            params,
            DashboardController.DEFAULT_PER_PAGE,
            DashboardController.MAX_PER_PAGE
        );

        var sortField = "activity_date";
        var sortDir = "desc";
        var orderColIndex = params["order[0][column]"];
        var orderDir = params["order[0][dir]"] || "desc";

        var dtParams = Object.assign({}, params, {
            page: page,
            per_page: perPage
        });

        if (orderColIndex !== undefined && orderColIndex !== null && orderColIndex !== "") {
            var fieldMapping = {
                1: "job_application.position",
                3: "activity_date",
                4: "status"
            };
            var mappedField = fieldMapping[parseInt(orderColIndex, 10)];
            if (mappedField) {
                sortField = mappedField;
                sortDir = String(orderDir).toLowerCase() === "asc" ? "asc" : "desc";
                delete dtParams["order[0][column]"];
                delete dtParams["order[0][dir]"];
                delete dtParams["order[0][name]"];
            }
        }

        var result = JobApplicationActivity
            .where("activity_type", "!=", "JOB_CREATED")
            .groupBy("job_application.job_identity")
            .with(["job_application", "job_application.company"])
            .orderBy(sortField, sortDir)
            .datatable(dtParams);

        if (!result || result.status === false) {
            return result || { status: false, message: "Failed to retrieve latest activities" };
        }

        var hasJobApp = function (obj) {
            return Boolean(
                obj &&
                typeof obj === "object" &&
                (obj.id !== undefined && obj.id !== null && String(obj.id).trim() !== "" ||
                 obj.job_identity !== undefined && obj.job_identity !== null && String(obj.job_identity).trim() !== "")
            );
        };

        var rawData = result.data || [];
        var data = rawData.map(function (activity) {
            var itemsArray = (Array.isArray(activity.items) ? activity.items : [])
                .filter(function (item) {
                    return item && hasJobApp(item.job_application);
                });
            itemsArray.sort(function (a, b) {
                var dateA = DateHelper.parseTimestamp(a.activity_date) || 0;
                var dateB = DateHelper.parseTimestamp(b.activity_date) || 0;
                return dateB - dateA;
            });

            var latestItem = itemsArray.length > 0 ? itemsArray[0] : null;
            var jobApp = (latestItem && hasJobApp(latestItem.job_application))
                ? latestItem.job_application
                : (hasJobApp(activity.job_application) ? activity.job_application : null);
            if (!jobApp) {
                return null;
            }
            return {
                job_identity: activity.group_key || jobApp.job_identity || null,
                job_application: jobApp,
                activity_date: latestItem && latestItem.activity_date !== undefined ? latestItem.activity_date : null,
                status: latestItem && latestItem.status !== undefined ? latestItem.status : null,
                items: itemsArray
            };
        }).filter(Boolean);

        var droppedCount = Math.max(0, rawData.length - data.length);
        return {
            status: true,
            draw: Number(params.draw) || result.draw || 0,
            data: data,
            recordsTotal: Math.max(0, (result.recordsTotal || 0) - droppedCount),
            recordsFiltered: Math.max(0, (result.recordsFiltered || 0) - droppedCount),
            meta: result.meta
        };
    }

    recentCvAccess(request) {
        var params = this._extractParams(request);
        var page = PaginationHelper.parsePage(params);
        var perPage = PaginationHelper.parsePerPage(
            params,
            DashboardController.DEFAULT_PER_PAGE,
            DashboardController.MAX_PER_PAGE
        );

        var rawSort = String(params.sort || "-id").trim();
        var sortDir = rawSort.charAt(0) === "-" ? "desc" : "asc";
        var sortField = rawSort.replace(/^[+-]/, "") || "id";

        var dtParams = Object.assign({}, params, {
            page: page,
            per_page: perPage
        });
        delete dtParams.sort;

        var result = JobApplicationActivity
            .where("activity_type", "PAGE_VIEW")
            .with(["job_application", "job_application.company"])
            .orderBy(sortField, sortDir)
            .datatable(dtParams);

        if (!result || result.status === false) {
            return result || { status: false, message: "Failed to retrieve recent CV access" };
        }

        var data = (result.data || []).map(function (activity) {
            return {
                id: activity.id,
                job_application_id: activity.job_application_id,
                activity_type: activity.activity_type,
                activity_date: activity.activity_date,
                ip_address: activity.ip_address,
                path: activity.path,
                notes: activity.notes,
                status: activity.status,
                user_agent: activity.user_agent,
                time_ago: DateHelper.timeAgo(activity.activity_date),
                job_application: activity.job_application || {}
            };
        });

        return {
            status: true,
            draw: Number(params.draw) || result.draw || 0,
            data: data,
            recordsTotal: result.recordsTotal || 0,
            recordsFiltered: result.recordsFiltered || 0,
            meta: Object.assign({}, result.meta || {}, { sort: rawSort })
        };
    }

    _extractParams(request) {
        if (!request || typeof request !== "object") return {};
        if (typeof request.all === "function") {
            return Object.assign({}, request.params || {}, request.all());
        }
        if (request.params && typeof request.params === "object") {
            return Object.assign({}, request.params);
        }
        return Object.assign({}, request);
    }

    _isGuestCompany(company) {
        if (!company) return false;
        var companyName = company.name ? String(company.name).trim().toLowerCase() : "";
        return companyName === "guest visitor";
    }

    _isGuestApplication(application, company) {
        if (!application) return true;
        var jobIdentity = application.job_identity ? String(application.job_identity).trim() : "";
        var positionName = application.position ? String(application.position).trim().toLowerCase() : "";
        var resolvedCompany = company || application.company || null;
        var companyName = resolvedCompany && resolvedCompany.name
            ? String(resolvedCompany.name).trim().toLowerCase()
            : "";

        return (
            jobIdentity === "Y7V5" ||
            companyName === "guest visitor" ||
            positionName === "guest visitor"
        );
    }

    _isCvActivity(activity) {
        var type = String(activity.activity_type || "").toUpperCase();
        return DashboardController.CV_ACTIVITY_TYPES.indexOf(type) !== -1;
    }
}

DashboardController.STATUS_KEY_MAP = (typeof JobApplicationConstants !== "undefined" && JobApplicationConstants.STATUS_KEY_MAP)
    ? JobApplicationConstants.STATUS_KEY_MAP
    : {
        0: "rejected",
        1: "applied",
        2: "under_review",
        3: "portfolio_review",
        4: "shortlisted",
        5: "assessment",
        6: "interview_hr",
        7: "interview_user",
        8: "offering",
        9: "hired",
        10: "withdrawn",
        11: "on_hold",
        12: "no_response",
        13: "talent_pool",
        14: "re_opened",
        15: "position_closed",
        16: "job_discovered",
        17: "skipped_pre_apply"
    };

DashboardController.CV_ACTIVITY_TYPES = (typeof JobApplicationConstants !== "undefined" && JobApplicationConstants.CV_ACTIVITY_TYPES)
    ? JobApplicationConstants.CV_ACTIVITY_TYPES
    : [
        "PAGE_VISITED",
        "PAGE_VIEW",
        "CV_VIEW",
        "CV_ACCESS"
    ];

DashboardController.DEFAULT_PER_PAGE = 5;
DashboardController.MAX_PER_PAGE = 100;
