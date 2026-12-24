import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../core/ui.dart';
import '../../l10n/app_localizations.dart';
import '../home/home_screen.dart';
import '../material/material_screen.dart';

/// Bandeja de solicitudes de material (GET /inventory/requests), para quien
/// gestiona el inventario.
class MaterialInboxScreen extends ConsumerStatefulWidget {
  const MaterialInboxScreen({super.key});

  @override
  ConsumerState<MaterialInboxScreen> createState() => _MaterialInboxScreenState();
}

class _MaterialInboxScreenState extends ConsumerState<MaterialInboxScreen> {
  String? _status = 'pendiente';
  int _reload = 0;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final api = ref.watch(apiProvider);

    return PagedList(
      key: ValueKey('$_status|$_reload'),
      load: (page) => api.get('/inventory/requests', query: {'estado': ?_status, 'page': page}),
      empty: EmptyState(icon: Icons.assignment_turned_in_outlined, text: t.noMaterialRequests),
      headerBuilder: (context, first) {
        final statuses = (first['statuses'] as List? ?? const []).cast<Map<String, dynamic>>();
        final counts = first['counts'] as Map<String, dynamic>? ?? const {};
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(children: [
              Padding(
                padding: const EdgeInsets.only(right: 6),
                child: ChoiceChip(label: Text(t.filterAll), selected: _status == null, onSelected: (_) => setState(() => _status = null)),
              ),
              for (final s in statuses)
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ChoiceChip(
                    label: Text(counts[s['key']] != null ? '${s['label']} · ${counts[s['key']]}' : '${s['label']}'),
                    selected: _status == s['key'],
                    onSelected: (_) => setState(() => _status = s['key'] as String?),
                  ),
                ),
            ]),
          ),
        );
      },
      itemBuilder: (context, request) => MaterialRequestTile(
        request: request,
        showEmployee: true,
        onTap: () async {
          final changed = await showMaterialRequestSheet(context, ref, request, manage: true);
          if (changed) {
            setState(() => _reload++);
            ref.invalidate(homeProvider);
          }
        },
      ),
    );
  }
}
