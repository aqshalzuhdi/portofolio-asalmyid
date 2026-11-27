function registerRoutes() {
    // Public routes
    Route.get("", function () {
        return {
            status: true,
            message: "Asal-GAS API is running",
            version: "1.0.0"
        };
    });

    Route.middleware("throttle:5,10", function () {
        Route.post("login", "AuthController@login");
    });

    Route.post("job_application_activities", "JobApplicationActivityController@hrView", {
        action: "hr_view"
    });

    Route.resource("companies", "CompanyController", { only: ["index"] });
    Route.resource("skills", "SkillController", { only: ["index"] });
    Route.resource("educations", "EducationController", { only: ["index"] });
    Route.resource("work_experiences", "WorkExperienceController", { only: ["index"] });
    Route.resource("work_experience_details", "WorkExperienceDetailController", { only: ["index"] });

    // Authenticated routes (requires `session` parameter or payload)
    Route.middleware("auth", function () {
        // Auth Session Management
        Route.post("logout", "AuthController@logout");
        Route.post("verify_session", "AuthController@verifySession");

        // Dashboard Endpoints (GET Only)
        Route.get("dashboard_overview", "DashboardController@overview");
        Route.get("dashboard_latest_activities", "DashboardController@latestActivities");
        Route.get("dashboard_recent_cv_access", "DashboardController@recentCvAccess");

        // Protected Mutations (store, update, destroy) untuk Resource Publik
        Route.resource("companies", "CompanyController", { except: ["index"] });
        Route.resource("skills", "SkillController", { except: ["index"] });
        Route.resource("educations", "EducationController", { except: ["index"] });
        Route.resource("work_experiences", "WorkExperienceController", { except: ["index"] });
        Route.resource("work_experience_details", "WorkExperienceDetailController", { except: ["index"] });

        // Full Protected Resources (index, store, update, destroy)
        Route.resource("users", "UserController");
        Route.get("job_applications/find", "JobApplicationController@find");
        Route.resource("job_applications", "JobApplicationController", { except: ["find"] });
        Route.resource("job_application_sections", "JobApplicationSectionController");
        Route.resource("job_application_section_items", "JobApplicationSectionItemController");
        Route.resource("job_application_activities", "JobApplicationActivityController");
        Route.get("job_application_activity_locations", "JobApplicationActivityLocationController@index");
        Route.get("job_application_activity_locations/detail", "JobApplicationActivityLocationController@detail");
    });
}
