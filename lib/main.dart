import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:vegasverse/theme.dart';
import 'package:vegasverse/models/user_model.dart';
import 'package:vegasverse/models/transaction_manager.dart';
import 'package:vegasverse/screens/onboarding_screen.dart';
import 'package:vegasverse/screens/main_hub.dart';
import 'package:vegasverse/services/storage_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(const VegasVerseApp());
}

class VegasVerseApp extends StatelessWidget {
  const VegasVerseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => UserModel()),
        ChangeNotifierProvider(create: (_) => TransactionManager()),
      ],
      child: MaterialApp(
        title: 'BET & PLAY - Casino 3D',
        debugShowCheckedModeBanner: false,
        theme: lightTheme,
        darkTheme: darkTheme,
        themeMode: ThemeMode.dark, // Casino theme is dark by default
        home: const AppInitializer(),
      ),
    );
  }
}

class AppInitializer extends StatefulWidget {
  const AppInitializer({super.key});

  @override
  State<AppInitializer> createState() => _AppInitializerState();
}

class _AppInitializerState extends State<AppInitializer> {
  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    final userModel = context.read<UserModel>();
    final transactionManager = context.read<TransactionManager>();
    
    await Future.delayed(const Duration(milliseconds: 500));
    await userModel.loadUser();
    await transactionManager.initialize();
    
    if (!mounted) return;
    
    if (userModel.isFirstLaunch) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => const OnboardingScreen()),
      );
    } else {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => const MainHub()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ShaderMask(
              shaderCallback: (bounds) => const LinearGradient(
                colors: [Color(0xFFFF006E), Color(0xFF00F5FF)],
              ).createShader(bounds),
              child: const Icon(
                Icons.casino,
                size: 80,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'BET & PLAY',
              style: Theme.of(context).textTheme.displaySmall?.copyWith(
                fontWeight: FontWeight.bold,
                foreground: Paint()
                  ..shader = const LinearGradient(
                    colors: [Color(0xFFFF006E), Color(0xFF00F5FF)],
                  ).createShader(const Rect.fromLTWH(0.0, 0.0, 200.0, 70.0)),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Casino 3D',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: const Color(0xFFFFD700),
              ),
            ),
            const SizedBox(height: 40),
            const CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFFF006E)),
            ),
          ],
        ),
      ),
    );
  }
}
