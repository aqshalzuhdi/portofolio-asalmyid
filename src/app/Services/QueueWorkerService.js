var QUEUE_HANDLER_REGISTRY = {
    SendFcmNotificationJob: () => SendFcmNotificationJob,
    ProcessCareerOpsWebhookJob: () => ProcessCareerOpsWebhookJob
};

class QueueWorkerService {
    static _getBackoffSeconds(attemptNumber) {
        if (attemptNumber === 1) return 60;
        if (attemptNumber === 2) return 180;
        return 300;
    }

    static _getRetentionDays(envKey, defaultDays) {
        var raw = "";
        if (typeof CONFIG !== "undefined" && typeof CONFIG.getOptional === "function") {
            raw = CONFIG.getOptional(envKey, "");
        }
        if (raw === "" || raw === null || raw === undefined) {
            if (typeof PropertiesService !== "undefined" && typeof PropertiesService.getScriptProperties === "function") {
                raw = PropertiesService.getScriptProperties().getProperty(envKey) || "";
            }
        }

        var trimmed = String(raw === null || raw === undefined ? "" : raw).trim();
        if (trimmed === "") {
            return defaultDays;
        }

        var parsed = parseFloat(trimmed);
        if (isNaN(parsed)) {
            return defaultDays;
        }

        return parsed > 0 ? parsed : 0;
    }

    static _parseTimestampMs(rawDate) {
        if (!rawDate) {
            return NaN;
        }
        if (rawDate instanceof Date) {
            return rawDate.getTime();
        }

        var str = String(rawDate).trim();
        if (!str) {
            return NaN;
        }

        var dmyMatch = str.match(/^(\d{1,2})[\/\-](\d{1,2})[\/\-](\d{4})(?:[T\s]+(\d{1,2}):(\d{2})(?::(\d{2}))?)?$/);
        if (dmyMatch) {
            var day = parseInt(dmyMatch[1], 10);
            var month = parseInt(dmyMatch[2], 10) - 1;
            var year = parseInt(dmyMatch[3], 10);
            var hour = parseInt(dmyMatch[4] || "0", 10);
            var minute = parseInt(dmyMatch[5] || "0", 10);
            var second = parseInt(dmyMatch[6] || "0", 10);
            return new Date(year, month, day, hour, minute, second).getTime();
        }

        var normalized = /^\d{4}-\d{2}-\d{2}\s+\d{2}:\d{2}/.test(str)
            ? str.replace(" ", "T")
            : str;

        return new Date(normalized).getTime();
    }

    static _permanentDelete(modelClass, id) {
        if (typeof modelClass.forceDelete === "function") {
            return modelClass.forceDelete(id);
        }
        return modelClass.delete(id);
    }

    static _fetchAllRecords(modelClass) {
        if (typeof modelClass.withTrashed === "function") {
            return modelClass.withTrashed().get();
        }
        return modelClass.get();
    }

    static _reclaimStaleProcessingJobs(allJobs, nowMs) {
        var staleTimeoutMs = 120000;

        for (var i = 0; i < allJobs.length; i++) {
            var job = allJobs[i];
            var status = String(job.status || "").trim().toLowerCase();
            if (status !== "processing") {
                continue;
            }

            var refTime = job.reserved_at || job.updated_at || job.created_at;
            var reservedTs = this._parseTimestampMs(refTime);
            if (!isNaN(reservedTs) && (nowMs - reservedTs) < staleTimeoutMs) {
                continue;
            }

            var attempts = parseInt(job.attempts, 10) || 1;
            var maxAttempts = parseInt(job.max_attempts, 10) || 3;
            var staleMsg = "Recovered stale processing job after execution timeout.";

            if (attempts < maxAttempts) {
                Job.update(job.id, {
                    status: "retrying",
                    available_at: new Date(nowMs).toISOString(),
                    reserved_at: "",
                    last_error: staleMsg
                });
                job.status = "retrying";
                job.available_at = new Date(nowMs).toISOString();
                job.reserved_at = "";
                job.last_error = staleMsg;
            } else {
                Job.update(job.id, {
                    status: "failed",
                    reserved_at: "",
                    last_error: staleMsg
                });
                job.status = "failed";
                job.reserved_at = "";
                job.last_error = staleMsg;
            }

            try {
                QueueLog.create({
                    job_id: job.id,
                    handler: job.handler,
                    attempt: attempts,
                    event: job.status,
                    message: staleMsg,
                    execution_ms: 0,
                    created_at: new Date(nowMs).toISOString()
                });
            } catch (_) { }
        }
    }

