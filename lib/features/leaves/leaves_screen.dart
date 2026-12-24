import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../core/theme.dart';
import '../../core/ui.dart';
import '../../l10n/app_localizations.dart';
import '../home/home_screen.dart';
import '../shell/shell.dart';
import 'leave_detail_screen.dart';
import 'leave_form_screen.dart';

/// Mis saldos del año (GET /leaves/summary).
final leavesSummaryProvider = FutureProvider.autoDispose<Map<String, dynamic>>((ref) {
  return ref.watch(apiProvider).get('/leaves/summary');
});

/// Ausencias (GET /leaves): pestañas según el rol, filtros y solicitudes.
class LeavesScreen extends ConsumerStatefulWidget {
  const LeavesScreen({super.key});

  @override
  ConsumerState<LeavesScreen> createState() => _LeavesScreenState();
}

class _LeavesScreenState extends ConsumerState<LeavesScreen> {
  late String _tab = ref.read(leavesTabProvider) ?? 'mis-solicitudes';
  String? _status;
  int _reload = 0;

  void _refresh() {
    setState(() => _reload++);
    ref.invalidate(leavesSummaryProvider);
    ref.invalidate(homeProvider);
  }

  Future<void> _request() async {
    final created = await Navigator.push<bool>(context, MaterialPageRoute(builder: (_) => const LeaveFormScreen()));
    if (created == true) {
      setState(() => _tab = 'mis-solicitudes');
      _refresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final api = ref.watch(apiProvider);

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _request,
        icon: const Icon(Icons.add),
        label: Text(t.requestLeave),
      ),
      body: PagedList(
        key: ValueKey('$_tab|$_status|$_reload'),
        load: (page) => api.get('/leaves', query: {'tab': _tab, 'estado': ?_status, 'page': page}),
        empty: EmptyState(icon: Icons.event_available_outlined, text: t.noLeaves),
        headerBuilder: (context, first) {
          final tabs = (first['tabs'] as List? ?? const []).cast<Map<String, dynamic>>();
          final statuses = {
            null: t.filterAll,
            'pendiente': t.statusPending,
            'aprobada': t.statusApproved,
            'rechazada': t.statusRejected,
            'cancelada': t.statusCancelled,
          };
          return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            if (_tab == 'mis-solicitudes') const _BalancesCard(),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(children: [
                    if (tabs.length > 1)
                      for (final tab in tabs)
                        Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: ChoiceChip(
                            label: Text(tab['label'] as String),
                            selected: (first['tab'] as String? ?? _tab) == tab['key'],
                            onSelected: (_) => setState(() {
                              _tab = tab['key'] as String;
                              ref.read(leavesTabProvider.notifier).state = _tab;
                            }),
                          ),
                        ),
                  ]),
                ),
              ),
              PopupMenuButton<String?>(
                tooltip: t.status,
                initialValue: _status,
                onSelected: (v) => setState(() => _status = v == '' ? null : v),
                itemBuilder: (_) => [for (final e in statuses.entries) PopupMenuItem(value: e.key ?? '', child: Text(e.value))],
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(Icons.filter_list, size: 20, color: _status == null ? Colors.black54 : JorniaColors.indigo),
                    const SizedBox(width: 4),
                    Text(statuses[_status]!, style: TextStyle(color: _status == null ? Colors.black54 : JorniaColors.indigo, fontWeight: FontWeight.w600)),
                  ]),
                ),
              ),
            ]),
            const SizedBox(height: 8),
          ]);
        },
        itemBuilder: (context, leave) => LeaveTile(leave: leave, showEmployee: _tab != 'mis-solicitudes', onChanged: _refresh),
      ),
    );
  }
}

