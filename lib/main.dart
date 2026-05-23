import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/theme/app_theme.dart';
import 'firebase_options.dart';
import 'pages/auth/login_page.dart';
import 'pages/auth/nickname_setup_page.dart';
import 'pages/main_screen.dart';
import 'providers/auth_provider.dart';
import 'providers/community_provider.dart';
import 'providers/mate_provider.dart';
import 'providers/request_provider.dart';
import 'services/user_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MateOnApp());
}

class MateOnApp extends StatelessWidget {
  const MateOnApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => CommunityProvider()),
        ChangeNotifierProvider(create: (_) => RequestProvider()),
        ChangeNotifierProvider(create: (_) => MateProvider()),
      ],
      child: MaterialApp(
        title: 'MateOn',
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(),
        home: const AuthGate(),
      ),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, auth, _) {
        if (auth.isInitializing) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (!auth.isLoggedIn) return const LoginPage();
        return StreamBuilder(
          stream: UserService().watchUser(auth.user!.uid),
          builder: (context, snapshot) {
            final user = snapshot.data;
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }
            if (user != null &&
                user.email.isNotEmpty &&
                user.nickname.isNotEmpty &&
                user.role == 'user') {
              final providerData = auth.user!.providerData
                  .map((provider) => provider.providerId)
                  .join(',');
              final needsNickname =
                  providerData.contains('google') &&
                  user.nicknameCompleted == false;
              if (needsNickname) return const NicknameSetupPage();
            }
            return const MainScreen();
          },
        );
      },
    );
  }
}
