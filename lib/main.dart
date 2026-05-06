import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'config/supabase_config.dart';
import 'constants/app_theme.dart';
import 'views/auth/splash_screen.dart';


Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Tắt tải font qua mạng - tránh màn hình đen khi không có mạng
  // GoogleFonts config removed

  String? supabaseError;
  try {
    await Supabase.initialize(
      url: SupabaseConfig.url,
      anonKey: SupabaseConfig.anonKey,
    );
    debugPrint('✅ Supabase khởi tạo thành công');
  } catch (e) {
    supabaseError = e.toString().replaceFirst('Exception: ', '');
  }
  // Luôn chạy app dù Supabase có lỗi - LoginScreen sẽ hiển thị thông báo lỗi
  runApp(MyApp(initError: supabaseError));
}

// ✅ App chính
class MyApp extends StatelessWidget {
  final String? initError;
  const MyApp({super.key, this.initError});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LuyenThiOnl',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('vi', 'VN'),
        Locale('en', 'US'),
      ],
      locale: const Locale('vi', 'VN'),
      home: SplashScreen(initError: initError),
    );
  }
}
