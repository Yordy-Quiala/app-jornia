import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/theme.dart';
import 'features/auth/auth_controller.dart';
import 'features/auth/login_screen.dart';
import 'features/auth/two_factor_screen.dart';
import 'features/shell/shell.dart';
import 'l10n/app_localizations.dart';

class JorniaApp extends ConsumerWidget {
  const JorniaApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider);

    // La pantalla depende solo del estado de la sesión: sin elegir empresa.
    final Widget screen = switch (auth) {
      AuthChecking() => const _Splash(),
      LoggedOut() => const LoginScreen(),
      TwoFactorPending() => const TwoFactorScreen(),
      LoggedIn() => const MainShell(),
    };

    return MaterialApp(
      title: 'Jornia',
      debugShowCheckedModeBanner: false,
      theme: jorniaTheme(),
      // Con sesión, la app usa el idioma del perfil (el mismo que la web y los mensajes del servidor).
      locale: auth is LoggedIn && AppLocalizations.supportedLocales.any((l) => l.languageCode == auth.me.locale) ? Locale(auth.me.locale) : null,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: AnimatedSwitcher(duration: const Duration(milliseconds: 250), child: screen),
    );
  }
}

class _Splash extends StatelessWidget {
  const _Splash();

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Center(child: Image.asset('assets/img/jornia-simbolo-512.png', width: 88, height: 88)),
      );
}
