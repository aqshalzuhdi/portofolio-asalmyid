var DASHBOARD_CONFIG = {
  sheets: {
    applications: "job_applications",
    companies: "companies",
    activities: "job_application_activities"
  },

  status: {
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
    ON_HOLD: 11
  },

  cvActivityTypes: [
    "PAGE_VISITED",
    "PAGE_VIEW",
    "CV_VIEW",
    "CV_ACCESS"
  ],

  defaultPerPage: 5,
  maxPerPage: 100
};

function dashboardGetRows(sheetName) {
  var currentSheet = sheet().getSheetByName(sheetName);

  if (!currentSheet) return [];

  var values = currentSheet.getDataRange().getValues();

  if (values.length <= 1) return [];

  var headers = values[0];

  return values.slice(1).map(function (row) {
    var item = {};

    headers.forEach(function (header, index) {
      item[header] = row[index];
    });

    return item;
  });
}

function dashboardIsActive(data) {
  return data && (
    data.deleted_at === "" ||
    data.deleted_at === null ||
    data.deleted_at === undefined
  );
}

function dashboardGetPage(params) {
  var page = parseInt(params.page, 10);

  return isNaN(page) || page < 1 ? 1 : page;
}

function dashboardGetLimit(params) {
  var limit = parseInt(params.per_page, 10);

  if (isNaN(limit) || limit < 1) {
    return DASHBOARD_CONFIG.defaultPerPage;
  }

  return Math.min(limit, DASHBOARD_CONFIG.maxPerPage);
}

function dashboardIsCvActivity(activity) {
  return DASHBOARD_CONFIG.cvActivityTypes.indexOf(
    String(activity.activity_type || "").toUpperCase()
  ) !== -1;
}

function dashboardGetDate(value) {
  if (!value) return null;

  var date = value instanceof Date
    ? value
    : new Date(value);

  return isNaN(date.getTime()) ? null : date;
}

function dashboardTimestamp(value) {
  var date = dashboardGetDate(value);

  return date ? date.getTime() : 0;
}

function dashboardTimeAgo(value) {
  var date = dashboardGetDate(value);

  if (!date) return null;

  var seconds = Math.floor(
    (new Date().getTime() - date.getTime()) / 1000
  );

  if (seconds < 60) return "Just now";

  var minutes = Math.floor(seconds / 60);

  if (minutes < 60) {
    return minutes + " minutes ago";
  }

  var hours = Math.floor(minutes / 60);

  if (hours < 24) {
    return hours + " hours ago";
  }

  var days = Math.floor(hours / 24);

  if (days < 2) {
    return days + " days ago";
  }

  return dateFormat(date, 'D, j F Y H:i:s');

  // var months = Math.floor(days / 30);

  // if (months < 12) {
  //   return months + " months ago";
  // }

  // var years = Math.floor(months / 12);

  // return years + " years ago";
}

function dashboardGetPaginationMeta(result) {
  var meta = result.meta || {};

  var page = Number(meta.current_page || 1);
  var perPage = Number(
    meta.per_page || DASHBOARD_CONFIG.defaultPerPage
  );
  var total = Number(meta.total || 0);
  var lastPage = Number(meta.last_page || 1);

  return {
    current_page: page,
    last_page: lastPage,
    per_page: perPage,
    total: total,
    from: total === 0 ? null : ((page - 1) * perPage) + 1,
    to: total === 0 ? null : Math.min(page * perPage, total),
    has_more_pages: page < lastPage
  };
}

function getDashboardOverview() {
  var applications = dashboardGetRows(
    DASHBOARD_CONFIG.sheets.applications
  ).filter(dashboardIsActive);

  var companies = dashboardGetRows(
    DASHBOARD_CONFIG.sheets.companies
  ).filter(dashboardIsActive);

  var activities = dashboardGetRows(
    DASHBOARD_CONFIG.sheets.activities
  ).filter(dashboardIsActive);

  var applicationStatus = {
    rejected: 0,
    applied: 0,
    under_review: 0,
    portfolio_review: 0,
    shortlisted: 0,
    assessment: 0,
    interview_hr: 0,
    interview_user: 0,
    offering: 0,
    hired: 0,
    withdrawn: 0,
    on_hold: 0
  };

  var latestStatuses = {};

  activities.forEach(function (activity) {
    var applicationId = activity.job_application_id;

    if (
      applicationId === null ||
      applicationId === undefined ||
      applicationId === ""
    ) {
      return;
    }

    if (
      activity.status === null ||
      activity.status === undefined ||
      activity.status === ""
    ) {
      return;
    }

    var key = String(applicationId).trim();
    var activityId = Number(activity.id) || 0;

    var current = latestStatuses[key];

    if (!current || activityId > current.id) {
      latestStatuses[key] = {
        id: activityId,
        status: Number(activity.status)
      };
    }
  });

  applications.forEach(function (application) {
    var key = String(application.id).trim();
    var latestActivity = latestStatuses[key];

    if (!latestActivity) return;

    var status = latestActivity.status;

    switch (status) {
      case DASHBOARD_CONFIG.status.REJECTED:
        applicationStatus.rejected++;
        break;

      case DASHBOARD_CONFIG.status.APPLIED:
        applicationStatus.applied++;
        break;

      case DASHBOARD_CONFIG.status.UNDER_REVIEW:
        applicationStatus.under_review++;
        break;

      case DASHBOARD_CONFIG.status.PORTFOLIO_REVIEW:
        applicationStatus.portfolio_review++;
        break;

      case DASHBOARD_CONFIG.status.SHORTLISTED:
        applicationStatus.shortlisted++;
        break;

      case DASHBOARD_CONFIG.status.ASSESSMENT:
        applicationStatus.assessment++;
        break;

      case DASHBOARD_CONFIG.status.INTERVIEW_HR:
        applicationStatus.interview_hr++;
        break;

      case DASHBOARD_CONFIG.status.INTERVIEW_USER:
        applicationStatus.interview_user++;
        break;

      case DASHBOARD_CONFIG.status.OFFERING:
        applicationStatus.offering++;
        break;

      case DASHBOARD_CONFIG.status.HIRED:
        applicationStatus.hired++;
        break;

      case DASHBOARD_CONFIG.status.WITHDRAWN:
        applicationStatus.withdrawn++;
        break;

      case DASHBOARD_CONFIG.status.ON_HOLD:
        applicationStatus.on_hold++;
        break;
    }
  });
  
  var cvActivities = activities.filter(function (activity) {
    return dashboardIsCvActivity(activity);
  });
  
  var totalCvViews = cvActivities.length;

  var uniqueIps = {};
  var lastCvAccessDate = null;

  cvActivities.forEach(function (activity) {
    if (activity.ip_address) {
      uniqueIps[activity.ip_address] = true;
    }

    var actDate = dashboardGetDate(activity.activity_date);
    if (actDate) {
      if (!lastCvAccessDate || actDate > lastCvAccessDate) {
        lastCvAccessDate = actDate;
      }
    }
  });

  var uniqueVisitors = Object.keys(uniqueIps).length;

  var lastCvAccess = lastCvAccessDate ? lastCvAccessDate.toISOString() : null;

  var activeCvLinks = 0;
  applications.forEach(function (app) {
    if (app.cv_url && String(app.cv_url).trim() !== "") {
      activeCvLinks++;
    }
  });

  return {
    status: true,
    data: {
      total_applications: applications.length,
      total_companies: companies.length,
      application_status: applicationStatus,
      total_cv_access: totalCvViews,
      total_cv_views: totalCvViews,
      unique_visitors: uniqueVisitors,
      active_cv_links: activeCvLinks,
      last_cv_access: lastCvAccess
    }
  };
}

