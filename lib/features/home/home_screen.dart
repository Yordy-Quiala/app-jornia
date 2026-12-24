import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../core/theme.dart';
import '../../core/ui.dart';
import '../../l10n/app_localizations.dart';
import '../auth/auth_controller.dart';
import '../leaves/leave_form_screen.dart';
import '../leaves/leaves_screen.dart';
import '../shell/shell.dart';
import '../time/clock_card.dart';
import '../time/day_form_screen.dart';

/// Inicio de la app (GET /home): estado del fichaje, horas y lo pendiente.
final homeProvider = FutureProvider.autoDispose<Map<String, dynamic>>((ref) {
  return ref.watch(apiProvider).get('/home');
});

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final home = ref.watch(homeProvider);
    return AsyncBody(
      value: home,
      onRefresh: () => ref.refresh(homeProvider.future),
      builder: (data) => _HomeContent(data: data),
    );
  }
}

class _HomeContent extends ConsumerWidget {
  const _HomeContent({required this.data});

  final Map<String, dynamic> data;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final auth = ref.watch(authControllerProvider);
    final me = auth is LoggedIn ? auth.me : null;
    final mine = data['me'] as Map<String, dynamic>?;
    final pending = (data['pending'] as Map<String, dynamic>? ?? {});
    final upcoming = (mine?['upcoming_leaves'] as List? ?? const []).cast<Map<String, dynamic>>();
    final vacation = mine?['vacation'] as Map<String, dynamic>?;
    final name = (me?.name ?? '').split(' ').first;

    final pendingLeaves = pending['leaves'] as int? ?? 0;
    final pendingDays = pending['time_days'] as int? ?? 0;
    final pendingMaterial = pending['material'] as int? ?? 0;

    return ListView(
      padding: const EdgeInsets.all(16),
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        Text(t.hello(name), style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
        Text(fmtDate(context, data['date'] as String?), style: const TextStyle(color: Colors.black54)),
        const SizedBox(height: 16),
        if (mine == null)
          Card(child: Padding(padding: const EdgeInsets.all(16), child: Text(t.noEmployeeRecord)))
        else ...[
          ClockCard(clock: mine['clock'] as Map<String, dynamic>, workplace: mine['workplace'] as Map<String, dynamic>?),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: StatTile(label: t.today, value: fmtDuration(context, mine['today_minutes'] as int?))),
            const SizedBox(width: 12),
            Expanded(child: StatTile(label: t.thisWeek, value: fmtDuration(context, mine['week_minutes'] as int?))),
          ]),
          if (vacation != null) ...[
            const SizedBox(height: 12),
            _VacationCard(vacation: vacation),
          ],
        ],
        if (pendingLeaves + pendingDays + pendingMaterial > 0) ...[
          SectionTitle(t.pendingTitle),
          if (pendingLeaves > 0)
            _PendingTile(icon: Icons.event_note_outlined, label: t.pendingLeaves, count: pendingLeaves, onTap: () => openSection(ref, Section.leaves, leavesTab: 'pendientes')),
          if (pendingDays > 0)
            _PendingTile(icon: Icons.fact_check_outlined, label: t.pendingTimeDays, count: pendingDays, onTap: () => openSection(ref, Section.timeApprovals)),
          if (pendingMaterial > 0)
            _PendingTile(icon: Icons.assignment_outlined, label: t.pendingMaterial, count: pendingMaterial, onTap: () => openSection(ref, Section.materialInbox)),
        ],
        SectionTitle(t.quickActions),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 2.4,
          children: [
            _QuickAction(
              icon: Icons.add_circle_outline,
              label: t.requestLeave,
              onTap: () async {
                final created = await Navigator.push<bool>(context, MaterialPageRoute(builder: (_) => const LeaveFormScreen()));
                if (created == true) ref.invalidate(homeProvider);
              },
            ),
            if (me?.canClock ?? false)
              _QuickAction(
                icon: Icons.edit_calendar_outlined,
                label: t.registerDay,
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const DayFormScreen())),
              ),
            _QuickAction(icon: Icons.calendar_month_outlined, label: t.navCalendar, onTap: () => openSection(ref, Section.calendar)),
            _QuickAction(icon: Icons.description_outlined, label: t.navDocuments, onTap: () => openSection(ref, Section.documents)),
          ],
        ),
        if (upcoming.isNotEmpty) ...[
          SectionTitle(t.upcomingLeaves, trailing: TextButton(onPressed: () => openSection(ref, Section.leaves), child: Text(t.seeAll))),
          for (final leave in upcoming) LeaveTile(leave: leave, showEmployee: false, onChanged: () => ref.invalidate(homeProvider)),
        ],
      ],
    );
  }
}

class _VacationCard extends StatelessWidget {
  const _VacationCard({required this.vacation});

  final Map<String, dynamic> vacation;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final total = (vacation['total'] as num?) ?? 0;
    final used = (vacation['used'] as num?) ?? 0;
    final pending = (vacation['pending'] as num?) ?? 0;
    final color = parseColor(vacation['color'] as String?) ?? JorniaColors.indigo;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: Text(t.vacation, style: const TextStyle(color: Colors.black54, fontSize: 13))),
            Text(t.vacationAvailable(fmtNumber(context, vacation['available'])), style: const TextStyle(fontWeight: FontWeight.w700)),
          ]),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: total > 0 ? ((used + pending) / total).clamp(0, 1).toDouble() : 0,
              minHeight: 8,
              color: color,
              backgroundColor: color.withValues(alpha: 0.15),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            t.vacationUsedOf(fmtNumber(context, used), fmtNumber(context, total), fmtNumber(context, pending)),
            style: const TextStyle(color: Colors.black54, fontSize: 12),
          ),
        ]),
      ),
    );
  }
}

class _PendingTile extends StatelessWidget {
  const _PendingTile({required this.icon, required this.label, required this.count, required this.onTap});

  final IconData icon;
  final String label;
  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Card(
          child: ListTile(
            onTap: onTap,
            leading: Icon(icon, color: JorniaColors.indigo),
            title: Text(label),
            trailing: Row(mainAxisSize: MainAxisSize.min, children: [
              CircleAvatar(radius: 14, backgroundColor: JorniaColors.amber, child: Text('$count', style: const TextStyle(fontSize: 13, color: JorniaColors.slate))),
              const Icon(Icons.chevron_right),
            ]),
          ),
        ),
      );
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(children: [
              Icon(icon, color: JorniaColors.indigo),
              const SizedBox(width: 10),
              Expanded(child: Text(label, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600))),
            ]),
          ),
        ),
      );
}
