import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../core/theme.dart';
import '../../core/ui.dart';
import '../../l10n/app_localizations.dart';
import '../auth/auth_controller.dart';
import '../time/history_screen.dart';

final _teamProvider = FutureProvider.autoDispose.family<Map<String, dynamic>, (String, String)>((ref, args) {
  final (status, query) = args;
  return ref.watch(apiProvider).get('/time/team', query: {
    if (status != 'todos') 'estado': status,
    if (query.isNotEmpty) 'q': query,
  });
});

/// Equipo hoy (GET /time/team): quién ha fichado, quién no y quién está ausente.
class TeamScreen extends ConsumerStatefulWidget {
  const TeamScreen({super.key});

  @override
  ConsumerState<TeamScreen> createState() => _TeamScreenState();
}

class _TeamScreenState extends ConsumerState<TeamScreen> {
  String _status = 'todos';
  String _query = '';
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final provider = _teamProvider((_status, _query));
    final auth = ref.watch(authControllerProvider);
    final canSeeHistory = auth is LoggedIn && (auth.me.isValidator || auth.me.isAdmin || auth.me.isManager);

    return Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
        child: TextField(
          decoration: InputDecoration(hintText: t.searchPeople, prefixIcon: const Icon(Icons.search), isDense: true),
          onChanged: (v) {
            _debounce?.cancel();
            _debounce = Timer(const Duration(milliseconds: 400), () {
              if (mounted) setState(() => _query = v.trim());
            });
          },
        ),
      ),
      Expanded(
        child: AsyncBody(
          value: ref.watch(provider),
          onRefresh: () => ref.refresh(provider.future),
          builder: (data) {
            final stats = data['stats'] as Map<String, dynamic>? ?? const {};
            final employees = (data['employees'] as List? ?? const []).cast<Map<String, dynamic>>();
            final filters = {
              'todos': (t.filterEveryone, stats['total']),
              'fichado': (t.teamWorking, stats['fichado']),
              'cerrado': (t.teamDone, stats['cerrado']),
              'sin_fichar': (t.teamNotClocked, stats['sin_fichar']),
              'ausente': (t.teamAbsent, stats['ausente']),
            };
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(children: [
                    for (final entry in filters.entries)
                      Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: ChoiceChip(
                          label: Text('${entry.value.$1} · ${entry.value.$2 ?? 0}'),
                          selected: _status == entry.key,
                          onSelected: (_) => setState(() => _status = entry.key),
                        ),
                      ),
                  ]),
                ),
                const SizedBox(height: 8),
                if (employees.isEmpty) EmptyState(icon: Icons.groups_outlined, text: t.noResults),
                for (final e in employees) _TeamMemberTile(employee: e, canSeeHistory: canSeeHistory),
              ],
            );
          },
        ),
      ),
    ]);
  }
}

class _TeamMemberTile extends StatelessWidget {
  const _TeamMemberTile({required this.employee, required this.canSeeHistory});

  final Map<String, dynamic> employee;
  final bool canSeeHistory;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final today = employee['today'] as Map<String, dynamic>? ?? const {};
    final state = today['state'] as String?;
    final leave = today['leave'];

    final (label, color) = switch (state) {
      'fichado' => (t.teamWorking, JorniaColors.emerald),
      'cerrado' => (t.teamDone, JorniaColors.indigo),
      'ausente' => (t.teamAbsent, const Color(0xFFD97706)),
      _ => (t.teamNotClocked, Colors.blueGrey),
    };

    final times = [
      if (today['first_in'] != null) fmtTime(today['first_in'] as String?),
      if (today['last_out'] != null) fmtTime(today['last_out'] as String?),
    ].join(' – ');

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Card(
        child: ListTile(
          leading: CircleAvatar(
            backgroundColor: color.withValues(alpha: 0.12),
            child: Text('${employee['initials'] ?? ''}', style: TextStyle(color: color, fontWeight: FontWeight.w700)),
          ),
          title: Text('${employee['full_name'] ?? ''}', style: const TextStyle(fontWeight: FontWeight.w600)),
          subtitle: Text([
            employee['job_title'] ?? employee['department'],
            if (times.isNotEmpty) times,
            if (leave is Map && leave['type'] != null) '${leave['type'] is Map ? leave['type']['name'] : leave['type']}',
          ].whereType<String>().join(' · ')),
          trailing: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.end, children: [
            StatusChip(label: label, color: color),
            if ((today['worked_minutes'] as int? ?? 0) > 0)
              Padding(padding: const EdgeInsets.only(top: 4), child: Text(fmtDuration(context, today['worked_minutes'] as int?), style: const TextStyle(fontSize: 12))),
          ]),
          onTap: canSeeHistory
              ? () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => HistoryScreen(employeeId: employee['id'] as String?, employeeName: employee['full_name'] as String?)),
                  )
              : null,
        ),
      ),
    );
  }
}
