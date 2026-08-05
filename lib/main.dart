import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/auth_provider.dart';
import 'providers/memo_provider.dart';
import 'providers/theme_provider.dart';
import 'providers/settings_provider.dart';
import 'services/notification_service.dart';
import 'pages/login_page.dart';
import 'pages/main_layout.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService.init();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext c) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => SettingsProvider()),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => MemoProvider()),
      ],
      child: Consumer<ThemeProvider>(
        builder: (_, theme, __) {
          return Consumer<AuthProvider>(
            builder: (_, auth, __) {
              return MaterialApp(
                title: '智能备忘录',
                debugShowCheckedModeBanner: false,
                themeMode: theme.mode,
                theme: ThemeData(
                  useMaterial3: true,
                  colorSchemeSeed: Colors.blue,
                  brightness: Brightness.light,
                ),
                darkTheme: ThemeData(
                  useMaterial3: true,
                  colorSchemeSeed: Colors.blue,
                  brightness: Brightness.dark,
                ),
                home: auth.loading
                    ? const Scaffold(
                        body: Center(child: CircularProgressIndicator()),
                      )
                    : auth.loggedIn
                    ? const MainLayout()
                    : const LoginPage(),
              );
            },
          );
        },
      ),
    );
  }
}
