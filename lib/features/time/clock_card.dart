import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api_client.dart';
import '../../core/location.dart';
import '../../core/providers.dart';
import '../../core/theme.dart';
import '../../core/ui.dart';
import '../../l10n/app_localizations.dart';
import '../home/home_screen.dart';
import 'time_screen.dart';

/// Estado del fichaje y botones de entrada, pausa, vuelta y salida.
/// La hora la pone siempre el servidor. Si la empresa exige fichar en el
/// centro de trabajo, se envía la ubicación del móvil con cada acción.
class ClockCard extends ConsumerStatefulWidget {
  const ClockCard({super.key, required this.clock, this.workplace});

  /// ClockState de la API.
  final Map<String, dynamic> clock;

  /// Centro de trabajo de la API (`location_required`, `name`, `radius_m`…).
  final Map<String, dynamic>? workplace;

  bool get locationRequired => workplace?['location_required'] == true;

  @override
  ConsumerState<ClockCard> createState() => _ClockCardState();
}

class _ClockCardState extends ConsumerState<ClockCard> {
  bool _busy = false;

  Future<void> _clock(String action) async {
    final t = AppLocalizations.of(context);
    if (action == 'clock-out' && !await confirmDialog(context, message: t.clockOutConfirm, confirmLabel: t.clockOut)) return;

    setState(() => _busy = true);
    try {
      Map<String, dynamic>? body;
      if (widget.locationRequired) {
        final location = await currentLocation();
        if (!mounted) return;
        if (!location.ok && !await _continueWithoutLocation(location.failure!)) return;
        body = location.toJson();
      }

      final response = await ref.read(apiProvider).post('/time/$action', body);
      if (mounted) showActionResult(context, response);
    } on ApiException catch (e) {
      if (mounted) showSnack(context, e.message, error: true);
    } finally {
      ref.invalidate(homeProvider);
      ref.invalidate(timeProvider);
      if (mounted) setState(() => _busy = false);
    }
  }

  /// No hay ubicación: explica el motivo y deja abrir los ajustes o fichar
  /// igualmente (el fichaje quedará marcado como fuera del centro).
  Future<bool> _continueWithoutLocation(LocationFailure failure) async {
    final t = AppLocalizations.of(context);
    final reason = switch (failure) {
      LocationFailure.serviceDisabled => t.locationServiceDisabled,
      LocationFailure.denied || LocationFailure.deniedForever => t.locationDenied,
      LocationFailure.unavailable => t.locationUnavailable,
    };
    final choice = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(t.locationTitle),
        content: Text('$reason\n\n${t.locationClockAnyway}'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(t.cancel)),
          if (failure != LocationFailure.unavailable)
            TextButton(onPressed: () => Navigator.pop(context, 'settings'), child: Text(t.locationOpenSettings)),
          FilledButton(onPressed: () => Navigator.pop(context, 'clock'), child: Text(t.locationClockAnywayButton)),
        ],
      ),
    );
    if (choice == 'settings') await openLocationSettings(failure);
    return choice == 'clock';
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final clock = widget.clock;
    final state = clock['state'] as String? ?? 'off';
    final since = fmtTime(clock['since'] as String?);

    final (label, color, icon) = switch (state) {
      'working' => (t.clockWorking(since), JorniaColors.emerald, Icons.play_circle_outline),
      'break' => (t.clockBreak(since), JorniaColors.amber, Icons.pause_circle_outline),
      'done' => (t.clockDone(since), JorniaColors.indigo, Icons.check_circle_outline),
      'stale' => (t.clockStale, JorniaColors.rose, Icons.warning_amber_outlined),
      _ => (t.clockOff, Colors.blueGrey, Icons.radio_button_unchecked),
    };

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: color.withValues(alpha: 0.12), shape: BoxShape.circle),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(width: 12),
            Expanded(child: Text(label, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600))),
            if (_busy) const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)),
          ]),
          if (widget.locationRequired && state != 'done') ...[
            const SizedBox(height: 10),
            Row(children: [
              const Icon(Icons.place_outlined, size: 16, color: Colors.blueGrey),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  (widget.workplace?['name'] as String?)?.isNotEmpty == true
                      ? t.locationRequiredAt(widget.workplace!['name'] as String)
                      : t.locationRequired,
                  style: const TextStyle(fontSize: 13, color: Colors.blueGrey),
                ),
              ),
            ]),
          ],
          if (clock['can_clock_in'] == true || clock['can_pause'] == true || clock['can_clock_out'] == true) const SizedBox(height: 16),
          if (clock['can_clock_in'] == true)
            FilledButton.icon(
              onPressed: _busy ? null : () => _clock('clock-in'),
              icon: Icon(state == 'break' ? Icons.play_arrow : Icons.login),
              label: Text(state == 'break' ? t.resume : t.clockIn),
            ),
          if (clock['can_pause'] == true || clock['can_clock_out'] == true) ...[
            if (clock['can_clock_in'] == true) const SizedBox(height: 10),
            Row(children: [
              if (clock['can_pause'] == true)
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _busy ? null : () => _clock('pause'),
                    icon: const Icon(Icons.coffee_outlined),
                    label: Text(t.pause),
                  ),
                ),
              if (clock['can_pause'] == true && clock['can_clock_out'] == true) const SizedBox(width: 10),
              if (clock['can_clock_out'] == true)
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(foregroundColor: JorniaColors.rose),
                    onPressed: _busy ? null : () => _clock('clock-out'),
                    icon: const Icon(Icons.logout),
                    label: Text(t.clockOut),
                  ),
                ),
            ]),
          ],
        ]),
      ),
    );
  }
}
