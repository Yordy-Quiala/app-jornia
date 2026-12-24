import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../core/theme.dart';
import '../../core/ui.dart';
import '../../l10n/app_localizations.dart';
import '../time/history_screen.dart';

/// Personas que el usuario puede ver (GET /employees): su equipo o toda la plantilla.
class EmployeesScreen extends ConsumerStatefulWidget {
  const EmployeesScreen({super.key});

  @override
  ConsumerState<EmployeesScreen> createState() => _EmployeesScreenState();
}

class _EmployeesScreenState extends ConsumerState<EmployeesScreen> {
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
    final api = ref.watch(apiProvider);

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
        child: PagedList(
          key: ValueKey(_query),
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          load: (page) => api.get('/employees', query: {if (_query.isNotEmpty) 'q': _query, 'page': page}),
          empty: EmptyState(icon: Icons.badge_outlined, text: t.noResults),
          itemBuilder: (context, e) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Card(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: JorniaColors.indigo.withValues(alpha: 0.12),
                  child: Text('${e['initials'] ?? ''}', style: const TextStyle(color: JorniaColors.indigo, fontWeight: FontWeight.w700)),
                ),
                title: Text('${e['full_name'] ?? ''}', style: const TextStyle(fontWeight: FontWeight.w600)),
                subtitle: Text([e['job_title'], e['department']].whereType<String>().join(' · ')),
                trailing: e['status_label'] != null ? StatusChip(label: e['status_label'] as String, status: e['status'] as String?) : null,
                onTap: () => _showEmployee(context, e),
              ),
            ),
          ),
        ),
      ),
    ]);
  }

  void _showEmployee(BuildContext context, Map<String, dynamic> e) {
    final t = AppLocalizations.of(context);

    Widget copyRow(IconData icon, String? value) {
      if (value == null || value.isEmpty) return const SizedBox.shrink();
      return ListTile(
        contentPadding: EdgeInsets.zero,
        leading: Icon(icon),
        title: Text(value),
        trailing: IconButton(
          tooltip: t.copy,
          icon: const Icon(Icons.copy, size: 20),
          onPressed: () {
            Clipboard.setData(ClipboardData(text: value));
            showSnack(context, t.copied);
          },
        ),
      );
    }

    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheet) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(children: [
              CircleAvatar(
                radius: 26,
                backgroundColor: JorniaColors.indigo,
                child: Text('${e['initials'] ?? ''}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 18)),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('${e['full_name'] ?? ''}', style: Theme.of(sheet).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
                  Text([e['job_title'], e['department']].whereType<String>().join(' · '), style: const TextStyle(color: Colors.black54)),
                ]),
              ),
            ]),
            const SizedBox(height: 12),
            if (e['code'] != null) InfoRow(t.employeeCode, e['code'] as String?),
            copyRow(Icons.mail_outline, e['email'] as String?),
            copyRow(Icons.phone_outlined, e['phone'] as String?),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              icon: const Icon(Icons.history),
              label: Text(t.viewTimeHistory),
              onPressed: () {
                Navigator.pop(sheet);
                Navigator.push(context, MaterialPageRoute(builder: (_) => HistoryScreen(employeeId: e['id'] as String?, employeeName: e['full_name'] as String?)));
              },
            ),
          ]),
        ),
      ),
    );
  }
}
