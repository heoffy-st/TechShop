import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'firebase_options.dart';
import 'cubit/catalog_cubit.dart';
import 'cubit/shop_cubit.dart';
import 'repositories/product_repository.dart';
import 'screens/home.dart';
import 'services/api_service.dart';
import 'services/firebase_service.dart' as app_firebase;
import 'cubit/auth_cubit.dart';
import 'screens/auth_screen.dart';
import 'l10n/app_localizations.dart';

final navigatorKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  var firebaseReady = false;
  try {
    await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform);
    try {
      await FirebaseAppCheck.instance.activate(
        providerAndroid: kDebugMode
            ? const AndroidDebugProvider()
            : const AndroidPlayIntegrityProvider(),
      );
    } catch (error, stack) {
      // App Check must not make Firebase Auth/Firestore unusable. In debug,
      // register the emitted token in Firebase Console to enable protected AI.
      debugPrint('TechShop App Check initialization failed: $error');
      debugPrintStack(stackTrace: stack);
    }
    FirebaseMessaging.onBackgroundMessage(
      app_firebase.firebaseMessagingBackgroundHandler,
    );
    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      final route = message.data['route'];
      if (route == 'cart')
        navigatorKey.currentState?.pushAndRemoveUntil(
            MaterialPageRoute(builder: (_) => const HomeScreen()),
            (r) => false);
    });
    firebaseReady = true;
  } catch (error, stack) {
    debugPrint('TechShop Firebase initialization failed: $error');
    debugPrintStack(stackTrace: stack);
    // The app remains usable in local/demo mode until google-services.json is added.
  }
  final prefs = await SharedPreferences.getInstance();
  final dio = Dio(BaseOptions(
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 15)));
  final firebaseService = firebaseReady ? app_firebase.FirebaseService() : null;
  runApp(
    MultiBlocProvider(
      providers: <BlocProvider<dynamic>>[
        BlocProvider<ShopCubit>(
          create: (_) => ShopCubit(prefs, remote: firebaseService),
        ),
        BlocProvider<CatalogCubit>(
          create: (_) =>
              CatalogCubit(ProductRepository(ApiService(dio)))..load(),
        ),
        if (firebaseReady)
          BlocProvider<AuthCubit>(
            create: (_) => AuthCubit(app_firebase.FirebaseService()),
          ),
      ],
      child: TechShopApp(firebaseReady: firebaseReady),
    ),
  );
}

class TechShopApp extends StatelessWidget {
  final bool firebaseReady;
  const TechShopApp({super.key, this.firebaseReady = false});
  @override
  Widget build(BuildContext context) => BlocBuilder<ShopCubit, ShopState>(
        buildWhen: (a, b) => a.language != b.language || a.dark != b.dark,
        builder: (context, state) => MaterialApp(
          title: 'TechShop',
          debugShowCheckedModeBanner: false,
          navigatorKey: navigatorKey,
          locale: Locale(state.language),
          supportedLocales: const [Locale('ru'), Locale('kk'), Locale('en')],
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          theme: _theme(Brightness.light),
          darkTheme: _theme(Brightness.dark),
          themeMode: state.dark ? ThemeMode.dark : ThemeMode.light,
          home: SplashScreen(firebaseReady: firebaseReady),
        ),
      );
  ThemeData _theme(Brightness brightness) {
    final light = brightness == Brightness.light;
    final scheme = ColorScheme.fromSeed(
      seedColor: const Color(0xff0057e7),
      brightness: brightness,
    ).copyWith(
      primary: light ? const Color(0xff0057e7) : const Color(0xff8bb7ff),
      onPrimary: light ? Colors.white : const Color(0xff08234d),
      surface: light ? Colors.white : const Color(0xff151d2b),
      onSurface: light ? const Color(0xff111827) : const Color(0xfff1f5f9),
      onSurfaceVariant:
          light ? const Color(0xff667085) : const Color(0xffa5afbf),
      outlineVariant: light ? const Color(0xffe5e7eb) : const Color(0xff303c4f),
      error: const Color(0xffdc2626),
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: brightness == Brightness.light
          ? const Color(0xfff6f7fa)
          : const Color(0xff0d1420),
      fontFamily: 'Manrope',
      cardTheme: CardThemeData(
          color: brightness == Brightness.light
              ? Colors.white
              : const Color(0xff151d2b),
          elevation: 0,
          margin: EdgeInsets.zero,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
      filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
        minimumSize: const Size(48, 48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      )),
      outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
        minimumSize: const Size(48, 48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      )),
      inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: brightness == Brightness.light
              ? Colors.white
              : const Color(0xff151d2b),
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 14)),
      navigationBarTheme: NavigationBarThemeData(
          elevation: 0,
          indicatorColor: scheme.primaryContainer,
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow),
    );
  }
}

class _AuthGate extends StatelessWidget {
  const _AuthGate();
  @override
  Widget build(BuildContext context) => BlocListener<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state.status == AuthStatus.signedIn)
          context.read<ShopCubit>().loadRemote();
        if (state.status == AuthStatus.signedOut)
          context.read<ShopCubit>().clearUserData();
      },
      child: BlocBuilder<AuthCubit, AuthState>(
          builder: (_, state) => state.status == AuthStatus.signedIn
              ? const HomeScreen()
              : AuthScreen(
                  onGuest: () => Navigator.of(context).pushReplacement(
                      MaterialPageRoute(builder: (_) => const HomeScreen())))));
}

class SplashScreen extends StatefulWidget {
  final bool firebaseReady;
  const SplashScreen({super.key, required this.firebaseReady});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController controller = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 900))
    ..forward();
  @override
  void initState() {
    super.initState();
    Future<void>.delayed(const Duration(milliseconds: 1000), () {
      if (mounted)
        Navigator.of(context).pushReplacement(MaterialPageRoute(
            builder: (_) =>
                widget.firebaseReady ? const _AuthGate() : const HomeScreen()));
    });
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
      body: Center(
          child: ScaleTransition(
              scale: CurvedAnimation(
                  parent: controller, curve: Curves.easeOutBack),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Container(
                    width: 78,
                    height: 78,
                    decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primary,
                        borderRadius: BorderRadius.circular(24)),
                    child: Icon(Icons.bolt_rounded,
                        size: 46,
                        color: Theme.of(context).colorScheme.onPrimary)),
                const SizedBox(height: 16),
                Text('TechShop',
                    style: Theme.of(context)
                        .textTheme
                        .headlineMedium
                        ?.copyWith(fontWeight: FontWeight.w900))
              ]))));
}
