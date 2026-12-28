function registerRoutes() {
    Route.get("", function () {
        return {
            status: true,
            message: "Asal-GAS API is running",
            version: "1.0.0"
        };
    });

    Route.middleware("throttle:5,10", function () {
        Route.post("login", "AuthController@login");
        Route.post("refresh", "AuthController@refresh");
    });

    Route.get("company", "CompanyController@index");
    Route.get("skill", "SkillController@index");
    Route.get("education", "EducationController@index");
    Route.get("work_experience", "WorkExperienceController@index");
    Route.get("work_experience_detail", "WorkExperienceDetailController@index");

    Route.middleware("throttle:30,1", function () {
        Route.post("job_application_activity", "JobApplicationActivityController@hr_view", {
            action: "hr_view"
        });
    });

    Route.post("queue/work", "QueueController@work");
    Route.post("webhook/career-ops", "JobApplicationTailoredCvController@webhook");
    Route.get("job-application/exists", "JobApplicationTailoredCvController@exists");

    Route.middleware("auth", function () {
        Route.post("logout", "AuthController@logout");
        Route.post("verify_session", "AuthController@verifySession");

        Route.get("sessions", "AuthController@sessions");
        Route.post("sessions/revoke-others", "AuthController@revokeOtherSessions");
        Route.match(["POST", "DELETE"], "sessions/{id}", "AuthController@revokeSession");

        Route.get("dashboard_overview", "DashboardController@overview");
        Route.get("dashboard_latest_activity", "DashboardController@latestActivity");
        Route.get("dashboard_recent_cv_access", "DashboardController@recentCvAccess");

        Route.apiResource("company", "CompanyController", { except: ["index"] });
        Route.match(["POST", "PUT", "PATCH"], "company/{id}/restore", "CompanyController@restore");
        Route.match(["POST", "DELETE"], "company/{id}/force-delete", "CompanyController@forceDelete");

        Route.apiResource("skill", "SkillController", { except: ["index"] });
        Route.match(["POST", "PUT", "PATCH"], "skill/{id}/restore", "SkillController@restore");
        Route.match(["POST", "DELETE"], "skill/{id}/force-delete", "SkillController@forceDelete");

        Route.apiResource("education", "EducationController", { except: ["index"] });
        Route.match(["POST", "PUT", "PATCH"], "education/{id}/restore", "EducationController@restore");
        Route.match(["POST", "DELETE"], "education/{id}/force-delete", "EducationController@forceDelete");

        Route.apiResource("work_experience", "WorkExperienceController", { except: ["index"] });
        Route.match(["POST", "PUT", "PATCH"], "work_experience/{id}/restore", "WorkExperienceController@restore");
        Route.match(["POST", "DELETE"], "work_experience/{id}/force-delete", "WorkExperienceController@forceDelete");

        Route.apiResource("work_experience_detail", "WorkExperienceDetailController", { except: ["index"] });
        Route.match(["POST", "PUT", "PATCH"], "work_experience_detail/{id}/restore", "WorkExperienceDetailController@restore");
        Route.match(["POST", "DELETE"], "work_experience_detail/{id}/force-delete", "WorkExperienceDetailController@forceDelete");

        Route.apiResource("user", "UserController");
        Route.match(["POST", "PUT", "PATCH"], "user/{id}/restore", "UserController@restore");
        Route.match(["POST", "DELETE"], "user/{id}/force-delete", "UserController@forceDelete");
        Route.get("user/{id}/tokens", "UserController@tokens");
        Route.post("user/{id}/revoke-tokens", "UserController@revokeTokens");
        Route.match(["POST", "DELETE"], "user/{id}/tokens/{tokenId}", "UserController@revokeToken");

        Route.apiResource("job_application", "JobApplicationController");
        Route.match(["POST", "PUT", "PATCH"], "job_application/{id}/restore", "JobApplicationController@restore");
        Route.match(["POST", "DELETE"], "job_application/{id}/force-delete", "JobApplicationController@forceDelete");

        Route.apiResource("job_application_section", "JobApplicationSectionController");
        Route.match(["POST", "PUT", "PATCH"], "job_application_section/{id}/restore", "JobApplicationSectionController@restore");
        Route.match(["POST", "DELETE"], "job_application_section/{id}/force-delete", "JobApplicationSectionController@forceDelete");

        Route.apiResource("job_application_section_item", "JobApplicationSectionItemController");
        Route.match(["POST", "PUT", "PATCH"], "job_application_section_item/{id}/restore", "JobApplicationSectionItemController@restore");
        Route.match(["POST", "DELETE"], "job_application_section_item/{id}/force-delete", "JobApplicationSectionItemController@forceDelete");

        Route.apiResource("job_application_activity", "JobApplicationActivityController");
        Route.match(["POST", "PUT", "PATCH"], "job_application_activity/{id}/restore", "JobApplicationActivityController@restore");
        Route.match(["POST", "DELETE"], "job_application_activity/{id}/force-delete", "JobApplicationActivityController@forceDelete");

        Route.get("job_application_activity_location/detail", "JobApplicationActivityLocationController@detail");
        Route.apiResource("job_application_activity_location", "JobApplicationActivityLocationController");

        Route.get("analytics", "AnalyticsController@index");

        Route.apiResource("rejection_reason", "RejectionReasonController");
        Route.post("rejection_reason/{id}/keywords", "RejectionReasonController@appendKeywords");
        Route.match(["POST", "DELETE"], "rejection_reason/{id}/keywords/remove", "RejectionReasonController@removeKeywords");
        Route.match(["POST", "PUT", "PATCH"], "rejection_reason/{id}/restore", "RejectionReasonController@restore");
        Route.match(["POST", "DELETE"], "rejection_reason/{id}/force-delete", "RejectionReasonController@forceDelete");

        Route.get("notification", "NotificationController@index");
        Route.get("notification/unread-count", "NotificationController@unreadCount");
        Route.get("notification/{id}", "NotificationController@show");
        Route.match(["POST", "PUT", "PATCH"], "notification/read-all", "NotificationController@markAllAsRead");
        Route.match(["POST", "PUT", "PATCH"], "notification/{id}/read", "NotificationController@markAsRead");
        Route.post("notification/{id}/retry", "NotificationController@retry");
        Route.delete("notification/{id}", "NotificationController@destroy");

        Route.get("notification_device", "NotificationDeviceController@index");
        Route.post("notification_device/sync", "NotificationDeviceController@sync");
        Route.post("notification_device/revoke", "NotificationDeviceController@revoke");

        Route.get("queue/jobs", "QueueController@jobs");
        Route.get("queue/logs", "QueueController@logs");
        Route.post("/queue/prune", "QueueController@prune");

        Route.match(["POST", "PUT", "PATCH"], "job-application/{id}/mark-applied", "JobApplicationTailoredCvController@markApplied");
        Route.match(["POST", "PUT", "PATCH"], "job-application/{id}/skip", "JobApplicationTailoredCvController@skip");

        Route.post("job-application/{id}/application-kit", "JobApplicationTailoredCvController@applicationKit");
        Route.post("job-application/{id}/tailored-cv", "JobApplicationTailoredCvController@tailoredCv");
        Route.post("job-application/{id}/cover-letter", "JobApplicationTailoredCvController@coverLetter");

        Route.get("job-application/tailored-cv", "JobApplicationTailoredCvController@index");
        Route.get("job-application/tailored-cv/{id}", "JobApplicationTailoredCvController@show");
        Route.match(["POST", "DELETE"], "job-application/tailored-cv/{id}", "JobApplicationTailoredCvController@destroy");
        Route.match(["POST", "PUT", "PATCH"], "job-application/tailored-cv/{id}/restore", "JobApplicationTailoredCvController@restore");
        Route.match(["POST", "DELETE"], "job-application/tailored-cv/{id}/force-delete", "JobApplicationTailoredCvController@forceDelete");
    });
}