    static prune(options) {
        var opts = options || {};
        var skipLock = Boolean(opts.skipLock);
        var maxDeletes = parseInt(opts.maxDeletes, 10);
        if (isNaN(maxDeletes) || maxDeletes < 1) {
            maxDeletes = 25;
        }

        var lock = null;

        if (!skipLock && typeof LockService !== "undefined" && typeof LockService.getScriptLock === "function") {
            lock = LockService.getScriptLock();
            if (!lock.tryLock(5000)) {
                return {
                    status: true,
                    code: 200,
                    message: "Queue prune skipped because another worker holds the script lock.",
                    deleted_jobs: 0,
                    deleted_logs: 0
                };
            }
        }

        try {
            var jobDays = opts.jobRetentionDays !== undefined
                ? Number(opts.jobRetentionDays)
                : this._getRetentionDays("QUEUE_JOB_RETENTION_DAYS", 7);
            var logDays = opts.logRetentionDays !== undefined
                ? Number(opts.logRetentionDays)
                : this._getRetentionDays("QUEUE_LOG_RETENTION_DAYS", 7);

            var nowMs = Date.now();
            var deletedJobs = 0;
            var deletedLogs = 0;

            if (!isNaN(jobDays) && jobDays > 0) {
                var jobCutoffMs = nowMs - (jobDays * 24 * 60 * 60 * 1000);
                var jobs = this._fetchAllRecords(Job);
                var terminalStatuses = ["completed", "failed"];

                for (var i = 0; i < jobs.length; i++) {
                    if (deletedJobs >= maxDeletes) {
                        break;
                    }

                    var job = jobs[i];
                    var status = String(job.status || "").trim().toLowerCase();
                    if (terminalStatuses.indexOf(status) === -1) {
                        continue;
                    }

                    var jobRefDate = job.updated_at || job.created_at || job.available_at;
                    var jobTs = this._parseTimestampMs(jobRefDate);
                    if (!isNaN(jobTs) && jobTs <= jobCutoffMs) {
                        var delJobRes = this._permanentDelete(Job, job.id);
                        if (delJobRes && delJobRes.status) {
                            deletedJobs++;
                        }
                    }
                }
            }

            if (!isNaN(logDays) && logDays > 0) {
                var logCutoffMs = nowMs - (logDays * 24 * 60 * 60 * 1000);
                var logs = this._fetchAllRecords(QueueLog);

                for (var j = 0; j < logs.length; j++) {
                    if (deletedLogs >= maxDeletes) {
                        break;
                    }

                    var log = logs[j];
                    var logRefDate = log.created_at || log.updated_at;
                    var logTs = this._parseTimestampMs(logRefDate);
                    if (!isNaN(logTs) && logTs <= logCutoffMs) {
                        var delLogRes = this._permanentDelete(QueueLog, log.id);
                        if (delLogRes && delLogRes.status) {
                            deletedLogs++;
                        }
                    }
                }
            }

            return {
                status: true,
                code: 200,
                message: "Pruned " + deletedJobs + " job(s) and " + deletedLogs + " queue log(s).",
                retention_days: {
                    jobs: jobDays,
                    queue_logs: logDays
                },
                deleted_jobs: deletedJobs,
                deleted_logs: deletedLogs
            };
        } finally {
            if (lock) {
                try {
                    lock.releaseLock();
                } catch (_) { }
            }
        }
    }

    static _maybeAutoPrune() {
        try {
            var jobDays = this._getRetentionDays("QUEUE_JOB_RETENTION_DAYS", 7);
            var logDays = this._getRetentionDays("QUEUE_LOG_RETENTION_DAYS", 7);
            var positiveDays = [];
            if (jobDays > 0) positiveDays.push(jobDays);
            if (logDays > 0) positiveDays.push(logDays);

            if (positiveDays.length === 0) {
                return null;
            }

            var minRetentionDays = Math.min.apply(null, positiveDays);
            var retentionSeconds = Math.floor(minRetentionDays * 24 * 60 * 60);
            var cooldownSeconds = Math.max(10, Math.min(3600, Math.floor(retentionSeconds / 2)));

            if (typeof CacheService !== "undefined" && typeof CacheService.getScriptCache === "function") {
                var cache = CacheService.getScriptCache();
                var cacheKey = "asal_gas_queue_auto_prune_v2";
                if (cache.get(cacheKey)) {
                    return null;
                }
                cache.put(cacheKey, "1", cooldownSeconds);
            }

            return this.prune({ skipLock: true, maxDeletes: 25 });
        } catch (_) {
            return null;
        }
    }

    static _safeCreateLog(payload) {
        try {
            QueueLog.create(payload);
        } catch (_) { }
    }

