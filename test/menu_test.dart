import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jornia_app/core/api_client.dart';
import 'package:jornia_app/features/auth/auth_controller.dart';
import 'package:jornia_app/features/auth/me.dart';
import 'package:jornia_app/features/home/home_screen.dart';
import 'package:jornia_app/features/shell/shell.dart';
import 'package:jornia_app/l10n/app_localizations.dart';

class _FixedAuth extends AuthController {
  _FixedAuth(this._state);

  final AuthState _state;

  @override
  AuthState build() => _state;

  int logouts = 0;

  @override
  Future<void> logout() async {
    logouts++;
    state = const LoggedOut();
  }
}

Me _me({String role = 'employee', Map<String, bool> permissions = const {}}) => Me.fromJson({
      'user': {'name': 'Lucía Fernández', 'email': 'lucia@example.com', 'phone': null, 'locale': 'es'},
      'company': {'name': 'Grupo Ejemplo', 'role': role, 'role_label': role == 'hr' ? 'RRHH' : 'Empleado'},
      'employee': {'full_name': 'Lucía Fernández', 'initials': 'LF', 'job_title': 'Desarrolladora'},
      'permissions': {'clock': true, ...permissions},
    });

/// Inicio con datos fijos, sin red.
final _home = {
  'date': '2026-12-24',
  'me': {
    'clock': {'state': 'off', 'can_clock_in': true, 'can_pause': false, 'can_clock_out': false},
    'today_minutes': 0,
    'week_minutes': 125,
    'vacation': {'total': 22, 'used': 11, 'pending': 0, 'available': 11, 'color': '#3B82F6'},
    'upcoming_leaves': <Object>[],
  },
  'pending': {'leaves': 2, 'time_days': 0, 'material': 0},
};

Widget _app(Me me, {_FixedAuth? auth}) => ProviderScope(
      overrides: [
        authControllerProvider.overrideWith(() => auth ?? _FixedAuth(LoggedIn(me))),
        homeProvider.overrideWith((ref) async => _home),
      ],
      child: const MaterialApp(
        locale: Locale('es'),
        localizationsDelegates: [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: MainShell(),
      ),
    );

Future<void> _openMenu(WidgetTester tester) async {
  await tester.tap(find.byTooltip('Abrir el menú de navegación'));
  await tester.pumpAndSettle();
}

/// Pantalla alta para que las listas construyan todos sus elementos.
void _tallScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(1200, 4000);
  tester.view.devicePixelRatio = 1.5;
  addTearDown(tester.view.reset);
}

void main() {
  testWidgets('cerrar sesión pide confirmación y cierra la sesión', (tester) async {
    _tallScreen(tester);
    final auth = _FixedAuth(LoggedIn(_me()));
    await tester.pumpWidget(_app(_me(), auth: auth));
    await tester.pumpAndSettle();

    await _openMenu(tester);
    await tester.tap(find.text('Cerrar sesión'));
    await tester.pumpAndSettle();
    expect(find.text('¿Cerrar la sesión en este móvil?'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Cerrar sesión'));
    await tester.pumpAndSettle();
    expect(auth.logouts, 1);
  });

  testWidgets('un empleado ve sus secciones y no las de gestión', (tester) async {
    _tallScreen(tester);
    await tester.pumpWidget(_app(_me(permissions: {'inventory': true})));
    await tester.pumpAndSettle();

    expect(find.text('Hola, Lucía'), findsOneWidget);
    expect(find.text('Fichar entrada'), findsOneWidget);

    await _openMenu(tester);
    final drawer = find.byType(Drawer);
    for (final label in ['Inicio', 'Fichaje', 'Ausencias', 'Calendario', 'Documentos', 'Mi material', 'Mi perfil', 'Cerrar sesión']) {
      expect(find.descendant(of: drawer, matching: find.text(label)), findsOneWidget, reason: label);
    }
    for (final label in ['GESTIÓN', 'Equipo hoy', 'Fichajes por aprobar', 'Solicitudes de material', 'Empleados']) {
      expect(find.descendant(of: drawer, matching: find.text(label)), findsNothing, reason: label);
    }
  });

  testWidgets('RRHH ve también las bandejas de aprobación', (tester) async {
    _tallScreen(tester);
    await tester.pumpWidget(_app(_me(role: 'hr', permissions: {
      'admin': true,
      'manager': true,
      'validator': true,
      'team': true,
      'inventory': true,
      'inventory_manager': true,
    })));
    await tester.pumpAndSettle();
    await _openMenu(tester);

    final drawer = find.byType(Drawer);
    for (final label in ['GESTIÓN', 'Equipo hoy', 'Fichajes por aprobar', 'Ausencias por aprobar', 'Solicitudes de material', 'Empleados']) {
      expect(find.descendant(of: drawer, matching: find.text(label)), findsOneWidget, reason: label);
    }
  });

  testWidgets('sin módulo de inventario no aparece Mi material', (tester) async {
    _tallScreen(tester);
    await tester.pumpWidget(_app(_me()));
    await tester.pumpAndSettle();
    await _openMenu(tester);

    expect(find.descendant(of: find.byType(Drawer), matching: find.text('Mi material')), findsNothing);
  });

  testWidgets('desde el menú se abre el perfil con el formulario', (tester) async {
    _tallScreen(tester);
    await tester.pumpWidget(_app(_me()));
    await tester.pumpAndSettle();
    await _openMenu(tester);

    await tester.tap(find.descendant(of: find.byType(Drawer), matching: find.text('Mi perfil')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Datos personales'), findsOneWidget);
    expect(find.widgetWithText(TextFormField, 'Lucía Fernández'), findsOneWidget);
    expect(find.text('Cambiar contraseña'), findsOneWidget);
  });

  test('Me lee los permisos y las iniciales', () {
    final me = _me(permissions: {'validator': true});
    expect(me.initials, 'LF');
    expect(me.canClock, isTrue);
    expect(me.isValidator, isTrue);
    expect(me.managesInventory, isFalse);
    expect(me.locale, 'es');
  });

  test('lee el nombre del fichero de Content-Disposition', () {
    expect(ApiClient.filenameFromDisposition('attachment; filename="nomina-12.pdf"'), 'nomina-12.pdf');
    expect(ApiClient.filenameFromDisposition("attachment; filename*=UTF-8''n%C3%B3mina.pdf"), 'nómina.pdf');
    expect(ApiClient.filenameFromDisposition(null), isNull);
  });
}
