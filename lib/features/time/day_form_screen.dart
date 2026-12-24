import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api_client.dart';
import '../../core/providers.dart';
import '../../core/ui.dart';
import '../../l10n/app_localizations.dart';
import '../home/home_screen.dart';

/// Registrar un día completo a posteriori (POST /time/day), o varios con
/// «hasta». Queda pendiente de aprobar, igual que en la web.
class DayFormScreen extends ConsumerStatefulWidget {
  const DayFormScreen({super.key, this.template});

  /// Tramos habituales (day_template de GET /time). Si no llegan, se piden.
  final List<Map<String, dynamic>>? template;

  @override
  ConsumerState<DayFormScreen> createState() => _DayFormScreenState();
}

class _Segment {
  _Segment(this.type, this.start, this.end);

  String type;
  TimeOfDay start;
  TimeOfDay end;
}

class _DayFormScreenState extends ConsumerState<DayFormScreen> {
  DateTime _date = DateTime.now();
  DateTime? _until;
  bool _workdaysOnly = true;
  final _segments = <_Segment>[];
  bool _busy = false;
  bool _loadingTemplate = false;
  ApiException? _error;

  @override
  void initState() {
    super.initState();
    if (widget.template != null && widget.template!.isNotEmpty) {
      _applyTemplate(widget.template!);
    } else {
      _loadTemplate();
    }
  }

  Future<void> _loadTemplate() async {
    setState(() => _loadingTemplate = true);
    try {
      final data = await ref.read(apiProvider).get('/time');
      final template = (data['day_template'] as List? ?? const []).cast<Map<String, dynamic>>();
      if (mounted) setState(() => _applyTemplate(template));
    } on ApiException {
      // Sin plantilla: se empieza con un tramo por defecto.
    } finally {
      if (mounted) {
        setState(() {
          _loadingTemplate = false;
          if (_segments.isEmpty) _segments.add(_Segment('trabajo', const TimeOfDay(hour: 9, minute: 0), const TimeOfDay(hour: 17, minute: 0)));
        });
      }
    }
  }

  void _applyTemplate(List<Map<String, dynamic>> template) {
    _segments
      ..clear()
      ..addAll(template.map((s) => _Segment(s['tipo'] as String? ?? 'trabajo', _parse(s['inicio'] as String?), _parse(s['fin'] as String?))));
  }

  static TimeOfDay _parse(String? hhmm) {
    final parts = (hhmm ?? '09:00').split(':');
    return TimeOfDay(hour: int.tryParse(parts[0]) ?? 9, minute: int.tryParse(parts.elementAtOrNull(1) ?? '0') ?? 0);
  }

  static String _fmt(TimeOfDay time) => '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';

  int get _workedMinutes {
    var total = 0;
    for (final s in _segments) {
      final minutes = (s.end.hour * 60 + s.end.minute) - (s.start.hour * 60 + s.start.minute);
      if (minutes > 0) total += s.type == 'trabajo' ? minutes : 0;
    }
    return total;
  }

  Future<void> _pickDate({required bool until}) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: until ? (_until ?? _date) : _date,
      firstDate: until ? _date : DateTime(now.year - 1),
      lastDate: DateTime(now.year + 1, 12, 31),
    );
    if (picked == null) return;
    setState(() {
      if (until) {
        _until = picked;
      } else {
        _date = picked;
        if (_until != null && _until!.isBefore(picked)) _until = picked;
      }
    });
  }

  Future<void> _pickTime(_Segment segment, {required bool start}) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: start ? segment.start : segment.end,
      builder: (context, child) => MediaQuery(data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true), child: child!),
    );
    if (picked == null) return;
    setState(() => start ? segment.start = picked : segment.end = picked);
  }

  Future<void> _submit() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final response = await ref.read(apiProvider).post('/time/day', {
        'fecha': apiDate(_date),
        if (_until != null) 'hasta': apiDate(_until!),
        if (_until != null) 'solo_laborables': _workdaysOnly,
        'tramos': [
          for (final s in _segments) {'tipo': s.type, 'inicio': _fmt(s.start), 'fin': _fmt(s.end)},
        ],
      });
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
      appBar: AppBar(title: Text(t.registerDay)),
      body: _loadingTemplate
          ? const Center(child: CircularProgressIndicator())
          : ListView(padding: const EdgeInsets.all(16), children: [
              Text(t.registerDayHelp, style: const TextStyle(color: Colors.black54)),
              const SizedBox(height: 16),
              Card(
                child: Column(children: [
                  ListTile(
                    leading: const Icon(Icons.event_outlined),
                    title: Text(t.date),
                    subtitle: Text(fmtDate(context, apiDate(_date))),
                    onTap: () => _pickDate(until: false),
                  ),
                  SwitchListTile(
                    secondary: const Icon(Icons.date_range_outlined),
                    title: Text(t.severalDays),
                    value: _until != null,
                    onChanged: (on) => setState(() => _until = on ? _date : null),
                  ),
                  if (_until != null) ...[
                    ListTile(
                      leading: const SizedBox(width: 24),
                      title: Text(t.until),
                      subtitle: Text(fmtDate(context, apiDate(_until!))),
                      onTap: () => _pickDate(until: true),
                    ),
                    CheckboxListTile(
                      secondary: const SizedBox(width: 24),
                      title: Text(t.workdaysOnly),
                      value: _workdaysOnly,
                      onChanged: (v) => setState(() => _workdaysOnly = v ?? true),
                    ),
                  ],
                ]),
              ),
              SectionTitle(
                t.segments,
                trailing: Text(t.totalWorked(fmtDuration(context, _workedMinutes)), style: const TextStyle(color: Colors.black54)),
              ),
              for (final (i, s) in _segments.indexed)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
                      child: Row(children: [
                        DropdownButton<String>(
                          value: s.type,
                          underline: const SizedBox.shrink(),
                          items: [
                            DropdownMenuItem(value: 'trabajo', child: Text(t.segmentWork)),
                            DropdownMenuItem(value: 'descanso', child: Text(t.segmentBreak)),
                          ],
                          onChanged: (v) => setState(() => s.type = v ?? 'trabajo'),
                        ),
                        const Spacer(),
                        TextButton(onPressed: () => _pickTime(s, start: true), child: Text(_fmt(s.start), style: const TextStyle(fontSize: 16))),
                        const Text('–'),
                        TextButton(onPressed: () => _pickTime(s, start: false), child: Text(_fmt(s.end), style: const TextStyle(fontSize: 16))),
                        IconButton(
                          tooltip: t.remove,
                          icon: const Icon(Icons.close),
                          onPressed: _segments.length > 1 ? () => setState(() => _segments.removeAt(i)) : null,
                        ),
                      ]),
                    ),
                  ),
                ),
              if (_segments.length < 9)
                TextButton.icon(
                  icon: const Icon(Icons.add),
                  label: Text(t.addSegment),
                  onPressed: () => setState(() {
                    final last = _segments.lastOrNull;
                    final start = last?.end ?? const TimeOfDay(hour: 9, minute: 0);
                    _segments.add(_Segment('trabajo', start, TimeOfDay(hour: (start.hour + 1) % 24, minute: start.minute)));
                  }),
                ),
              if (_error != null) ...[
                const SizedBox(height: 8),
                FormErrorBox(messages: errorMessages(_error!)),
              ],
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _busy ? null : _submit,
                child: _busy ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : Text(t.send),
              ),
            ]),
    );
  }
}
