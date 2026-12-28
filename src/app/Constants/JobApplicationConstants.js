/**
 * Single Source of Truth (SOT) for Job Application statuses and activity types.
 * GAS V8 compatible (global object, no ESM import/export, no Node globals).
 */
var JobApplicationConstants = {
    STATUS: {
        REJECTED: 0,
        APPLIED: 1,
        UNDER_REVIEW: 2,
        PORTFOLIO_REVIEW: 3,
        SHORTLISTED: 4,
        ASSESSMENT: 5,
        INTERVIEW_HR: 6,
        INTERVIEW_USER: 7,
        OFFERING: 8,
        HIRED: 9,
        WITHDRAWN: 10,
        ON_HOLD: 11,
        NO_RESPONSE: 12,
        TALENT_POOL: 13,
        RE_OPENED: 14,
        POSITION_CLOSED: 15,
        JOB_DISCOVERED: 16,
        SKIPPED_PRE_APPLY: 17
    },

    STATUS_LABEL_MAP: {
        0: "Rejected",
        1: "Applied",
        2: "Under Review",
        3: "Portfolio Review",
        4: "Shortlisted",
        5: "Assessment",
        6: "HR Interview",
        7: "User Interview",
        8: "Offering",
        9: "Hired",
        10: "Withdrawn",
        11: "On Hold",
        12: "No Response",
        13: "Talent Pool",
        14: "Re-opened",
        15: "Position Closed",
        16: "Discovered",
        17: "Skipped"
    },

    STATUS_KEY_MAP: {
        0: "rejected",
        1: "applied",
        2: "under_review",
        3: "portfolio_review",
        4: "shortlisted",
        5: "assessment",
        6: "interview_hr",
        7: "interview_user",
        8: "offering",
        9: "hired",
        10: "withdrawn",
        11: "on_hold",
        12: "no_response",
        13: "talent_pool",
        14: "re_opened",
        15: "position_closed",
        16: "job_discovered",
        17: "skipped_pre_apply"
    },

    STATUS_DEFAULT_NOTE: {
        0: "Application was not selected to proceed.",
        1: "Application submitted and logged.",
        2: "Application is currently under review by the recruitment team.",
        3: "Recruiter visited portfolio link; status updated to Portfolio Review.",
        4: "Candidate shortlisted for the next selection stage.",
        5: "Technical assessment or test stage assigned.",
        6: "HR interview stage scheduled.",
        7: "User interview stage scheduled.",
        8: "Job offer extended to candidate.",
        9: "Candidate officially hired.",
        10: "Application withdrawn by candidate.",
        11: "Recruitment process is temporarily on hold.",
        12: "No response received after 30+ days since last activity.",
        13: "Candidate profile saved in company talent pool for future openings.",
        14: "Previously inactive application re-opened by recruiter.",
        15: "Recruitment closed or position frozen by the company.",
        16: "Job discovered via Career-Ops; awaiting candidate review before applying.",
        17: "Skipped during candidate review prior to applying."
    },

    ACTIVITY_TYPES: {
        JOB_CREATED: "JOB_CREATED",
        JOB_UPDATED: "JOB_UPDATED",
        JOB_AUTO: "JOB_AUTO",
        JOB_CAREER_OPS: "JOB_CAREER-OPS",
        PAGE_VISITED: "PAGE_VISITED",
        PAGE_VIEW: "PAGE_VIEW",
        CV_VIEW: "CV_VIEW",
        CV_ACCESS: "CV_ACCESS"
    },

    CV_ACTIVITY_TYPES: [
        "PAGE_VISITED",
        "PAGE_VIEW",
        "CV_VIEW",
        "CV_ACCESS"
    ],

    resolveStatusId: function (rawValue) {
        var str = String(rawValue === undefined || rawValue === null ? "" : rawValue).trim().toUpperCase();
        if (str === "") return null;
        if (str === "JOB_DISCOVERED" || str === "PENDING_REVIEW") return 16;
        if (str === "SKIPPED_PRE_APPLY" || str === "SKIPPED") return 17;
        if (str === "UNDER_REVIEW") return 2;
        if (str === "APPLIED") return 1;
        if (str === "WITHDRAWN") return 10;
        if (str === "REJECTED") return 0;

        // Match any STATUS_KEY_MAP value dynamically
        for (var code in this.STATUS_KEY_MAP) {
            if (!Object.prototype.hasOwnProperty.call(this.STATUS_KEY_MAP, code)) continue;
            if (String(this.STATUS_KEY_MAP[code]).toUpperCase() === str) {
                return Number(code);
            }
        }

        var parsed = parseInt(str, 10);
        return isNaN(parsed) ? null : parsed;
    },

    getStatusLabel: function (statusId) {
        var key = Number(statusId);
        if (Object.prototype.hasOwnProperty.call(this.STATUS_LABEL_MAP, key)) {
            return this.STATUS_LABEL_MAP[key];
        }
        return "Updated";
    },

    getDefaultNote: function (statusId) {
        var key = Number(statusId);
        if (Object.prototype.hasOwnProperty.call(this.STATUS_DEFAULT_NOTE, key)) {
            return this.STATUS_DEFAULT_NOTE[key];
        }
        return this.STATUS_DEFAULT_NOTE[1];
    }
};
