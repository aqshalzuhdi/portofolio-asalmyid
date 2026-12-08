class JobApplicationActivityController extends Controller {
    index(request) {
        return JobApplicationActivity.with([
            "job_application.company",
            "job_application_activity_locations"
        ]).datatable(request);
    }

    store(request) {
        var data = request.all();
        var validation = Validator.make(data, {
            job_application_id: "required|int|exists:job_applications,id",
            ip_address: "nullable|string",
            activity_type: "required|string",
            path: "nullable|string",
            user_agent: "nullable|string",
            notes: "nullable|string",
            activity_date: "required|datetime",
            status: "required|int"
        });
        if (validation.fails()) {
            return failResponse("Validation failed.", 422, { errors: validation.errors() });
        }

        return JobApplicationActivity.create(data);
    }

    show(request, id) {
        var item = JobApplicationActivity.with([
            "job_application.company",
            "job_application_activity_locations"
        ]).find(id);
        if (!item) {
            return failResponse("JobApplicationActivity not found.", 404);
        }

        return { status: true, code: 200, data: item };
    }

    update(request, id) {
        var item = JobApplicationActivity.find(id);
        if (!item) {
            return failResponse("JobApplicationActivity not found.", 404);
        }

        var data = request.all();
        var validation = Validator.make(data, {
            job_application_id: "required|int|exists:job_applications,id",
            ip_address: "nullable|string",
            activity_type: "required|string",
            path: "nullable|string",
            user_agent: "nullable|string",
            notes: "nullable|string",
            activity_date: "required|datetime",
            status: "required|int"
        });
        if (validation.fails()) {
            return failResponse("Validation failed.", 422, { errors: validation.errors() });
        }

        return item.update(data);
    }

    destroy(request, id) {
        var item = JobApplicationActivity.find(id);
        if (!item) {
            return failResponse("JobApplicationActivity not found.", 404);
        }

        return item.delete();
    }

    restore(request, id) {
        const jobApplicationActivity = JobApplicationActivity.onlyTrashed().find(id);
        if (!jobApplicationActivity) {
            return failResponse("Trashed job application activity not found.", 404);
        }

        return JobApplicationActivity.restore(jobApplicationActivity.id);
    }

    forceDelete(request, id) {
        const jobApplicationActivity = JobApplicationActivity.withTrashed().find(id);
        if (!id || !jobApplicationActivity) {
            return failResponse("Job application activity not found.", 404);
        }

        return JobApplicationActivity.forceDelete(jobApplicationActivity.id);
    }

    _isBotVisitor(userAgent) {
        if (!userAgent || typeof userAgent !== "string") return false;
        return JobApplicationActivityController.BOT_UA_REGEX.test(userAgent.trim());
    }

    _isPublicIp(ip) {
        if (!ip || typeof ip !== "string") return false;
        var cleanIp = ip.trim();
        if (!cleanIp || cleanIp.toLowerCase() === "unknown") return false;

        var ipv4Match = cleanIp.match(/^(\d{1,3})\.(\d{1,3})\.(\d{1,3})\.(\d{1,3})$/);
        if (ipv4Match) {
            var a = parseInt(ipv4Match[1], 10);
            var b = parseInt(ipv4Match[2], 10);
            var c = parseInt(ipv4Match[3], 10);
            var d = parseInt(ipv4Match[4], 10);

            if (a > 255 || b > 255 || c > 255 || d > 255) return false;
            if (a === 0 || a === 10 || a === 127) return false;
            if (a === 169 && b === 254) return false;
            if (a === 172 && b >= 16 && b <= 31) return false;
            if (a === 192 && b === 168) return false;
            if (a === 100 && b >= 64 && b <= 127) return false;
            if (a >= 224) return false;
            return true;
        }

        // Filter IPv6 loopback, link-local, dan unique local (fc00::/7)
        if (cleanIp.indexOf(":") !== -1) {
            var lower = cleanIp.toLowerCase();
            if (lower === "::1" || lower === "::") return false;
            if (/^(fe80|fc|fd)/i.test(lower)) return false;
            return true;
        }

        return false;
    }

    _cleanCellValue(val) {
        return (val === null || val === undefined) ? "" : val;
    }

    _findRecentIpSnapshot(ip) {
        if (!ip) return null;

        var latest = JobApplicationActivityLocation
            .where("ip_address", ip)
            .latest("id")
            .first();

        if (!latest || !latest.created_at) return null;

        var lastTime = new Date(latest.created_at).getTime();
        if (isNaN(lastTime)) return null;

        if ((new Date().getTime() - lastTime) < JobApplicationActivityController.IP_SNAPSHOT_TTL_MS) {
            return latest;
        }

        return null;
    }

    _fetchIpInfo(ip) {
        var url = "https://ip-info.com/json?ip=" + encodeURIComponent(ip);
        var response = UrlFetchApp.fetch(url, {
            method: "get",
            muteHttpExceptions: true,
            headers: {
                "Accept": "application/json",
                "User-Agent": "Mozilla/5.0 (compatible; AsalMyIdTracker/1.0)"
            }
        });

        var code = response.getResponseCode();
        var rawText = response.getContentText();
        if (code !== 200 || !rawText) {
            return { ok: false, error: "HTTP " + code + ": " + String(rawText).slice(0, 120) };
        }

        try {
            var parsed = JSON.parse(rawText);
            if (!parsed || typeof parsed !== "object" || parsed.error || !parsed.ip) {
                return { ok: false, error: "Invalid JSON structure from ip-info.com" };
            }
            return { ok: true, parsed: parsed, rawText: rawText };
        } catch (parseErr) {
            return { ok: false, error: "JSON parse failed: " + String(rawText).slice(0, 120) };
        }
    }

    _buildLocationRecord(activityId, ip, geo, rawText) {
        return {
            job_application_activity_id: activityId,
            ip_address: this._cleanCellValue(geo.ip || ip),
            continent: this._cleanCellValue(geo.continent),
            country: this._cleanCellValue(geo.country),
            country_name: this._cleanCellValue(geo.country_name),
            region_code: this._cleanCellValue(geo.region_code),
            region: this._cleanCellValue(geo.region),
            city: this._cleanCellValue(geo.city),
            district: this._cleanCellValue(geo.district),
            postal: this._cleanCellValue(geo.postal),
            latitude: this._cleanCellValue(geo.latitude),
            longitude: this._cleanCellValue(geo.longitude),
            timezone: this._cleanCellValue(geo.timezone),
            asn: this._cleanCellValue(geo.asn),
            as_name: this._cleanCellValue(geo.as_name),
            isp: this._cleanCellValue(geo.isp),
            org: this._cleanCellValue(geo.org),
            connection_type: this._cleanCellValue(geo.connection_type),
            user_type: this._cleanCellValue(geo.user_type),
            is_anycast: typeof geo.is_anycast === "boolean" ? geo.is_anycast : "",
            raw_payload: rawText || JSON.stringify(geo)
        };
    }

    _recordVisitorIpLog(activityId, ipAddress) {
        try {
            if (!activityId || !this._isPublicIp(ipAddress)) {
                return { status: false, reason: "non_public_or_empty_ip" };
            }

            var cleanIp = String(ipAddress).trim();
            var locationData = null;
            var source = "api";

            var cachedSnapshot = this._findRecentIpSnapshot(cleanIp);
            if (cachedSnapshot) {
                source = "cache";
                locationData = Object.assign({}, cachedSnapshot, {
                    job_application_activity_id: activityId
                });
                delete locationData.id;
                delete locationData.created_at;
            } else {
                var apiRes = this._fetchIpInfo(cleanIp);
                if (!apiRes.ok) {
                    return { status: false, reason: "api_lookup_failed", message: apiRes.error };
                }
                locationData = this._buildLocationRecord(activityId, cleanIp, apiRes.parsed, apiRes.rawText);
            }

            var createRes = JobApplicationActivityLocation.create(locationData);
            if (!createRes || !createRes.status) {
                return {
                    status: false,
                    reason: "sheet_insert_failed",
                    message: createRes ? createRes.message : "Unknown create() error"
                };
            }

            return {
                status: true,
                source: source,
                id: createRes.data ? createRes.data.id : null
            };
        } catch (err) {
            return {
                status: false,
                reason: "exception",
                message: err && err.message ? err.message : String(err)
            };
        }
    }

    _dispatchHrViewNotification(jobApplication, activityRecord, ipLogMeta) {
        try {
            var isGuest = String(jobApplication.job_identity || "").toUpperCase() === JobApplicationActivityController.GUEST_JOB_IDENTITY;
            var companyName = "";

            if (!isGuest && jobApplication.company_id) {
                var company = Company.find(jobApplication.company_id);
                if (company && company.name) {
                    companyName = String(company.name).trim();
                }
            }

            var locationLabel = "";
            if (ipLogMeta && ipLogMeta.status && ipLogMeta.id) {
                var locRecord = JobApplicationActivityLocation.find(ipLogMeta.id);
                if (locRecord) {
                    var locParts = [];
                    if (locRecord.city) locParts.push(String(locRecord.city).trim());
                    if (locRecord.country_name) locParts.push(String(locRecord.country_name).trim());
                    locationLabel = locParts.join(", ");
                }
            }

            var visitPath = activityRecord.path || "/";
            var ipAddress = activityRecord.ip_address || "";
            var title = isGuest
                ? "Visitor Membuka Portfolio"
                : ("HR View: " + (companyName || jobApplication.job_identity));

            var body = isGuest
                ? ("Pengunjung membuka " + visitPath + (locationLabel ? " dari " + locationLabel : (ipAddress ? " (" + ipAddress + ")" : "")))
                : ("Posisi " + (jobApplication.position || jobApplication.job_identity) + " dibuka pada " + visitPath + (locationLabel ? " dari " + locationLabel : ""));

            var dataPayload = {
                route: "/job-application/detail",
                job_identity: String(jobApplication.job_identity || ""),
                job_application_id: jobApplication.id,
                activity_id: activityRecord.id,
                ip_address: ipAddress,
                path: visitPath
            };

            var notifRes = Notification.create({
                type: "hr_view",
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

            return {
                status: true,
                notification_id: notifRes.data.id,
                job_id: dispatchRes && dispatchRes.job ? dispatchRes.job.id : null
            };
        } catch (err) {
            return {
                status: false,
                message: err && err.message ? err.message : String(err)
            };
        }
    }

    hr_view(request) {
        var payload = request.except(["job_identity_id", "activity_date", "notes"]);
        var data = (payload && payload.data && typeof payload.data === "object")
            ? payload.data
            : payload;

        var validation = Validator.make(data, {
            ip_address: "required|string",
            activity_type: "required|string",
            path: "required|string",
            user_agent: "required|string",
            status: "nullable|int"
        });
        if (validation.fails()) {
            return failResponse("Validation failed.", 422, { errors: validation.errors() });
        }

        if (!data || typeof data !== "object" || Object.keys(data).length === 0) {
            return { status: false, message: "Payload must be filled!" };
        }

        var userAgent = data.user_agent || "";
        if (this._isBotVisitor(userAgent)) {
            return {
                status: false,
                message: "Ignored: Bot or crawler traffic detected."
            };
        }

        var defaultIdentity = JobApplicationActivityController.GUEST_JOB_IDENTITY;
        var jobIdentity = (data.job_identity !== undefined && data.job_identity !== null && String(data.job_identity).trim() !== "")
            ? String(data.job_identity).trim().toUpperCase()
            : defaultIdentity;

        var jobApplication = JobApplication.where("job_identity", jobIdentity).first();

        if (!jobApplication && jobIdentity !== defaultIdentity) {
            jobIdentity = defaultIdentity;
            jobApplication = JobApplication.where("job_identity", jobIdentity).first();
        }

        if (!jobApplication || !jobApplication.id) {
            return { status: false, message: "Job Application #" + jobIdentity + " not available!" };
        }

        var jobApplicationId = jobApplication.id;
        var ipAddress = data.ip_address ? String(data.ip_address).trim() : "";
        var visitPath = data.path ? String(data.path).trim() : "";

        var latestActivity = JobApplicationActivity.where({
            job_application_id: jobApplicationId,
            ip_address: ipAddress,
            path: visitPath
        }).latest("id").first();

        if (latestActivity && latestActivity.created_at) {
            var lastRecordTime = new Date(latestActivity.created_at).getTime();
            var currentTime = new Date().getTime();

            if (!isNaN(lastRecordTime) && (currentTime - lastRecordTime) < JobApplicationActivityController.ACTIVITY_TTL_MS) {
                return {
                    status: false,
                    message: "Ignored: Activity for this job was already recorded less than the specified time ago."
                };
            }
        }

        var activityData = Object.assign({}, data, {
            job_identity: jobIdentity,
            job_application_id: jobApplicationId,
            ip_address: ipAddress,
            path: visitPath,
            user_agent: userAgent,
            activity_type: data.activity_type || "PAGE_VISITED",
            activity_date: new Date().toISOString(),
            status: (data.status !== undefined) ? data.status : 3
        });

        var activityResult = JobApplicationActivity.create(activityData);

        if (activityResult && activityResult.status && activityResult.data && activityResult.data.id) {
            var ipLogMeta = this._recordVisitorIpLog(activityResult.data.id, ipAddress);
            activityResult.ip_log = ipLogMeta;
            activityResult.notification = this._dispatchHrViewNotification(jobApplication, activityResult.data, ipLogMeta);
        }

        return activityResult;
    }
}

JobApplicationActivityController.GUEST_JOB_IDENTITY = "Y7V5";
JobApplicationActivityController.ACTIVITY_TTL_MS = 5 * 60 * 1000;
JobApplicationActivityController.IP_SNAPSHOT_TTL_MS = 24 * 60 * 60 * 1000;

JobApplicationActivityController.BOT_UA_REGEX = new RegExp(
    [
        "bot", "crawl", "spider", "slurp", "mediapartners",
        "whatsapp", "facebookexternalhit", "facebot", "linkedinbot",
        "twitterbot", "telegrambot", "discordbot", "slackbot",
        "googlebot", "bingbot", "yandex", "baiduspider", "duckduckbot",
        "applebot", "pinterest", "embedly", "quora link preview",
        "showyoubot", "outbrain", "vkshare", "w3c_validator",
        "curl", "wget", "python-requests", "python-urllib",
        "axios", "node-fetch", "go-http-client", "okhttp",
        "postmanruntime", "insomnia", "headlesschrome",
        "phantomjs", "selenium", "puppeteer", "playwright"
    ].join("|"),
    "i"
);
