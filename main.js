// Daftar rute/sheet publik yang BISA diakses TANPA autentikasi
var PUBLIC_GET_ROUTES = [
  'companies',
  'skills',
  'educations',
  'work_experiences',
  'work_experience_details'
];

var PUBLIC_POST_ROUTES = [
  'login'
];

function doGet(e) {
  if (!e || !e.parameter) {
    return handleResponse({ status: false, message: "Parameter must be filled!" });
  }

  if (!e.parameter.route) {
    return handleResponse({ status: false, message: "404 not found" });
  }

  var SHEET_NAME = e.parameter.route;

  if (!PUBLIC_GET_ROUTES.includes(SHEET_NAME)) {
    var auth = middlewareAuth(e, false);
    if (!auth.status) {
      return handleResponse(auth);
    }
  }

  var params = sanitizeClientPayload(e.parameter);

  var flt = {};
  var page = params.page || 1;
  var perPage = params.per_page || 10;
  var sort = params.sort || null;

  for (var key in params) {
    // Cek pola 1: filter[kolom][operator] atau filter[kolom][value]
    var matchNested = key.match(/^filter\[([^\]]+)\]\[([^\]]+)\]$/);

    // Cek pola 2: filter[kolom] (untuk pencarian '=' biasa)
    var matchSingle = key.match(/^filter\[([^\]]+)\]$/);

    if (matchNested) {
      var field = matchNested[1];
      var prop = matchNested[2];

      if (!flt[field]) flt[field] = {};

      flt[field][prop] = params[key];
    } else if (matchSingle) {
      var field = matchSingle[1];
      flt[field] = params[key];
    } else if (!key.startsWith('filter')) {
      flt[key] = params[key];
    }
  }

  // ==========================================
  // DASHBOARD ROUTES
  // ==========================================
  switch (SHEET_NAME) {
    case 'dashboard_overview':
      return handleResponse(getDashboardOverview());

    case 'dashboard_latest_activities':
      return handleResponse(getDashboardLatestActivities(params, flt));

    case 'dashboard_recent_cv_access':
      return handleResponse(getDashboardRecentCvAccess(params, flt));
  }

  let result = read(SHEET_NAME, flt, page, perPage, sort);
  return handleResponse(result);
}