class _BalancesCard extends ConsumerWidget {
  const _BalancesCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final summary = ref.watch(leavesSummaryProvider).valueOrNull;
    if (summary == null) return const SizedBox.shrink();
    final vacation = summary['vacation'] as Map<String, dynamic>?;
    final others = (summary['others'] as List? ?? const []).cast<Map<String, dynamic>>();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(t.balancesOf('${summary['year'] ?? ''}'), style: const TextStyle(fontWeight: FontWeight.w700)),
          if (vacation != null) ...[
            const SizedBox(height: 10),
            Row(children: [
              Expanded(child: _Balance(label: t.available, value: fmtNumber(context, vacation['available']), color: JorniaColors.emerald)),
              Expanded(child: _Balance(label: t.used, value: fmtNumber(context, vacation['used']))),
              Expanded(child: _Balance(label: t.pending, value: fmtNumber(context, vacation['pending']), color: const Color(0xFFD97706))),
              Expanded(child: _Balance(label: t.total, value: fmtNumber(context, vacation['total']))),
            ]),
            if (vacation['carried'] is Map) ...[
              const SizedBox(height: 6),
              Text(
                t.carriedOver(fmtNumber(context, (vacation['carried'] as Map)['left']), '${(vacation['carried'] as Map)['from'] ?? ''}'),
                style: const TextStyle(fontSize: 12, color: Colors.black54),
              ),
            ],
          ],
          if (others.isNotEmpty) ...[
            const Divider(height: 20),
            for (final o in others)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(children: [
                  Container(width: 10, height: 10, decoration: BoxDecoration(color: parseColor(o['color'] as String?) ?? Colors.grey, shape: BoxShape.circle)),
                  const SizedBox(width: 8),
                  Expanded(child: Text(o['name'] as String? ?? '')),
                  Text(
                    o['total'] == null
                        ? t.usedNoLimit(fmtNumber(context, o['used']), o['unit'] == 'horas' ? t.unitHours : t.unitDays)
                        : t.usedOfTotal(fmtNumber(context, o['used']), fmtNumber(context, o['total']), o['unit'] == 'horas' ? t.unitHours : t.unitDays),
                    style: const TextStyle(color: Colors.black54, fontSize: 13),
                  ),
                ]),
              ),
          ],
        ]),
      ),
    );
  }
}

class _Balance extends StatelessWidget {
  const _Balance({required this.label, required this.value, this.color});

  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) => Column(children: [
        Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: color)),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.black54)),
      ]);
}

/// Una solicitud de ausencia en un listado. Al tocarla se abre el detalle.
class LeaveTile extends StatelessWidget {
  const LeaveTile({super.key, required this.leave, required this.showEmployee, required this.onChanged});

  final Map<String, dynamic> leave;
  final bool showEmployee;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final type = leave['type'] as Map<String, dynamic>?;
    final employee = leave['employee'] as Map<String, dynamic>?;
    final color = parseColor(type?['color'] as String?) ?? JorniaColors.indigo;
    final hourly = leave['start_time'] != null;
    final when = hourly
        ? '${fmtDate(context, leave['start_date'] as String?)} · ${leave['start_time']}–${leave['end_time']}'
        : fmtDateRange(context, leave['start_date'] as String?, leave['end_date'] as String?);

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () async {
            final changed = await Navigator.push<bool>(context, MaterialPageRoute(builder: (_) => LeaveDetailScreen(id: leave['id'] as String)));
            if (changed == true) onChanged();
          },
          child: IntrinsicHeight(
            child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Container(width: 5, color: color),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Expanded(
                        child: Text(
                          showEmployee && employee != null ? '${employee['full_name']}' : (type?['name'] as String? ?? ''),
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                      StatusChip(label: leave['status_label'] as String? ?? '', status: leave['status'] as String?),
                    ]),
                    if (showEmployee && type != null) Text(type['name'] as String? ?? '', style: TextStyle(color: color, fontSize: 13)),
                    const SizedBox(height: 4),
                    Row(children: [
                      Expanded(child: Text(when, style: const TextStyle(color: Colors.black54))),
                      Text(leave['duration_label'] as String? ?? '', style: const TextStyle(fontWeight: FontWeight.w600)),
                    ]),
                  ]),
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}
