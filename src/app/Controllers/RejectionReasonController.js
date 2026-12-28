class RejectionReasonController extends Controller {
    index(request) {
        var query = RejectionReason.orderBy("sort_order", "asc");
        var isActiveParam = request.query("is_active", null);

        if (isActiveParam !== null && String(isActiveParam).trim() !== "") {
            var activeFlag = this._toBoolean(isActiveParam, true);
            query = query.where("is_active", activeFlag);
        }

        var useAll = this._toBoolean(request.query("all", false), false);
        if (useAll) {
            var items = query.get();
            return {
                status: true,
                code: 200,
                data: items
            };
        }

        return query.datatable(request);
    }

    store(request) {
        var data = request.only([
            "code",
            "label",
            "keywords",
            "is_actionable",
            "is_active",
            "sort_order"
        ]);

        var validation = Validator.make(data, {
            code: "required|string|max:100",
            label: "required|string|max:255"
        });
        if (validation.fails()) {
            return failResponse("Validation failed.", 422, { errors: validation.errors() });
        }

        var normalizedCode = this._normalizeCode(data.code);
        if (!normalizedCode) {
            return failResponse("Please use a valid reason code format.", 422);
        }

        var existing = RejectionReason.where("code", normalizedCode).first();
        if (existing) {
            return failResponse("Rejection reason code already exists.", 422, {
                errors: { code: ["Code '" + normalizedCode + "' is already used."] }
            });
        }

        var normalizedKeywords = this._normalizeKeywords(data.keywords);
        var patternError = this._validateKeywordsRegex(normalizedKeywords);
        if (patternError) {
            return failResponse("Invalid keyword matching pattern.", 422, {
                errors: { keywords: [patternError] }
            });
        }

        var payload = {
            code: normalizedCode,
            label: String(data.label).trim(),
            keywords: normalizedKeywords,
            is_actionable: this._toInteger(data.is_actionable, 0),
            is_active: this._toInteger(data.is_active, 1),
            sort_order: this._toInteger(data.sort_order, 99)
        };

        return RejectionReason.create(payload);
    }

    show(request, id) {
        var item = this._findByIdOrCode(id);
        if (!item) {
            return failResponse("Rejection reason not found.", 404);
        }

        return {
            status: true,
            code: 200,
            data: item
        };
    }

    update(request, id) {
        var item = RejectionReason.find(id);
        if (!item) {
            return failResponse("Rejection reason not found.", 404);
        }

        var data = request.only([
            "code",
            "label",
            "keywords",
            "is_actionable",
            "is_active",
            "sort_order"
        ]);

        var validation = Validator.make(data, {
            code: "string|max:100",
            label: "string|max:255"
        });
        if (validation.fails()) {
            return failResponse("Validation failed.", 422, { errors: validation.errors() });
        }

        var payload = {};

        if (data.code !== undefined && String(data.code).trim() !== "") {
            var normalizedCode = this._normalizeCode(data.code);
            if (!normalizedCode) {
                return failResponse("Please use a valid reason code format.", 422);
            }
            var duplicate = RejectionReason.where("code", normalizedCode).first();
            if (duplicate && String(duplicate.id) !== String(item.id)) {
                return failResponse("Rejection reason code already exists.", 422, {
                    errors: { code: ["Code '" + normalizedCode + "' is already used."] }
                });
            }
            payload.code = normalizedCode;
        }

        if (data.label !== undefined && String(data.label).trim() !== "") {
            payload.label = String(data.label).trim();
        }

        if (data.keywords !== undefined) {
            var normalizedKeywords = this._normalizeKeywords(data.keywords);
            var patternError = this._validateKeywordsRegex(normalizedKeywords);
            if (patternError) {
                return failResponse("Invalid keyword matching pattern.", 422, {
                    errors: { keywords: [patternError] }
                });
            }
            payload.keywords = normalizedKeywords;
        }

        if (data.is_actionable !== undefined) {
            payload.is_actionable = this._toInteger(data.is_actionable, item.is_actionable || 0);
        }

        if (data.is_active !== undefined) {
            payload.is_active = this._toInteger(data.is_active, item.is_active || 1);
        }

        if (data.sort_order !== undefined && data.sort_order !== "") {
            payload.sort_order = this._toInteger(data.sort_order, item.sort_order || 99);
        }

        return item.update(payload);
    }

    appendKeywords(request, id) {
        var item = RejectionReason.find(id);
        if (!item) {
            return failResponse("Rejection reason not found.", 404);
        }

        var rawIncoming = request.input("keywords", null);
        if (rawIncoming === null || rawIncoming === undefined || String(rawIncoming).trim() === "") {
            return failResponse("Validation failed.", 422, {
                errors: { keywords: ["The keywords field is required."] }
            });
        }

        var existingList = this._splitKeywords(item.keywords);
        var incomingList = this._splitKeywords(rawIncoming);
        var seen = {};
        var merged = [];

        for (var i = 0; i < existingList.length; i++) {
            var keyExisting = existingList[i].toLowerCase();
            if (!seen[keyExisting]) {
                seen[keyExisting] = true;
                merged.push(existingList[i]);
            }
        }

        for (var j = 0; j < incomingList.length; j++) {
            var keyIncoming = incomingList[j].toLowerCase();
            if (!seen[keyIncoming]) {
                seen[keyIncoming] = true;
                merged.push(incomingList[j]);
            }
        }

        var mergedStr = merged.join("|");
        var patternError = this._validateKeywordsRegex(mergedStr);
        if (patternError) {
            return failResponse("Invalid keyword matching pattern.", 422, {
                errors: { keywords: [patternError] }
            });
        }

        return item.update({ keywords: mergedStr });
    }

    removeKeywords(request, id) {
        var item = RejectionReason.find(id);
        if (!item) {
            return failResponse("Rejection reason not found.", 404);
        }

        var rawIncoming = request.input("keywords", null);
        if (rawIncoming === null || rawIncoming === undefined || String(rawIncoming).trim() === "") {
            return failResponse("Validation failed.", 422, {
                errors: { keywords: ["The keywords field is required."] }
            });
        }

        var existingList = this._splitKeywords(item.keywords);
        var incomingList = this._splitKeywords(rawIncoming);

        if (incomingList.length === 0) {
            return failResponse("Validation failed.", 422, {
                errors: { keywords: ["At least one valid keyword is required."] }
            });
        }

        var removeMap = {};
        for (var i = 0; i < incomingList.length; i++) {
            removeMap[incomingList[i].toLowerCase()] = true;
        }

        var remaining = [];
        var removedCount = 0;
        for (var j = 0; j < existingList.length; j++) {
            var token = existingList[j];
            if (removeMap[token.toLowerCase()]) {
                removedCount++;
            } else {
                remaining.push(token);
            }
        }

        if (removedCount === 0) {
            return failResponse("Keyword not found in this rejection reason.", 404, {
                errors: { keywords: ["None of the specified keywords matched existing keywords."] }
            });
        }

        var updatedKeywords = remaining.join("|");
        if (updatedKeywords !== "") {
            var patternError = this._validateKeywordsRegex(updatedKeywords);
            if (patternError) {
                return failResponse("Invalid keyword matching pattern.", 422, {
                    errors: { keywords: [patternError] }
                });
            }
        }

        return item.update({ keywords: updatedKeywords });
    }

    destroy(request, id) {
        var item = RejectionReason.find(id);
        if (!item) {
            return failResponse("Rejection reason not found.", 404);
        }

        return item.delete();
    }

    restore(request, id) {
        var item = RejectionReason.onlyTrashed().find(id);
        if (!item) {
            return failResponse("Deleted rejection reason not found.", 404);
        }

        return item.restore();
    }

    forceDelete(request, id) {
        var item = RejectionReason.withTrashed().find(id);
        if (!item) {
            return failResponse("Rejection reason not found.", 404);
        }

        return item.forceDelete();
    }

    _findByIdOrCode(identifier) {
        if (identifier === null || identifier === undefined || String(identifier).trim() === "") {
            return null;
        }
        var byId = RejectionReason.find(identifier);
        if (byId) return byId;

        var normalizedCode = this._normalizeCode(identifier);
        return normalizedCode ? RejectionReason.where("code", normalizedCode).first() : null;
    }

    _normalizeCode(rawCode) {
        return String(rawCode || "")
            .trim()
            .replace(/[^a-zA-Z0-9]+/g, "_")
            .replace(/^_+|_+$/g, "");
            // .toUpperCase();
    }

    _splitKeywords(rawKeywords) {
        if (rawKeywords === null || rawKeywords === undefined) return [];
        var list = Array.isArray(rawKeywords)
            ? rawKeywords
            : String(rawKeywords).split(/[\r\n,|]+/);

        var cleaned = [];
        for (var i = 0; i < list.length; i++) {
            var token = String(list[i] || "").trim();
            if (token !== "") {
                cleaned.push(token);
            }
        }
        return cleaned;
    }

    _normalizeKeywords(rawKeywords) {
        var list = this._splitKeywords(rawKeywords);
        var seen = {};
        var unique = [];

        for (var i = 0; i < list.length; i++) {
            var lower = list[i].toLowerCase();
            if (!seen[lower]) {
                seen[lower] = true;
                unique.push(list[i]);
            }
        }
        return unique.join("|");
    }

    _validateKeywordsRegex(normalizedKeywords) {
        var list = this._splitKeywords(normalizedKeywords);
        for (var i = 0; i < list.length; i++) {
            var term = list[i];
            var rawSlashMatch = term.match(/^\/(.+)\/([gimsuy]*)$/);
            try {
                if (rawSlashMatch) {
                    new RegExp(rawSlashMatch[1], rawSlashMatch[2] || "i");
                } else {
                    var escaped = term
                        .replace(/[.*+?^${}()|[\]\\]/g, "\\$&")
                        .replace(/\s+/g, "\\s+");
                    new RegExp(escaped, "i");
                }
            } catch (err) {
                return "Invalid pattern '" + term + "': " + err.message;
            }
        }
        return null;
    }

    _toBoolean(val, defaultVal) {
        if (val === undefined || val === null || val === "") return defaultVal;
        if (typeof val === "boolean") return val;
        var lower = String(val).trim().toLowerCase();
        if (lower === "true" || lower === "1" || lower === "yes") return true;
        if (lower === "false" || lower === "0" || lower === "no") return false;
        return defaultVal;
    }

    _toInteger(val, defaultVal) {
        if (val === undefined || val === null || val === "") return defaultVal;
        var parsed = parseInt(val, 10);
        return isNaN(parsed) ? defaultVal : parsed;
    }
}
