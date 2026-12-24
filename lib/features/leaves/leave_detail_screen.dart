import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/files.dart';
import '../../core/providers.dart';
import '../../core/theme.dart';
import '../../core/ui.dart';
import '../../l10n/app_localizations.dart';

final _leaveProvider = FutureProvider.autoDispose.family<Map<String, dynamic>, String>((ref, id) {
  return ref.watch(apiProvider).get('/leaves/$id');
});

/// Detalle de una ausencia (GET /leaves/{id}) con los botones que permite `can`.
/// Devuelve true al cerrar si se ha cambiado algo.
class LeaveDetailScreen extends ConsumerStatefulWidget {
  const LeaveDetailScreen({super.key, required this.id});

  final String id;

  @override
  ConsumerState<LeaveDetailScreen> createState() => _LeaveDetailScreenState();
}

class _LeaveDetailScreenState extends ConsumerState<LeaveDetailScreen> {
  bool _changed = false;
  bool _busy = false;

  Future<void> _do(Future<Map<String, dynamic>> Function() action) async {
    setState(() => _busy = true);
    final ok = await runAction(context, action);
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) {
      _changed = true;
      ref.invalidate(_leaveProvider(widget.id));
    }
  }

  Future<void> _cancel() async {
    final t = AppLocalizations.of(context);
    if (!await confirmDialog(context, message: t.cancelLeaveConfirm, confirmLabel: t.cancelLeave, destructive: true)) return;
    if (mounted) await _do(() => ref.read(apiProvider).post('/leaves/${widget.id}/cancel'));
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
    await _do(() => ref.read(apiProvider).post('/leaves/${widget.id}/$action', {'review_note': note.isEmpty ? null : note}));
  }

  Future<void> _attach() async {
    final file = await pickAttachment();
    if (file == null || !mounted) return;
    await _do(() => ref.read(apiProvider).post('/leaves/${widget.id}/attachment', FormData.fromMap({'attachment': file})));
  }

  Future<void> _shorten(Map<String, dynamic> leave) async {
    final t = AppLocalizations.of(context);
    final start = DateTime.parse(leave['start_date'] as String);
    final end = DateTime.parse(leave['end_date'] as String);
    final picked = await showDatePicker(
      context: context,
      helpText: t.newEndDate,
      initialDate: end.subtract(const Duration(days: 1)).isBefore(start) ? start : end.subtract(const Duration(days: 1)),
      firstDate: start,
      lastDate: end,
    );
    if (picked == null || !mounted) return;
    final reason = await textDialog(context, title: t.shorten, label: t.reasonOptional, confirmLabel: t.shorten);
    if (reason == null || !mounted) return;
    await _do(() => ref.read(apiProvider).post('/leaves/${widget.id}/shorten', {
          'end_date': apiDate(picked),
          if (reason.isNotEmpty) 'reason': reason,
        }));
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final provider = _leaveProvider(widget.id);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) Navigator.pop(context, _changed);
      },
      child: Scaffold(
        appBar: AppBar(title: Text(t.leaveDetail)),
        body: AsyncBody(
          value: ref.watch(provider),
          onRefresh: () => ref.refresh(provider.future),
          builder: (data) {
            final leave = data['leave'] as Map<String, dynamic>;
            final can = (data['can'] as Map<String, dynamic>? ?? const {}).map((k, v) => MapEntry(k, v == true));
            final balance = data['balance'] as Map<String, dynamic>?;
            final type = leave['type'] as Map<String, dynamic>?;
            final employee = leave['employee'] as Map<String, dynamic>?;
            final color = parseColor(type?['color'] as String?) ?? JorniaColors.indigo;
            final hourly = leave['start_time'] != null;

            return ListView(
              padding: const EdgeInsets.all(16),
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(children: [
                        Container(width: 12, height: 12, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
                        const SizedBox(width: 8),
                        Expanded(child: Text(type?['name'] as String? ?? '', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700))),
                        StatusChip(label: leave['status_label'] as String? ?? '', status: leave['status'] as String?),
                      ]),
                      const SizedBox(height: 12),
                      if (data['is_own'] != true && employee != null) InfoRow(t.employee, employee['full_name'] as String?),
                      InfoRow(
                        t.dates,
                        hourly
                            ? '${fmtDate(context, leave['start_date'] as String?)} · ${leave['start_time']}–${leave['end_time']}'
                            : fmtDateRange(context, leave['start_date'] as String?, leave['end_date'] as String?),
                      ),
                      if (leave['start_half_day'] == true) InfoRow(t.halfDay, t.startsHalfDay),
                      if (leave['end_half_day'] == true) InfoRow(t.halfDay, t.endsHalfDay),
                      InfoRow(t.duration, leave['duration_label'] as String?),
                      InfoRow(t.reason, leave['reason'] as String?),
                      InfoRow(t.requestedOn, fmtDate(context, leave['created_at'] as String?)),
                      InfoRow(t.reviewedBy, leave['reviewed_by'] as String?),
                      InfoRow(t.reviewedOn, fmtDate(context, leave['reviewed_at'] as String?)),
                      InfoRow(t.reviewNote, leave['review_note'] as String?),
                      InfoRow(t.cancelReasonLabel, data['cancel_reason'] as String?),
                    ]),
                  ),
                ),
                if (balance != null) ...[
                  const SizedBox(height: 12),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(t.vacationBalanceOf('${balance['year'] ?? ''}'), style: const TextStyle(fontWeight: FontWeight.w700)),
                        const SizedBox(height: 8),
                        InfoRow(t.total, fmtNumber(context, balance['total'])),
                        InfoRow(t.pending, fmtNumber(context, balance['pending'])),
                        InfoRow(t.available, fmtNumber(context, balance['available'])),
                      ]),
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                if (leave['has_attachment'] == true)
                  OutlinedButton.icon(
                    icon: const Icon(Icons.attach_file),
                    label: Text(t.viewAttachment),
                    onPressed: () => downloadAndOpen(context, ref.read(apiProvider), '/leaves/${widget.id}/attachment', fallbackName: 'justificante'),
                  ),
                if (can['attach'] == true) ...[
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    icon: const Icon(Icons.upload_file),
                    label: Text(leave['has_attachment'] == true ? t.replaceAttachment : t.uploadAttachment),
                    onPressed: _busy ? null : _attach,
                  ),
                ],
                if (can['approve'] == true || can['reject'] == true) ...[
                  const SizedBox(height: 10),
                  Row(children: [
                    if (can['reject'] == true)
                      Expanded(
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(foregroundColor: JorniaColors.rose),
                          icon: const Icon(Icons.close),
                          label: Text(t.reject),
                          onPressed: _busy ? null : () => _review('reject'),
                        ),
                      ),
                    if (can['approve'] == true && can['reject'] == true) const SizedBox(width: 10),
                    if (can['approve'] == true)
                      Expanded(
                        child: FilledButton.icon(
                          style: FilledButton.styleFrom(backgroundColor: JorniaColors.emerald),
                          icon: const Icon(Icons.check),
                          label: Text(t.approve),
                          onPressed: _busy ? null : () => _review('approve'),
                        ),
                      ),
                  ]),
                ],
                if (can['shorten'] == true) ...[
                  const SizedBox(height: 10),
                  OutlinedButton.icon(icon: const Icon(Icons.content_cut), label: Text(t.shorten), onPressed: _busy ? null : () => _shorten(leave)),
                ],
                if (can['cancel'] == true) ...[
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(foregroundColor: JorniaColors.rose),
                    icon: const Icon(Icons.block),
                    label: Text(t.cancelLeave),
                    onPressed: _busy ? null : _cancel,
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}
