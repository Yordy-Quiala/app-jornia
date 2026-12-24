import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api_client.dart';
import '../../core/providers.dart';
import '../../core/theme.dart';
import '../../core/ui.dart';
import '../../l10n/app_localizations.dart';

/// Mi material (GET /material): equipos asignados y mis solicitudes.
class MaterialScreen extends ConsumerStatefulWidget {
  const MaterialScreen({super.key});

  @override
  ConsumerState<MaterialScreen> createState() => _MaterialScreenState();
}

class _MaterialScreenState extends ConsumerState<MaterialScreen> {
  int _reload = 0;

  Future<void> _request() async {
    final created = await Navigator.push<bool>(context, MaterialPageRoute(builder: (_) => const MaterialRequestFormScreen()));
    if (created == true) setState(() => _reload++);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final api = ref.watch(apiProvider);

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(onPressed: _request, icon: const Icon(Icons.add), label: Text(t.requestMaterial)),
      body: PagedList(
        key: ValueKey(_reload),
        load: (page) => api.get('/material', query: {'page': page}),
        empty: EmptyState(icon: Icons.inventory_2_outlined, text: t.noMaterialRequests),
        headerBuilder: (context, first) {
          final equipment = (first['equipment'] as List? ?? const []).cast<Map<String, dynamic>>();
          return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            SectionTitle(t.myEquipment),
            if (equipment.isEmpty)
              Text(t.noEquipment, style: const TextStyle(color: Colors.black54))
            else
              for (final e in equipment)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Card(
                    child: ListTile(
                      leading: const CircleAvatar(child: Icon(Icons.laptop_outlined)),
                      title: Text('${e['brand'] ?? ''} ${e['model'] ?? ''}'.trim(), style: const TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: Text([e['asset_tag'], if (e['serial_number'] != null) 'S/N ${e['serial_number']}'].whereType<String>().join(' · ')),
                      trailing: StatusChip(label: e['status_label'] as String? ?? '', status: e['status'] as String?),
                    ),
                  ),
                ),
            SectionTitle(t.myRequests),
          ]);
        },
        itemBuilder: (context, request) => MaterialRequestTile(
          request: request,
          onTap: () async {
            final changed = await showMaterialRequestSheet(context, ref, request, manage: false);
            if (changed) setState(() => _reload++);
          },
        ),
      ),
    );
  }
}

/// Una solicitud de material en un listado.
class MaterialRequestTile extends StatelessWidget {
  const MaterialRequestTile({super.key, required this.request, required this.onTap, this.showEmployee = false});

  final Map<String, dynamic> request;
  final VoidCallback onTap;
  final bool showEmployee;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final employee = request['employee'] as Map<String, dynamic>?;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Card(
        child: ListTile(
          onTap: onTap,
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          title: Text('${request['material']?['name'] ?? ''}', style: const TextStyle(fontWeight: FontWeight.w600)),
          subtitle: Text([
            if (showEmployee && employee != null) employee['full_name'] as String?,
            t.quantityShort(request['quantity'] as int? ?? 1),
            fmtDate(context, request['created_at'] as String?),
          ].whereType<String>().join(' · ')),
          trailing: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.end, children: [
            StatusChip(label: request['status_label'] as String? ?? '', status: request['status'] as String?),
            if (request['awaiting_stock'] == true) Padding(padding: const EdgeInsets.only(top: 4), child: Text(t.awaitingStock, style: const TextStyle(fontSize: 11, color: Color(0xFFD97706)))),
          ]),
        ),
      ),
    );
  }
}

/// Detalle de una solicitud de material, con sus acciones. Con [manage] se
/// muestran las del gestor de inventario (aprobar, rechazar, entregar, anular).
/// Devuelve true si se ha cambiado algo.
Future<bool> showMaterialRequestSheet(BuildContext context, WidgetRef ref, Map<String, dynamic> request, {required bool manage}) async {
  final changed = await showModalBottomSheet<bool>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (_) => _MaterialRequestSheet(request: request, manage: manage),
  );
  return changed == true;
}

