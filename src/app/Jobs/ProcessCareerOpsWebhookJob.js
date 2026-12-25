class ProcessCareerOpsWebhookJob {
    handle(job) {
        var payload = job && job.payload ? job.payload : {};
        if (typeof payload === "string") {
            try {
                payload = JSON.parse(payload);
            } catch (parseErr) {
                return {
                    ok: false,
                    error: "Invalid JSON payload in ProcessCareerOpsWebhookJob."
                };
            }
        }

        var eventName = String((payload && payload.event) || "").trim().toLowerCase();
        var body = payload && payload.body && typeof payload.body === "object" ? payload.body : payload;
        var ctrl = new JobApplicationTailoredCvController();

        try {
            var res;
            if (eventName === "scheduled_scan.jobs_matched") {
                res = ctrl._handleScheduledScanJobsMatched(body);
            } else if (eventName === "scheduled_scan.job_matched") {
                var singleJob = body && body.job && typeof body.job === "object" ? body.job : body;
                var singlePayload = {};
                var sKeys = Object.keys(singleJob || {});
                for (var si = 0; si < sKeys.length; si++) {
                    singlePayload[sKeys[si]] = singleJob[sKeys[si]];
                }
                if (!singlePayload.portalKey && !singlePayload.portal_key) {
                    singlePayload.portalKey = String(ctrl._pickField(body, ["portalKey", "portal_key", "jobId"]) || "career-ops").trim();
                }
                res = ctrl._handleJobDiscovered(singlePayload);
            } else if (eventName === "job_discovered") {
                res = ctrl._handleJobDiscovered(body);
            } else {
                return {
                    ok: false,
                    error: "Unsupported webhook event in queue job: " + eventName
                };
            }

            if (res && res.status) {
                return {
                    ok: true,
                    message: res.message || ("Processed " + eventName),
                    data: res.data || null
                };
            }

            return {
                ok: false,
                error: (res && res.message) ? String(res.message) : ("Failed processing " + eventName)
            };
        } catch (err) {
            return {
                ok: false,
                error: err && err.message ? String(err.message) : String(err)
            };
        }
    }
}
