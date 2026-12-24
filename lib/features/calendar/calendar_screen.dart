import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../core/providers.dart';
import '../../core/theme.dart';
import '../../core/ui.dart';
import '../../l10n/app_localizations.dart';
import '../auth/auth_controller.dart';
import '../leaves/leave_detail_screen.dart';

final _calendarProvider = FutureProvider.autoDispose.family<Map<String, dynamic>, String>((ref, month) {
  return ref.watch(apiProvider).get('/calendar', query: {'mes': month});
});

final _teamCalendarProvider = FutureProvider.autoDispose.family<Map<String, dynamic>, String>((ref, month) {
  return ref.watch(apiProvider).get('/calendar/team', query: {'mes': month, 'con_ausencias': 1});
});

/// Calendario del mes (GET /calendar) y, para responsables, RRHH y
/// validadores, el del equipo (GET /calendar/team).
class CalendarScreen extends ConsumerStatefulWidget {
  const CalendarScreen({super.key});

  @override
  ConsumerState<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends ConsumerState<CalendarScreen> {
  String _month = apiMonth(DateTime.now());
  bool _team = false;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final auth = ref.watch(authControllerProvider);
    final seesTeam = auth is LoggedIn && auth.me.seesTeam;

    return Column(children: [
      if (seesTeam)
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: SizedBox(
            width: double.infinity,
            child: SegmentedButton<bool>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(value: false, label: Text(t.calendarCompany), icon: const Icon(Icons.calendar_month_outlined)),
                ButtonSegment(value: true, label: Text(t.calendarTeam), icon: const Icon(Icons.groups_outlined)),
              ],
              selected: {_team},
              onSelectionChanged: (s) => setState(() => _team = s.first),
            ),
          ),
        ),
      Padding(padding: const EdgeInsets.fromLTRB(8, 8, 8, 0), child: MonthSwitcher(month: _month, onChanged: (m) => setState(() => _month = m))),
      Expanded(child: _team && seesTeam ? _TeamView(month: _month) : _MonthView(month: _month)),
    ]);
  }
}

class _MonthView extends ConsumerWidget {
  const _MonthView({required this.month});

  final String month;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final provider = _calendarProvider(month);
    final locale = Localizations.localeOf(context).toLanguageTag();

    return AsyncBody(
      value: ref.watch(provider),
      onRefresh: () => ref.refresh(provider.future),
      builder: (data) {
        final days = (data['days'] as List? ?? const []).cast<Map<String, dynamic>>();
        final inMonth = days.where((d) => d['in_month'] == true);
        final holidays = [for (final d in inMonth) ...(d['holidays'] as List? ?? const []).cast<Map<String, dynamic>>()];
        final leaves = <String, Map<String, dynamic>>{};
        for (final d in inMonth) {
          for (final l in (d['leaves'] as List? ?? const []).cast<Map<String, dynamic>>()) {
            leaves.putIfAbsent('${l['employee']?['full_name']}|${l['start_date']}|${l['end_date']}', () => l);
          }
        }
        // Lunes a domingo: los siete primeros días de la cuadrícula.
        final weekdays = days.take(7).map((d) => DateFormat.E(locale).format(DateTime.parse(d['date'] as String))).toList();

        return ListView(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Column(children: [
                  Row(children: [
                    for (final w in weekdays)
                      Expanded(child: Center(child: Text(w, style: const TextStyle(fontSize: 12, color: Colors.black54, fontWeight: FontWeight.w600)))),
                  ]),
                  const SizedBox(height: 4),
                  GridView.count(
                    crossAxisCount: 7,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    childAspectRatio: 0.8,
                    children: [for (final d in days) _DayCell(day: d)],
                  ),
                ]),
              ),
            ),
            if (holidays.isNotEmpty) ...[
              SectionTitle(t.holidays),
              for (final h in holidays)
                ListTile(
                  dense: true,
                  leading: const Icon(Icons.celebration_outlined, color: JorniaColors.rose),
                  title: Text(h['name'] as String? ?? ''),
                  subtitle: Text(fmtDate(context, h['date'] as String?)),
                ),
            ],
            SectionTitle(t.absencesThisMonth),
            if (leaves.isEmpty) EmptyState(icon: Icons.beach_access_outlined, text: t.noAbsencesThisMonth),
            for (final l in leaves.values) _CalendarLeaveTile(leave: l),
          ],
        );
      },
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({required this.day});

  final Map<String, dynamic> day;

  @override
  Widget build(BuildContext context) {
    final inMonth = day['in_month'] == true;
    final isToday = day['is_today'] == true;
    final holidays = (day['holidays'] as List? ?? const []);
    final leaves = (day['leaves'] as List? ?? const []).cast<Map<String, dynamic>>();
    final date = DateTime.parse(day['date'] as String);
    final weekend = day['is_weekend'] == true;

    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: holidays.isEmpty && leaves.isEmpty ? null : () => _showDay(context, day),
      child: Opacity(
        opacity: inMonth ? 1 : 0.35,
        child: Container(
          margin: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            color: holidays.isNotEmpty ? JorniaColors.rose.withValues(alpha: 0.08) : (weekend ? const Color(0xFFF1F5F9) : null),
            borderRadius: BorderRadius.circular(10),
            border: isToday ? Border.all(color: JorniaColors.indigo, width: 2) : null,
          ),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Text(
              '${date.day}',
              style: TextStyle(
                fontWeight: isToday ? FontWeight.w800 : FontWeight.w500,
                color: holidays.isNotEmpty ? JorniaColors.rose : (isToday ? JorniaColors.indigo : null),
              ),
            ),
            const SizedBox(height: 3),
            Wrap(spacing: 2, runSpacing: 2, alignment: WrapAlignment.center, children: [
              for (final l in leaves.take(3))
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: l['masked'] == true ? Colors.blueGrey : (parseColor(l['color'] as String?) ?? JorniaColors.indigo),
                    shape: BoxShape.circle,
                  ),
                ),
            ]),
          ]),
        ),
      ),
    );
  }

  static void _showDay(BuildContext context, Map<String, dynamic> day) {
    final t = AppLocalizations.of(context);
    final holidays = (day['holidays'] as List? ?? const []).cast<Map<String, dynamic>>();
    final leaves = (day['leaves'] as List? ?? const []).cast<Map<String, dynamic>>();
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: ListView(shrinkWrap: true, padding: const EdgeInsets.fromLTRB(16, 0, 16, 16), children: [
          Text(fmtDate(context, day['date'] as String?), style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          for (final h in holidays)
            ListTile(leading: const Icon(Icons.celebration_outlined, color: JorniaColors.rose), title: Text(h['name'] as String? ?? ''), subtitle: Text(t.holiday)),
          for (final l in leaves) _CalendarLeaveTile(leave: l),
        ]),
      ),
    );
  }
}

