class QueueController extends Controller {
    _constantTimeEqual(a, b) {
        var strA = String(a || "");
        var strB = String(b || "");
        if (strA.length !== strB.length) return false;
        var diff = 0;
        for (var i = 0; i < strA.length; i++) {
            diff |= strA.charCodeAt(i) ^ strB.charCodeAt(i);
        }
        return diff === 0;
    }

    work(request) {
        var expectedSecret = CONFIG.getOptional("QUEUE_SECRET", "");
        if (!expectedSecret) {
            return failResponse("Background task service is not configured yet.", 500);
        }

        var providedSecret = request.header("x-queue-secret") || request.input("queue_secret", "");
        if (!providedSecret || !this._constantTimeEqual(providedSecret, expectedSecret)) {
            return failResponse("Unauthorized background task request.", 401);
        }

        var batchSize = parseInt(request.input("batch_size", 5), 10) || 5;
        return QueueWorkerService.work({ batchSize: batchSize });
    }

    prune(request) {
        var expectedSecret = CONFIG.getOptional("QUEUE_SECRET", "");
        if (!expectedSecret) {
            return failResponse("Background task service is not configured yet.", 500);
        }

        var providedSecret = request.header("x-queue-secret") || request.input("queue_secret", "");
        if (!providedSecret || !this._constantTimeEqual(providedSecret, expectedSecret)) {
            return failResponse("Unauthorized cleanup request.", 401);
        }

        var rawJobDays = request.input("job_retention_days", null);
        var rawLogDays = request.input("log_retention_days", null);
        var options = {};

        if (rawJobDays !== null && String(rawJobDays).trim() !== "") {
            options.jobRetentionDays = Number(rawJobDays);
        }
        if (rawLogDays !== null && String(rawLogDays).trim() !== "") {
            options.logRetentionDays = Number(rawLogDays);
        }

        return QueueWorkerService.prune(options);
    }

    jobs(request) {
        return Job.latest("id").datatable(request);
    }

    logs(request) {
        return QueueLog.latest("id").datatable(request);
    }
}
