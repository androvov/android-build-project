import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'services/storage_service.dart';
import 'services/game_service.dart';
import 'services/session_service.dart';
import 'services/battery_service.dart';
import 'screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Set up status bar styling
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Color(0xFF0A0A0A),
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  runApp(const CrowsnalApp());
}

class CrowsnalApp extends StatelessWidget {
  const CrowsnalApp({super.key});

  @override
  Widget build(BuildContext context) {
    final storageService = StorageService();

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => BatteryService()..init()),
        ChangeNotifierProvider(
          create: (context) => GameService(storageService),
        ),
        ChangeNotifierProvider(
          create: (context) => SessionService(storageService),
        ),
      ],
      child: MaterialApp(
        title: 'Crowsnal',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          brightness: Brightness.dark,
          scaffoldBackgroundColor: const Color(0xFF0A0A0A),
          colorScheme: ColorScheme.dark(
            primary: const Color(0xFFF2C94C),
            secondary: const Color(0xFF6FCF97),
            surface: const Color(0xFF0A0A0A),
            surfaceContainer: const Color(0xFF3A1B5A),
            onSurface: const Color(0xFFFFFFFF),
            onSurfaceVariant: const Color(0xFFBDBDBD),
          ),
          appBarTheme: const AppBarTheme(
            backgroundColor: Color(0xFF0A0A0A),
            elevation: 0,
            iconTheme: IconThemeData(color: Color(0xFFFFFFFF)),
            titleTextStyle: TextStyle(
              color: Color(0xFFFFFFFF),
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
          ),
          cardTheme: CardThemeData(
            color: const Color(0xFF0A0A0A),
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
              side: const BorderSide(color: Color(0xFF3A1B5A)),
            ),
          ),
          floatingActionButtonTheme: const FloatingActionButtonThemeData(
            backgroundColor: Color(0xFFF2C94C),
            foregroundColor: Color(0xFF0A0A0A),
          ),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFF2C94C),
              foregroundColor: const Color(0xFF0A0A0A),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              minimumSize: const Size(48, 48),
            ),
          ),
          textButtonTheme: TextButtonThemeData(
            style: TextButton.styleFrom(
              foregroundColor: const Color(0xFFF2C94C),
            ),
          ),
          inputDecorationTheme: InputDecorationTheme(
            filled: false,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFF3A1B5A)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFF3A1B5A)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Color(0xFFF2C94C)),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Colors.red),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Colors.red),
            ),
            labelStyle: const TextStyle(color: Color(0xFFBDBDBD)),
          ),
          sliderTheme: SliderThemeData(
            activeTrackColor: const Color(0xFFF2C94C),
            inactiveTrackColor: const Color(0xFF3A1B5A),
            thumbColor: const Color(0xFFF2C94C),
            overlayColor: const Color(0xFFF2C94C).withValues(alpha: 0.2),
            valueIndicatorColor: const Color(0xFF3A1B5A),
            valueIndicatorTextStyle: const TextStyle(color: Color(0xFFFFFFFF)),
          ),
          switchTheme: SwitchThemeData(
            thumbColor: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.selected)) {
                return const Color(0xFFF2C94C);
              }
              return const Color(0xFFBDBDBD);
            }),
            trackColor: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.selected)) {
                return const Color(0xFFF2C94C).withValues(alpha: 0.5);
              }
              return const Color(0xFF3A1B5A);
            }),
          ),
          radioTheme: RadioThemeData(
            fillColor: WidgetStateProperty.resolveWith((states) {
              if (states.contains(WidgetState.selected)) {
                return const Color(0xFFF2C94C);
              }
              return const Color(0xFFBDBDBD);
            }),
          ),
          snackBarTheme: const SnackBarThemeData(
            backgroundColor: Color(0xFF3A1B5A),
            contentTextStyle: TextStyle(color: Color(0xFFFFFFFF)),
          ),
          dialogTheme: DialogThemeData(
            backgroundColor: const Color(0xFF3A1B5A),
            titleTextStyle: const TextStyle(
              color: Color(0xFFFFFFFF),
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
            contentTextStyle: const TextStyle(
              color: Color(0xFFFFFFFF),
              fontSize: 16,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          dividerColor: const Color(0xFF3A1B5A),
          fontFamily: 'Roboto',
        ),
        home: const HomeScreen(),
      ),
    );
  }
}
