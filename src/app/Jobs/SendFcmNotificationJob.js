class SendFcmNotificationJob {
    handle(job) {
        var payload = job.payload || {};
        if (typeof payload === "string") {
            payload = JSON.parse(payload);
        }

        var notificationId = payload.notification_id;
        if (!notificationId) {
            return {
                ok: false,
                error: "Missing notification_id in job payload."
            };
        }

        var notification = Notification.find(notificationId);
        if (!notification) {
            return {
                ok: true,
                message: "Notification #" + notificationId + " not found or deleted, skipped."
            };
        }

        var attemptNum = parseInt(job.attempts, 10) || 1;
        var maxAttempts = parseInt(job.max_attempts, 10) || 3;

        try {
            Notification.update(notification.id, {
                delivery_status: "processing"
            });

            var fcmDevices = NotificationDevice.where("provider", "fcm").get();
            var activeDevices = fcmDevices.filter(function (dev) {
                var activeFlag = dev.is_active === true ||
                    String(dev.is_active).toLowerCase() === "true" ||
                    String(dev.is_active) === "1";
                return activeFlag && dev.token && String(dev.token).trim() !== "";
            });

            if (activeDevices.length === 0) {
                var noDeviceMsg = "No active FCM devices registered.";
                Notification.update(notification.id, {
                    delivery_status: attemptNum >= maxAttempts ? "failed" : "pending",
                    retry_count: attemptNum,
                    last_error: noDeviceMsg
                });
                return {
                    ok: false,
                    error: noDeviceMsg
                };
            }

            var extraData = {};
            if (notification.data) {
                if (typeof notification.data === "string") {
                    try {
                        var parsedData = JSON.parse(notification.data);
                        if (parsedData && typeof parsedData === "object") {
                            extraData = parsedData;
                        }
                    } catch (_) { }
                } else if (typeof notification.data === "object") {
                    extraData = notification.data;
                }
            }

            var dataPayload = Object.assign({}, extraData, {
                notification_id: notification.id,
                type: notification.type || "",
                job_application_id: notification.job_application_id || ""
            });

            var successCount = 0;
            var prunedCount = 0;
            var errors = [];
            var nowIso = new Date().toISOString();

            for (var i = 0; i < activeDevices.length; i++) {
                var device = activeDevices[i];
                var sendRes;

                try {
                    sendRes = FcmService.sendToToken(device.token, notification, dataPayload);
                } catch (sendErr) {
                    sendRes = {
                        status: false,
                        unregistered: false,
                        error: sendErr && sendErr.message ? sendErr.message : String(sendErr)
                    };
                }

                var isDelivered = Boolean(sendRes && (sendRes.status === true || sendRes.ok === true));

                if (isDelivered) {
                    successCount++;
                    NotificationDevice.update(device.id, {
                        last_used_at: nowIso
                    });
                } else {
                    var errDetail = (sendRes && (sendRes.error || sendRes.message)) || "Unknown FCM delivery error.";
                    errors.push("Device#" + device.id + ": " + errDetail);

                    var isPermanentError = Boolean(sendRes && (sendRes.unregistered === true || sendRes.permanentTokenError === true));
                    if (isPermanentError) {
                        prunedCount++;
                        NotificationDevice.update(device.id, {
                            is_active: 0
                        });

                        try {
                            QueueLog.create({
                                job_id: job.id,
                                handler: job.handler,
                                attempt: attemptNum,
                                event: "token_pruned",
                                message: "Deactivated invalid FCM token on device #" + device.id + " (" + errDetail + ")",
                                execution_ms: 0,
                                created_at: new Date().toISOString()
                            });
                        } catch (_) { }
                    }
                }
            }

            if (successCount > 0) {
                Notification.update(notification.id, {
                    delivery_status: "sent",
                    sent_at: nowIso,
                    retry_count: attemptNum,
                    last_error: ""
                });

                return {
                    ok: true,
                    message: "Delivered to " + successCount + "/" + activeDevices.length + " FCM device(s)" +
                        (prunedCount > 0 ? " (" + prunedCount + " invalid token pruned)" : "")
                };
            }

            var combinedError = errors.join(" | ").slice(0, 500);
            Notification.update(notification.id, {
                delivery_status: attemptNum >= maxAttempts ? "failed" : "pending",
                retry_count: attemptNum,
                last_error: combinedError
            });

            return {
                ok: false,
                error: combinedError || "All FCM delivery attempts failed."
            };
        } catch (unexpectedErr) {
            var unexpectedMsg = unexpectedErr && unexpectedErr.message ? unexpectedErr.message : String(unexpectedErr);
            try {
                Notification.update(notification.id, {
                    delivery_status: attemptNum >= maxAttempts ? "failed" : "pending",
                    retry_count: attemptNum,
                    last_error: unexpectedMsg.slice(0, 500)
                });
            } catch (_) { }

            return {
                ok: false,
                error: unexpectedMsg
            };
        }
    }
}