class _CalendarLeaveTile extends ConsumerWidget {
  const _CalendarLeaveTile({required this.leave});

  final Map<String, dynamic> leave;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final masked = leave['masked'] == true;
    final color = masked ? Colors.blueGrey : (parseColor(leave['color'] as String?) ?? JorniaColors.indigo);
    final id = leave['id'] as String?;

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 4),
      leading: CircleAvatar(radius: 6, backgroundColor: color),
      title: Text('${leave['employee']?['full_name'] ?? ''}'),
      subtitle: Text('${masked ? t.absent : (leave['type'] ?? '')} · ${fmtDateRange(context, leave['start_date'] as String?, leave['end_date'] as String?)}'),
      trailing: leave['status'] == 'pendiente' ? StatusChip(label: t.statusPending, status: 'pendiente') : null,
      onTap: masked || id == null ? null : () => Navigator.push(context, MaterialPageRoute(builder: (_) => LeaveDetailScreen(id: id))),
    );
  }
}

class _TeamView extends ConsumerWidget {
  const _TeamView({required this.month});

  final String month;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final provider = _teamCalendarProvider(month);

    return AsyncBody(
      value: ref.watch(provider),
      onRefresh: () => ref.refresh(provider.future),
      builder: (data) {
        final rows = (data['rows'] as List? ?? const []).cast<Map<String, dynamic>>().where((r) => (r['cells'] as List? ?? const []).isNotEmpty).toList();
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            if (data['scope'] != null) Padding(padding: const EdgeInsets.only(bottom: 8), child: Text('${data['scope']}', style: const TextStyle(color: Colors.black54))),
            if (rows.isEmpty) EmptyState(icon: Icons.beach_access_outlined, text: t.noAbsencesThisMonth),
            for (final row in rows) _TeamRow(row: row),
          ],
        );
      },
    );
  }
}

class _TeamRow extends StatelessWidget {
  const _TeamRow({required this.row});

  final Map<String, dynamic> row;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final employee = row['employee'] as Map<String, dynamic>? ?? const {};
    final cells = (row['cells'] as List? ?? const []).cast<Map<String, dynamic>>();
    final days = row['days'] as num? ?? 0;
    final hours = row['hours'] as num? ?? 0;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              CircleAvatar(radius: 16, backgroundColor: JorniaColors.indigo.withValues(alpha: 0.12), child: Text('${employee['initials'] ?? ''}', style: const TextStyle(fontSize: 12, color: JorniaColors.indigo))),
              const SizedBox(width: 10),
              Expanded(child: Text('${employee['full_name'] ?? ''}', style: const TextStyle(fontWeight: FontWeight.w600))),
              Text(
                [if (days > 0) t.daysCount(fmtNumber(context, days)), if (hours > 0) t.hoursCount(fmtNumber(context, hours))].join(' · '),
                style: const TextStyle(color: Colors.black54, fontSize: 13),
              ),
            ]),
            const SizedBox(height: 8),
            Wrap(spacing: 4, runSpacing: 4, children: [
              for (final c in cells)
                Tooltip(
                  message: '${c['type'] ?? ''} · ${c['status'] ?? ''}',
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                    decoration: BoxDecoration(
                      color: (parseColor(c['color'] as String?) ?? JorniaColors.indigo).withValues(alpha: c['status'] == 'pendiente' ? 0.12 : 0.22),
                      borderRadius: BorderRadius.circular(6),
                      border: c['status'] == 'pendiente' ? Border.all(color: parseColor(c['color'] as String?) ?? JorniaColors.indigo) : null,
                    ),
                    child: Text(
                      '${DateTime.parse(c['date'] as String).day}${c['kind'] == 'half' ? '½' : (c['kind'] == 'hours' ? 'h' : '')}',
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
            ]),
          ]),
        ),
      ),
    );
  }
}