function doPost(e) {
  try {
    if (!e.parameter.route) {
      return handleResponse({ status: false, message: "404 not found" });
    }

    var SHEET_NAME = e.parameter.route;

    // var payload = JSON.parse(e.postData.contents);
    var rawPayload = {};
    if (e.postData && e.postData.contents) {
      try {
        rawPayload = JSON.parse(e.postData.contents);
      } catch (parseErr) {
        rawPayload = e.parameter || {};
      }
    } else {
      rawPayload = e.parameter || {};
    }

    var payload = sanitizeClientPayload(rawPayload);
    var action = payload.action || '';

    if (SHEET_NAME == 'login') {
      if (payload.username == undefined) return handleResponse({ status: false, message: 'Username is required' });
      if (payload.password == undefined) return handleResponse({ status: false, message: 'Password is required' });

      var username = String(payload.username).trim();
      var password = payload.password;

      let result = read("users", { username: username, with_password: true });
      if (result.status && result.data && result.data.length >= 1) {
        let data = result.data[0];
        delete data.session;

        if (Hash.check(password, data.password)) {
          let updatePayload = {};
          if (Hash.needsRehash(data.password)) {
            updatePayload.password = Hash.make(password);
          }

          const session = generateSessionKey();

          updatePayload.id = data.id;
          updatePayload.session = session;
          update("users", { data: updatePayload });

          delete data.password;
          return handleResponse({ status: true, session: session, data: data });
        }
      }

      return handleResponse({ status: false, message: 'Unauthorized' });
    }
    if (action == 'hr_view') {
      if (payload.data === undefined) {
        return handleResponse({ status: false, message: "Payload must be filled!" });
      }

      let data = payload.data;

      let jobIdentity = data.job_identity ?? 'Y7V5';

      let jobApplication = read("job_applications", { job_identity: jobIdentity.toString().toUpperCase() });
      if (!jobApplication.status) return handleResponse(jobApplication);

      let jobApplicationId = jobApplication.data[0]?.id ?? '';
      if (!jobApplicationId) {
        jobIdentity = 'Y7V5';

        jobApplication = read("job_applications", { job_identity: jobIdentity });
        if (!jobApplication.status) return handleResponse(jobApplication);

        jobApplicationId = jobApplication.data[0]?.id ?? '';
        // return handleResponse({ status: false, message: "Job Application not registered or not avaialble" });
      }

      let jobApplicationActivity = read("job_application_activities", {
        job_application_id: jobApplicationId,
        ip_address: data.ip_address ?? '',
        path: data.path ?? '',
      });

      const jobApplicationActivityCreatedAt = jobApplicationActivity?.data[0]?.created_at || null;
      if (jobApplicationActivity.status && jobApplicationActivity.data && jobApplicationActivityCreatedAt) {
        let lastRecordTime = new Date(jobApplicationActivityCreatedAt).getTime();

        let currentTime = new Date().getTime();
        let timeDifference = currentTime - lastRecordTime;
        let limitTime = 5 * 60 * 1000; // 5 menit

        // return handleResponse({
        //   data: jobApplicationActivity.data[0].created_at,
        //   latestRecordTime: lastRecordTime,
        //   currentTime: currentTime,
        //   timeDifference: timeDifference,
        //   limitTime: limitTime,
        // })

        if (timeDifference < limitTime) {
          return handleResponse({
            status: false,
            message: "Ignored: Aktivitas pada job ini sudah tercatat kurang dari waktu yang telah ditentukan."
          });
        }
      }

      payload.data.job_application_id = jobApplicationId;
      payload.data.activity_type = data.activity_type ?? "PAGE_VISITED";
      payload.data.activity_date = new Date();
      payload.data.status = data.status ?? 3;

      return handleResponse(create(SHEET_NAME, payload));
    }

    // cek apakah bukan public routes, jika bukan maka cek autentikasi / sesi login
    if (!PUBLIC_POST_ROUTES.includes(SHEET_NAME)) {
      var auth = middlewareAuth(e, true);
      if (!auth.status) {
        return handleResponse(auth);
      }

      if (SHEET_NAME == 'verify_session') {
        return handleResponse(auth);
      }
    }

    if (SHEET_NAME === 'users' && action != 'delete') {
      if (payload.data?.username) {
        var username = String(payload.data.username).trim();
        payload.data.username = username;

        var user = read(SHEET_NAME, { username: username, with_trashed: true });
        if (user.status && user.data && user.data.length >= 1) {
          var data = user.data[0];

          const isCreateConflict = (action === 'create');
          const isUpdateConflict = (action === 'update' && String(data.id) !== String(payload.data?.id));

          if (isCreateConflict || isUpdateConflict) {
            return handleResponse({
              status: false,
              message: 'Username is already taken.'
            });
          }
        }
      }

      if(action == 'create') {
        //delete exsisting generated session
        delete payload.data.session;
      }

      var rawPassword = payload.data.password;
      if (rawPassword !== undefined && rawPassword !== null && String(rawPassword).trim() !== '') {
        payload.data.password = Hash.make(String(rawPassword));
      } else {
        delete payload.data.password;
      }
    }

    if (SHEET_NAME == 'logout') {
      if (!auth.data[0]) {
        return handleResponse({ status: false, message: "User ID not found in session." });
      }

      // Update kolom session menjadi kosong ("")
      var logoutProcess = update("users", { data: { id: auth.data[0], session: "" } });

      if (logoutProcess.status) {
        return handleResponse({ status: true, message: "Successfully logout!" });
      } else {
        return handleResponse(logoutProcess);
      }
    } else if (action == 'create') {
      if (payload.data === undefined) {
        return handleResponse({ status: false, message: "Payload must be filled!" });
      }

      const result = create(SHEET_NAME, payload);

      if (SHEET_NAME == 'job_applications') {
        const jobIdentity = payload.data.job_identity;
        const companyName = payload.data?.company_name || '';

        if (!result.status) return handleResponse(result);

        const generateCVPdf = processJobApplicationCV(jobIdentity, companyName);
        if (!generateCVPdf.status) {
          const message = (generateCVPdf.message != undefined) ? "Generate CV PDF Error: " + generateCVPdf.message : '';
          return handleResponse({ status: false, message: message })
        }
        if (generateCVPdf.output == undefined || generateCVPdf.output == '') {
          return handleResponse({ status: false, message: 'Generate CV PDF Error: output pdf URL is not exists!' });
        }

        const cvURL = generateCVPdf.output;
        const execUpdate = update(SHEET_NAME, { data: { id: result.data?.id || '0', cv_url: cvURL } })

        if (!execUpdate.status) return handleResponse(execUpdate);
      }

      return handleResponse(result);
    } else if (action == 'update') {
      return handleResponse(update(SHEET_NAME, payload));
    } else if (action == 'delete') {
      if (payload.id == undefined) return handleResponse({ status: false, message: "Payload id is required" });

      return handleResponse(destroy(SHEET_NAME, payload.id));
    }

    return handleResponse({ status: false, message: "Action tidak valid" });
  } catch (error) {
    return handleResponse({ status: false, message: error.message });
  }
}