class _MaterialRequestSheet extends ConsumerStatefulWidget {
  const _MaterialRequestSheet({required this.request, required this.manage});

  final Map<String, dynamic> request;
  final bool manage;

  @override
  ConsumerState<_MaterialRequestSheet> createState() => _MaterialRequestSheetState();
}

class _MaterialRequestSheetState extends ConsumerState<_MaterialRequestSheet> {
  bool _busy = false;
  bool? _canCancel;

  @override
  void initState() {
    super.initState();
    if (!widget.manage) _loadDetail();
  }

  Future<void> _loadDetail() async {
    try {
      final data = await ref.read(apiProvider).get('/material/requests/${widget.request['id']}');
      if (mounted) setState(() => _canCancel = data['can_cancel'] == true);
    } on ApiException {
      if (mounted) setState(() => _canCancel = false);
    }
  }

  Future<void> _act(String path, {Map<String, dynamic>? body}) async {
    setState(() => _busy = true);
    final ok = await runAction(context, () => ref.read(apiProvider).post(path, body));
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) Navigator.pop(context, true);
  }

  Future<void> _review(String action) async {
    final t = AppLocalizations.of(context);
    final note = await textDialog(
      context,
      title: action == 'approve' ? t.approve : t.reject,
      label: t.reviewNoteOptional,
      confirmLabel: action == 'approve' ? t.approve : t.reject,
      destructive: action == 'reject',
    );
    if (note == null || !mounted) return;
    await _act('/inventory/requests/${widget.request['id']}/$action', body: {'review_note': note.isEmpty ? null : note});
  }

  Future<void> _confirm(String message, String label, String path, {bool destructive = false}) async {
    if (!await confirmDialog(context, message: message, confirmLabel: label, destructive: destructive) || !mounted) return;
    await _act(path);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final r = widget.request;
    final status = r['status'] as String?;
    final employee = r['employee'] as Map<String, dynamic>?;
    final id = r['id'];

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            Expanded(child: Text('${r['material']?['name'] ?? ''}', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700))),
            StatusChip(label: r['status_label'] as String? ?? '', status: status),
          ]),
          const SizedBox(height: 12),
          if (employee != null) InfoRow(t.employee, employee['full_name'] as String?),
          InfoRow(t.quantity, '${r['quantity'] ?? 1}'),
          InfoRow(t.reason, r['reason'] as String?),
          InfoRow(t.requestedOn, fmtMoment(context, r['created_at'] as String?)),
          InfoRow(t.reviewedOn, fmtMoment(context, r['reviewed_at'] as String?)),
          InfoRow(t.reviewNote, r['review_note'] as String?),
          InfoRow(t.deliveredOn, fmtMoment(context, r['delivered_at'] as String?)),
          if (r['awaiting_stock'] == true) InfoRow(t.status, t.awaitingStock),
          const SizedBox(height: 12),
          if (!widget.manage && _canCancel == true)
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(foregroundColor: JorniaColors.rose),
              icon: const Icon(Icons.block),
              label: Text(t.cancelRequest),
              onPressed: _busy ? null : () => _confirm(t.cancelRequestConfirm, t.cancelRequest, '/material/requests/$id/cancel', destructive: true),
            ),
          if (widget.manage && status == 'pendiente')
            Row(children: [
              Expanded(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(foregroundColor: JorniaColors.rose),
                  icon: const Icon(Icons.close),
                  label: Text(t.reject),
                  onPressed: _busy ? null : () => _review('reject'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(backgroundColor: JorniaColors.emerald),
                  icon: const Icon(Icons.check),
                  label: Text(t.approve),
                  onPressed: _busy ? null : () => _review('approve'),
                ),
              ),
            ]),
          if (widget.manage && status == 'aprobada') ...[
            FilledButton.icon(
              icon: const Icon(Icons.local_shipping_outlined),
              label: Text(t.markDelivered),
              onPressed: _busy ? null : () => _confirm(t.markDeliveredConfirm, t.markDelivered, '/inventory/requests/$id/deliver'),
            ),
            const SizedBox(height: 10),
          ],
          if (widget.manage && (status == 'aprobada' || status == 'entregada'))
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(foregroundColor: JorniaColors.rose),
              icon: const Icon(Icons.undo),
              label: Text(t.voidRequest),
              onPressed: _busy ? null : () => _confirm(t.voidRequestConfirm, t.voidRequest, '/inventory/requests/$id/void', destructive: true),
            ),
        ]),
      ),
    );
  }
}

