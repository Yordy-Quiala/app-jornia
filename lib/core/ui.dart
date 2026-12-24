import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../l10n/app_localizations.dart';
import 'api_client.dart';
import 'theme.dart';

// ---------------------------------------------------------------------------
// Avisos y diálogos
// ---------------------------------------------------------------------------

void showSnack(BuildContext context, String text, {bool error = false, bool warning = false}) {
  if (!context.mounted || text.trim().isEmpty) return;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Text(text),
      backgroundColor: error ? JorniaColors.rose : (warning ? JorniaColors.amber : null),
      duration: warning ? const Duration(seconds: 8) : const Duration(seconds: 4),
    ));
}

/// Muestra el resultado de una acción: `message` y, si llegan, `warning` e `info`
/// (ya traducidos por el servidor). Con aviso, se ve en ámbar y dura más.
void showActionResult(BuildContext context, Map<String, dynamic> response) {
  showSnack(
    context,
    [response['message'], response['warning'], response['info']].whereType<String>().join('\n'),
    warning: response['warning'] is String,
  );
}

/// Ejecuta una acción contra la API y muestra el mensaje del servidor.
/// Devuelve true si ha ido bien.
Future<bool> runAction(BuildContext context, Future<Map<String, dynamic>> Function() action) async {
  try {
    final response = await action();
    if (context.mounted) showActionResult(context, response);
    return true;
  } on ApiException catch (e) {
    if (context.mounted) showSnack(context, e.message, error: true);
    return false;
  }
}

Future<bool> confirmDialog(
  BuildContext context, {
  required String message,
  required String confirmLabel,
  bool destructive = false,
}) async {
  final t = AppLocalizations.of(context);
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      content: Text(message),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: Text(t.cancel)),
        FilledButton(
          style: destructive ? FilledButton.styleFrom(backgroundColor: JorniaColors.rose, minimumSize: const Size(0, 44)) : FilledButton.styleFrom(minimumSize: const Size(0, 44)),
          onPressed: () => Navigator.pop(context, true),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return ok == true;
}

/// Pide un texto (motivo, nota). Devuelve null si se cancela.
Future<String?> textDialog(
  BuildContext context, {
  required String title,
  required String label,
  required String confirmLabel,
  bool required = false,
  int minLength = 0,
  bool destructive = false,
}) {
  return showDialog<String>(
    context: context,
    builder: (context) => _TextDialog(
      title: title,
      label: label,
      confirmLabel: confirmLabel,
      required: required,
      minLength: minLength,
      destructive: destructive,
    ),
  );
}

class _TextDialog extends StatefulWidget {
  const _TextDialog({
    required this.title,
    required this.label,
    required this.confirmLabel,
    required this.required,
    required this.minLength,
    required this.destructive,
  });

  final String title;
  final String label;
  final String confirmLabel;
  final bool required;
  final int minLength;
  final bool destructive;

  @override
  State<_TextDialog> createState() => _TextDialogState();
}

