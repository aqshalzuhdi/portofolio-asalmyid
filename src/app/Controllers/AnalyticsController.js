class AnalyticsController extends Controller {
    index(request) {
        var rawApplications = JobApplication.with(["company", "job_application_activities"]).get();
        var records = this._prepareApplicationRecords(rawApplications);

        return {
            status: true,
            code: 200,
            data: {
                summary: this._buildSummary(records),
                funnel: this._buildFunnel(records),
                applications_breakdown: this._buildApplicationsBreakdown(records),
                channel_effectiveness: this._buildChannelEffectiveness(records),
                industry_distribution: this._buildIndustryDistribution(records),
                location_distribution: this._buildLocationDistribution(records),
                repeat_applications: this._buildRepeatApplications(records)
            }
        };
    }

    _prepareApplicationRecords(applications) {
        var nowMs = Date.now();
        var records = [];

        for (var i = 0; i < applications.length; i++) {
            var app = applications[i];
            if (!app || app.deleted_at) continue;

            var companyName = app.company && app.company.name ? String(app.company.name).trim() : "";
            var positionName = app.position ? String(app.position).trim() : "";
            var jobIdentity = app.job_identity ? String(app.job_identity).trim() : "";

            if (
                jobIdentity === "Y7V5" ||
                companyName.toLowerCase() === "guest visitor" ||
                positionName.toLowerCase() === "guest visitor"
            ) {
                continue;
            }

            var allActivities = Array.isArray(app.job_application_activities)
                ? app.job_application_activities
                : [];

            var cvActivityTypes = (typeof JobApplicationConstants !== "undefined" && Array.isArray(JobApplicationConstants.CV_ACTIVITY_TYPES))
                ? JobApplicationConstants.CV_ACTIVITY_TYPES
                : ["PAGE_VISITED", "PAGE_VIEW", "CV_VIEW", "CV_ACCESS"];
            var pipelineActivities = [];
            for (var a = 0; a < allActivities.length; a++) {
                var act = allActivities[a];
                if (!act || act.deleted_at) continue;
                if (cvActivityTypes.indexOf(String(act.activity_type || "").toUpperCase()) !== -1) continue;
                pipelineActivities.push(act);
            }

            pipelineActivities.sort(function (x, y) {
                var xIsCreated = String(x.activity_type || "").toUpperCase() === "JOB_CREATED" ? 0 : 1;
                var yIsCreated = String(y.activity_type || "").toUpperCase() === "JOB_CREATED" ? 0 : 1;
                if (xIsCreated !== yIsCreated) {
                    return xIsCreated - yIsCreated;
                }
                return (Number(x.id) || 0) - (Number(y.id) || 0);
            });

            var statusHistory = [];
            var rejectionNotes = [];
            var lastActivityRaw = app.applied_at || app.created_at || null;

            for (var p = 0; p < pipelineActivities.length; p++) {
                var pAct = pipelineActivities[p];
                var st = Number(pAct.status);
                if (!isNaN(st)) {
                    statusHistory.push(st);
                    if (st === 0) {
                        rejectionNotes.push(pAct.notes ? String(pAct.notes).trim() : "");
                    }
                }
                if (pAct.activity_date) {
                    lastActivityRaw = pAct.activity_date;
                } else if (pAct.created_at) {
                    lastActivityRaw = pAct.created_at;
                }
            }

            if (statusHistory.length === 0) {
                statusHistory.push(1);
            } else {
                var hasAppliedOrLater = false;
                for (var sh = 0; sh < statusHistory.length; sh++) {
                    if (statusHistory[sh] !== 16 && statusHistory[sh] !== 17) {
                        hasAppliedOrLater = true;
                        break;
                    }
                }
                if (!hasAppliedOrLater) {
                    continue;
                }
            }

            var latestStatus = statusHistory[statusHistory.length - 1];
            var latestStatusNotes = [];

            for (var nIdx = 0; nIdx < pipelineActivities.length; nIdx++) {
                var nAct = pipelineActivities[nIdx];
                if (Number(nAct.status) === latestStatus) {
                    var noteText = nAct.notes ? String(nAct.notes).trim() : "";
                    if (noteText && noteText !== "First activity") {
                        latestStatusNotes.push(noteText);
                    }
                }
            }

            var highestStageRank = 0;
            var highestStageStatus = latestStatus;

            for (var h = 0; h < statusHistory.length; h++) {
                var rank = this._getStageRank(statusHistory[h]);
                if (rank > highestStageRank) {
                    highestStageRank = rank;
                    highestStageStatus = statusHistory[h];
                }
            }

            var lastDateObj = lastActivityRaw ? new Date(lastActivityRaw) : null;
            var daysSinceLastActivity = (lastDateObj && !isNaN(lastDateObj.getTime()))
                ? Math.max(0, Math.floor((nowMs - lastDateObj.getTime()) / 86400000))
                : 0;

            var normalizedLocation = this._normalizeLocation(
                app.location,
                app.company && app.company.address ? app.company.address : "",
                app.job_type
            );

            records.push({
                id: app.id,
                job_identity: jobIdentity,
                company_id: app.company_id,
                company_name: companyName || "Unknown Company",
                company_industry: this._normalizeIndustry(app.company && app.company.industry ? app.company.industry : ""),
                location_city: normalizedLocation.city,
                location_region: normalizedLocation.region,
                location_country_code: normalizedLocation.country_code,
                location_province_code: normalizedLocation.province_code,
                location_regency_code: normalizedLocation.regency_code,
                location_district_code: normalizedLocation.district_code,
                is_remote: normalizedLocation.is_remote,
                position: positionName || "-",
                channel: this._normalizeChannel(app.apply_in, app.source),
                applied_at: app.applied_at || app.created_at || null,
                last_activity_at: lastActivityRaw,
                days_since_last_activity: daysSinceLastActivity,
                status_history: statusHistory,
                latest_status: latestStatus,
                highest_stage_rank: highestStageRank,
                highest_stage_status: highestStageStatus,
                rejection_notes: rejectionNotes,
                latest_status_notes: latestStatusNotes
            });
        }

        return records;
    }

    _buildSummary(records) {
        var total = records.length;
        var respondedStatuses = { 0: true, 2: true, 3: true, 4: true, 5: true, 6: true, 7: true, 8: true, 9: true };
        var noResponseStatuses = { 1: true, 11: true, 12: true, 13: true };

        var respondedCount = 0;
        var interviewPoolCount = 0;
        var interviewPassedCount = 0;
        var noResponseCount = 0;
        var noResponseBreakdown = {
            applied: 0,
            on_hold: 0,
            ghosted: 0,
            talent_pool: 0
        };

        for (var i = 0; i < records.length; i++) {
            var rec = records[i];
            var st = rec.latest_status;
            var hist = rec.status_history;

            var hasEverResponded = Boolean(respondedStatuses[st]);
            if (!hasEverResponded) {
                for (var h = 0; h < hist.length; h++) {
                    if (respondedStatuses[hist[h]]) {
                        hasEverResponded = true;
                        break;
                    }
                }
            }
            if (hasEverResponded) {
                respondedCount++;
            }

            var reachedInterview = false;
            var reachedOfferOrHired = false;
            for (var k = 0; k < hist.length; k++) {
                var code = hist[k];
                if (code === 6 || code === 7 || code === 8 || code === 9) {
                    reachedInterview = true;
                }
                if (code === 8 || code === 9) {
                    reachedOfferOrHired = true;
                }
            }
            if (reachedInterview) {
                interviewPoolCount++;
                if (reachedOfferOrHired) {
                    interviewPassedCount++;
                }
            }

            if (noResponseStatuses[st]) {
                noResponseCount++;
                if (st === 1) noResponseBreakdown.applied++;
                else if (st === 11) noResponseBreakdown.on_hold++;
                else if (st === 12) noResponseBreakdown.ghosted++;
                else if (st === 13) noResponseBreakdown.talent_pool++;
            }
        }

        return {
            total_applications: total,
            response_rate: {
                percentage: this._roundPct(respondedCount, total),
                responded_count: respondedCount,
                unresponded_count: total - respondedCount,
                total_count: total
            },
            interview_pass_rate: {
                percentage: this._roundPct(interviewPassedCount, interviewPoolCount),
                passed_count: interviewPassedCount,
                interviewed_count: interviewPoolCount
            },
            no_response: {
                count: noResponseCount,
                percentage: this._roundPct(noResponseCount, total),
                breakdown: noResponseBreakdown
            }
        };
    }

    _buildFunnel(records) {
        var total = records.length;
        var stageCounts = {
            applied: total,
            screening: 0,
            interview: 0,
            offering: 0,
            hired: 0
        };

        var rejectedByStage = {
            cv_screening: 0,
            interview: 0,
            offering: 0
        };

        var stalledByStage = {
            cv_screening: 0,
            interview: 0
        };

        var explicitGhostedCount = 0;
        var expiredOnHoldCount = 0;
        var staleAppliedCount = 0;

        for (var i = 0; i < records.length; i++) {
            var rec = records[i];
            var hist = rec.status_history;
            var latest = rec.latest_status;

            var maxTier = 1;
            var lastActiveBeforeReject = 1;

            for (var h = 0; h < hist.length; h++) {
                var s = hist[h];
                if (s === 2 || s === 3 || s === 4 || s === 5) {
                    if (maxTier < 2) maxTier = 2;
                    lastActiveBeforeReject = s;
                } else if (s === 6 || s === 7) {
                    if (maxTier < 3) maxTier = 3;
                    lastActiveBeforeReject = s;
                } else if (s === 8) {
                    if (maxTier < 4) maxTier = 4;
                    lastActiveBeforeReject = s;
                } else if (s === 9) {
                    if (maxTier < 5) maxTier = 5;
                    lastActiveBeforeReject = s;
                } else if (s === 1 || s === 14) {
                    lastActiveBeforeReject = s;
                }
            }

            if (maxTier >= 2) stageCounts.screening++;
            if (maxTier >= 3) stageCounts.interview++;
            if (maxTier >= 4) stageCounts.offering++;
            if (maxTier >= 5) stageCounts.hired++;

            if (latest === 0) {
                if (maxTier >= 4 || lastActiveBeforeReject === 8) {
                    rejectedByStage.offering++;
                } else if (maxTier >= 3 || lastActiveBeforeReject === 6 || lastActiveBeforeReject === 7) {
                    rejectedByStage.interview++;
                } else {
                    rejectedByStage.cv_screening++;
                }
            }

            if (latest === 12) {
                explicitGhostedCount++;
            } else if (latest === 11 && rec.days_since_last_activity > 30) {
                expiredOnHoldCount++;
            } else if (latest === 1 && rec.days_since_last_activity > 30) {
                staleAppliedCount++;
            }
        }

        var stages = [
            {
                key: "applied",
                label: "Terkirim",
                statuses: [1],
                count: stageCounts.applied,
                percentage_of_total: this._roundPct(stageCounts.applied, total),
                conversion_from_previous: 100
            },
            {
                key: "screening",
                label: "Screening / Review",
                statuses: [2, 3, 4, 5],
                count: stageCounts.screening,
                percentage_of_total: this._roundPct(stageCounts.screening, total),
                conversion_from_previous: this._roundPct(stageCounts.screening, stageCounts.applied)
            },
            {
                key: "interview",
                label: "Interview",
                statuses: [6, 7],
                count: stageCounts.interview,
                percentage_of_total: this._roundPct(stageCounts.interview, total),
                conversion_from_previous: this._roundPct(stageCounts.interview, stageCounts.screening)
            },
            {
                key: "offering",
                label: "Offering",
                statuses: [8],
                count: stageCounts.offering,
                percentage_of_total: this._roundPct(stageCounts.offering, total),
                conversion_from_previous: this._roundPct(stageCounts.offering, stageCounts.interview)
            },
            {
                key: "hired",
                label: "Hired",
                statuses: [9],
                count: stageCounts.hired,
                percentage_of_total: this._roundPct(stageCounts.hired, total),
                conversion_from_previous: this._roundPct(stageCounts.hired, stageCounts.offering)
            }
        ];

        var totalCvScreeningDrop = rejectedByStage.cv_screening + stalledByStage.cv_screening;
        var totalInterviewDrop = rejectedByStage.interview + stalledByStage.interview;
        var topDropOffStage = totalCvScreeningDrop >= totalInterviewDrop
            ? {
                key: "screening",
                label: "CV / Screening",
                rejected_count: rejectedByStage.cv_screening,
                stalled_count: stalledByStage.cv_screening,
                total_count: totalCvScreeningDrop
            }
            : {
                key: "interview",
                label: "Setelah Interview",
                rejected_count: rejectedByStage.interview,
                stalled_count: stalledByStage.interview,
                total_count: totalInterviewDrop
            };

        var ghostedAndExpiredTotal = explicitGhostedCount + expiredOnHoldCount;

        return {
            stages: stages,
            drop_off: {
                top_stage: topDropOffStage,
                rejected_breakdown: {
                    cv_screening: rejectedByStage.cv_screening,
                    interview: rejectedByStage.interview,
                    offering: rejectedByStage.offering
                },
                stalled_breakdown: {
                    cv_screening: stalledByStage.cv_screening,
                    interview: stalledByStage.interview
                }
            },
            ghosted_and_expired: {
                count: ghostedAndExpiredTotal,
                percentage: this._roundPct(ghostedAndExpiredTotal, total),
                explicit_ghosted_count: explicitGhostedCount,
                expired_on_hold_30d_count: expiredOnHoldCount,
                stale_applied_30d_count: staleAppliedCount
            }
        };
    }

    _buildRejectionInsights(records) {
        var rejectedRecords = [];
        for (var i = 0; i < records.length; i++) {
            if (records[i].latest_status === 0) {
                rejectedRecords.push(records[i]);
            }
        }

        var totalRejected = rejectedRecords.length;
        var reasonConfigs = this._loadActiveRejectionReasons();
        var buckets = {};
        var orderedCodes = [];
        var fallbackCode = null;

        for (var c = 0; c < reasonConfigs.length; c++) {
            var cfg = reasonConfigs[c];
            buckets[cfg.code] = {
                code: cfg.code,
                label: cfg.label,
                is_actionable: cfg.is_actionable,
                sort_order: cfg.sort_order,
                matchers: cfg.matchers,
                count: 0,
                applications: []
            };
            orderedCodes.push(cfg.code);

            if (cfg.matchers.length === 0 && !fallbackCode) {
                fallbackCode = cfg.code;
            }
        }

        if (!fallbackCode) {
            fallbackCode = "NO_SPECIFIC_REASON";
            if (!buckets[fallbackCode]) {
                buckets[fallbackCode] = {
                    code: fallbackCode,
                    label: "Tanpa Alasan Spesifik",
                    is_actionable: false,
                    sort_order: 999,
                    matchers: [],
                    count: 0,
                    applications: []
                };
                orderedCodes.push(fallbackCode);
            }
        }

        for (var r = 0; r < rejectedRecords.length; r++) {
            var item = rejectedRecords[r];
            var combinedNotes = item.rejection_notes.join(" | ").trim();
            var matchedCodes = this._classifyRejectionNotes(combinedNotes, reasonConfigs, fallbackCode);

            for (var m = 0; m < matchedCodes.length; m++) {
                var code = matchedCodes[m];
                if (!buckets[code]) continue;
                buckets[code].count++;
                buckets[code].applications.push({
                    id: item.id,
                    job_identity: item.job_identity,
                    company_name: item.company_name,
                    position: item.position,
                    notes: combinedNotes || null
                });
            }
        }

        var reasons = [];
        for (var o = 0; o < orderedCodes.length; o++) {
            var bucket = buckets[orderedCodes[o]];
            reasons.push({
                code: bucket.code,
                label: bucket.label,
                is_actionable: bucket.is_actionable,
                count: bucket.count,
                percentage: this._roundPct(bucket.count, totalRejected),
                applications: bucket.applications,
                _sort_order: bucket.sort_order
            });
        }

        reasons.sort(function (a, b) {
            if (b.count !== a.count) {
                return b.count - a.count;
            }
            return a._sort_order - b._sort_order;
        });

        for (var cleanIdx = 0; cleanIdx < reasons.length; cleanIdx++) {
            delete reasons[cleanIdx]._sort_order;
        }

        return {
            total_rejected: totalRejected,
            reasons: reasons
        };
    }

    _loadActiveRejectionReasons() {
        var rows = [];
        try {
            if (typeof RejectionReason !== "undefined") {
                rows = RejectionReason.orderBy("sort_order", "asc").get();
            }
        } catch (e) {
            rows = [];
        }

        if (!Array.isArray(rows) || rows.length === 0) {
            return this._getDefaultRejectionReasonConfigs();
        }

        var configs = [];
        for (var i = 0; i < rows.length; i++) {
            var row = rows[i];
            if (!row) continue;

            var isActive = row.is_active === true ||
                String(row.is_active).trim().toLowerCase() === "true" ||
                String(row.is_active).trim() === "1";
            if (!isActive) continue;

            var code = String(row.code || "").trim().toUpperCase();
            var label = String(row.label || code).trim();
            if (!code) continue;

            var isActionable = row.is_actionable === true ||
                String(row.is_actionable).trim().toLowerCase() === "true" ||
                String(row.is_actionable).trim() === "1";

            var sortOrder = parseInt(row.sort_order, 10);
            if (isNaN(sortOrder)) sortOrder = 99;

            configs.push({
                code: code,
                label: label,
                is_actionable: isActionable,
                sort_order: sortOrder,
                matchers: this._compileReasonMatchers(row.keywords)
            });
        }

        return configs.length > 0 ? configs : this._getDefaultRejectionReasonConfigs();
    }

    _compileReasonMatchers(rawKeywords) {
        if (rawKeywords === null || rawKeywords === undefined) return [];
        var tokens = Array.isArray(rawKeywords)
            ? rawKeywords
            : String(rawKeywords).split(/[\r\n,|]+/);

        var matchers = [];
        for (var i = 0; i < tokens.length; i++) {
            var term = String(tokens[i] || "").trim();
            if (!term) continue;

            var slashRegex = term.match(/^\/(.+)\/([gimsuy]*)$/);
            try {
                if (slashRegex) {
                    var flags = slashRegex[2] || "i";
                    if (flags.indexOf("i") === -1) flags += "i";
                    matchers.push(new RegExp(slashRegex[1], flags));
                } else {
                    var escaped = term
                        .replace(/[.*+?^${}()|[\]\\]/g, "\\$&")
                        .replace(/\s+/g, "\\s+");
                    matchers.push(new RegExp(escaped, "i"));
                }
            } catch (_) {
            }
        }
        return matchers;
    }

    _classifyRejectionNotes(notes, reasonConfigs, fallbackCode) {
        if (!notes) {
            return [fallbackCode];
        }

        var matched = [];
        for (var i = 0; i < reasonConfigs.length; i++) {
            var cfg = reasonConfigs[i];
            if (!cfg.matchers || cfg.matchers.length === 0) continue;

            for (var m = 0; m < cfg.matchers.length; m++) {
                if (cfg.matchers[m].test(notes)) {
                    matched.push(cfg.code);
                    break;
                }
            }
        }

        if (matched.length === 0) {
            matched.push(fallbackCode);
        }
        return matched;
    }

    _getDefaultRejectionReasonConfigs() {
        return [
            {
                code: "QUALIFICATION_EXPERIENCE",
                label: "Pengalaman / Kualifikasi",
                is_actionable: true,
                sort_order: 1,
                matchers: this._compileReasonMatchers("kualifikasi, pengalaman, experience, keterampilan, keahlian, skill, tahun, jurusan, pendidikan, strict")
            },
            {
                code: "SALARY_MISMATCH",
                label: "Ekspektasi Gaji",
                is_actionable: true,
                sort_order: 2,
                matchers: this._compileReasonMatchers("gaji, salary, kompensasi, upah, budget")
            },
            {
                code: "POSITION_CLOSED",
                label: "Posisi Ditutup / Dibatalkan",
                is_actionable: false,
                sort_order: 3,
                matchers: this._compileReasonMatchers("ditutup, closed, cancel, dibatalkan, freeze, penuh, filled, expired, kedaluwarsa")
            },
            {
                code: "NO_SPECIFIC_REASON",
                label: "Tanpa Alasan Spesifik",
                is_actionable: false,
                sort_order: 99,
                matchers: []
            }
        ];
    }

    _buildChannelEffectiveness(records) {
        var total = records.length;
        var channelMap = {};

        for (var i = 0; i < records.length; i++) {
            var rec = records[i];
            var ch = rec.channel;
            if (!channelMap[ch]) {
                channelMap[ch] = {
                    channel: ch,
                    volume: 0,
                    responded_count: 0,
                    screening_or_beyond_count: 0,
                    interview_or_beyond_count: 0,
                    rejected_count: 0,
                    passive_count: 0
                };
            }

            var entry = channelMap[ch];
            entry.volume++;

            var hist = rec.status_history;
            var latest = rec.latest_status;
            var hasResponded = false;
            var reachedScreening = false;
            var reachedInterview = false;

            for (var h = 0; h < hist.length; h++) {
                var st = hist[h];
                if (st === 0 || (st >= 2 && st <= 9)) {
                    hasResponded = true;
                }
                if (st >= 2 && st <= 9) {
                    reachedScreening = true;
                }
                if (st >= 6 && st <= 9) {
                    reachedInterview = true;
                }
            }

            if (hasResponded) entry.responded_count++;
            if (reachedScreening) entry.screening_or_beyond_count++;
            if (reachedInterview) entry.interview_or_beyond_count++;
            if (latest === 0) entry.rejected_count++;
            if (latest === 1 || latest === 11 || latest === 12 || latest === 13) entry.passive_count++;
        }

        var keys = Object.keys(channelMap);
        var avgVolume = keys.length > 0 ? (total / keys.length) : 1;
        var channels = [];

        for (var k = 0; k < keys.length; k++) {
            var item = channelMap[keys[k]];
            var effectivenessScore = item.screening_or_beyond_count > 0
                ? this._roundPct(item.screening_or_beyond_count, item.volume + avgVolume)
                : 0;

            channels.push({
                channel: item.channel,
                volume: item.volume,
                volume_share_percentage: this._roundPct(item.volume, total),
                responded_count: item.responded_count,
                response_rate: this._roundPct(item.responded_count, item.volume),
                screening_count: item.screening_or_beyond_count,
                screening_conversion_rate: this._roundPct(item.screening_or_beyond_count, item.volume),
                interview_count: item.interview_or_beyond_count,
                interview_conversion_rate: this._roundPct(item.interview_or_beyond_count, item.volume),
                rejected_count: item.rejected_count,
                passive_count: item.passive_count,
                passive_rate: this._roundPct(item.passive_count, item.volume),
                effectiveness_score: effectivenessScore
            });
        }

        channels.sort(function (a, b) {
            if (b.effectiveness_score !== a.effectiveness_score) {
                return b.effectiveness_score - a.effectiveness_score;
            }
            if (b.screening_count !== a.screening_count) {
                return b.screening_count - a.screening_count;
            }
            if (b.interview_count !== a.interview_count) {
                return b.interview_count - a.interview_count;
            }
            return b.volume - a.volume;
        });

        var topConvertingChannel = (channels.length > 0 && channels[0].effectiveness_score > 0)
            ? channels[0]
            : null;

        return {
            total_channels: channels.length,
            top_converting_channel: topConvertingChannel,
            channels: channels
        };
    }

    _normalizeIndustry(rawIndustry) {
        var raw = String(rawIndustry || "").trim();
        if (!raw || raw === "-") return "Lainnya";

        var lower = raw.toLowerCase();

        if (this._hasAnyKeyword(lower, [
            "information technology", "it services", "it consulting", "it consultant",
            "jasa ti", "konsultan ti", "teknologi, informasi", "layanan dan teknologi informasi",
            "perangkat lunak", "software", "digital technology", "technology services",
            "robotics", "automation", "robot industri", "system integration",
            "telekomunikasi"
        ])) {
            return "IT, Software & Automation";
        }

        if (this._hasAnyKeyword(lower, [
            "kendaraan bermotor", "otomotif", "automotive", "manufaktur mesin",
            "pompa air"
        ])) {
            return "Automotive & Machinery";
        }

        if (this._hasAnyKeyword(lower, [
            "health", "kesehatan", "medical", "medis", "hospital",
            "pharmaceutical", "farmasi", "bioteknologi", "biotechnology",
            "biomedis", "veterinary"
        ])) {
            return "Healthcare & Pharma";
        }

        if (this._hasAnyKeyword(lower, [
            "fmcg", "makanan", "minuman", "food", "beverage", "fast food",
            "susu", "tobacco", "tembakau", "kosmetik", "perawatan diri",
            "pembersih", "penyetan cok", "kapal api"
        ])) {
            return "FMCG & F&B";
        }

        if (this._hasAnyKeyword(lower, [
            "construction", "konstruksi", "real estate", "property",
            "material bangunan", "building material", "semen", "kawasan industri"
        ])) {
            return "Construction & Property";
        }

        if (this._hasAnyKeyword(lower, [
            "logistik", "logistics", "transportasi", "transportation",
            "freight", "warehousing", "container depot", "rantai pasokan"
        ])) {
            return "Logistics & Supply Chain";
        }

        if (this._hasAnyKeyword(lower, [
            "fintech", "banking", "financial", "multifinance", "asuransi", "insurance"
        ])) {
            return "Financial Services";
        }

        if (this._hasAnyKeyword(lower, [
            "pertambangan", "mining", "oil and gas", "agriculture",
            "agribisnis", "farm equipment", "forestry", "fishing"
        ])) {
            return "Mining, Energy & Agribusiness";
        }

        if (this._hasAnyKeyword(lower, [
            "manufaktur", "manufacturing", "manufacture", "plastik", "plastics",
            "kimia", "chemicals", "kemasan", "packaging", "kertas", "paper",
            "logam", "tekstil", "textile", "garment", "apparel", "barang konsumsi"
        ])) {
            return "Manufacturing & Industrial";
        }

        if (this._hasAnyKeyword(lower, [
            "retail", "ritel", "trading", "trade", "perdagangan", "direct selling",
            "industrial trading"
        ])) {
            return "Retail & Trading";
        }

        if (this._hasAnyKeyword(lower, [
            "education", "perguruan tinggi"
        ])) {
            return "Education";
        }

        if (this._hasAnyKeyword(lower, [
            "konsultan", "consulting", "manajemen strategis", "human resources",
            "sumber daya manusia", "outsourcing", "employment", "job portal",
            "periklanan", "advertising", "media", "entertainment", "hiburan",
            "exhibition", "mice", "tourism", "travel", "percetakan", "franchise"
        ])) {
            return "Consulting, HR & Media";
        }

        return "Lainnya";
    }

    _hasAnyKeyword(text, keywords) {
        for (var i = 0; i < keywords.length; i++) {
            if (text.indexOf(keywords[i]) !== -1) {
                return true;
            }
        }
        return false;
    }

    _buildIndustryDistribution(records) {
        var totalApplications = records.length;
        var industryMap = {};
        var globalCompanySeen = {};
        var totalCompanies = 0;

        for (var i = 0; i < records.length; i++) {
            var rec = records[i];
            var ind = rec.company_industry || "Lainnya";

            if (!industryMap[ind]) {
                industryMap[ind] = {
                    industry: ind,
                    company_count: 0,
                    application_count: 0,
                    _seenCompanies: {}
                };
            }

            var entry = industryMap[ind];
            entry.application_count++;

            var compKey = rec.company_id ? String(rec.company_id) : ("name:" + rec.company_name);
            if (!entry._seenCompanies[compKey]) {
                entry._seenCompanies[compKey] = true;
                entry.company_count++;
            }
            if (!globalCompanySeen[compKey]) {
                globalCompanySeen[compKey] = true;
                totalCompanies++;
            }
        }

        var keys = Object.keys(industryMap);
        var industries = [];

        for (var k = 0; k < keys.length; k++) {
            var item = industryMap[keys[k]];
            industries.push({
                industry: item.industry,
                company_count: item.company_count,
                application_count: item.application_count,
                share_percentage: this._roundPct(item.application_count, totalApplications)
            });
        }

        industries.sort(function (a, b) {
            if (b.application_count !== a.application_count) {
                return b.application_count - a.application_count;
            }
            if (b.company_count !== a.company_count) {
                return b.company_count - a.company_count;
            }
            return a.industry.localeCompare(b.industry);
        });

        return {
            total_industries: industries.length,
            total_companies: totalCompanies,
            total_applications: totalApplications,
            industries: industries
        };
    }

    _formatProvinceDisplayName(rawName) {
        var upper = String(rawName || "").trim().toUpperCase();
        if (!upper) return "Lainnya";
        var acronyms = { DKI: true, DI: true, NTB: true, NTT: true };
        var words = upper.split(/\s+/);
        var formatted = [];
        for (var i = 0; i < words.length; i++) {
            var w = words[i];
            if (acronyms[w]) {
                formatted.push(w);
            } else {
                formatted.push(w.charAt(0) + w.slice(1).toLowerCase());
            }
        }
        return formatted.join(" ");
    }

    _formatRegencyDisplayName(rawName, provinceCode) {
        if (String(provinceCode || "") === "31") {
            return "DKI Jakarta";
        }
        var cleaned = String(rawName || "")
            .trim()
            .replace(/^(KAB\.|KOTA)\s+(ADM\.\s+)?/i, "")
            .replace(/^KEP\.\s+/i, "Kepulauan ");
        if (!cleaned) return "Lainnya";
        var words = cleaned.toUpperCase().split(/\s+/);
        var formatted = [];
        for (var i = 0; i < words.length; i++) {
            var w = words[i];
            formatted.push(w.charAt(0) + w.slice(1).toLowerCase());
        }
        return formatted.join(" ");
    }

    _normalizeLocationSearchText(text) {
        return String(text || "")
            .toLowerCase()
            .replace(/\bsidaorjo\b/g, "sidoarjo")
            .replace(/\bjogjakarta\b/g, "yogyakarta")
            .replace(/\bjogja\b/g, "yogyakarta")
            .replace(/\bjabodetabek\b/g, "jakarta")
            .replace(/[^a-z0-9\s]/g, " ")
            .replace(/\s+/g, " ")
            .trim();
    }

    _containsPhrase(paddedText, phrase) {
        if (!phrase) return false;
        return paddedText.indexOf(" " + phrase + " ") !== -1;
    }

    _getLocationResolver() {
        if (this._locationResolver) {
            return this._locationResolver;
        }

        var self = this;
        var countriesRaw = [];
        var provincesRaw = [];
        var regenciesRaw = [];
        var districtsRaw = [];

        try {
            if (typeof LocationCountry !== "undefined") countriesRaw = LocationCountry.all();
        } catch (_) {
            countriesRaw = [];
        }
        try {
            if (typeof LocationProvince !== "undefined") provincesRaw = LocationProvince.all();
        } catch (_) {
            provincesRaw = [];
        }
        try {
            if (typeof LocationRegency !== "undefined") regenciesRaw = LocationRegency.all();
        } catch (_) {
            regenciesRaw = [];
        }
        try {
            if (typeof LocationDistrict !== "undefined") districtsRaw = LocationDistrict.all();
        } catch (_) {
            districtsRaw = [];
        }

        var countryEntries = [];
        for (var c = 0; c < countriesRaw.length; c++) {
            var cRow = countriesRaw[c];
            if (!cRow || !cRow.name) continue;
            var cName = String(cRow.name).trim();
            var cKey = this._normalizeLocationSearchText(cName);
            if (cKey && cKey.length >= 4) {
                countryEntries.push({
                    key: cKey,
                    name: cName,
                    iso2: String(cRow.iso2 || "").trim().toUpperCase(),
                    region: String(cRow.region || "").trim()
                });
            }
        }
        countryEntries.sort(function (a, b) {
            return b.key.length - a.key.length;
        });

        var provinceByCode = {};
        var provinceById = {};
        var provinceEntries = [];

        for (var p = 0; p < provincesRaw.length; p++) {
            var pRow = provincesRaw[p];
            if (!pRow || !pRow.code) continue;
            var pCode = String(pRow.code).trim();
            var pDisplay = this._formatProvinceDisplayName(pRow.name);
            var pInfo = {
                id: Number(pRow.id) || 0,
                code: pCode,
                name: pDisplay
            };
            provinceByCode[pCode] = pInfo;
            if (pInfo.id) provinceById[pInfo.id] = pInfo;

            var pKey = this._normalizeLocationSearchText(pRow.name);
            if (pKey) {
                provinceEntries.push({
                    key: pKey,
                    code: pCode
                });
            }
        }

        var englishProvinceAliases = [
            { key: "east java", code: "35" },
            { key: "west java", code: "32" },
            { key: "central java", code: "33" },
            { key: "greater jakarta", code: "31" },
            { key: "special region of yogyakarta", code: "34" },
            { key: "north sumatra", code: "12" },
            { key: "west sumatra", code: "13" },
            { key: "south sumatra", code: "16" },
            { key: "riau islands", code: "21" },
            { key: "bangka belitung", code: "19" },
            { key: "west nusa tenggara", code: "52" },
            { key: "east nusa tenggara", code: "53" },
            { key: "west kalimantan", code: "61" },
            { key: "central kalimantan", code: "62" },
            { key: "south kalimantan", code: "63" },
            { key: "east kalimantan", code: "64" },
            { key: "north kalimantan", code: "65" },
            { key: "north sulawesi", code: "71" },
            { key: "central sulawesi", code: "72" },
            { key: "south sulawesi", code: "73" },
            { key: "southeast sulawesi", code: "74" },
            { key: "west sulawesi", code: "76" }
        ];

        for (var ep = 0; ep < englishProvinceAliases.length; ep++) {
            if (provinceByCode[englishProvinceAliases[ep].code]) {
                provinceEntries.push(englishProvinceAliases[ep]);
            }
        }
        provinceEntries.sort(function (a, b) {
            return b.key.length - a.key.length;
        });

        var regencyByCode = {};
        var regencyById = {};
        var regencyEntries = [];

        for (var r = 0; r < regenciesRaw.length; r++) {
            var rRow = regenciesRaw[r];
            if (!rRow || !rRow.code) continue;
            var rCode = String(rRow.code).trim();
            var rProvCode = String(rRow.province_code || rCode.split(".")[0] || "").trim();
            var rDisplay = this._formatRegencyDisplayName(rRow.name, rProvCode);
            var rInfo = {
                id: Number(rRow.id) || 0,
                code: rCode,
                province_code: rProvCode,
                raw_name: String(rRow.name || "").trim(),
                name: rDisplay
            };
            regencyByCode[rCode] = rInfo;
            if (rInfo.id) regencyById[rInfo.id] = rInfo;

            var strippedKey = this._normalizeLocationSearchText(
                String(rRow.name || "").replace(/^(KAB\.|KOTA)\s+(ADM\.\s+)?/i, "")
            );
            var fullRegKey = this._normalizeLocationSearchText(rRow.name);

            if (strippedKey && strippedKey.length >= 4) {
                regencyEntries.push({
                    key: strippedKey,
                    code: rCode,
                    province_code: rProvCode,
                    is_kota: /^KOTA\b/i.test(rInfo.raw_name)
                });
            }
            if (fullRegKey && fullRegKey !== strippedKey) {
                regencyEntries.push({
                    key: fullRegKey,
                    code: rCode,
                    province_code: rProvCode,
                    is_kota: /^KOTA\b/i.test(rInfo.raw_name)
                });
            }
        }

        if (provinceByCode["31"]) {
            regencyEntries.push({
                key: "jakarta",
                code: "31.71",
                province_code: "31",
                is_kota: true
            });
        }
        if (regencyByCode["36.74"]) {
            regencyEntries.push({
                key: "south tangerang",
                code: "36.74",
                province_code: "36",
                is_kota: true
            });
        }

        regencyEntries.sort(function (a, b) {
            return b.key.length - a.key.length;
        });

        var genericDistrictWords = {
            tengah: true, utara: true, selatan: true, barat: true, timur: true,
            kota: true, baru: true, indah: true, jaya: true, sari: true,
            maju: true, batu: true, air: true, sungai: true, gunung: true,
            pulau: true, pondok: true, pasar: true, kebon: true, karang: true,
            tanjung: true, lubuk: true, muara: true, pantai: true, bukit: true,
            lembah: true, teluk: true, kuala: true, taman: true
        };

        var districtByCode = {};
        var districtEntries = [];

        for (var d = 0; d < districtsRaw.length; d++) {
            var dRow = districtsRaw[d];
            if (!dRow || !dRow.code) continue;
            var dCode = String(dRow.code).trim();
            var dParts = dCode.split(".");
            var dProvCode = String(dRow.province_code || dParts[0] || "").trim();
            var dRegCode = String(dRow.regency_code || (dParts.length >= 2 ? dParts[0] + "." + dParts[1] : "")).trim();
            var dName = String(dRow.name || "").trim();
            var dKey = this._normalizeLocationSearchText(dName);

            districtByCode[dCode] = {
                id: Number(dRow.id) || 0,
                code: dCode,
                regency_code: dRegCode,
                province_code: dProvCode,
                name: dName
            };

            if (dKey && dKey.length >= 4) {
                districtEntries.push({
                    key: dKey,
                    code: dCode,
                    regency_code: dRegCode,
                    province_code: dProvCode,
                    is_generic: Boolean(genericDistrictWords[dKey])
                });
            }
        }

        var commercialAreaAliases = [
            { key: "scbd", code: "31.74.07", regency_code: "31.74", province_code: "31", is_generic: false },
            { key: "sudirman", code: "31.74.07", regency_code: "31.74", province_code: "31", is_generic: false },
            { key: "senayan", code: "31.74.07", regency_code: "31.74", province_code: "31", is_generic: false },
            { key: "blok m", code: "31.74.07", regency_code: "31.74", province_code: "31", is_generic: false },
            { key: "mega kuningan", code: "31.74.02", regency_code: "31.74", province_code: "31", is_generic: false },
            { key: "rasuna said", code: "31.74.02", regency_code: "31.74", province_code: "31", is_generic: false },
            { key: "gatot subroto", code: "31.74.02", regency_code: "31.74", province_code: "31", is_generic: false },
            { key: "tb simatupang", code: "31.74.06", regency_code: "31.74", province_code: "31", is_generic: false },
            { key: "pondok indah", code: "31.74.05", regency_code: "31.74", province_code: "31", is_generic: false },
            { key: "kemang", code: "31.74.03", regency_code: "31.74", province_code: "31", is_generic: false },
            { key: "thamrin", code: "31.71.06", regency_code: "31.71", province_code: "31", is_generic: false },
            { key: "cempaka mas", code: "31.71.03", regency_code: "31.71", province_code: "31", is_generic: false },
            { key: "binus anggrek", code: "31.73.07", regency_code: "31.73", province_code: "31", is_generic: false },
            { key: "pantai indah kapuk", code: "31.72.01", regency_code: "31.72", province_code: "31", is_generic: false },
            { key: "pik", code: "31.72.01", regency_code: "31.72", province_code: "31", is_generic: false },
            { key: "pluit", code: "31.72.01", regency_code: "31.72", province_code: "31", is_generic: false },
            { key: "sunter", code: "31.72.02", regency_code: "31.72", province_code: "31", is_generic: false },
            { key: "kelapa gading", code: "31.72.06", regency_code: "31.72", province_code: "31", is_generic: false },
            { key: "alam sutera", code: "36.74.02", regency_code: "36.74", province_code: "36", is_generic: false },
            { key: "bsd", code: "36.74.01", regency_code: "36.74", province_code: "36", is_generic: false },
            { key: "bintaro", code: "36.74.03", regency_code: "36.74", province_code: "36", is_generic: false },
            { key: "lippo karawaci", code: "36.03.17", regency_code: "36.03", province_code: "36", is_generic: false },
            { key: "gading serpong", code: "36.03.17", regency_code: "36.03", province_code: "36", is_generic: false },
            { key: "margonda", code: "32.76.05", regency_code: "32.76", province_code: "32", is_generic: false },
            { key: "sentul", code: "32.01.05", regency_code: "32.01", province_code: "32", is_generic: false },
            { key: "cikarang", code: "32.16.20", regency_code: "32.16", province_code: "32", is_generic: false },
            { key: "delta silicon", code: "32.16.20", regency_code: "32.16", province_code: "32", is_generic: false },
            { key: "jababeka", code: "32.16.08", regency_code: "32.16", province_code: "32", is_generic: false },
            { key: "mm2100", code: "32.16.07", regency_code: "32.16", province_code: "32", is_generic: false },
            { key: "lippo cikarang", code: "32.16.19", regency_code: "32.16", province_code: "32", is_generic: false },
            { key: "ejip", code: "32.16.19", regency_code: "32.16", province_code: "32", is_generic: false },
            { key: "tambun", code: "32.16.06", regency_code: "32.16", province_code: "32", is_generic: false },
            { key: "kiic", code: "32.15.27", regency_code: "32.15", province_code: "32", is_generic: false },
            { key: "suryacipta", code: "32.15.26", regency_code: "32.15", province_code: "32", is_generic: false },
            { key: "ungaran", code: "33.22.18", regency_code: "33.22", province_code: "33", is_generic: false },
            { key: "sier", code: "35.78.03", regency_code: "35.78", province_code: "35", is_generic: false },
            { key: "pier", code: "35.14.13", regency_code: "35.14", province_code: "35", is_generic: false }
        ];

        for (var ca = 0; ca < commercialAreaAliases.length; ca++) {
            if (regencyByCode[commercialAreaAliases[ca].regency_code]) {
                districtEntries.push(commercialAreaAliases[ca]);
            }
        }

        districtEntries.sort(function (a, b) {
            return b.key.length - a.key.length;
        });

        var villageEntriesCache = null;
        var getVillageEntries = function () {
            if (villageEntriesCache !== null) {
                return villageEntriesCache;
            }
            villageEntriesCache = [];
            var villagesRaw = [];
            try {
                if (typeof LocationVillage !== "undefined") {
                    villagesRaw = LocationVillage.all();
                }
            } catch (_) {
                villagesRaw = [];
            }

            for (var v = 0; v < villagesRaw.length; v++) {
                var vRow = villagesRaw[v];
                if (!vRow || !vRow.code) continue;
                var vCode = String(vRow.code).trim();
                var vParts = vCode.split(".");
                var vProvCode = String(vRow.province_code || vParts[0] || "").trim();
                var vRegCode = String(vRow.regency_code || (vParts.length >= 2 ? vParts[0] + "." + vParts[1] : "")).trim();
                var vDistCode = String(vRow.district_code || (vParts.length >= 3 ? vParts[0] + "." + vParts[1] + "." + vParts[2] : "")).trim();
                var vKey = self._normalizeLocationSearchText(vRow.name);

                if (vKey && vKey.length >= 5 && !genericDistrictWords[vKey]) {
                    villageEntriesCache.push({
                        key: vKey,
                        code: vCode,
                        district_code: vDistCode,
                        regency_code: vRegCode,
                        province_code: vProvCode
                    });
                }
            }
            return villageEntriesCache;
        };

        this._locationResolver = {
            countryEntries: countryEntries,
            provinceByCode: provinceByCode,
            provinceById: provinceById,
            provinceEntries: provinceEntries,
            regencyByCode: regencyByCode,
            regencyById: regencyById,
            regencyEntries: regencyEntries,
            districtByCode: districtByCode,
            districtEntries: districtEntries,
            getVillageEntries: getVillageEntries
        };

        return this._locationResolver;
    }

    _matchLocationText(sourceText, isRemote) {
        var resolver = this._getLocationResolver();
        var normalized = this._normalizeLocationSearchText(sourceText);
        if (!normalized) {
            return {
                city: "Lainnya",
                region: "Lainnya",
                is_remote: isRemote,
                country_code: null,
                province_code: null,
                regency_code: null,
                district_code: null
            };
        }

        var padded = " " + normalized + " ";

        var matchedProvinceCodes = {};
        var matchedProvinceList = [];
        for (var p = 0; p < resolver.provinceEntries.length; p++) {
            var pEntry = resolver.provinceEntries[p];
            if (this._containsPhrase(padded, pEntry.key)) {
                if (!matchedProvinceCodes[pEntry.code]) {
                    matchedProvinceCodes[pEntry.code] = true;
                    matchedProvinceList.push(pEntry.code);
                }
            }
        }

        var matchedRegencyCodes = {};
        var bestRegency = null;
        var bestRegencyScore = -1;

        for (var r = 0; r < resolver.regencyEntries.length; r++) {
            var rEntry = resolver.regencyEntries[r];
            if (!this._containsPhrase(padded, rEntry.key)) continue;

            matchedRegencyCodes[rEntry.code] = true;
            var rScore = 10 + rEntry.key.length;

            if (matchedProvinceCodes[rEntry.province_code]) {
                rScore += 60;
            } else if (matchedProvinceList.length > 0) {
                rScore -= 40;
            }

            if (this._containsPhrase(padded, "kota " + rEntry.key) && rEntry.is_kota) {
                rScore += 25;
            } else if ((this._containsPhrase(padded, "kab " + rEntry.key) || this._containsPhrase(padded, "kabupaten " + rEntry.key)) && !rEntry.is_kota) {
                rScore += 25;
            }

            if (rScore > bestRegencyScore) {
                bestRegencyScore = rScore;
                bestRegency = rEntry;
            }
        }

        var bestDistrict = null;
        var bestDistrictScore = -1;

        for (var d = 0; d < resolver.districtEntries.length; d++) {
            var dEntry = resolver.districtEntries[d];
            if (!this._containsPhrase(padded, dEntry.key)) continue;

            var hasRegContext = Boolean(matchedRegencyCodes[dEntry.regency_code]);
            var hasProvContext = Boolean(matchedProvinceCodes[dEntry.province_code]);

            if (dEntry.is_generic && !hasRegContext && !hasProvContext) {
                continue;
            }

            var dScore = 10 + dEntry.key.length;
            if (hasRegContext) {
                dScore += 100;
            }
            if (hasProvContext) {
                dScore += 60;
            }
            if (!hasProvContext && matchedProvinceList.length > 0) {
                dScore -= 80;
            }
            if (!hasRegContext && bestRegency && bestRegencyScore >= 20 && bestRegency.code !== dEntry.regency_code) {
                dScore -= 50;
            }

            if (dScore > bestDistrictScore) {
                bestDistrictScore = dScore;
                bestDistrict = dEntry;
            }
        }

        if (bestDistrict && bestDistrictScore >= 15) {
            var distRegency = resolver.regencyByCode[bestDistrict.regency_code];
            var distProvince = resolver.provinceByCode[bestDistrict.province_code];
            if (distRegency && distProvince) {
                return {
                    city: distRegency.name,
                    region: distProvince.name,
                    is_remote: isRemote,
                    country_code: "ID",
                    province_code: distProvince.code,
                    regency_code: distRegency.code,
                    district_code: bestDistrict.code
                };
            }
        }

        if (bestRegency && bestRegencyScore >= 14) {
            var regInfo = resolver.regencyByCode[bestRegency.code];
            var regProvince = resolver.provinceByCode[bestRegency.province_code];
            if (regInfo && regProvince) {
                return {
                    city: regInfo.name,
                    region: regProvince.name,
                    is_remote: isRemote,
                    country_code: "ID",
                    province_code: regProvince.code,
                    regency_code: regInfo.code,
                    district_code: null
                };
            }
        }

        var hasIndonesianContext = matchedProvinceList.length > 0 || this._containsPhrase(padded, "indonesia");
        if (hasIndonesianContext || normalized.split(" ").length <= 4) {
            var villageEntries = resolver.getVillageEntries();
            var bestVillage = null;
            var bestVillageScore = -1;

            for (var v = 0; v < villageEntries.length; v++) {
                var vEntry = villageEntries[v];
                if (!this._containsPhrase(padded, vEntry.key)) continue;

                var vHasProv = Boolean(matchedProvinceCodes[vEntry.province_code]);
                var vHasReg = Boolean(matchedRegencyCodes[vEntry.regency_code]);
                if (!vHasProv && !vHasReg && vEntry.key.length < 7) {
                    continue;
                }

                var vScore = 10 + vEntry.key.length;
                if (vHasReg) vScore += 100;
                if (vHasProv) vScore += 60;
                if (!vHasProv && matchedProvinceList.length > 0) vScore -= 80;

                if (vScore > bestVillageScore) {
                    bestVillageScore = vScore;
                    bestVillage = vEntry;
                }
            }

            if (bestVillage && bestVillageScore >= 17) {
                var vilRegency = resolver.regencyByCode[bestVillage.regency_code];
                var vilProvince = resolver.provinceByCode[bestVillage.province_code];
                if (vilRegency && vilProvince) {
                    return {
                        city: vilRegency.name,
                        region: vilProvince.name,
                        is_remote: isRemote,
                        country_code: "ID",
                        province_code: vilProvince.code,
                        regency_code: vilRegency.code,
                        district_code: bestVillage.district_code || null
                    };
                }
            }
        }

        if (matchedProvinceList.length > 0) {
            var provObj = resolver.provinceByCode[matchedProvinceList[0]];
            if (provObj) {
                var provCity = provObj.code === "31" ? "DKI Jakarta" : (provObj.name + " (Lainnya)");
                return {
                    city: provCity,
                    region: provObj.name,
                    is_remote: isRemote,
                    country_code: "ID",
                    province_code: provObj.code,
                    regency_code: null,
                    district_code: null
                };
            }
        }

        for (var c = 0; c < resolver.countryEntries.length; c++) {
            var cEntry = resolver.countryEntries[c];
            if (this._containsPhrase(padded, cEntry.key)) {
                if (cEntry.iso2 === "ID") {
                    return {
                        city: "Indonesia (Nasional)",
                        region: "Nasional",
                        is_remote: isRemote,
                        country_code: "ID",
                        province_code: null,
                        regency_code: null,
                        district_code: null
                    };
                }
                return {
                    city: cEntry.name,
                    region: "Internasional",
                    is_remote: isRemote,
                    country_code: cEntry.iso2 || null,
                    province_code: null,
                    regency_code: null,
                    district_code: null
                };
            }
        }

        return {
            city: "Lainnya",
            region: "Lainnya",
            is_remote: isRemote,
            country_code: null,
            province_code: null,
            regency_code: null,
            district_code: null
        };
    }

    _normalizeLocation(rawLocation, fallbackAddress, rawJobType) {
        var primary = String(rawLocation || "").trim();
        var fallback = String(fallbackAddress || "").trim();
        var jobTypeLower = String(rawJobType || "").trim().toLowerCase();
        var combinedLower = (primary + " " + fallback).toLowerCase();
        var isRemote = combinedLower.indexOf("remote") !== -1 || jobTypeLower.indexOf("remote") !== -1;

        var primaryMatch = null;
        if (primary && primary !== "-") {
            primaryMatch = this._matchLocationText(primary, isRemote);
            if (primaryMatch.city !== "Lainnya" && primaryMatch.city !== "Indonesia (Nasional)") {
                return primaryMatch;
            }
        }

        if (fallback && fallback !== "-") {
            var fallbackMatch = this._matchLocationText(fallback, isRemote);
            if (fallbackMatch.city !== "Lainnya") {
                return fallbackMatch;
            }
        }

        if (primaryMatch) {
            return primaryMatch;
        }

        return {
            city: "Lainnya",
            region: "Lainnya",
            is_remote: isRemote,
            country_code: null,
            province_code: null,
            regency_code: null,
            district_code: null
        };
    }

    _buildLocationDistribution(records) {
        var totalApplications = records.length;
        var cityMap = {};
        var regionMap = {};
        var globalCompanySeen = {};
        var totalCompanies = 0;
        var remoteCount = 0;

        for (var i = 0; i < records.length; i++) {
            var rec = records[i];
            var city = rec.location_city || "Lainnya";
            var region = rec.location_region || "Lainnya";
            var compKey = rec.company_id ? String(rec.company_id) : ("name:" + rec.company_name);

            if (rec.is_remote) {
                remoteCount++;
            }

            if (!globalCompanySeen[compKey]) {
                globalCompanySeen[compKey] = true;
                totalCompanies++;
            }

            if (!cityMap[city]) {
                cityMap[city] = {
                    location: city,
                    region: region,
                    company_count: 0,
                    application_count: 0,
                    remote_count: 0,
                    _seenCompanies: {}
                };
            }

            var cityEntry = cityMap[city];
            cityEntry.application_count++;
            if (rec.is_remote) {
                cityEntry.remote_count++;
            }
            if (!cityEntry._seenCompanies[compKey]) {
                cityEntry._seenCompanies[compKey] = true;
                cityEntry.company_count++;
            }

            if (!regionMap[region]) {
                regionMap[region] = {
                    region: region,
                    city_count: 0,
                    company_count: 0,
                    application_count: 0,
                    _seenCities: {},
                    _seenCompanies: {}
                };
            }

            var regEntry = regionMap[region];
            regEntry.application_count++;
            if (!regEntry._seenCities[city]) {
                regEntry._seenCities[city] = true;
                regEntry.city_count++;
            }
            if (!regEntry._seenCompanies[compKey]) {
                regEntry._seenCompanies[compKey] = true;
                regEntry.company_count++;
            }
        }

        var cityKeys = Object.keys(cityMap);
        var locations = [];
        for (var c = 0; c < cityKeys.length; c++) {
            var cItem = cityMap[cityKeys[c]];
            locations.push({
                location: cItem.location,
                region: cItem.region,
                company_count: cItem.company_count,
                application_count: cItem.application_count,
                remote_count: cItem.remote_count,
                share_percentage: this._roundPct(cItem.application_count, totalApplications)
            });
        }

        locations.sort(function (a, b) {
            if (b.application_count !== a.application_count) {
                return b.application_count - a.application_count;
            }
            if (b.company_count !== a.company_count) {
                return b.company_count - a.company_count;
            }
            return a.location.localeCompare(b.location);
        });

        var regionKeys = Object.keys(regionMap);
        var regions = [];
        for (var r = 0; r < regionKeys.length; r++) {
            var rItem = regionMap[regionKeys[r]];
            regions.push({
                region: rItem.region,
                city_count: rItem.city_count,
                company_count: rItem.company_count,
                application_count: rItem.application_count,
                share_percentage: this._roundPct(rItem.application_count, totalApplications)
            });
        }

        regions.sort(function (a, b) {
            if (b.application_count !== a.application_count) {
                return b.application_count - a.application_count;
            }
            if (b.company_count !== a.company_count) {
                return b.company_count - a.company_count;
            }
            return a.region.localeCompare(b.region);
        });

        return {
            total_locations: locations.length,
            total_regions: regions.length,
            total_companies: totalCompanies,
            total_applications: totalApplications,
            remote_applications_count: remoteCount,
            locations: locations,
            regions: regions
        };
    }

    _buildRepeatApplications(records) {
        var byCompany = {};

        for (var i = 0; i < records.length; i++) {
            var rec = records[i];
            if (!rec.company_id) continue;
            var key = String(rec.company_id);
            if (!byCompany[key]) {
                byCompany[key] = {
                    company_id: rec.company_id,
                    company_name: rec.company_name,
                    industry: rec.company_industry,
                    applications: []
                };
            }
            byCompany[key].applications.push(rec);
        }

        var repeatCompanies = [];
        var progressedFurtherCount = 0;
        var sameOutcomeCount = 0;
        var pendingOrEarlierCount = 0;
        var totalRepeatApplications = 0;

        var companyKeys = Object.keys(byCompany);
        for (var c = 0; c < companyKeys.length; c++) {
            var group = byCompany[companyKeys[c]];
            if (group.applications.length <= 1) continue;

            group.applications.sort(function (a, b) {
                var ta = a.applied_at ? new Date(a.applied_at).getTime() : 0;
                var tb = b.applied_at ? new Date(b.applied_at).getTime() : 0;
                if (!isNaN(ta) && !isNaN(tb) && ta !== tb) {
                    return ta - tb;
                }
                return (Number(a.id) || 0) - (Number(b.id) || 0);
            });

            var firstApp = group.applications[0];
            var latestApp = group.applications[group.applications.length - 1];
            var bestSubsequentRank = -1;

            for (var s = 1; s < group.applications.length; s++) {
                if (group.applications[s].highest_stage_rank > bestSubsequentRank) {
                    bestSubsequentRank = group.applications[s].highest_stage_rank;
                }
            }

            var comparisonOutcome = "pending_or_earlier";
            var comparisonLabel = "Masih Berjalan / Tahap Lebih Awal";

            if (bestSubsequentRank > firstApp.highest_stage_rank) {
                comparisonOutcome = "progressed_further";
                comparisonLabel = "Menembus Tahap Lebih Jauh";
                progressedFurtherCount++;
            } else if (
                latestApp.highest_stage_rank === firstApp.highest_stage_rank &&
                latestApp.latest_status === firstApp.latest_status
            ) {
                comparisonOutcome = "same_outcome";
                comparisonLabel = "Hasil / Tahap Sama";
                sameOutcomeCount++;
            } else {
                pendingOrEarlierCount++;
            }

            var mappedApps = [];
            for (var m = 0; m < group.applications.length; m++) {
                var appItem = group.applications[m];
                mappedApps.push({
                    attempt: m + 1,
                    id: appItem.id,
                    job_identity: appItem.job_identity,
                    position: appItem.position,
                    channel: appItem.channel,
                    applied_at: appItem.applied_at,
                    latest_status: appItem.latest_status,
                    latest_status_label: this._getStatusLabel(appItem.latest_status),
                    highest_stage_status: appItem.highest_stage_status,
                    highest_stage_label: this._getStatusLabel(appItem.highest_stage_status),
                    status_history: appItem.status_history
                });
            }

            totalRepeatApplications += mappedApps.length;

            repeatCompanies.push({
                company_id: group.company_id,
                company_name: group.company_name,
                industry: group.industry,
                application_count: mappedApps.length,
                comparison_outcome: comparisonOutcome,
                comparison_label: comparisonLabel,
                first_application: mappedApps[0],
                latest_application: mappedApps[mappedApps.length - 1],
                applications: mappedApps
            });
        }

        repeatCompanies.sort(function (a, b) {
            if (b.application_count !== a.application_count) {
                return b.application_count - a.application_count;
            }
            return a.company_name.localeCompare(b.company_name);
        });

        return {
            total_repeat_companies: repeatCompanies.length,
            total_repeat_applications: totalRepeatApplications,
            progressed_further_count: progressedFurtherCount,
            same_outcome_count: sameOutcomeCount,
            pending_or_earlier_count: pendingOrEarlierCount,
            companies: repeatCompanies
        };
    }

    _normalizeChannel(applyIn, source) {
        var raw = String(applyIn || source || "").trim();
        if (!raw) return "Lainnya";

        var lower = raw.toLowerCase();
        if (lower.indexOf("jobstreet") !== -1 || lower.indexOf("jobsteret") !== -1 || lower.indexOf("jobsreet") !== -1) {
            return "Jobstreet";
        }
        if (lower.indexOf("glints") !== -1) {
            return "Glints";
        }
        if (lower.indexOf("linkedin") !== -1) {
            return "LinkedIn";
        }
        if (lower.indexOf("dealls") !== -1) {
            return "Dealls";
        }
        if (lower.indexOf("pintarnya") !== -1) {
            return "Pintarnya";
        }
        if (lower.indexOf("microsoft form") !== -1 || lower.indexOf("forms.cloud.microsoft") !== -1 || lower.indexOf("forms.office.com") !== -1) {
            return "Microsoft Form";
        }
        if (
            lower.indexOf("google form") !== -1 ||
            lower.indexOf("gform") !== -1 ||
            lower.indexOf("forms.gle") !== -1 ||
            lower.indexOf("docs.google.com/forms") !== -1 ||
            lower.indexOf("bit.ly/") !== -1 ||
            lower.indexOf("tinyurl.com/") !== -1 ||
            lower.indexOf("bmhg.link/") !== -1
        ) {
            return "Google Form";
        }
        if (
            lower.indexOf("web karir") !== -1 ||
            lower.indexOf("web career") !== -1 ||
            lower.indexOf("career") !== -1 ||
            lower.indexOf("karir") !== -1 ||
            lower.indexOf("myworkdayjobs") !== -1 ||
            lower.indexOf("successfactors") !== -1 ||
            /^https?:\/\//i.test(raw)
        ) {
            return "Website Perusahaan";
        }
        if (lower.indexOf("email") !== -1 || /@/.test(raw)) {
            return "Email";
        }
        return "Lainnya";
    }

    _getStageRank(status) {
        var ranks = {
            0: 0,
            10: 0,
            15: 0,
            16: 0,
            17: 0,
            11: 1,
            12: 1,
            13: 1,
            1: 2,
            14: 2,
            2: 3,
            3: 4,
            4: 5,
            5: 6,
            6: 7,
            7: 8,
            8: 9,
            9: 10
        };
        return Object.prototype.hasOwnProperty.call(ranks, status) ? ranks[status] : 0;
    }

    _getApplicationStatusDefinitions() {
        return [
            { id: 0, label: "Rejected (Ditolak)", is_active_pipeline: false },
            { id: 1, label: "Applied (Dikirim)", is_active_pipeline: true },
            { id: 2, label: "Under Review (Ditinjau manual)", is_active_pipeline: true },
            { id: 3, label: "Portfolio Review (Ditinjau HR)", is_active_pipeline: true },
            { id: 4, label: "Shortlisted (Seleksi)", is_active_pipeline: true },
            { id: 5, label: "Assesment (Psikotest)", is_active_pipeline: true },
            { id: 6, label: "Interview HR", is_active_pipeline: true },
            { id: 7, label: "Interview User/Technical test", is_active_pipeline: true },
            { id: 8, label: "Offering", is_active_pipeline: true },
            { id: 9, label: "Hired (Diterima)", is_active_pipeline: true },
            { id: 10, label: "Withdrawn (Tidak melanjutkan)", is_active_pipeline: false },
            { id: 11, label: "On Hold (Ditunda)", is_active_pipeline: false },
            { id: 12, label: "Ghosted / No Response (30D+)", is_active_pipeline: false },
            { id: 13, label: "Talent Pool", is_active_pipeline: false },
            { id: 14, label: "Re-Opened (Diproses Ulang)", is_active_pipeline: true },
            { id: 15, label: "Position Closed (Posisi Ditutup)", is_active_pipeline: false },
            { id: 16, label: "Job Discovered (Ditemukan)", is_active_pipeline: false },
            { id: 17, label: "Skipped Pre-Apply (Dilewati)", is_active_pipeline: false }
        ];
    }

    _matchSpecificRejectionReasons(notes, reasonConfigs, fallbackCode) {
        if (!notes) return [];

        var matched = [];
        for (var i = 0; i < reasonConfigs.length; i++) {
            var cfg = reasonConfigs[i];
            if (cfg.code === fallbackCode || !cfg.matchers || cfg.matchers.length === 0) {
                continue;
            }
            for (var m = 0; m < cfg.matchers.length; m++) {
                if (cfg.matchers[m].test(notes)) {
                    matched.push(cfg.code);
                    break;
                }
            }
        }
        return matched;
    }

    _buildApplicationsBreakdown(records) {
        var total = records.length;
        var activeStatuses = { 1: true, 2: true, 3: true, 4: true, 5: true, 6: true, 7: true, 8: true, 11: true, 13: true, 14: true };
        var closedNonRejectedStatuses = { 10: true, 12: true, 15: true };

        var statusLabels = {
            1: "Applied (Dikirim)",
            2: "Under Review (Ditinjau manual)",
            3: "Portfolio Review (Ditinjau HR)",
            4: "Shortlisted (Masuk kandidat)",
            5: "Assesment (Psikotest)",
            6: "Interview HR",
            7: "Interview User / Technical Test",
            8: "Offering (Negosiasi)",
            9: "Hired (Diterima)",
            10: "Withdrawn (Tidak melanjutkan)",
            11: "On Hold (Ditunda)",
            12: "Ghosted (Tidak ada kabar)",
            13: "Talent Pool (Cadangan)",
            14: "Re-Opened (Dibuka kembali)",
            15: "Position Closed (Posisi Ditutup)",
            16: "Job Discovered (Ditemukan)",
            17: "Skipped Pre-Apply (Dilewati)"
        };

        var reasonConfigs = this._loadActiveRejectionReasons();
        var reasonMap = {};
        var orderedReasonCodes = [];
        var fallbackCode = null;

        for (var r = 0; r < reasonConfigs.length; r++) {
            var cfg = reasonConfigs[r];
            reasonMap[cfg.code] = {
                key: "reason_" + cfg.code.toLowerCase(),
                source: "rejection_reason",
                code: cfg.code,
                status_id: null,
                label: cfg.label,
                is_actionable: cfg.is_actionable,
                count: 0,
                percentage: 0,
                applications: [],
                _sort_order: cfg.sort_order
            };
            orderedReasonCodes.push(cfg.code);

            if ((!cfg.matchers || cfg.matchers.length === 0) && !fallbackCode) {
                fallbackCode = cfg.code;
            }
        }

        if (!fallbackCode) {
            fallbackCode = "NO_SPECIFIC_REASON";
            if (!reasonMap[fallbackCode]) {
                reasonMap[fallbackCode] = {
                    key: "reason_no_specific_reason",
                    source: "rejection_reason",
                    code: fallbackCode,
                    status_id: null,
                    label: "Tanpa Alasan Spesifik",
                    is_actionable: false,
                    count: 0,
                    percentage: 0,
                    applications: [],
                    _sort_order: 999
                };
                orderedReasonCodes.push(fallbackCode);
            }
        }

        var statusMap = {};

        var totalRejected = 0;
        var activePipelineCount = 0;
        var rejectedAndClosedCount = 0;

        for (var i = 0; i < records.length; i++) {
            var rec = records[i];
            var st = rec.latest_status;
            var hist = rec.status_history || [];

            var hasRejectedHistory = (st === 0);
            if (!hasRejectedHistory) {
                for (var h = 0; h < hist.length; h++) {
                    if (hist[h] === 0) {
                        hasRejectedHistory = true;
                        break;
                    }
                }
            }

            if (st === 0) {
                totalRejected++;
                rejectedAndClosedCount++;
            } else if (closedNonRejectedStatuses[st]) {
                rejectedAndClosedCount++;
            } else if (activeStatuses[st]) {
                activePipelineCount++;
            }

            var cleanRejNotes = [];
            var rawRejNotes = Array.isArray(rec.rejection_notes) ? rec.rejection_notes : [];
            for (var rn = 0; rn < rawRejNotes.length; rn++) {
                if (rawRejNotes[rn]) {
                    cleanRejNotes.push(rawRejNotes[rn]);
                }
            }

            var combinedRejNotes = cleanRejNotes.join(" | ").trim();
            var latestStatusNotesText = Array.isArray(rec.latest_status_notes)
                ? rec.latest_status_notes.join(" | ").trim()
                : "";
            var effectiveNotes = combinedRejNotes || latestStatusNotesText;

            var brief = {
                id: rec.id,
                job_identity: rec.job_identity,
                company_name: rec.company_name,
                position: rec.position,
                latest_status: st,
                latest_status_label: st === 0 ? "Rejected" : (statusLabels[st] || ("Status " + st)),
                applied_at: rec.applied_at,
                notes: effectiveNotes
            };

            if (hasRejectedHistory) {
                var matchedCodes = this._classifyRejectionNotes(effectiveNotes, reasonConfigs, fallbackCode);

                for (var m = 0; m < matchedCodes.length; m++) {
                    var targetReason = reasonMap[matchedCodes[m]];
                    if (!targetReason) continue;
                    targetReason.count++;
                    targetReason.applications.push(brief);
                }
            }

            if (st !== 0) {
                if (!statusMap[st]) {
                    statusMap[st] = {
                        key: "status_" + st,
                        source: "status",
                        code: null,
                        status_id: st,
                        label: statusLabels[st] || ("Status " + st),
                        is_actionable: false,
                        count: 0,
                        percentage: 0,
                        applications: [],
                        _sort_order: st
                    };
                }
                statusMap[st].count++;
                statusMap[st].applications.push(brief);
            }
        }

        var items = [];
        var totalStatusCount = 0;
        var totalReasonMentions = 0;

        for (var rIdx = 0; rIdx < orderedReasonCodes.length; rIdx++) {
            var rItem = reasonMap[orderedReasonCodes[rIdx]];
            if (rItem && rItem.count > 0) {
                totalReasonMentions += rItem.count;
                items.push(rItem);
            }
        }

        var statusKeys = Object.keys(statusMap);
        for (var sIdx = 0; sIdx < statusKeys.length; sIdx++) {
            var sItem = statusMap[statusKeys[sIdx]];
            if (sItem.count > 0) {
                totalStatusCount += sItem.count;
                items.push(sItem);
            }
        }

        for (var idx = 0; idx < items.length; idx++) {
            var entry = items[idx];
            var sliceDenominator = entry.source === "rejection_reason"
                ? totalReasonMentions
                : totalStatusCount;
            entry.percentage = this._roundPct(entry.count, sliceDenominator);
        }

        items.sort(function (a, b) {
            if (b.count !== a.count) return b.count - a.count;
            if (a._sort_order !== b._sort_order) return a._sort_order - b._sort_order;
            return String(a.label).localeCompare(String(b.label));
        });

        for (var cleanIdx = 0; cleanIdx < items.length; cleanIdx++) {
            delete items[cleanIdx]._sort_order;
        }

        return {
            total_applications: total,
            total_rejected: totalRejected,
            non_rejected_count: totalStatusCount,
            total_reason_mentions: totalReasonMentions,
            active_pipeline_count: activePipelineCount,
            rejected_and_closed_count: rejectedAndClosedCount,
            items: items
        };
    }

    _getStatusLabel(status) {
        var definitions = this._getApplicationStatusDefinitions();
        for (var i = 0; i < definitions.length; i++) {
            if (definitions[i].id === Number(status)) {
                return definitions[i].label;
            }
        }
        return "Unknown";
    }

    _roundPct(numerator, denominator) {
        if (!denominator || denominator <= 0) return 0;
        return Math.round((numerator / denominator) * 10000) / 100;
    }
}