final _catalogProvider = FutureProvider.autoDispose<Map<String, dynamic>>((ref) {
  return ref.watch(apiProvider).get('/material/catalog');
});

/// Pedir material (POST /material).
class MaterialRequestFormScreen extends ConsumerStatefulWidget {
  const MaterialRequestFormScreen({super.key});

  @override
  ConsumerState<MaterialRequestFormScreen> createState() => _MaterialRequestFormScreenState();
}

class _MaterialRequestFormScreenState extends ConsumerState<MaterialRequestFormScreen> {
  final _form = GlobalKey<FormState>();
  final _reason = TextEditingController();
  String? _materialId;
  int _quantity = 1;
  bool _busy = false;
  ApiException? _error;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final response = await ref.read(apiProvider).post('/material', {
        'material_id': _materialId,
        'quantity': _quantity,
        'reason': _reason.text.trim(),
      });
      if (!mounted) return;
      showActionResult(context, response);
      Navigator.pop(context, true);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(t.requestMaterial)),
      body: AsyncBody(
        value: ref.watch(_catalogProvider),
        onRefresh: () => ref.refresh(_catalogProvider.future),
        builder: (data) {
          final items = (data['data'] as List? ?? const []).cast<Map<String, dynamic>>();
          return Form(
            key: _form,
            child: ListView(padding: const EdgeInsets.all(16), children: [
              if (items.isEmpty) EmptyState(icon: Icons.inventory_2_outlined, text: t.emptyCatalog),
              if (items.isNotEmpty) ...[
                DropdownButtonFormField<String>(
                  initialValue: _materialId,
                  isExpanded: true,
                  decoration: InputDecoration(labelText: t.material, errorText: _error?.fieldError('material_id')),
                  validator: (v) => v == null ? t.requiredField : null,
                  items: [
                    for (final m in items)
                      DropdownMenuItem(
                        value: m['id'] as String,
                        child: Row(children: [
                          Expanded(child: Text(m['name'] as String? ?? '', overflow: TextOverflow.ellipsis)),
                          const SizedBox(width: 8),
                          Text(
                            (m['stock'] as int? ?? 0) > 0 ? t.inStock(m['stock'] as int) : t.outOfStock,
                            style: TextStyle(fontSize: 12, color: (m['stock'] as int? ?? 0) > 0 ? JorniaColors.emerald : const Color(0xFFD97706)),
                          ),
                        ]),
                      ),
                  ],
                  onChanged: (v) => setState(() => _materialId = v),
                ),
                const SizedBox(height: 16),
                Row(children: [
                  Expanded(child: Text(t.quantity, style: const TextStyle(fontSize: 16))),
                  IconButton.outlined(icon: const Icon(Icons.remove), onPressed: _quantity > 1 ? () => setState(() => _quantity--) : null),
                  SizedBox(width: 48, child: Text('$_quantity', textAlign: TextAlign.center, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700))),
                  IconButton.outlined(icon: const Icon(Icons.add), onPressed: _quantity < 999 ? () => setState(() => _quantity++) : null),
                ]),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _reason,
                  maxLines: 3,
                  maxLength: 1000,
                  decoration: InputDecoration(labelText: t.reason, errorText: _error?.fieldError('reason')),
                  validator: (v) => (v?.trim().isEmpty ?? true) ? t.requiredField : null,
                ),
                if (_error != null) ...[const SizedBox(height: 8), FormErrorBox(messages: errorMessages(_error!))],
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: _busy ? null : _submit,
                  child: _busy ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : Text(t.send),
                ),
              ],
            ]),
          );
        },
      ),
    );
  }
}
