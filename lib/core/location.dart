import 'package:geolocator/geolocator.dart';

/// Por qué no se ha podido obtener la ubicación.
enum LocationFailure { serviceDisabled, denied, deniedForever, unavailable }

/// Resultado de pedir la ubicación: coordenadas o el motivo del fallo.
class LocationResult {
  const LocationResult._(this.position, this.failure);

  final Position? position;
  final LocationFailure? failure;

  bool get ok => position != null;

  /// Cuerpo que espera la API al fichar (latitude, longitude, accuracy).
  Map<String, dynamic> toJson() => position == null
      ? const {}
      : {
          'latitude': position!.latitude,
          'longitude': position!.longitude,
          'accuracy': position!.accuracy.round(),
        };
}

/// Pide permiso (si hace falta) y obtiene la posición actual.
/// Nunca lanza: devuelve el motivo si no se puede.
Future<LocationResult> currentLocation() async {
  try {
    if (!await Geolocator.isLocationServiceEnabled()) {
      return const LocationResult._(null, LocationFailure.serviceDisabled);
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.deniedForever) {
      return const LocationResult._(null, LocationFailure.deniedForever);
    }
    if (permission == LocationPermission.denied) {
      return const LocationResult._(null, LocationFailure.denied);
    }

    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.high, timeLimit: Duration(seconds: 15)),
    );
    return LocationResult._(position, null);
  } catch (_) {
    // Sin señal a tiempo: probamos con la última posición conocida.
    try {
      final last = await Geolocator.getLastKnownPosition();
      if (last != null) return LocationResult._(last, null);
    } catch (_) {}
    return const LocationResult._(null, LocationFailure.unavailable);
  }
}

/// Abre los ajustes del sistema para activar la ubicación o el permiso.
Future<void> openLocationSettings(LocationFailure failure) async {
  if (failure == LocationFailure.serviceDisabled) {
    await Geolocator.openLocationSettings();
  } else {
    await Geolocator.openAppSettings();
  }
}
