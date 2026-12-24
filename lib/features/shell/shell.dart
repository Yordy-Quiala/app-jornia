import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import '../../core/ui.dart';
import '../../l10n/app_localizations.dart';
import '../approvals/material_inbox_screen.dart';
import '../approvals/time_approvals_screen.dart';
import '../auth/auth_controller.dart';
import '../auth/me.dart';
import '../calendar/calendar_screen.dart';
import '../documents/documents_screen.dart';
import '../employees/employees_screen.dart';
import '../home/home_screen.dart';
import '../leaves/leaves_screen.dart';
import '../material/material_screen.dart';
import '../profile/profile_screen.dart';
import '../team/team_screen.dart';
import '../time/time_screen.dart';

/// Secciones del menú: las mismas que el menú de la web para cada rol.
enum Section { home, time, leaves, calendar, documents, material, team, timeApprovals, materialInbox, employees, profile }

/// Sección abierta.
/// Al cerrar sesión (o entrar con otra cuenta) se vuelve al inicio.
final sectionProvider = StateProvider<Section>((ref) {
  ref.watch(authControllerProvider.select((s) => s is LoggedIn));
  return Section.home;
});

/// Pestaña con la que se abre Ausencias (por ejemplo «pendientes» desde el inicio).
final leavesTabProvider = StateProvider<String?>((ref) => null);

extension SectionInfo on Section {
  String label(AppLocalizations t) => switch (this) {
        Section.home => t.navHome,
        Section.time => t.navTime,
        Section.leaves => t.navLeaves,
        Section.calendar => t.navCalendar,
        Section.documents => t.navDocuments,
        Section.material => t.navMaterial,
        Section.team => t.navTeam,
        Section.timeApprovals => t.navTimeApprovals,
        Section.materialInbox => t.navMaterialInbox,
        Section.employees => t.navEmployees,
        Section.profile => t.navProfile,
      };

  IconData get icon => switch (this) {
        Section.home => Icons.space_dashboard_outlined,
        Section.time => Icons.schedule_outlined,
        Section.leaves => Icons.event_available_outlined,
        Section.calendar => Icons.calendar_month_outlined,
        Section.documents => Icons.description_outlined,
        Section.material => Icons.inventory_2_outlined,
        Section.team => Icons.groups_outlined,
        Section.timeApprovals => Icons.fact_check_outlined,
        Section.materialInbox => Icons.assignment_outlined,
        Section.employees => Icons.badge_outlined,
        Section.profile => Icons.person_outline,
      };

  /// Si el usuario puede ver la sección (permisos de GET /me).
  bool visibleFor(Me me) => switch (this) {
        Section.time => me.canClock,
        Section.material => me.hasInventory,
        Section.team => me.seesTeam,
        Section.timeApprovals => me.isValidator,
        Section.materialInbox => me.managesInventory,
        Section.employees => me.isManager || me.isValidator,
        _ => true,
      };
}

/// Abre una sección desde cualquier pantalla.
void openSection(WidgetRef ref, Section section, {String? leavesTab}) {
  if (section == Section.leaves) ref.read(leavesTabProvider.notifier).state = leavesTab;
  ref.read(sectionProvider.notifier).state = section;
}

class MainShell extends ConsumerWidget {
  const MainShell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final auth = ref.watch(authControllerProvider);
    if (auth is! LoggedIn) return const SizedBox.shrink();
    final me = auth.me;

    var section = ref.watch(sectionProvider);
    // Si cambian los permisos (otro rol), no se queda en una sección prohibida.
    if (!section.visibleFor(me)) section = Section.home;

    final Widget body = switch (section) {
      Section.home => const HomeScreen(),
      Section.time => const TimeScreen(),
      Section.leaves => const LeavesScreen(),
      Section.calendar => const CalendarScreen(),
      Section.documents => const DocumentsScreen(),
      Section.material => const MaterialScreen(),
      Section.team => const TeamScreen(),
      Section.timeApprovals => const TimeApprovalsScreen(),
      Section.materialInbox => const MaterialInboxScreen(),
      Section.employees => const EmployeesScreen(),
      Section.profile => const ProfileScreen(),
    };

