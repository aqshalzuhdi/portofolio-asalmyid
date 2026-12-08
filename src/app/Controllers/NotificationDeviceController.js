class NotificationDeviceController extends Controller {
    _getAuthUserId(request) {
        var authObj = request.user();
        if (authObj && authObj.data && authObj.data.id !== undefined) {
            return authObj.data.id;
        }
        return null;
    }

    index(request) {
        var userId = this._getAuthUserId(request);
        if (!userId) {
            return failResponse("Unauthorized.", 401);
        }

        var devices = NotificationDevice.where("user_id", userId).latest("id").get();
        return {
            status: true,
            code: 200,
            data: devices
        };
    }

    sync(request) {
        var userId = this._getAuthUserId(request);
        if (!userId) {
            return failResponse("Unauthorized.", 401);
        }

        var data = request.all();
        var validation = Validator.make(data, {
            device_id: "required|string",
            provider: "nullable|string",
            platform: "required|string|in:android,ios,web",
            token: "required|string",
            provider_metadata: "nullable",
            device_name: "nullable|string",
            app_version: "nullable|string"
        });
        if (validation.fails()) {
            return failResponse("Validation failed.", 422, { errors: validation.errors() });
        }

        var deviceId = String(data.device_id).trim();
        var provider = data.provider ? String(data.provider).trim().toLowerCase() : "fcm";
        var platform = String(data.platform).trim().toLowerCase();
        var token = String(data.token).trim();
        var nowIso = new Date().toISOString();

        var existing = NotificationDevice
            .where("user_id", userId)
            .where("device_id", deviceId)
            .where("provider", provider)
            .first();

        var recordPayload = {
            user_id: userId,
            device_id: deviceId,
            provider: provider,
            platform: platform,
            token: token,
            provider_metadata: data.provider_metadata !== undefined && data.provider_metadata !== null ? data.provider_metadata : "",
            device_name: data.device_name ? String(data.device_name).trim() : "",
            app_version: data.app_version ? String(data.app_version).trim() : "",
            is_active: 1,
            last_used_at: nowIso
        };

        if (existing) {
            return existing.update(recordPayload);
        }

        return NotificationDevice.create(recordPayload);
    }

    revoke(request) {
        var userId = this._getAuthUserId(request);
        if (!userId) {
            return failResponse("Unauthorized.", 401);
        }

        var data = request.all();
        var validation = Validator.make(data, {
            device_id: "required|string",
            provider: "nullable|string"
        });
        if (validation.fails()) {
            return failResponse("Validation failed.", 422, { errors: validation.errors() });
        }

        var deviceId = String(data.device_id).trim();
        var provider = data.provider ? String(data.provider).trim().toLowerCase() : "fcm";

        var existing = NotificationDevice
            .where("user_id", userId)
            .where("device_id", deviceId)
            .where("provider", provider)
            .first();

        if (!existing) {
            return {
                status: true,
                code: 200,
                message: "Device already revoked or not found."
            };
        }

        return existing.update({
            is_active: 0
        });
    }
}
