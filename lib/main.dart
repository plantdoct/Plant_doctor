import 'package:flutter/material.dart';
import 'dart:async';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';
import 'core/theme/app_theme.dart';
import 'core/providers/auth_provider.dart';
import 'features/auth/widgets/auth_wrapper.dart';
import 'features/auth/screens/signup_screen.dart';
import 'features/auth/screens/login_screen.dart';
import 'core/models/detection.dart';
import 'core/models/prediction.dart';
import 'core/providers/detection_provider.dart';

void main() {
  runZonedGuarded(() async {
    WidgetsFlutterBinding.ensureInitialized();
    FlutterError.onError = (FlutterErrorDetails details) {
      FlutterError.presentError(details);
    };
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    await _initHive();
    runApp(const PlantAnalyzerApp());
  }, (Object error, StackTrace stack) {
    debugPrint('Uncaught zone error: $error');
  });
}

Future<void> _initHive() async {
  await Hive.initFlutter();
  Hive.registerAdapter(DetectionAdapter());
  Hive.registerAdapter(PredictionAdapter());
  await Hive.openBox<Detection>('detections');
}

class PlantAnalyzerApp extends StatelessWidget {
  const PlantAnalyzerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => DetectionProvider()),
      ],
      child: ScreenUtilInit(
        designSize: const Size(375, 812), // iPhone 12 Pro design size
        minTextAdapt: true,
        splitScreenMode: true,
        builder: (context, child) {
          return MaterialApp(
            title: 'Plant Doctor',
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: ThemeMode.system,
            home: const AuthWrapper(),
            debugShowCheckedModeBanner: false,
            routes: {
              '/signup': (context) => const SignupScreen(),
              '/login': (context) => const LoginScreen(),
            },
          );
        },
      ),
    );
  }
}