class _TextDialogState extends State<_TextDialog> {
  final _form = GlobalKey<FormState>();
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(widget.title),
      content: Form(
        key: _form,
        child: TextFormField(
          controller: _text,
          autofocus: true,
          maxLines: 3,
          maxLength: 1000,
          decoration: InputDecoration(labelText: widget.label),
          validator: (value) {
            final text = value?.trim() ?? '';
            if (widget.required && text.isEmpty) return t.requiredField;
            if (text.isNotEmpty && text.length < widget.minLength) return t.minLength(widget.minLength);
            return null;
          },
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(t.cancel)),
        FilledButton(
          style: FilledButton.styleFrom(
            minimumSize: const Size(0, 44),
            backgroundColor: widget.destructive ? JorniaColors.rose : null,
          ),
          onPressed: () {
            if (_form.currentState!.validate()) Navigator.pop(context, _text.text.trim());
          },
          child: Text(widget.confirmLabel),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Formatos
// ---------------------------------------------------------------------------

String _locale(BuildContext context) => Localizations.localeOf(context).toLanguageTag();

DateTime? parseDate(String? value) => value == null || value.isEmpty ? null : DateTime.tryParse(value)?.toLocal();

/// «24 dic 2026».
String fmtDate(BuildContext context, String? value) {
  final date = parseDate(value);
  return date == null ? '' : DateFormat.yMMMd(_locale(context)).format(date);
}

/// «jue, 24 dic».
String fmtDayShort(BuildContext context, String? value) {
  final date = parseDate(value);
  return date == null ? '' : DateFormat.MMMEd(_locale(context)).format(date);
}

/// Intervalo de fechas: «24 dic 2026» o «24 dic 2026 – 31 dic 2026».
String fmtDateRange(BuildContext context, String? start, String? end) {
  final from = fmtDate(context, start);
  if (end == null || end == start) return from;
  return '$from – ${fmtDate(context, end)}';
}

/// «09:00».
String fmtTime(String? value) {
  final date = parseDate(value);
  return date == null ? '' : DateFormat.Hm().format(date);
}

/// «24 dic 2026, 09:00».
String fmtMoment(BuildContext context, String? value) {
  final date = parseDate(value);
  return date == null ? '' : '${DateFormat.yMMMd(_locale(context)).format(date)}, ${DateFormat.Hm().format(date)}';
}

/// «diciembre de 2026» a partir de «2026-12».
String fmtMonth(BuildContext context, String month) {
  final date = DateTime.tryParse('$month-01');
  if (date == null) return month;
  final text = DateFormat.yMMMM(_locale(context)).format(date);
  return text.isEmpty ? text : text[0].toUpperCase() + text.substring(1);
}

/// «2026-12» para la API.
String apiMonth(DateTime date) => DateFormat('yyyy-MM').format(date);

/// «2026-12-24» para la API.
String apiDate(DateTime date) => DateFormat('yyyy-MM-dd').format(date);

String fmtDuration(BuildContext context, int? minutes) {
  final m = minutes ?? 0;
  return AppLocalizations.of(context).hoursMinutes(m ~/ 60, m % 60);
}

/// 11 → «11», 1.5 → «1,5».
String fmtNumber(BuildContext context, Object? value) {
  final n = value is num ? value : num.tryParse('$value') ?? 0;
  if (n == n.roundToDouble()) return '${n.toInt()}';
  return NumberFormat('#,##0.#', _locale(context)).format(n);
}

/// «#3B82F6» → Color.
Color? parseColor(String? hex) {
  if (hex == null) return null;
  final clean = hex.replaceFirst('#', '');
  if (clean.length != 6) return null;
  final value = int.tryParse(clean, radix: 16);
  return value == null ? null : Color(0xFF000000 | value);
}

// ---------------------------------------------------------------------------
// Piezas comunes
// ---------------------------------------------------------------------------

/// Pinta un AsyncValue: cargando, error con «Reintentar» o los datos.
/// Todo el contenido se puede refrescar deslizando hacia abajo.
class AsyncBody<T> extends StatelessWidget {
  const AsyncBody({super.key, required this.value, required this.onRefresh, required this.builder});

  final AsyncValue<T> value;
  final Future<void> Function() onRefresh;
  final Widget Function(T data) builder;

  @override
  Widget build(BuildContext context) {
    return value.when(
      skipLoadingOnRefresh: true,
      skipLoadingOnReload: true,
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => ErrorRetry(message: '$error', onRetry: onRefresh),
      data: (data) => RefreshIndicator(onRefresh: onRefresh, child: builder(data)),
    );
  }
}

class ErrorRetry extends StatelessWidget {
  const ErrorRetry({super.key, required this.message, required this.onRetry});

  final String message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return RefreshIndicator(
      onRefresh: onRetry,
      child: ListView(padding: const EdgeInsets.all(24), children: [
        const SizedBox(height: 40),
        const Icon(Icons.cloud_off_outlined, size: 48, color: Colors.black38),
        const SizedBox(height: 12),
        Text(message, textAlign: TextAlign.center),
        const SizedBox(height: 16),
        Center(child: OutlinedButton(style: OutlinedButton.styleFrom(minimumSize: const Size(160, 44)), onPressed: onRetry, child: Text(t.retry))),
      ]),
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 24),
        child: Column(children: [
          Icon(icon, size: 44, color: Colors.black26),
          const SizedBox(height: 10),
          Text(text, textAlign: TextAlign.center, style: const TextStyle(color: Colors.black54)),
        ]),
      );
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.trailing});

  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 20, bottom: 8),
        child: Row(children: [
          Expanded(child: Text(text, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700))),
          ?trailing,
        ]),
      );
}

/// Color de un estado (ausencias, fichajes, material…).
Color statusColor(String? status) => switch (status) {
      'pendiente' || 'pendiente_aprobacion' || 'abierto' => const Color(0xFFD97706),
      'aprobada' || 'entregada' || 'completo' || 'aprobado' || 'asignado' || 'activo' => JorniaColors.emerald,
      'rechazada' || 'rechazado' || 'anulada' => JorniaColors.rose,
      _ => Colors.blueGrey,
    };

class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.label, this.status, this.color});

  final String label;
  final String? status;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = color ?? statusColor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: c.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(20)),
      child: Text(label, style: TextStyle(color: c, fontSize: 12, fontWeight: FontWeight.w600)),
    );
  }
}

/// Caja roja con los errores de un formulario.
class FormErrorBox extends StatelessWidget {
  const FormErrorBox({super.key, required this.messages});

  final List<String> messages;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: JorniaColors.rose.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: JorniaColors.rose.withValues(alpha: 0.4)),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [for (final m in messages) Text(m)]),
      );
}

