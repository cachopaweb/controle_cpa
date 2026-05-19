import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';
import 'providers/auth_provider.dart';
import 'screens/login_screen.dart';
import 'screens/admin_dashboard.dart';
import 'screens/operator_panel.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [ChangeNotifierProvider(create: (_) => AuthProvider())],
      child: Consumer<AuthProvider>(
        builder: (context, authProvider, _) {
          final router = GoRouter(
            initialLocation: '/',
            redirect: (context, state) {
              final isAuthenticated = authProvider.isAuthenticated;
              final isLogin = state.matchedLocation == '/';

              if (!isAuthenticated) {
                return '/';
              }

              if (isLogin && isAuthenticated) {
                return authProvider.isAdmin ? '/admin' : '/operator';
              }

              return null;
            },
            routes: [
              GoRoute(
                path: '/',
                builder: (context, state) => const LoginScreen(),
              ),
              GoRoute(
                path: '/admin',
                builder: (context, state) => const AdminDashboard(),
              ),
              GoRoute(
                path: '/operator',
                builder: (context, state) => const OperatorPanel(),
              ),
            ],
          );

          return MaterialApp.router(
            title: 'Controle CPA',
            theme: ThemeData(
              colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
              useMaterial3: true,
            ),
            routerConfig: router,
            debugShowCheckedModeBanner: false,
          );
        },
      ),
    );
  }
}
