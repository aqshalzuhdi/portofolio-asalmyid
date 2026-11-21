var DashboardController = {
    CONFIG: {
        sheets: {
            applications: "job_applications",
            companies: "companies",
            activities: "job_application_activities"
        },

        statusKeyMap: {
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
            11: "on_hold"
        },

        cvActivityTypes: [
            "PAGE_VISITED",
            "PAGE_VIEW",
            "CV_VIEW",
            "CV_ACCESS"
        ],

        defaultPerPage: 5,
        maxPerPage: 100
    },

    /**
     * GET ?route=dashboard_overview
     */
    overview: function () {
        var cfg = this.CONFIG;
        var applications = this._getActiveRecords(cfg.sheets.applications);
        var companies = this._getActiveRecords(cfg.sheets.companies);
        var activities = this._getActiveRecords(cfg.sheets.activities);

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

        // Ambil status dari aktivitas terbaru (ID terbesar) per lamaran
        var latestStatuses = {};
        activities.forEach(function (activity) {
            var appId = activity.job_application_id;
            var statusVal = activity.status;
            if (appId === null || appId === undefined || appId === "") return;
            if (statusVal === null || statusVal === undefined || statusVal === "") return;

            var key = String(appId).trim();
            var actId = Number(activity.id) || 0;
            if (!latestStatuses[key] || actId > latestStatuses[key].id) {
                latestStatuses[key] = { id: actId, status: Number(statusVal) };
            }
        });

        applications.forEach(function (app) {
            var latest = latestStatuses[String(app.id).trim()];
            if (!latest) return;

            var statusKey = cfg.statusKeyMap[latest.status];
            if (statusKey && applicationStatus.hasOwnProperty(statusKey)) {
                applicationStatus[statusKey]++;
            }
        });

        var self = this;
        var uniqueIps = {};
        var lastCvAccessDate = null;
        var totalCvViews = 0;

        activities.forEach(function (activity) {
            if (!self._isCvActivity(activity)) return;
            totalCvViews++;

            if (activity.ip_address) {
                uniqueIps[activity.ip_address] = true;
            }

            var actDate = DateHelper.toDate(activity.activity_date);
            if (actDate && (!lastCvAccessDate || actDate > lastCvAccessDate)) {
                lastCvAccessDate = actDate;
            }
        });

        var activeCvLinks = 0;
        applications.forEach(function (app) {
            if (app.cv_url && String(app.cv_url).trim() !== "") {
                activeCvLinks++;
            }
        });

        return {
            status: true,
            data: {
                total_applications: applications.length,
                total_companies: companies.length,
                application_status: applicationStatus,
                total_cv_access: totalCvViews,
                total_cv_views: totalCvViews,
                unique_visitors: Object.keys(uniqueIps).length,
                active_cv_links: activeCvLinks,
                last_cv_access: lastCvAccessDate ? lastCvAccessDate.toISOString() : null
            }
        };
    },

    /**
     * GET ?route=dashboard_latest_activities
     */
    latestActivities: function (ctx) {
        var cfg = this.CONFIG;
        var params = ctx.params || {};
        var queryFilters = Object.assign({}, params, params);

        var page = PaginationHelper.parsePage(params);
        var perPage = PaginationHelper.parsePerPage(params, cfg.defaultPerPage, cfg.maxPerPage);

        var sort = "-activity_date";
        var orderColIndex = params["order[0][column]"];
        var orderDir = params["order[0][dir]"] || "desc";

        if (orderColIndex !== undefined && orderColIndex !== null && orderColIndex !== "") {
            var fieldMapping = {
                1: "job_application.position",
                3: "activity_date",
                4: "status"
            };
            var targetField = fieldMapping[parseInt(orderColIndex, 10)];
            if (targetField) {
                sort = (String(orderDir).toLowerCase() === "desc" ? "-" : "") + targetField;
            }
        }

        queryFilters.activity_type = { operator: "!=", value: "JOB_CREATED" };
        queryFilters.group_by = "job_application.job_identity";
        queryFilters.with = ["job_application", "job_application.company"];
        queryFilters.sort = sort;

        var result = read(cfg.sheets.activities, queryFilters, page, perPage, sort);
        if (!result || result.status === false) {
            return result || { status: false, message: "Failed to retrieve latest activities" };
        }

        var data = (result.data || []).map(function (activity) {
            var itemsArray = activity.items || [];
            itemsArray.sort(function (a, b) {
                var dateA = DateHelper.parseTimestamp(a.activity_date) || 0;
                var dateB = DateHelper.parseTimestamp(b.activity_date) || 0;
                return dateB - dateA;
            });

            var latestItem = itemsArray.length > 0 ? itemsArray[0] : {};
            return {
                job_identity: activity.group_key,
                job_application: latestItem.job_application || activity.job_application || {},
                activity_date: latestItem.activity_date !== undefined ? latestItem.activity_date : null,
                status: latestItem.status !== undefined ? latestItem.status : null,
                items: itemsArray
            };
        });

        return {
            status: true,
            draw: Number(params.draw) || result.draw || 0,
            data: data,
            recordsTotal: result.recordsTotal || 0,
            recordsFiltered: result.recordsFiltered || 0,
            meta: result.meta
        };
    },

    /**
     * GET ?route=dashboard_recent_cv_access
     */
    recentCvAccess: function (ctx) {
        var cfg = this.CONFIG;
        var params = ctx.params || {};
        var queryFilters = params;

        var page = PaginationHelper.parsePage(params);
        var perPage = PaginationHelper.parsePerPage(params, cfg.defaultPerPage, cfg.maxPerPage);

        var sort = String(params.sort || queryFilters.sort || "-id").trim();
        queryFilters.sort = sort;
        queryFilters.activity_type = "PAGE_VIEW";
        queryFilters.with = ["job_application", "job_application.company"];

        var result = read(cfg.sheets.activities, queryFilters, page, perPage, sort);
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
            meta: Object.assign({}, result.meta || {}, { sort: sort })
        };
    },

    /**
     * ==========================================================================
     * PRIVATE HELPERS
     * ==========================================================================
     */
    _getActiveRecords: function (sheetName) {
        var rows = sheetRowsCached(sheetName);
        if (!rows || rows.length <= 1) return [];

        var headers = rows[0];
        var deletedIdx = headers.indexOf("deleted_at");
        var records = [];

        for (var r = 1; r < rows.length; r++) {
            var row = rows[r];
            if (
                deletedIdx !== -1 &&
                row[deletedIdx] !== "" &&
                row[deletedIdx] !== null &&
                row[deletedIdx] !== undefined
            ) {
                continue;
            }

            var item = {};
            for (var c = 0; c < headers.length; c++) {
                item[headers[c]] = row[c];
            }
            records.push(item);
        }

        return records;
    },

    _isCvActivity: function (activity) {
        var type = String(activity.activity_type || "").toUpperCase();
        return this.CONFIG.cvActivityTypes.indexOf(type) !== -1;
    }
};
