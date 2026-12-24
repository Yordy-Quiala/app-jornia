import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../core/theme.dart';
import '../../core/ui.dart';
import '../../l10n/app_localizations.dart';
import 'clock_card.dart';
import 'day_form_screen.dart';
import 'history_screen.dart';

/// Mi fichaje (GET /time).
final timeProvider = FutureProvider.autoDispose<Map<String, dynamic>>((ref) {
  return ref.watch(apiProvider).get('/time');
});

class TimeScreen extends ConsumerWidget {
  const TimeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    return AsyncBody(
      value: ref.watch(timeProvider),
      onRefresh: () => ref.refresh(timeProvider.future),
      builder: (data) {
        final today = (data['today'] as List? ?? const []).cast<Map<String, dynamic>>();
        final recent = (data['recent_days'] as List? ?? const []).cast<Map<String, dynamic>>();
        final week = data['week'] as Map<String, dynamic>? ?? const {};
        final month = data['month'] as Map<String, dynamic>?;

        return ListView(
          padding: const EdgeInsets.all(16),
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            ClockCard(clock: data['clock'] as Map<String, dynamic>, workplace: data['workplace'] as Map<String, dynamic>?),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(child: StatTile(label: t.thisWeek, value: fmtDuration(context, week['worked_minutes'] as int?))),
              const SizedBox(width: 12),
              Expanded(
                child: month != null
                    ? StatTile(label: t.thisMonth, value: fmtDuration(context, month['worked_minutes'] as int?))
                    : StatTile(label: t.overtime, value: fmtDuration(context, week['overtime_minutes'] as int?)),
              ),
            ]),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.history),
                  label: Text(t.history),
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HistoryScreen())),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.edit_calendar_outlined),
                  label: Text(t.registerDay),
                  onPressed: () async {
                    final saved = await Navigator.push<bool>(
                      context,
                      MaterialPageRoute(builder: (_) => DayFormScreen(template: (data['day_template'] as List?)?.cast<Map<String, dynamic>>())),
                    );
                    if (saved == true) ref.invalidate(timeProvider);
                  },
                ),
              ),
            ]),
            SectionTitle(t.todayEntries),
            if (today.isEmpty)
              EmptyState(icon: Icons.schedule_outlined, text: t.noEntriesToday)
            else
              Card(
                child: Column(children: [
                  for (final entry in today)
                    ListTile(
                      leading: Icon(entry['source'] == 'mobile' ? Icons.smartphone : Icons.computer, color: JorniaColors.indigo),
                      title: Text('${fmtTime(entry['clock_in'] as String?)} – ${entry['clock_out'] == null ? t.now : fmtTime(entry['clock_out'] as String?)}'),
                      subtitle: (entry['break_minutes'] as int? ?? 0) > 0 ? Text(t.breakOf(fmtDuration(context, entry['break_minutes'] as int?))) : null,
                      trailing: Text(fmtDuration(context, entry['worked_minutes'] as int?), style: const TextStyle(fontWeight: FontWeight.w600)),
                    ),
                ]),
              ),
            SectionTitle(t.recentDays),
            if (recent.isEmpty) EmptyState(icon: Icons.event_busy_outlined, text: t.noRecentDays),
            for (final day in recent) WorkDayTile(day: day),
          ],
        );
      },
    );
  }
}

/// Un día de fichaje: horario, horas trabajadas y estado. Al tocarlo se ven los tramos.
class WorkDayTile extends StatelessWidget {
  const WorkDayTile({super.key, required this.day, this.showEmployee = false, this.trailing});

  final Map<String, dynamic> day;
  final bool showEmployee;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final employee = day['employee'] as Map<String, dynamic>?;
    final open = day['open'] == true;
    final range = '${fmtTime(day['first_in'] as String?)} – ${open ? t.now : fmtTime(day['last_out'] as String?)}';

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Card(
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => showWorkDaySheet(context, day),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(
                  child: Text(
                    showEmployee && employee != null ? '${employee['full_name']} · ${fmtDayShort(context, day['date'] as String?)}' : fmtDayShort(context, day['date'] as String?),
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                Text(fmtDuration(context, day['worked_minutes'] as int?), style: const TextStyle(fontWeight: FontWeight.w700)),
              ]),
              const SizedBox(height: 6),
              Row(children: [
                Expanded(child: Text(range, style: const TextStyle(color: Colors.black54))),
                if (day['pending_approval'] == true)
                  StatusChip(label: t.pendingApproval, status: 'pendiente')
                else if (day['status_label'] != null)
                  StatusChip(label: day['status_label'] as String, status: day['status'] as String?),
              ]),
              if (day['corrected'] == true) ...[
                const SizedBox(height: 4),
                Text(t.corrected, style: const TextStyle(fontSize: 12, color: Colors.black45)),
              ],
              if (trailing != null) ...[const SizedBox(height: 10), trailing!],
            ]),
          ),
        ),
      ),
    );
  }
}

void showWorkDaySheet(BuildContext context, Map<String, dynamic> day) {
  final t = AppLocalizations.of(context);
  final segments = (day['segments'] as List? ?? const []).cast<Map<String, dynamic>>();
  final entries = (day['entries'] as List? ?? const []).cast<Map<String, dynamic>>();
  final notes = entries.map((e) => e['note']).whereType<String>().where((n) => n.isNotEmpty).toList();

  showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (context) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(fmtDate(context, day['date'] as String?), style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
          if (day['employee'] is Map) Text('${(day['employee'] as Map)['full_name']}', style: const TextStyle(color: Colors.black54)),
          const SizedBox(height: 12),
          InfoRow(t.worked, fmtDuration(context, day['worked_minutes'] as int?)),
          InfoRow(t.breaks, fmtDuration(context, day['break_minutes'] as int?)),
          if ((day['overtime_minutes'] as int? ?? 0) > 0) InfoRow(t.overtime, fmtDuration(context, day['overtime_minutes'] as int?)),
          InfoRow(t.status, day['pending_approval'] == true ? t.pendingApproval : day['status_label'] as String?),
          if (segments.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(t.segments, style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            for (final s in segments)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(children: [
                  Icon(s['type'] == 'descanso' ? Icons.coffee_outlined : Icons.work_outline, size: 18, color: s['type'] == 'descanso' ? JorniaColors.amber : JorniaColors.indigo),
                  const SizedBox(width: 8),
                  Expanded(child: Text('${fmtTime(s['from'] as String?)} – ${s['to'] == null ? t.now : fmtTime(s['to'] as String?)}')),
                  Text(fmtDuration(context, s['minutes'] as int?), style: const TextStyle(color: Colors.black54)),
                ]),
              ),
          ],
          if (notes.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(t.notes, style: const TextStyle(fontWeight: FontWeight.w700)),
            for (final n in notes) Text(n),
          ],
        ]),
      ),
    ),
  );
}
