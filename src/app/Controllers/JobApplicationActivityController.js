var JobApplicationActivityController = (function () {
    var _instance;

    var IP_LOG_SHEET = "job_application_activity_locations";
    var GUEST_JOB_IDENTITY = "Y7V5";
    var ACTIVITY_TTL_MS = 5 * 60 * 1000;
    var IP_SNAPSHOT_TTL_MS = 24 * 60 * 60 * 1000;

    var BOT_UA_REGEX = new RegExp(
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

    function _isBotVisitor(userAgent) {
        if (!userAgent || typeof userAgent !== "string") return false;
        return BOT_UA_REGEX.test(userAgent.trim());
    }

    function _isPublicIp(ip) {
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
            if (a === 0 || a === 10 || a === 127) return false;               // 0.0.0.0/8, 10.0.0.0/8, Loopback
            if (a === 169 && b === 254) return false;                         // Link-local
            if (a === 172 && b >= 16 && b <= 31) return false;                // 172.16.0.0/12
            if (a === 192 && b === 168) return false;                         // 192.168.0.0/16
            if (a === 100 && b >= 64 && b <= 127) return false;               // 100.64.0.0/10 (Carrier-Grade NAT)
            if (a >= 224) return false;                                       // Multicast & Reserved
            return true;
        }

        // Filter IPv6 loopback, link-local, & unique local (fc00::/7)
        if (cleanIp.indexOf(":") !== -1) {
            var lower = cleanIp.toLowerCase();
            if (lower === "::1" || lower === "::") return false;
            if (/^(fe80|fc|fd)/i.test(lower)) return false;
            return true;
        }

        return false;
    }

    function _cleanCellValue(val) {
        return (val === null || val === undefined) ? "" : val;
    }

    function _findRecentIpSnapshot(ip) {
        var existing = read(IP_LOG_SHEET, {
            ip_address: ip,
            with: "none"
        }, 1, 1, "-id");

        if (!existing || !existing.status || !Array.isArray(existing.data) || existing.data.length === 0) {
            return null;
        }

        var latest = existing.data[0];
        if (!latest || !latest.created_at) return null;

        var lastTime = new Date(latest.created_at).getTime();
        if (isNaN(lastTime)) return null;

        if ((new Date().getTime() - lastTime) < IP_SNAPSHOT_TTL_MS) {
            return latest;
        }

        return null;
    }

    function _fetchIpInfo(ip) {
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

    function _buildLocationRecord(activityId, ip, geo, rawText) {
        return {
            job_application_activity_id: activityId,
            ip_address: _cleanCellValue(geo.ip || ip),
            continent: _cleanCellValue(geo.continent),
            country: _cleanCellValue(geo.country),
            country_name: _cleanCellValue(geo.country_name),
            region_code: _cleanCellValue(geo.region_code),
            region: _cleanCellValue(geo.region),
            city: _cleanCellValue(geo.city),
            district: _cleanCellValue(geo.district),
            postal: _cleanCellValue(geo.postal),
            latitude: _cleanCellValue(geo.latitude),
            longitude: _cleanCellValue(geo.longitude),
            timezone: _cleanCellValue(geo.timezone),
            asn: _cleanCellValue(geo.asn),
            as_name: _cleanCellValue(geo.as_name),
            isp: _cleanCellValue(geo.isp),
            org: _cleanCellValue(geo.org),
            connection_type: _cleanCellValue(geo.connection_type),
            user_type: _cleanCellValue(geo.user_type),
            is_anycast: typeof geo.is_anycast === "boolean" ? geo.is_anycast : "",
            raw_payload: rawText || JSON.stringify(geo)
        };
    }

    function _recordVisitorIpLog(activityId, ipAddress) {
        try {
            if (!activityId || !_isPublicIp(ipAddress)) {
                return { status: false, reason: "non_public_or_empty_ip" };
            }

            var cleanIp = String(ipAddress).trim();
            var locationData = null;
            var source = "api";

            var cachedSnapshot = _findRecentIpSnapshot(cleanIp);
            if (cachedSnapshot) {
                source = "cache";
                locationData = Object.assign({}, cachedSnapshot, {
                    job_application_activity_id: activityId
                });
                delete locationData.id;
                delete locationData.created_at;
            } else {
                var apiRes = _fetchIpInfo(cleanIp);
                if (!apiRes.ok) {
                    return { status: false, reason: "api_lookup_failed", message: apiRes.error };
                }
                locationData = _buildLocationRecord(activityId, cleanIp, apiRes.parsed, apiRes.rawText);
            }

            var createRes = create(IP_LOG_SHEET, { data: locationData });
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

    return new Proxy({}, {
        get: function (_, prop) {
            if (!_instance) {
                _instance = BaseController.init({
                    sheet: "job_application_activities",
                    with: ['job_application_activity_locations'],

                    // Optional lifecycle hooks (beforeStore, afterStore, beforeUpdate, afterUpdate, beforeDestroy, afterDestroy):
                    // beforeStore: function (ctx) {
                    //     return { status: true };
                    // },
                    //
                    // Or override resource methods (index, store, update, destroy, restore, forceDelete):
                    // store: function (ctx) {
                    //     return this.superStore(ctx);
                    // }

                    hrView: function (ctx) {
                        var payload = ctx.payload;
                        if (!payload || payload.data === undefined) {
                            return { status: false, message: "Payload must be filled!" };
                        }

                        var data = payload.data;
                        var userAgent = data.user_agent || "";

                        if (_isBotVisitor(userAgent)) {
                            return {
                                status: false,
                                message: "Ignored: Bot or crawler traffic detected."
                            };
                        }

                        var jobIdentity = (data.job_identity !== undefined && data.job_identity !== null && String(data.job_identity).trim() !== "")
                            ? String(data.job_identity).trim().toUpperCase()
                            : GUEST_JOB_IDENTITY;

                        var jobApplication = read("job_applications", {
                            job_identity: jobIdentity,
                            with: []
                        });

                        if (!jobApplication.status) {
                            return { status: false, message: "Job Application #" + jobIdentity + " not available!" };
                        }

                        var jobApplicationId = (jobApplication.data && jobApplication.data[0] && jobApplication.data[0].id)
                            ? jobApplication.data[0].id
                            : "";

                        if (!jobApplicationId) {
                            jobIdentity = GUEST_JOB_IDENTITY;
                            jobApplication = read("job_applications", { job_identity: jobIdentity, with: [] });

                            if (!jobApplication.status || !jobApplication.data || jobApplication.data.length === 0) {
                                return { status: false, message: "Job Application not available!" };
                            }
                            jobApplicationId = (jobApplication.data[0] && jobApplication.data[0].id)
                                ? jobApplication.data[0].id
                                : "";
                        }

                        var ipAddress = data.ip_address ? String(data.ip_address).trim() : "";
                        var visitPath = data.path ? String(data.path).trim() : "";

                        var jobApplicationActivity = read("job_application_activities", {
                            job_application_id: jobApplicationId,
                            ip_address: ipAddress,
                            path: visitPath,
                            with: "none"
                        });

                        var lastCreatedAt = (jobApplicationActivity.data && jobApplicationActivity.data[0])
                            ? jobApplicationActivity.data[0].created_at
                            : null;

                        if (jobApplicationActivity.status && jobApplicationActivity.data && lastCreatedAt) {
                            var lastRecordTime = new Date(lastCreatedAt).getTime();
                            var currentTime = new Date().getTime();

                            if ((currentTime - lastRecordTime) < ACTIVITY_TTL_MS) {
                                return {
                                    status: false,
                                    message: "Ignored: Aktivitas pada job ini sudah tercatat kurang dari waktu yang telah ditentukan."
                                };
                            }
                        }

                        payload.data.job_identity = jobIdentity;
                        payload.data.job_application_id = jobApplicationId;
                        payload.data.ip_address = ipAddress;
                        payload.data.path = visitPath;
                        payload.data.user_agent = userAgent;
                        payload.data.activity_type = data.activity_type || "PAGE_VISITED";
                        payload.data.activity_date = new Date();
                        payload.data.status = (data.status !== undefined) ? data.status : 3;

                        var activityResult = create("job_application_activities", payload);

                        if (activityResult && activityResult.status && activityResult.data && activityResult.data.id) {
                            var ipLogMeta = _recordVisitorIpLog(activityResult.data.id, ipAddress);
                            activityResult.ip_log = ipLogMeta;
                        }

                        return activityResult;
                    }
                });
            }
            var val = _instance[prop];
            return typeof val === "function" ? val.bind(_instance) : val;
        }
    });
})();