function getDashboardLatestActivities(params, filters) {
  params = params || {};

  filters = Object.assign({}, params);

  var page = params.page || 1;
  var perPage = params.per_page || 5;

  filters.activity_type = { operator: "!=", value: "JOB_CREATED" };
  filters.group_by = "job_application.job_identity";

  var sort = "-activity_date";

  var orderColIndex = params['order[0][column]'];
  var orderDir = params['order[0][dir]'] || 'desc';

  if (orderColIndex !== undefined && orderColIndex !== null && orderColIndex !== '') {
    orderColIndex = parseInt(orderColIndex, 10);
    
    var fieldMapping = {
      1: 'job_application.position',
      3: 'activity_date',
      4: 'status'
    };

    var targetField = fieldMapping[orderColIndex];
    if (targetField) {
      sort = (orderDir.toLowerCase() === 'desc' ? '-' : '') + targetField;
    }
  }

  filters.sort = sort;

  var result = read(
    DASHBOARD_CONFIG.sheets.activities,
    filters,
    page, 
    perPage, 
    sort
  );

  if (!result || result.status === false) {
    return result || { status: false, message: "Failed to retrieve latest activities" };
  }

  var data = (result.data || []).map(function (activity) {
    var itemsArray = activity.items || [];

    itemsArray.sort(function (a, b) {
      var dateA = a.activity_date ? new Date(a.activity_date).getTime() : 0;
      var dateB = b.activity_date ? new Date(b.activity_date).getTime() : 0;
      return dateB - dateA;
    });

    var latestItem = itemsArray.length > 0 ? itemsArray[0] : {};

    return {
      job_identity: activity.group_key,
      job_application: activity.job_application || {},
      activity_date: latestItem.activity_date !== undefined ? latestItem.activity_date : null,
      status: latestItem.status !== undefined ? latestItem.status : null,
      items: itemsArray
    };
  });

  return {
    status: true,
    draw: Number(params.draw) || result.draw || 0,
    data: data || [],
    recordsTotal: result.recordsTotal || 0,
    recordsFiltered: result.recordsFiltered || 0,
    meta: result.meta
  };
}

function getDashboardRecentCvAccess(params, filters) {
  params = params || {};
  filters = Object.assign({}, filters || {});

  var page = dashboardGetPage(params);
  var perPage = dashboardGetLimit(params);

  var sort = String(
    params.sort ||
    filters.sort ||
    "-id"
  ).trim();

  filters.sort = sort;
  filters.activity_type = "PAGE_VIEW";

  var result = read(
    DASHBOARD_CONFIG.sheets.activities,
    filters,
    page,
    perPage,
    sort
  );

  if (!result || result.status === false) {
    return result || {
      status: false,
      message: "Failed to retrieve recent CV access"
    };
  }

  var data = (result.data || []).map(function (activity) {
    return {
      id: activity.id,
      job_application_id: activity.job_application_id,
      activity_type: activity.activity_type,
      activity_date: activity.activity_date,
      ip_address: activity.ip_address,
      path: activity.path,
      notes: activity.notes,
      status: activity.status,
      user_agent: activity.user_agent,
      time_ago: dashboardTimeAgo(activity.activity_date),
      job_application: activity.job_application
    };
  });

  return {
    status: true,
    draw: Number(params.draw) || result.draw || 0,
    data: data,
    recordsTotal: result.recordsTotal || 0,
    recordsFiltered: result.recordsFiltered || 0,
    meta: Object.assign({}, result.meta || {}, {
      sort: sort
    })
  };
}