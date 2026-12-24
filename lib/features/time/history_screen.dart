import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../core/ui.dart';
import '../../l10n/app_localizations.dart';
import 'time_screen.dart';

/// Historial de fichajes de un mes (GET /time/history). Quien revisa a otros
/// puede pasar [employeeId] para ver el de esa persona.
final _historyProvider = FutureProvider.autoDispose.family<Map<String, dynamic>, (String, String?)>((ref, args) {
  final (month, employee) = args;
  return ref.watch(apiProvider).get('/time/history', query: {'mes': month, 'empleado': ?employee});
});

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key, this.employeeId, this.employeeName});

  final String? employeeId;
  final String? employeeName;

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  String _month = apiMonth(DateTime.now());

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final provider = _historyProvider((_month, widget.employeeId));

    return Scaffold(
      appBar: AppBar(title: Text(widget.employeeName ?? t.history)),
      body: Column(children: [
        Padding(padding: const EdgeInsets.fromLTRB(8, 8, 8, 0), child: MonthSwitcher(month: _month, onChanged: (m) => setState(() => _month = m))),
        Expanded(
          child: AsyncBody(
            value: ref.watch(provider),
            onRefresh: () => ref.refresh(provider.future),
            builder: (data) {
              final totals = data['totals'] as Map<String, dynamic>? ?? const {};
              final days = (data['days'] as List? ?? const []).cast<Map<String, dynamic>>();
              return ListView(
                padding: const EdgeInsets.all(16),
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  Row(children: [
                    Expanded(child: StatTile(label: t.worked, value: fmtDuration(context, totals['minutes'] as int?))),
                    const SizedBox(width: 10),
                    Expanded(child: StatTile(label: t.daysWorked, value: '${totals['days'] ?? 0}')),
                  ]),
                  const SizedBox(height: 10),
                  Row(children: [
                    Expanded(child: StatTile(label: t.dailyAverage, value: fmtDuration(context, totals['average'] as int?))),
                    const SizedBox(width: 10),
                    Expanded(child: StatTile(label: t.overtime, value: fmtDuration(context, totals['overtime'] as int?))),
                  ]),
                  const SizedBox(height: 16),
                  if (days.isEmpty) EmptyState(icon: Icons.event_busy_outlined, text: t.noDaysInMonth),
                  for (final day in days) WorkDayTile(day: day),
                ],
              );
            },
          ),
        ),
      ]),
    );
  }
}
