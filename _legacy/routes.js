/**
 * ============================================================================
 * CENTRALIZED ROUTE REGISTRY
 * ============================================================================
 */
function registerRoutes() {
  // ==========================================================================
  // PUBLIC ROUTES (Tanpa Autentikasi)
  // ==========================================================================
  Route.post("login", "AuthController@login");

  // Publik khusus action `hr_view`
  Route.post("job_application_activities", "JobApplicationActivityController@hrView", {
    action: "hr_view"
  });

  // Publik hanya untuk index (GET)
  Route.resource("companies", "CompanyController", { only: ["index"] });
  Route.resource("skills", "SkillController", { only: ["index"] });
  Route.resource("educations", "EducationController", { only: ["index"] });
  Route.resource("work_experiences", "WorkExperienceController", { only: ["index"] });
  Route.resource("work_experience_details", "WorkExperienceDetailController", { only: ["index"] });

  // ==========================================================================
  // AUTHENTICATED ROUTES (Wajib Sesi Login Valid)
  // ==========================================================================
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
    Route.resource("job_applications", "JobApplicationController");
    Route.resource("job_application_sections", "JobApplicationSectionController");
    Route.resource("job_application_section_items", "JobApplicationSectionItemController");
    Route.resource("job_application_activities", "JobApplicationActivityController");
  });
}
