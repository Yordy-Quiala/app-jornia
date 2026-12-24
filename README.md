# Jornia · app móvil

App de Jornia para Android e iOS (Flutter). Sirve para fichar, pedir ausencias, consultar
documentos y aprobar solicitudes desde el móvil, contra la API `/api/v1` de la plataforma web.

- Identificador: `space.jornia.app` (Android e iOS).
- La guía y la especificación de la API están en el repositorio de la web:
  `docs/api/README.md` y `docs/api/openapi.yaml`.

## Arrancar

```bash
flutter pub get
flutter run                                                         # contra el servidor local
flutter run --dart-define=API_URL=https://otn.jornia.space/api/v1   # contra producción
```

En VS Code: panel **Run and Debug**, con dos configuraciones: *Jornia · servidor local (Mac)* y
*Jornia · producción*. El emulador o simulador se elige en la barra inferior (dispositivo).

### Servidor local

En la carpeta de la web (`holded_my`):

```bash
php artisan serve --port=8777
```

- El emulador de Android lo ve en `10.0.2.2:8777`; el simulador de iOS, en `127.0.0.1:8777`.
- La empresa tiene que tener activada la casilla **App móvil**: Plataforma → Empresas → ficha →
  Módulos. Sin ella, la app muestra «Tu empresa no tiene habilitado el acceso desde la app».
- Usuarios demo: `empleado@demo.com` (empleado) y `rrhh@demo.com` (RRHH, con las bandejas de
  aprobación), los dos con `password`. El código de verificación aparece en la propia
  app mientras el servidor no tenga correo real.

## Comprobaciones

```bash
flutter analyze
flutter test
```

## Estructura

| Carpeta | Contenido |
|---|---|
| `lib/core/` | Configuración (URL de la API), cliente HTTP (`dio`), token en almacén seguro, tema, piezas comunes (`ui.dart`) y descargas (`files.dart`) |
| `lib/features/auth/` | Acceso: login, verificación en dos pasos, sesión (`AuthController`) |
| `lib/features/shell/` | Menú hamburguesa: secciones según los permisos de `GET /me` |
| `lib/features/home/` | Inicio: fichaje, horas, vacaciones, pendientes y accesos rápidos |
| `lib/features/time/` | Fichaje, historial por meses y registrar un día completo |
| `lib/features/leaves/` | Ausencias: saldos, solicitudes, detalle (cancelar, justificante, aprobar, rechazar, acortar) |
| `lib/features/calendar/` | Calendario del mes y del equipo |
| `lib/features/documents/` | Documentos: buscar, filtrar, descargar y abrir |
| `lib/features/material/` | Mi material: equipos asignados y solicitudes |
| `lib/features/team/`, `employees/`, `approvals/` | Gestión: equipo hoy, empleados, fichajes por aprobar y solicitudes de material |
| `lib/features/profile/` | Mi perfil: datos, idioma, contraseña y dispositivos |
| `lib/l10n/` | Textos en español (`app_es.arb`, plantilla) e inglés (`app_en.arb`) |
