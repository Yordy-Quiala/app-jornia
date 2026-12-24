# Jornia · app móvil (Flutter) — instrucciones para Claude

**Habla siempre en español con el usuario.**

App de Jornia para Android e iOS. Consume la API de la plataforma web, que está en
`/Applications/XAMPP/xamppfiles/htdocs/holded_my`. Antes de tocar llamadas, lee su guía y su
especificación: `docs/api/README.md` y `docs/api/openapi.yaml`.

## Decisiones del usuario (no cambiar sin preguntar)

- Identificador `space.jornia.app` (no se puede cambiar tras publicar). Plataformas: Android e iOS.
- **La app nunca pregunta la empresa**: no hay selector ni se envía `X-Company`; el servidor usa la
  empresa por defecto del usuario.
- Si la empresa no tiene la app activada (`403` con `code: app_disabled`), se muestra un aviso
  destacado: «Tu empresa no tiene habilitado el acceso desde la app». También si ocurre con la
  sesión abierta (cierra sesión y lo muestra en el login).

## Reglas

- Commit y push solo cuando el usuario lo pida. Remoto: `origin`
  (https://github.com/Yordy-Quiala/app-jornia.git), rama `main`.
- Textos de la app en `lib/l10n/app_es.arb` (plantilla) y `app_en.arb`; `flutter gen-l10n`.
- Los mensajes que llegan del servidor (`message`, `warning`) ya vienen traducidos: se muestran
  tal cual.
- El token solo se guarda en `flutter_secure_storage`.
- La hora de los fichajes la pone el servidor: nunca guardar fichajes en local para enviarlos luego.
- Si una pantalla necesita algo que la API no da, se añade en la web (patrón de
  `app/Http/Controllers/Api/V1/`: reutilizar el controlador web) y se documenta en `openapi.yaml`.
- Antes de dar algo por terminado: `flutter analyze` sin avisos y `flutter test` en verde.

## Estado

- Hecho: login, verificación en dos pasos, aviso de app no habilitada y menú hamburguesa con lo
  mismo que la web de empleados: inicio, fichaje (historial y registrar día), ausencias (saldos,
  solicitar, cancelar, justificante), calendario (propio y de equipo), documentos, mi material y
  mi perfil (datos, idioma, contraseña, dispositivos). Para responsables, RRHH y validadores:
  equipo hoy, empleados, fichajes y ausencias por aprobar y solicitudes de material.
- El menú sale de `permissions` de `GET /me` (`Section.visibleFor` en `lib/features/shell/`).
- Las pantallas leen con `apiProvider`, que se recrea al cambiar de usuario (no mezclar datos de
  cuentas). `apiClientProvider` es solo para `AuthController`.
- iOS mínimo: 14.0 (lo exige `file_picker`).
- Siguiente: notificaciones push (`PUT /me/push-token`) cuando el servidor las envíe.
