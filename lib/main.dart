import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:wakelock/wakelock.dart';
import 'package:timezone/data/latest.dart' as tz;

import 'data_layer/bloc/bloc_observer/bloc_observer.dart';
import 'data_layer/bloc/intial_cubit/general_app_cubit.dart';
import 'data_layer/bloc/intial_cubit/general_app_cubit_states.dart';
import 'data_layer/bloc/login_cubit/login_cubit.dart';
import 'data_layer/bloc/room_cubit/room_cubit.dart';
import 'data_layer/cash/cash.dart';
import 'data_layer/dio/dio_setup.dart';
import 'data_layer/notification/local_notification.dart';
import 'presentation_layer/components/constant/constant.dart';
import 'presentation_layer/components/theme/app_theme.dart';
import 'presentation_layer/screens/splash_onboarding/splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // If a widget throws during build, show an error screen instead of a blank
  // Flutter error surface. The original app did not provide an error builder.
  ErrorWidget.builder = (FlutterErrorDetails details) {
    return Material(
      color: Colors.white,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'MIKA gặp lỗi khi hiển thị giao diện. Vui lòng đóng và mở lại ứng dụng.',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.black87, fontSize: 16),
          ),
        ),
      ),
    );
  };

  try {
    DioHelper.init();
    await CachHelper.init();

    // A first installation has no saved token/theme yet.
    token = CachHelper.getData(key: 'token') ?? '';
    final bool isDark = CachHelper.getData(key: 'isDark') == true;

    tz.initializeTimeZones();

    // Notifications and wakelock are optional; neither should block app launch.
    try {
      await NotificationService().init();
    } catch (error, stackTrace) {
      debugPrint('MIKA notification init failed: $error\n$stackTrace');
    }

    try {
      await Wakelock.enable();
    } catch (error) {
      debugPrint('MIKA wakelock init failed: $error');
    }

    Bloc.observer = MyBlocObserver();
    runApp(MyApp(isDark: isDark));
  } catch (error, stackTrace) {
    debugPrint('MIKA startup failed: $error\n$stackTrace');
    runApp(StartupErrorApp(message: error.toString()));
  }
}

class MyApp extends StatelessWidget {
  final bool isDark;

  const MyApp({Key? key, required this.isDark}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<RoomCubit>(create: (_) => RoomCubit()),
        BlocProvider<LoginCubit>(create: (_) => LoginCubit()),
        BlocProvider<GeneralAppCubit>(
          create: (context) => GeneralAppCubit()
            ..getAllRoomsData(context)
            ..getMyFollowingPodcast(token ?? '', context)
            ..getUserData(token: token ?? '')
            ..getAllCategory()
            ..getDark(isDark)
            ..getMyEvents()
            ..getMyFollowingEvents(context)
            ..getLocalDownloadedPodCast(),
        ),
      ],
      child: BlocBuilder<GeneralAppCubit, GeneralAppStates>(
        builder: (context, state) {
          final cubit = GeneralAppCubit.get(context);
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'MIKA',
            theme: (cubit.isDark ?? isDark) ? darkMode : lightMode,
            home: const SplashScreen(),
          );
        },
      ),
    );
  }
}

class StartupErrorApp extends StatelessWidget {
  final String message;

  const StartupErrorApp({Key? key, required this.message}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'MIKA',
      home: Scaffold(
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.error_outline, size: 56, color: Colors.red),
                  const SizedBox(height: 16),
                  const Text(
                    'MIKA không thể khởi động',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  Text(message, textAlign: TextAlign.center),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
