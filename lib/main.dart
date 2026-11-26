import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:get/route_manager.dart';
import 'package:portofolio_backoffice_asalmyid_flutter/cubit/auth_login_cubit.dart';
import 'package:portofolio_backoffice_asalmyid_flutter/cubit/dashboard_latest_activity_cubit.dart';
import 'package:portofolio_backoffice_asalmyid_flutter/cubit/dashboard_overview_cubit.dart';
import 'package:portofolio_backoffice_asalmyid_flutter/cubit/job_application_cubit.dart';
import 'package:portofolio_backoffice_asalmyid_flutter/cubit/job_application_find_cubit.dart';
import 'package:portofolio_backoffice_asalmyid_flutter/shared/shared.dart';
import 'package:portofolio_backoffice_asalmyid_flutter/ui/pages/page.dart';

void main() async {
  WidgetsBinding widgetsBinding = WidgetsFlutterBinding.ensureInitialized();

  await dotenv.load(fileName: '.env');

  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    // DeviceOrientation.portraitDown,
  ]);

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
      ],
      child: GetMaterialApp(
        debugShowCheckedModeBanner: Config.isDebug,
        title: 'Asal.My.ID',
        home: hasSession ? MainPage() : LoginPage(),
      ),
    );
  }
}
