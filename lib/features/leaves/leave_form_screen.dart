import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api_client.dart';
import '../../core/files.dart';
import '../../core/providers.dart';
import '../../core/ui.dart';
import '../../l10n/app_localizations.dart';
import '../home/home_screen.dart';

final _leaveFormProvider = FutureProvider.autoDispose<Map<String, dynamic>>((ref) {
  return ref.watch(apiProvider).get('/leaves/form');
});

/// Solicitar una ausencia (POST /leaves). Por días o, si el tipo es por
/// horas, un tramo de un día con justificante opcional.
class LeaveFormScreen extends ConsumerStatefulWidget {
  const LeaveFormScreen({super.key});

  @override
  ConsumerState<LeaveFormScreen> createState() => _LeaveFormScreenState();
}

class _LeaveFormScreenState extends ConsumerState<LeaveFormScreen> {
  final _reason = TextEditingController();
  String? _typeId;
  DateTimeRange? _range;
  bool _startHalf = false;
  bool _endHalf = false;
  DateTime? _day;
  TimeOfDay _from = const TimeOfDay(hour: 9, minute: 0);
  TimeOfDay _to = const TimeOfDay(hour: 10, minute: 0);
  MultipartFile? _attachment;
  bool _busy = false;
  ApiException? _error;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  static String _hm(TimeOfDay t) => '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  Future<void> _pickRange() async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 2, 12, 31),
      initialDateRange: _range,
    );
    if (picked != null) setState(() => _range = picked);
  }

  Future<void> _pickDay() async {
    final now = DateTime.now();
    final picked = await showDatePicker(context: context, initialDate: _day ?? now, firstDate: DateTime(now.year - 1), lastDate: DateTime(now.year + 2, 12, 31));
    if (picked != null) setState(() => _day = picked);
  }

  Future<void> _pickTime({required bool from}) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: from ? _from : _to,
      builder: (context, child) => MediaQuery(data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true), child: child!),
    );
    if (picked != null) setState(() => from ? _from = picked : _to = picked);
  }

  Future<void> _submit(Map<String, dynamic> type) async {
    final t = AppLocalizations.of(context);
    final hourly = type['hourly'] == true;
    if ((hourly && _day == null) || (!hourly && _range == null)) {
      showSnack(context, t.chooseDates, error: true);
      return;
    }

    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final api = ref.read(apiProvider);
      final reason = _reason.text.trim();
      final Map<String, dynamic> response;
      if (hourly) {
        response = await api.post('/leaves', FormData.fromMap({
          'leave_type_id': _typeId,
          'start_date': apiDate(_day!),
          'start_time': _hm(_from),
          'end_time': _hm(_to),
          if (reason.isNotEmpty) 'reason': reason,
          'attachment': ?_attachment,
        }));
      } else {
        final sameDay = _range!.start == _range!.end;
        response = await api.post('/leaves', {
          'leave_type_id': _typeId,
          'start_date': apiDate(_range!.start),
          'end_date': apiDate(_range!.end),
          'start_half_day': _startHalf,
          'end_half_day': sameDay ? _startHalf : _endHalf,
          if (reason.isNotEmpty) 'reason': reason,
        });
      }
      if (!mounted) return;
      showActionResult(context, response);
      ref.invalidate(homeProvider);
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
      appBar: AppBar(title: Text(t.requestLeave)),
      body: AsyncBody(
        value: ref.watch(_leaveFormProvider),
        onRefresh: () => ref.refresh(_leaveFormProvider.future),
        builder: (data) {
          final types = (data['types'] as List? ?? const []).cast<Map<String, dynamic>>();
          final open = (data['open_requests'] as List? ?? const []).cast<Map<String, dynamic>>();
          // Se abre con el primer tipo (normalmente Vacaciones) ya elegido.
          _typeId ??= types.firstOrNull?['id'] as String?;
          final type = types.where((x) => x['id'] == _typeId).firstOrNull;
          final hourly = type?['hourly'] == true;
          final sameDay = _range != null && _range!.start == _range!.end;

          return ListView(padding: const EdgeInsets.all(16), children: [
            DropdownButtonFormField<String>(
              initialValue: _typeId,
              isExpanded: true,
              decoration: InputDecoration(labelText: t.leaveType, errorText: _error?.fieldError('leave_type_id')),
              items: [
                for (final x in types)
                  DropdownMenuItem(
                    value: x['id'] as String,
                    child: Row(children: [
                      Container(width: 10, height: 10, decoration: BoxDecoration(color: parseColor(x['color'] as String?) ?? Colors.grey, shape: BoxShape.circle)),
                      const SizedBox(width: 8),
                      Expanded(child: Text(x['name'] as String? ?? '', overflow: TextOverflow.ellipsis)),
                    ]),
                  ),
              ],
              onChanged: (v) => setState(() => _typeId = v),
            ),
            if (type != null) ...[
              const SizedBox(height: 8),
              Wrap(spacing: 8, runSpacing: 4, children: [
                if (type['available'] != null) Chip(label: Text(t.availableBalance(fmtNumber(context, type['available']), hourly ? t.unitHours : t.unitDays))),
                if (type['requires_approval'] == true) Chip(label: Text(t.requiresApproval)),
                if (type['deducts_balance'] == true) Chip(label: Text(t.deductsBalance)),
              ]),
              const SizedBox(height: 8),
              Card(
                child: Column(children: [
                  if (!hourly) ...[
                    ListTile(
                      leading: const Icon(Icons.date_range_outlined),
                      title: Text(t.dates),
                      subtitle: Text(_range == null ? t.choose : fmtDateRange(context, apiDate(_range!.start), apiDate(_range!.end))),
                      onTap: _pickRange,
                    ),
                    if (_range != null) ...[
                      CheckboxListTile(
                        title: Text(sameDay ? t.halfDayOnly : t.firstDayHalf),
                        value: _startHalf,
                        onChanged: (v) => setState(() => _startHalf = v ?? false),
                      ),
                      if (!sameDay)
                        CheckboxListTile(title: Text(t.lastDayHalf), value: _endHalf, onChanged: (v) => setState(() => _endHalf = v ?? false)),
                    ],
                  ] else ...[
                    ListTile(
                      leading: const Icon(Icons.event_outlined),
                      title: Text(t.date),
                      subtitle: Text(_day == null ? t.choose : fmtDate(context, apiDate(_day!))),
                      onTap: _pickDay,
                    ),
                    ListTile(
                      leading: const Icon(Icons.schedule_outlined),
                      title: Text(t.timeRange),
                      trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                        TextButton(onPressed: () => _pickTime(from: true), child: Text(_hm(_from), style: const TextStyle(fontSize: 16))),
                        const Text('–'),
                        TextButton(onPressed: () => _pickTime(from: false), child: Text(_hm(_to), style: const TextStyle(fontSize: 16))),
                      ]),
                    ),
                    ListTile(
                      leading: const Icon(Icons.attach_file),
                      title: Text(_attachment?.filename ?? t.attachmentOptional),
                      subtitle: Text(t.attachmentHelp),
                      trailing: _attachment == null ? null : IconButton(icon: const Icon(Icons.close), onPressed: () => setState(() => _attachment = null)),
                      onTap: () async {
                        final file = await pickAttachment();
                        if (file != null) setState(() => _attachment = file);
                      },
                    ),
                  ],
                ]),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _reason,
                maxLines: 3,
                maxLength: 1000,
                decoration: InputDecoration(labelText: t.reasonOptional, errorText: _error?.fieldError('reason')),
              ),
            ],
            if (open.isNotEmpty) ...[
              SectionTitle(t.openRequests),
              for (final r in open)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(children: [
                    const Icon(Icons.event_busy_outlined, size: 18, color: Colors.black45),
                    const SizedBox(width: 8),
                    Expanded(child: Text(fmtDateRange(context, r['start_date'] as String?, r['end_date'] as String?))),
                    StatusChip(label: _statusLabel(t, r['status'] as String?), status: r['status'] as String?),
                  ]),
                ),
            ],
            if (_error != null) ...[const SizedBox(height: 12), FormErrorBox(messages: errorMessages(_error!))],
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _busy || type == null ? null : () => _submit(type),
              child: _busy ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : Text(t.send),
            ),
          ]);
        },
      ),
    );
  }

  static String _statusLabel(AppLocalizations t, String? status) => switch (status) {
        'pendiente' => t.statusPending,
        'aprobada' => t.statusApproved,
        'rechazada' => t.statusRejected,
        'cancelada' => t.statusCancelled,
        _ => status ?? '',
      };
}
