import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:rupee_forge/l10n/app_localizations.dart';
import 'package:rupee_forge/providers/app_state.dart';
import 'package:rupee_forge/screens/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Uncomment when Firebase constants are configured
  // await Firebase.initializeApp();
  runApp(const RupeeForgeApp());
}

class RupeeForgeApp extends StatelessWidget {
  const RupeeForgeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppState()),
      ],
      child: MaterialApp(
        title: 'RupeeForge',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          brightness: Brightness.dark,
          colorSchemeSeed: const Color(0xFF7F0DF2), // Stitch Purple
          scaffoldBackgroundColor: const Color(0xFF191022),
          cardColor: const Color(0xFF261834),
        ),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: const [
          Locale('en'),
          Locale('hi'),
          Locale('kn'),
        ],
        home: const SplashScreen(),
      ),
    );
  }
}
