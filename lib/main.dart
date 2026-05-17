import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';

import 'providers/auth_provider.dart';
import 'providers/antrian_provider.dart';
import 'presentation/screens/auth/login_screen.dart';
import 'presentation/screens/dashboard/dashboard_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => AntrianProvider()),
      ],
      child: MaterialApp(
        title: 'Cuci JGMT',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF0288D1), // Sky water blue
            primary: const Color(0xFF0288D1),
            secondary: const Color(0xFF26A69A), // Teal wash
            surface: const Color(0xFFF4F9FC), // Soft clean light-blue tint background
            onSurface: const Color(0xFF1E293B), // Navy grey text
          ),
          textTheme: GoogleFonts.outfitTextTheme(Theme.of(context).textTheme),
          cardTheme: CardThemeData(
            elevation: 4,
            shadowColor: const Color(0x200288D1),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            color: Colors.white,
          ),
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: Colors.blueGrey.shade100, width: 1),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(color: Colors.blueGrey.shade100, width: 1),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: Color(0xFF0288D1), width: 2),
            ),
            labelStyle: const TextStyle(color: Colors.blueGrey),
          ),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              elevation: 2,
              backgroundColor: const Color(0xFF0288D1),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ),
        ),
        home: const AppLandingDirector(),
      ),
    );
  }
}

class AppLandingDirector extends StatelessWidget {
  const AppLandingDirector({super.key});

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    // Jika sedang auto-login (mengecek token lama), tampilkan splash screen bertema air
    if (authProvider.isAutoLoading) {
      return const Scaffold(
        body: ContainerWaterSplash(),
      );
    }

    // Jika sudah login, bawa ke Dashboard. Jika belum, bawa ke Login.
    if (authProvider.isAuthenticated) {
      return const DashboardScreen();
    } else {
      return const LoginScreen();
    }
  }
}

// Visual Splash Screen loading bertema air
class ContainerWaterSplash extends StatelessWidget {
  const ContainerWaterSplash({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF01579B), Color(0xFF0288D1), Color(0xFF26A69A)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.local_car_wash,
              size: 80,
              color: Colors.white,
            ),
            const SizedBox(height: 16),
            Text(
              "WASH STATION",
              style: GoogleFonts.outfit(
                fontSize: 28,
                fontWeight: FontWeight.w900,
                color: Colors.white,
                letterSpacing: 2,
              ),
            ),
            Text(
              "Jasa Cuci Kendaraan JLN JGMT R",
              style: GoogleFonts.outfit(
                fontSize: 14,
                color: Colors.white70,
                fontWeight: FontWeight.w300,
              ),
            ),
            const SizedBox(height: 40),
            const SpinKitRipple(
              color: Colors.white,
              size: 60.0,
            ),
          ],
        ),
      ),
    );
  }
}
