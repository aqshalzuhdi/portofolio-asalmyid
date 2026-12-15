import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:get/route_manager.dart';
import 'package:portofolio_backoffice_asalmyid_flutter/cubit/analytics_cubit.dart';
import 'package:portofolio_backoffice_asalmyid_flutter/cubit/auth_login_cubit.dart';
import 'package:portofolio_backoffice_asalmyid_flutter/cubit/company_cubit.dart';
import 'package:portofolio_backoffice_asalmyid_flutter/cubit/dashboard_latest_activity_cubit.dart';
import 'package:portofolio_backoffice_asalmyid_flutter/cubit/dashboard_overview_cubit.dart';
import 'package:portofolio_backoffice_asalmyid_flutter/cubit/education_cubit.dart';
import 'package:portofolio_backoffice_asalmyid_flutter/cubit/experience_cubit.dart';
import 'package:portofolio_backoffice_asalmyid_flutter/cubit/job_application_cubit.dart';
import 'package:portofolio_backoffice_asalmyid_flutter/cubit/job_application_find_cubit.dart';
import 'package:portofolio_backoffice_asalmyid_flutter/cubit/job_application_tailored_cv_cubit.dart';
import 'package:portofolio_backoffice_asalmyid_flutter/cubit/notification_cubit.dart';
import 'package:portofolio_backoffice_asalmyid_flutter/cubit/skill_cubit.dart';
import 'package:portofolio_backoffice_asalmyid_flutter/cubit/user_cubit.dart';
import 'package:portofolio_backoffice_asalmyid_flutter/services/service.dart';
import 'package:portofolio_backoffice_asalmyid_flutter/shared/shared.dart';
import 'package:portofolio_backoffice_asalmyid_flutter/ui/pages/page.dart';
import 'package:portofolio_backoffice_asalmyid_flutter/ui/widgets/widget.dart';

void main() async {
  WidgetsBinding widgetsBinding = WidgetsFlutterBinding.ensureInitialized();

  await dotenv.load(fileName: '.env');
  await PushNotificationService.instance.initialize();

  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    // DeviceOrientation.portraitDown,
  ]);

  bool shouldShowError() {
    if (!dotenv.isInitialized) {
      return !kReleaseMode;
    }

    final environment = Config.environment.trim().toLowerCase();
    if (Config.isDebug || environment == 'testing') {
      return true;
    }

    if (kReleaseMode || (environment == 'production' && !Config.isDebug)) {
      return false;
    }

    return true;
  }

  ErrorWidget.builder = (FlutterErrorDetails details) {
    final exceptionObj = details.exception;
    final stackLines = details.stack?.toString().split('\n') ?? [];
    final firstFrame = stackLines.firstWhere(
      (line) => line.contains('package:portofolio_backoffice_asalmyid_flutter'),
      orElse: () => stackLines.isNotEmpty ? stackLines.first : 'Unknown stack',
    );

    final environment = dotenv.isInitialized
        ? Config.environment.trim().toLowerCase()
        : '';
    final showDetailedError = dotenv.isInitialized
        ? (environment == 'testing' || Config.isDebug || !kReleaseMode)
        : !kReleaseMode;

    return (shouldShowError()) ? Material(
      color: kWhiteColor,
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: kRedColor, width: 2.5)),
        ),
        child: ErrorCustomableWidget(
          layer: 'UI Render Layer',
          badgeCode: 'WIDGET_BUILD_ERROR',
          payload: {
            'status': false,
            'title': showDetailedError
                ? 'Render Exception'
                : 'Unable to load this screen',
            if (showDetailedError)
              'subTitle': exceptionObj.runtimeType.toString(),
            'message': showDetailedError ? details.exceptionAsString() : 'We ran into an unexpected issue while displaying this screen. Please try again.',
            'button': 'Try Again',
            'stackOffset': firstFrame.trim(),
            'exception': {
              'type': exceptionObj.runtimeType.toString(),
              'osError': details.exceptionAsString(),
              'library': details.library ?? 'widgets',
            },
          },
        ),
      ),
    ) : const SizedBox();
  };

  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.presentError(details);
    Utils.log('FlutterError: ${details.exceptionAsString()}');
  };

  PlatformDispatcher.instance.onError = (Object error, StackTrace stack) {
    Utils.log('Uncaught Async Error: $error\n$stack');
    return true;
  };

  String? session;
  try {
    session = await Session.getSession();
  } catch (e) {
    Utils.log('Session error: $e');
  }

  FlutterNativeSplash.remove();

  runApp(MyApp(hasSession: session != null && session.isNotEmpty));
}

class MyApp extends StatelessWidget {
  final bool hasSession;
  const MyApp({super.key, required this.hasSession});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => AuthLoginCubit()),
        BlocProvider(create: (_) => DashboardOverviewCubit()),
        BlocProvider(create: (_) => DashboardLatestActivityCubit()),
        BlocProvider(create: (_) => JobApplicationCubit()),
        BlocProvider(create: (_) => JobApplicationFindCubit()),
        BlocProvider(create: (_) => AnalyticsCubit()),
        BlocProvider(create: (_) => NotificationCubit()),
        BlocProvider(create: (_) => CompanyCubit()),
        BlocProvider(create: (_) => EducationCubit()),
        BlocProvider(create: (_) => SkillCubit()),
        BlocProvider(create: (_) => ExperienceCubit()),
        BlocProvider(create: (_) => UserCubit()),
        BlocProvider(create: (_) => JobApplicationTailoredCvCubit()),
      ],
      child: GetMaterialApp(
        debugShowCheckedModeBanner: (kDebugMode || Config.isDebug || Config.environment != 'production'),
        title: 'Asal.My.ID',
        builder: (context, child) {
          final env = Config.environment.trim().toUpperCase();
          final isDebug = Config.isDebug;
          if (env.isNotEmpty && isDebug && child != null) {
            return Banner(
              message: (env == 'PRODUCTION') ? 'DEBUG' : env,
              location: BannerLocation.topEnd,
              color: kRedColor,
              child: child,
            );
          }
          return child ?? const SizedBox.shrink();
        },
        home: hasSession ? MainPage() : LoginPage(),
      ),
    );
  }
}