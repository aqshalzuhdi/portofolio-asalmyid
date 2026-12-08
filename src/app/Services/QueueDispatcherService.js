class QueueDispatcherService {
    static dispatch(handlerName, payload, options) {
        var opts = options || {};
        var nowIso = new Date().toISOString();
        var delaySeconds = Number(opts.delaySeconds || 0);
        var availableAtIso = delaySeconds > 0
            ? new Date(Date.now() + (delaySeconds * 1000)).toISOString()
            : nowIso;

        var maxAttempts = parseInt(opts.maxAttempts, 10);
        if (isNaN(maxAttempts) || maxAttempts < 1) {
            maxAttempts = 3;
        }

        var jobRes = Job.create({
            queue: opts.queue ? String(opts.queue).trim() : "default",
            handler: String(handlerName).trim(),
            payload: payload || {},
            status: "pending",
            attempts: 0,
            max_attempts: maxAttempts,
            available_at: availableAtIso,
            reserved_at: "",
            last_error: ""
        });

        if (!jobRes || !jobRes.status || !jobRes.data) {
            return {
                status: false,
                message: jobRes && jobRes.message ? jobRes.message : "Failed to enqueue job."
            };
        }

        QueueLog.create({
            job_id: jobRes.data.id,
            handler: String(handlerName).trim(),
            attempt: 0,
            event: "queued",
            message: "Job queued on [" + (opts.queue || "default") + "]",
            execution_ms: 0,
            created_at: nowIso
        });

        return {
            status: true,
            job: jobRes.data
        };
    }
}
