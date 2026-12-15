import 'dart:async';
import 'dart:convert';
import 'dart:core';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:portofolio_backoffice_asalmyid_flutter/models/model.dart';
import 'package:portofolio_backoffice_asalmyid_flutter/shared/shared.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:portofolio_backoffice_asalmyid_flutter/ui/pages/page.dart';

part 'api_service.dart';
part 'auth_service.dart';
part 'dashboard_service.dart';
part 'job_application_service.dart';
part 'analytics_service.dart';

part 'notification_service.dart';
part 'notification_device_service.dart';
part 'push_notification_service.dart';
part 'company_service.dart';
part 'education_service.dart';
part 'skill_service.dart';
part 'experience_service.dart';
part 'user_service.dart';
part 'job_application_tailored_cv_service.dart';