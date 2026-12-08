class FcmService {
    static getCredentials() {
        const props = PropertiesService.getScriptProperties();
        const rawJson = String(props.getProperty("FIREBASE_SERVICE_ACCOUNT_JSON") || "").trim();

        if (rawJson) {
            const parsed = JSON.parse(rawJson);
            const projectId = String(parsed.project_id || "").trim();
            const clientEmail = String(parsed.client_email || "").trim();
            const privateKey = this.normalizePrivateKey(parsed.private_key);

            if (!projectId || !clientEmail || !privateKey) {
                throw new Error("Incomplete FIREBASE_SERVICE_ACCOUNT_JSON credentials.");
            }

            return { projectId, clientEmail, privateKey };
        }

        const projectId = String(props.getProperty("FIREBASE_PROJECT_ID") || "").trim();
        const clientEmail = String(props.getProperty("FIREBASE_CLIENT_EMAIL") || "").trim();
        const rawPrivateKey = props.getProperty("FIREBASE_PRIVATE_KEY");
        const privateKey = this.normalizePrivateKey(rawPrivateKey);

        if (!projectId || !clientEmail || !privateKey) {
            throw new Error("Missing FIREBASE_PROJECT_ID, FIREBASE_CLIENT_EMAIL, or FIREBASE_PRIVATE_KEY in Script Properties.");
        }

        return { projectId, clientEmail, privateKey };
    }

    static normalizePrivateKey(rawKey) {
        let key = String(rawKey || "").trim();
        while (
            (key.startsWith('"') && key.endsWith('"')) ||
            (key.startsWith("'") && key.endsWith("'"))
        ) {
            key = key.slice(1, -1).trim();
        }

        key = key
            .replace(/\\\\r\\\\n/g, "\n")
            .replace(/\\\\n/g, "\n")
            .replace(/\\r\\n/g, "\n")
            .replace(/\\n/g, "\n")
            .replace(/\r\n/g, "\n")
            .replace(/\r/g, "\n")
            .trim();

        const beginHeader = "-----BEGIN PRIVATE KEY-----";
        const endFooter = "-----END PRIVATE KEY-----";

        if (key.includes(beginHeader) && !key.includes(endFooter)) {
            throw new Error("FIREBASE_PRIVATE_KEY is truncated in Script Properties (missing END PRIVATE KEY footer).");
        }

        if (key.includes(beginHeader) && key.includes(endFooter)) {
            const startIdx = key.indexOf(beginHeader) + beginHeader.length;
            const endIdx = key.indexOf(endFooter);
            const base64Body = key.slice(startIdx, endIdx).replace(/\s+/g, "");
            if (!base64Body) {
                throw new Error("FIREBASE_PRIVATE_KEY body is empty.");
            }
            const lines = base64Body.match(/.{1,64}/g) || [];
            return `${beginHeader}\n${lines.join("\n")}\n${endFooter}\n`;
        }

        return key;
    }

    static base64UrlEncode(input) {
        const encoded = typeof input === "string"
            ? Utilities.base64EncodeWebSafe(input, Utilities.Charset.UTF_8)
            : Utilities.base64EncodeWebSafe(input);
        return encoded.replace(/=+$/g, "");
    }

    static getAccessToken() {
        const cache = CacheService.getScriptCache();
        const cacheKey = "fcm_oauth_access_token_v1";
        const cachedToken = cache.get(cacheKey);
        if (cachedToken) {
            return cachedToken;
        }

        const creds = this.getCredentials();
        const now = Math.floor(Date.now() / 1000);

        const header = {
            alg: "RS256",
            typ: "JWT"
        };

        const claimSet = {
            iss: creds.clientEmail,
            sub: creds.clientEmail,
            aud: "https://oauth2.googleapis.com/token",
            iat: now,
            exp: now + 3600,
            scope: "https://www.googleapis.com/auth/firebase.messaging"
        };

        const signingInput = `${this.base64UrlEncode(JSON.stringify(header))}.${this.base64UrlEncode(JSON.stringify(claimSet))}`;
        const signatureBytes = Utilities.computeRsaSha256Signature(signingInput, creds.privateKey);
        const jwt = `${signingInput}.${this.base64UrlEncode(signatureBytes)}`;

        const response = UrlFetchApp.fetch("https://oauth2.googleapis.com/token", {
            method: "post",
            contentType: "application/x-www-form-urlencoded",
            payload: {
                grant_type: "urn:ietf:params:oauth:grant-type:jwt-bearer",
                assertion: jwt
            },
            muteHttpExceptions: true
        });

        const statusCode = response.getResponseCode();
        const bodyText = response.getContentText();
        let parsed = {};
        try {
            parsed = JSON.parse(bodyText);
        } catch (_) { }

        if (statusCode < 200 || statusCode >= 300 || !parsed.access_token) {
            const detail = parsed.error_description || parsed.error || bodyText || `HTTP ${statusCode}`;
            throw new Error(`Failed to obtain Firebase OAuth token: ${detail}`);
        }

        const expiresIn = Number(parsed.expires_in || 3600);
        const ttl = Math.max(60, Math.min(3300, expiresIn - 300));
        cache.put(cacheKey, parsed.access_token, ttl);

        return parsed.access_token;
    }

    static normalizeDataPayload(rawData) {
        const normalized = {};
        if (!rawData || typeof rawData !== "object") {
            return normalized;
        }

        for (const [key, value] of Object.entries(rawData)) {
            if (value === null || value === undefined) continue;
            normalized[String(key)] = typeof value === "object" ? JSON.stringify(value) : String(value);
        }
        return normalized;
    }

    static sendToToken(token, notificationPayload = {}, dataPayload = {}) {
        try {
            const cleanToken = String(token || "").trim();
            if (!cleanToken) {
                return {
                    status: false,
                    code: 400,
                    error: "Device FCM token is empty.",
                    message: "Device FCM token is empty.",
                    unregistered: true
                };
            }

            const creds = this.getCredentials();
            const accessToken = this.getAccessToken();
            const endpoint = `https://fcm.googleapis.com/v1/projects/${creds.projectId}/messages:send`;

            const title = String(notificationPayload.title || "Asal.My.ID");
            const body = String(notificationPayload.body || "");
            const dataMap = this.normalizeDataPayload({
                ...dataPayload,
                title,
                body
            });

            const payload = {
                message: {
                    token: cleanToken,
                    notification: {
                        title,
                        body
                    },
                    data: dataMap,
                    android: {
                        priority: "HIGH",
                        notification: {
                            channel_id: "asalmyid_high_importance",
                            sound: "default"
                        }
                    },
                    apns: {
                        payload: {
                            aps: {
                                sound: "default",
                                badge: 1
                            }
                        }
                    }
                }
            };

            const response = UrlFetchApp.fetch(endpoint, {
                method: "post",
                contentType: "application/json",
                headers: {
                    Authorization: `Bearer ${accessToken}`
                },
                payload: JSON.stringify(payload),
                muteHttpExceptions: true
            });

            const statusCode = response.getResponseCode();
            const bodyText = response.getContentText();
            let parsed = {};
            try {
                parsed = JSON.parse(bodyText);
            } catch (_) { }

            if (statusCode >= 200 && statusCode < 300) {
                return {
                    status: true,
                    code: statusCode,
                    message_id: parsed.name || null,
                    message: "FCM notification delivered."
                };
            }

            const fcmError = parsed.error || {};
            const errMessage = fcmError.message || bodyText || `FCM HTTP ${statusCode}`;
            const errStatus = String(fcmError.status || "");
            const details = Array.isArray(fcmError.details) ? fcmError.details : [];
            const errorCode = details.map((d) => d.errorCode || "").join(",");
            const isUnregistered =
                statusCode === 404 ||
                errStatus === "NOT_FOUND" ||
                errorCode.includes("UNREGISTERED") ||
                errMessage.toLowerCase().includes("not a valid fcm registration token");

            return {
                status: false,
                code: statusCode,
                error: errMessage,
                message: errMessage,
                unregistered: isUnregistered
            };
        } catch (e) {
            const msg = e && e.message ? e.message : String(e);
            return {
                status: false,
                code: 500,
                error: msg,
                message: msg,
                unregistered: false
            };
        }
    }
}
