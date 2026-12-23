import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/api_client.dart';
import '../../core/providers.dart';
import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';
import '../auth/auth_controller.dart';

/// Inicio de la app (GET /home): estado del fichaje, horas y lo pendiente.
final homeProvider = FutureProvider.autoDispose<Map<String, dynamic>>((ref) {
  return ref.watch(apiClientProvider).get('/home');
});

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  bool _busy = false;

  /// Fichar: entrada / pausa / salida. El servidor pone la hora y el mensaje.
  Future<void> _clock(String action, {bool confirm = false}) async {
    final t = AppLocalizations.of(context);
    if (confirm) {
      final ok = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          content: Text(t.clockOutConfirm),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: Text(t.cancel)),
            FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(t.clockOut)),
          ],
        ),
      );
      if (ok != true) return;
    }

    setState(() => _busy = true);
    try {
      final response = await ref.read(apiClientProvider).post('/time/$action');
      _snack([response['message'], response['warning']].whereType<String>().join('\n'));
    } on ApiException catch (e) {
      _snack(e.message, error: true);
    } finally {
      ref.invalidate(homeProvider);
      if (mounted) setState(() => _busy = false);
    }
  }

  void _snack(String text, {bool error = false}) {
    if (!mounted || text.isEmpty) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(text),
      backgroundColor: error ? JorniaColors.rose : null,
    ));
  }

  Future<void> _logout() async {
    final t = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(t.logoutConfirm),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(t.cancel)),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(t.logout)),
        ],
      ),
    );
    if (ok == true) await ref.read(authControllerProvider.notifier).logout();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final auth = ref.watch(authControllerProvider);
    final me = auth is LoggedIn ? auth.me : null;
    final home = ref.watch(homeProvider);

    return Scaffold(
      appBar: AppBar(
        title: Row(children: [
          Image.asset('assets/img/jornia-simbolo-512.png', width: 28, height: 28),
          const SizedBox(width: 10),
          Expanded(child: Text(me?.companyName ?? t.appName, overflow: TextOverflow.ellipsis)),
        ]),
        actions: [IconButton(tooltip: t.logout, icon: const Icon(Icons.logout), onPressed: _logout)],
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(homeProvider.future),
        child: home.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => ListView(padding: const EdgeInsets.all(24), children: [
            Text('$error', textAlign: TextAlign.center),
            const SizedBox(height: 12),
            OutlinedButton(onPressed: () => ref.invalidate(homeProvider), child: Text(t.retry)),
          ]),
          data: (data) => _content(context, data, me?.name ?? ''),
        ),
      ),
    );
  }

  Widget _content(BuildContext context, Map<String, dynamic> data, String name) {
    final t = AppLocalizations.of(context);
    final mine = data['me'] as Map<String, dynamic>?;
    final pending = (data['pending'] as Map<String, dynamic>? ?? {});

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(t.hello(name.split(' ').first), style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: 16),
        if (mine == null)
          Card(child: Padding(padding: const EdgeInsets.all(16), child: Text(t.noEmployeeRecord)))
        else ...[
          _clockCard(context, mine),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: _stat(context, t.today, _duration(context, mine['today_minutes'] as int? ?? 0))),
            const SizedBox(width: 12),
            Expanded(child: _stat(context, t.thisWeek, _duration(context, mine['week_minutes'] as int? ?? 0))),
          ]),
          if (mine['vacation'] is Map) ...[
            const SizedBox(height: 12),
            _stat(context, t.vacation, t.vacationAvailable(_number((mine['vacation'] as Map)['available']))),
          ],
        ],
        if ((pending.values.whereType<int>().fold<int>(0, (a, b) => a + b)) > 0) ...[
          const SizedBox(height: 20),
          Text(t.pendingTitle, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          if ((pending['leaves'] ?? 0) > 0) _pendingTile(Icons.event_available_outlined, t.pendingLeaves, pending['leaves'] as int),
          if ((pending['time_days'] ?? 0) > 0) _pendingTile(Icons.schedule_outlined, t.pendingTimeDays, pending['time_days'] as int),
          if ((pending['material'] ?? 0) > 0) _pendingTile(Icons.inventory_2_outlined, t.pendingMaterial, pending['material'] as int),
        ],
      ],
    );
  }

  Widget _clockCard(BuildContext context, Map<String, dynamic> mine) {
    final t = AppLocalizations.of(context);
    final clock = mine['clock'] as Map<String, dynamic>;
    final state = clock['state'] as String;
    final since = _time(clock['since'] as String?);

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
            Icon(icon, color: color, size: 30),
            const SizedBox(width: 12),
            Expanded(child: Text(label, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600))),
          ]),
          const SizedBox(height: 16),
          if (clock['can_clock_in'] == true)
            FilledButton.icon(
              onPressed: _busy ? null : () => _clock('clock-in'),
              icon: const Icon(Icons.login),
              label: Text(state == 'break' ? t.resume : t.clockIn),
            ),
          if (clock['can_pause'] == true) ...[
            const SizedBox(height: 10),
            OutlinedButton.icon(onPressed: _busy ? null : () => _clock('pause'), icon: const Icon(Icons.coffee_outlined), label: Text(t.pause)),
          ],
          if (clock['can_clock_out'] == true) ...[
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: _busy ? null : () => _clock('clock-out', confirm: true),
              icon: const Icon(Icons.logout),
              label: Text(t.clockOut),
            ),
          ],
        ]),
      ),
    );
  }

  Widget _stat(BuildContext context, String label, String value) => Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label, style: const TextStyle(color: Colors.black54, fontSize: 13)),
            const SizedBox(height: 4),
            Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          ]),
        ),
      );

  Widget _pendingTile(IconData icon, String label, int count) => Card(
        child: ListTile(
          leading: Icon(icon, color: JorniaColors.indigo),
          title: Text(label),
          trailing: CircleAvatar(radius: 14, backgroundColor: JorniaColors.amber, child: Text('$count', style: const TextStyle(fontSize: 13, color: JorniaColors.slate))),
        ),
      );

  String _time(String? iso) => iso == null ? '' : DateFormat.Hm().format(DateTime.parse(iso).toLocal());

  String _duration(BuildContext context, int minutes) => AppLocalizations.of(context).hoursMinutes(minutes ~/ 60, minutes % 60);

  String _number(Object? value) {
    final n = value is num ? value : num.tryParse('$value') ?? 0;
    return n == n.roundToDouble() ? '${n.toInt()}' : n.toStringAsFixed(1);
  }
}
