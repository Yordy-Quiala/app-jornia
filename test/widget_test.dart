import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jornia_app/features/auth/auth_controller.dart';
import 'package:jornia_app/features/auth/login_screen.dart';
import 'package:jornia_app/l10n/app_localizations.dart';

/// Controlador de sesión fijo para la prueba (sin red ni almacén seguro).
class _FixedAuth extends AuthController {
  _FixedAuth(this._state);

  final AuthState _state;

  @override
  AuthState build() => _state;
}

Widget _login(AuthState state) => ProviderScope(
      overrides: [authControllerProvider.overrideWith(() => _FixedAuth(state))],
      child: const MaterialApp(
        locale: Locale('es'),
        localizationsDelegates: [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: LoginScreen(),
      ),
    );

void main() {
  testWidgets('avisa de que la empresa no tiene habilitado el acceso desde la app', (tester) async {
    await tester.pumpWidget(_login(const LoggedOut(appDisabled: true)));
    await tester.pumpAndSettle();

    expect(find.text('Acceso desde la app no habilitado'), findsOneWidget);
    expect(find.textContaining('Tu empresa no tiene habilitado el acceso desde la app'), findsOneWidget);
    expect(find.text('Entrar'), findsOneWidget);
  });

  testWidgets('el acceso normal no muestra el aviso', (tester) async {
    await tester.pumpWidget(_login(const LoggedOut()));
    await tester.pumpAndSettle();

    expect(find.text('Accede a tu cuenta'), findsOneWidget);
    expect(find.text('Acceso desde la app no habilitado'), findsNothing);
  });
}