/// Mensajes de un error de la API: los de cada campo o, si no hay, el general.
List<String> errorMessages(ApiException error) {
  final all = error.errors.values.expand((e) => e).toSet().toList();
  return all.isEmpty ? [error.message] : all;
}

/// Fila «etiqueta: valor» de las fichas de detalle.
class InfoRow extends StatelessWidget {
  const InfoRow(this.label, this.value, {super.key});

  final String label;
  final String? value;

  @override
  Widget build(BuildContext context) {
    if (value == null || value!.trim().isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SizedBox(width: 120, child: Text(label, style: const TextStyle(color: Colors.black54))),
        Expanded(child: Text(value!, style: const TextStyle(fontWeight: FontWeight.w500))),
      ]),
    );
  }
}

class StatTile extends StatelessWidget {
  const StatTile({super.key, required this.label, required this.value, this.color});

  final String label;
  final String value;
  final Color? color;

  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label, style: const TextStyle(color: Colors.black54, fontSize: 13)),
            const SizedBox(height: 4),
            Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: color)),
          ]),
        ),
      );
}

/// Selector de mes: «‹ diciembre de 2026 ›».
class MonthSwitcher extends StatelessWidget {
  const MonthSwitcher({super.key, required this.month, required this.onChanged});

  /// «2026-12».
  final String month;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final date = DateTime.parse('$month-01');
    return Row(children: [
      IconButton(icon: const Icon(Icons.chevron_left), onPressed: () => onChanged(apiMonth(DateTime(date.year, date.month - 1)))),
      Expanded(child: Text(fmtMonth(context, month), textAlign: TextAlign.center, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600))),
      IconButton(icon: const Icon(Icons.chevron_right), onPressed: () => onChanged(apiMonth(DateTime(date.year, date.month + 1)))),
    ]);
  }
}

// ---------------------------------------------------------------------------
// Listados paginados ({data, meta})
// ---------------------------------------------------------------------------

/// Lista que pide más páginas al llegar al final. Cambia [reloadKey] para
/// volver a cargarla desde la primera página.
class PagedList extends StatefulWidget {
  const PagedList({
    super.key,
    required this.load,
    required this.itemBuilder,
    required this.empty,
    this.headerBuilder,
    this.padding = const EdgeInsets.fromLTRB(16, 8, 16, 96),
  });

  final Future<Map<String, dynamic>> Function(int page) load;
  final Widget Function(BuildContext context, Map<String, dynamic> item) itemBuilder;

  /// Cabecera construida con la primera página (totales, pestañas…).
  final Widget Function(BuildContext context, Map<String, dynamic> firstPage)? headerBuilder;
  final Widget empty;
  final EdgeInsets padding;

  @override
  State<PagedList> createState() => PagedListState();
}

class PagedListState extends State<PagedList> {
  final _items = <Map<String, dynamic>>[];
  Map<String, dynamic>? _first;
  int _page = 0;
  int _lastPage = 1;
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    reload();
  }

  @override
  void didUpdateWidget(covariant PagedList oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.key != widget.key) reload();
  }

  Future<void> reload() async {
    setState(() {
      _items.clear();
      _first = null;
      _page = 0;
      _lastPage = 1;
      _error = null;
    });
    await _more();
  }

  Future<void> _more() async {
    if (_loading || _page >= _lastPage) return;
    setState(() => _loading = true);
    try {
      final response = await widget.load(_page + 1);
      if (!mounted) return;
      final meta = response['meta'] as Map<String, dynamic>?;
      setState(() {
        _first ??= response;
        _page = meta?['current_page'] as int? ?? _page + 1;
        _lastPage = meta?['last_page'] as int? ?? _page;
        _items.addAll((response['data'] as List? ?? const []).cast<Map<String, dynamic>>());
      });
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_first == null && _error != null) return ErrorRetry(message: _error!, onRetry: reload);
    if (_first == null) return const Center(child: CircularProgressIndicator());

    final header = widget.headerBuilder?.call(context, _first!);
    final hasMore = _page < _lastPage;

    return RefreshIndicator(
      onRefresh: reload,
      child: NotificationListener<ScrollNotification>(
        onNotification: (n) {
          if (n.metrics.pixels > n.metrics.maxScrollExtent - 300) _more();
          return false;
        },
        child: ListView(
          padding: widget.padding,
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            ?header,
            if (_items.isEmpty) widget.empty,
            for (final item in _items) widget.itemBuilder(context, item),
            if (hasMore || _loading)
              const Padding(padding: EdgeInsets.all(16), child: Center(child: CircularProgressIndicator())),
            if (_error != null && _items.isNotEmpty)
              Padding(padding: const EdgeInsets.all(8), child: Text(_error!, textAlign: TextAlign.center, style: const TextStyle(color: JorniaColors.rose))),
          ],
        ),
      ),
    );
  }
}