    return PopScope(
      // El botón atrás vuelve al inicio antes de salir de la app.
      canPop: section == Section.home,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) openSection(ref, Section.home);
      },
      child: Scaffold(
        appBar: AppBar(
          title: section == Section.home
              ? Row(children: [
                  Image.asset('assets/img/jornia-simbolo-512.png', width: 28, height: 28),
                  const SizedBox(width: 10),
                  Expanded(child: Text(me.companyName, overflow: TextOverflow.ellipsis)),
                ])
              : Text(section.label(t)),
        ),
        drawer: AppDrawer(me: me, current: section),
        body: KeyedSubtree(key: ValueKey(section), child: body),
      ),
    );
  }
}

class AppDrawer extends ConsumerWidget {
  const AppDrawer({super.key, required this.me, required this.current});

  final Me me;
  final Section current;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final pending = (ref.watch(homeProvider).valueOrNull?['pending'] as Map<String, dynamic>?) ?? const {};

    Widget item(Section section, {int badge = 0}) {
      if (!section.visibleFor(me)) return const SizedBox.shrink();
      final selected = section == current;
      return ListTile(
        leading: Icon(section.icon, color: selected ? JorniaColors.indigo : null),
        title: Text(section.label(t), style: TextStyle(fontWeight: selected ? FontWeight.w700 : FontWeight.w500)),
        selected: selected,
        selectedColor: JorniaColors.indigo,
        selectedTileColor: JorniaColors.indigo.withValues(alpha: 0.08),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        trailing: badge > 0
            ? CircleAvatar(radius: 12, backgroundColor: JorniaColors.amber, child: Text('$badge', style: const TextStyle(fontSize: 12, color: JorniaColors.slate)))
            : null,
        onTap: () {
          Navigator.pop(context);
          openSection(ref, section);
        },
      );
    }

    Widget group(String label) => Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
          child: Text(label.toUpperCase(), style: const TextStyle(fontSize: 12, letterSpacing: 0.6, color: Colors.black45, fontWeight: FontWeight.w600)),
        );

    final showManagement = me.seesTeam || me.isValidator || me.managesInventory || me.isManager;

    return Drawer(
      child: SafeArea(
        child: Column(children: [
          InkWell(
            onTap: () {
              Navigator.pop(context);
              openSection(ref, Section.profile);
            },
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
              child: Row(children: [
                CircleAvatar(
                  radius: 26,
                  backgroundColor: JorniaColors.indigo,
                  child: Text(me.initials, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 18)),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(me.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16), overflow: TextOverflow.ellipsis),
                    Text(me.email, style: const TextStyle(color: Colors.black54, fontSize: 13), overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 4),
                    Text(
                      [me.companyName, me.roleLabel].whereType<String>().join(' · '),
                      style: const TextStyle(color: Colors.black54, fontSize: 12),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ]),
                ),
              ]),
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: ListView(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8), children: [
              item(Section.home),
              item(Section.time),
              item(Section.leaves),
              item(Section.calendar),
              item(Section.documents),
              item(Section.material),
              if (showManagement) group(t.navManagement),
              item(Section.team),
              item(Section.timeApprovals, badge: pending['time_days'] as int? ?? 0),
              if (me.isValidator)
                ListTile(
                  leading: const Icon(Icons.event_note_outlined),
                  title: Text(t.pendingLeaves, style: const TextStyle(fontWeight: FontWeight.w500)),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  trailing: (pending['leaves'] as int? ?? 0) > 0
                      ? CircleAvatar(radius: 12, backgroundColor: JorniaColors.amber, child: Text('${pending['leaves']}', style: const TextStyle(fontSize: 12, color: JorniaColors.slate)))
                      : null,
                  onTap: () {
                    Navigator.pop(context);
                    openSection(ref, Section.leaves, leavesTab: 'pendientes');
                  },
                ),
              item(Section.materialInbox, badge: pending['material'] as int? ?? 0),
              item(Section.employees),
              group(t.navAccount),
              item(Section.profile),
            ]),
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.logout, color: JorniaColors.rose),
            title: Text(t.logout, style: const TextStyle(color: JorniaColors.rose, fontWeight: FontWeight.w600)),
            onTap: () async {
              // Se confirma con el menú aún abierto: si se cerrase antes, este context y ref
              // dejarían de valer y el diálogo no llegaría a salir.
              final auth = ref.read(authControllerProvider.notifier);
              final ok = await confirmDialog(context, message: t.logoutConfirm, confirmLabel: t.logout, destructive: true);
              if (ok) await auth.logout();
            },
          ),
          const SizedBox(height: 8),
        ]),
      ),
    );
  }
}
