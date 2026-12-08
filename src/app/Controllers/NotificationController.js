class NotificationController extends Controller {
    _countUnread() {
        var rows = Notification.get();
        var unread = 0;
        for (var i = 0; i < rows.length; i++) {
            var isRead = Number(rows[i].is_read) === 1 ||
                String(rows[i].is_read).toLowerCase() === "true";
            if (!isRead) {
                unread++;
            }
        }
        return unread;
    }

    index(request) {
        var perPage = parseInt(request.query("per_page", 15), 10) || 15;
        var page = parseInt(request.query("page", 1), 10) || 1;
        var isReadFilter = request.query("is_read", null);
        var deliveryFilter = request.query("delivery_status", null);

        var query = Notification.latest("id");

        if (isReadFilter !== null && String(isReadFilter).trim() !== "") {
            var normalizedRead = ["true", "1", "yes"].indexOf(String(isReadFilter).trim().toLowerCase()) !== -1 ? 1 : 0;
            query = query.where("is_read", normalizedRead);
        }

        if (deliveryFilter !== null && String(deliveryFilter).trim() !== "") {
            query = query.where("delivery_status", String(deliveryFilter).trim());
        }

        var result = query.paginate(perPage, page);
        if (result && result.status) {
            result.unread_count = this._countUnread();
        }
        return result;
    }

    unreadCount(request) {
        return {
            status: true,
            code: 200,
            data: {
                unread_count: this._countUnread()
            }
        };
    }

    show(request, id) {
        var item = Notification.find(id);
        if (!item) {
            return failResponse("Notification not found.", 404);
        }

        return {
            status: true,
            code: 200,
            data: item
        };
    }

    markAsRead(request, id) {
        var item = Notification.find(id);
        if (!item) {
            return failResponse("Notification not found.", 404);
        }

        var alreadyRead = Number(item.is_read) === 1 ||
            String(item.is_read).toLowerCase() === "true";

        if (alreadyRead) {
            return {
                status: true,
                code: 200,
                message: "Notification already marked as read.",
                data: item
            };
        }

        var updateRes = item.update({
            is_read: 1,
            read_at: new Date().toISOString()
        });

        if (updateRes && updateRes.status) {
            updateRes.unread_count = this._countUnread();
        }

        return updateRes;
    }

    markAllAsRead(request) {
        var rows = Notification.get();
        var nowIso = new Date().toISOString();
        var updatedCount = 0;

        for (var i = 0; i < rows.length; i++) {
            var row = rows[i];
            var isRead = Number(row.is_read) === 1 ||
                String(row.is_read).toLowerCase() === "true";

            if (!isRead) {
                var res = Notification.update(row.id, {
                    is_read: 1,
                    read_at: nowIso
                });
                if (res && res.status) {
                    updatedCount++;
                }
            }
        }

        return {
            status: true,
            code: 200,
            message: "Marked " + updatedCount + " notification(s) as read.",
            data: {
                updated_count: updatedCount,
                unread_count: 0
            }
        };
    }

    retry(request, id) {
        var item = Notification.find(id);
        if (!item) {
            return failResponse("Notification not found.", 404);
        }

        var updateRes = item.update({
            is_read: 0,
            read_at: "",
            delivery_status: "pending",
            retry_count: 0,
            last_error: ""
        });

        if (!updateRes || !updateRes.status) {
            return updateRes || failResponse("Failed to reset notification delivery status.", 500);
        }

        var dispatchRes = QueueDispatcherService.dispatch(
            "SendFcmNotificationJob",
            { notification_id: item.id },
            { queue: "notifications" }
        );

        if (!dispatchRes || !dispatchRes.status) {
            return failResponse(dispatchRes ? dispatchRes.message : "Failed to dispatch retry job.", 500);
        }

        return {
            status: true,
            code: 200,
            message: "Notification re-queued for delivery.",
            unread_count: this._countUnread(),
            data: updateRes.data,
            job: dispatchRes.job
        };
    }

    destroy(request, id) {
        var item = Notification.find(id);
        if (!item) {
            return failResponse("Notification not found.", 404);
        }

        return item.delete();
    }
}
