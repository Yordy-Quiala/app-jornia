import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../core/theme.dart';
import '../../core/ui.dart';
import '../../l10n/app_localizations.dart';
import '../home/home_screen.dart';
import '../time/time_screen.dart';

final _pendingDaysProvider = FutureProvider.autoDispose<Map<String, dynamic>>((ref) {
  return ref.watch(apiProvider).get('/time/pending');
});

/// Fichajes por aprobar (GET /time/pending), solo validadores.
class TimeApprovalsScreen extends ConsumerStatefulWidget {
  const TimeApprovalsScreen({super.key});

  @override
  ConsumerState<TimeApprovalsScreen> createState() => _TimeApprovalsScreenState();
}

class _TimeApprovalsScreenState extends ConsumerState<TimeApprovalsScreen> {
  final _busy = <String>{};

  Future<void> _decide(Map<String, dynamic> day, {required bool approve}) async {
    final t = AppLocalizations.of(context);
    final employeeId = day['employee']?['id'] as String?;
    if (employeeId == null) return;

    String? reason;
    if (!approve) {
      reason = await textDialog(context, title: t.rejectDay, label: t.rejectReason, confirmLabel: t.reject, required: true, minLength: 3, destructive: true);
      if (reason == null) return;
    }
    if (!mounted) return;

    final key = '$employeeId|${day['date']}';
    setState(() => _busy.add(key));
    final api = ref.read(apiProvider);
    final ok = await runAction(
      context,
      () => approve
          ? api.post('/time/pending/$employeeId/approve', {'fecha': day['date']})
          : api.post('/time/pending/$employeeId/reject', {'fecha': day['date'], 'reason': reason}),
    );
    if (!mounted) return;
    setState(() => _busy.remove(key));
    if (ok) {
      ref.invalidate(_pendingDaysProvider);
      ref.invalidate(homeProvider);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return AsyncBody(
      value: ref.watch(_pendingDaysProvider),
      onRefresh: () => ref.refresh(_pendingDaysProvider.future),
      builder: (data) {
        final days = (data['data'] as List? ?? const []).cast<Map<String, dynamic>>();
        return ListView(
          padding: const EdgeInsets.all(16),
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            if (days.isEmpty) EmptyState(icon: Icons.task_alt, text: t.nothingToApprove),
            for (final day in days)
              WorkDayTile(
                day: day,
                showEmployee: true,
                trailing: Builder(builder: (context) {
                  final busy = _busy.contains('${day['employee']?['id']}|${day['date']}');
                  return Row(children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(foregroundColor: JorniaColors.rose, minimumSize: const Size.fromHeight(44)),
                        icon: const Icon(Icons.close),
                        label: Text(t.reject),
                        onPressed: busy ? null : () => _decide(day, approve: false),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(backgroundColor: JorniaColors.emerald, minimumSize: const Size.fromHeight(44)),
                        icon: const Icon(Icons.check),
                        label: Text(t.approve),
                        onPressed: busy ? null : () => _decide(day, approve: true),
                      ),
                    ),
                  ]);
                }),
              ),
          ],
        );
      },
    );
  }
}