    static work(options) {
        var opts = options || {};
        var batchSize = parseInt(opts.batchSize, 10);
        if (isNaN(batchSize) || batchSize < 1) {
            batchSize = 5;
        }
        if (batchSize > 20) {
            batchSize = 20;
        }

        var lock = null;
        if (typeof LockService !== "undefined" && typeof LockService.getScriptLock === "function") {
            lock = LockService.getScriptLock();
            if (!lock.tryLock(5000)) {
                return {
                    status: true,
                    code: 200,
                    message: "Queue worker is already locked by another execution.",
                    processed: 0,
                    results: []
                };
            }
        }

        try {
            var nowMs = Date.now();
            var allJobs = Job.orderBy("id", "asc").get();
            this._reclaimStaleProcessingJobs(allJobs, nowMs);

            var runnableJobs = [];

            for (var i = 0; i < allJobs.length; i++) {
                var candidate = allJobs[i];
                var status = String(candidate.status || "").trim();
                if (status !== "pending" && status !== "retrying") {
                    continue;
                }

                var availTs = this._parseTimestampMs(candidate.available_at);
                if (!isNaN(availTs) && availTs > nowMs) {
                    continue;
                }

                runnableJobs.push(candidate);
                if (runnableJobs.length >= batchSize) {
                    break;
                }
            }

            if (runnableJobs.length === 0) {
                var idlePrune = this._maybeAutoPrune();
                return {
                    status: true,
                    code: 200,
                    message: "No pending jobs ready for execution.",
                    processed: 0,
                    results: [],
                    pruned: idlePrune
                };
            }

            var summary = [];

            for (var j = 0; j < runnableJobs.length; j++) {
                var job = runnableJobs[j];
                var startMs = Date.now();
                var nextAttempt = (parseInt(job.attempts, 10) || 0) + 1;
                var maxAttempts = parseInt(job.max_attempts, 10) || 3;
                var reservedIso = new Date().toISOString();

                var execResult = null;
                var caughtError = null;

                try {
                    Job.update(job.id, {
                        status: "processing",
                        attempts: nextAttempt,
                        reserved_at: reservedIso
                    });
                    job.attempts = nextAttempt;

                    this._safeCreateLog({
                        job_id: job.id,
                        handler: job.handler,
                        attempt: nextAttempt,
                        event: "processing",
                        message: "Started attempt " + nextAttempt + " of " + maxAttempts,
                        execution_ms: 0,
                        created_at: reservedIso
                    });

                    var registered = QUEUE_HANDLER_REGISTRY[job.handler];
                    var HandlerClass = (typeof registered === "function" && !registered.prototype)
                        ? registered()
                        : registered;

                    if (typeof HandlerClass !== "function") {
                        caughtError = "Unregistered queue handler: " + job.handler;
                    } else {
                        var handlerInstance = new HandlerClass();
                        execResult = handlerInstance.handle(job);
                    }
                } catch (err) {
                    caughtError = err && err.message ? err.message : String(err);
                }

                var elapsedMs = Date.now() - startMs;

                if (!caughtError && execResult && execResult.ok) {
                    var okMsg = execResult.message || "Job completed successfully.";
                    Job.update(job.id, {
                        status: "completed",
                        reserved_at: "",
                        last_error: ""
                    });

                    this._safeCreateLog({
                        job_id: job.id,
                        handler: job.handler,
                        attempt: nextAttempt,
                        event: "completed",
                        message: okMsg,
                        execution_ms: elapsedMs,
                        created_at: new Date().toISOString()
                    });

                    summary.push({
                        job_id: job.id,
                        handler: job.handler,
                        status: "completed",
                        message: okMsg
                    });
                } else {
                    var failMsg = caughtError || (execResult && execResult.error) || "Handler execution returned failure.";

                    if (nextAttempt < maxAttempts) {
                        var delaySec = this._getBackoffSeconds(nextAttempt);
                        var nextAvailIso = new Date(Date.now() + (delaySec * 1000)).toISOString();

                        Job.update(job.id, {
                            status: "retrying",
                            available_at: nextAvailIso,
                            reserved_at: "",
                            last_error: failMsg
                        });

                        this._safeCreateLog({
                            job_id: job.id,
                            handler: job.handler,
                            attempt: nextAttempt,
                            event: "retrying",
                            message: "Retry scheduled in " + delaySec + "s: " + failMsg,
                            execution_ms: elapsedMs,
                            created_at: new Date().toISOString()
                        });

                        summary.push({
                            job_id: job.id,
                            handler: job.handler,
                            status: "retrying",
                            next_available_at: nextAvailIso,
                            message: failMsg
                        });
                    } else {
                        Job.update(job.id, {
                            status: "failed",
                            reserved_at: "",
                            last_error: failMsg
                        });

                        this._safeCreateLog({
                            job_id: job.id,
                            handler: job.handler,
                            attempt: nextAttempt,
                            event: "failed",
                            message: "Max attempts reached: " + failMsg,
                            execution_ms: elapsedMs,
                            created_at: new Date().toISOString()
                        });

                        summary.push({
                            job_id: job.id,
                            handler: job.handler,
                            status: "failed",
                            message: failMsg
                        });
                    }
                }
            }

            var activePrune = this._maybeAutoPrune();

            return {
                status: true,
                code: 200,
                message: "Processed " + summary.length + " job(s).",
                processed: summary.length,
                results: summary,
                pruned: activePrune
            };
        } finally {
            if (lock) {
                try {
                    lock.releaseLock();
                } catch (_) { }
            }
        }
    }
}

function runQueueWorker() {
    return QueueWorkerService.work({ batchSize: 10 });
}

function pruneQueueData() {
    return QueueWorkerService.prune();
}
