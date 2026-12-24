import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/files.dart';
import '../../core/providers.dart';
import '../../core/theme.dart';
import '../../core/ui.dart';
import '../../l10n/app_localizations.dart';

/// Documentos que el usuario puede ver (GET /documents). Al tocar uno se
/// descarga y se abre con la app del móvil.
class DocumentsScreen extends ConsumerStatefulWidget {
  const DocumentsScreen({super.key});

  @override
  ConsumerState<DocumentsScreen> createState() => _DocumentsScreenState();
}

class _DocumentsScreenState extends ConsumerState<DocumentsScreen> {
  final _search = TextEditingController();
  Timer? _debounce;
  String _query = '';
  String? _category;
  List<Map<String, dynamic>> _categories = const [];

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  void _onSearch(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      if (mounted && value.trim() != _query) setState(() => _query = value.trim());
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final api = ref.watch(apiProvider);

    return Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
        child: TextField(
          controller: _search,
          onChanged: _onSearch,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: t.searchDocuments,
            prefixIcon: const Icon(Icons.search),
            isDense: true,
            suffixIcon: _search.text.isEmpty
                ? null
                : IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () {
                      _search.clear();
                      setState(() => _query = '');
                    },
                  ),
          ),
        ),
      ),
      if (_categories.isNotEmpty)
        SizedBox(
          height: 52,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            children: [
              Padding(
                padding: const EdgeInsets.only(right: 6),
                child: ChoiceChip(label: Text(t.filterAll), selected: _category == null, onSelected: (_) => setState(() => _category = null)),
              ),
              for (final c in _categories)
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ChoiceChip(
                    label: Text(c['label'] as String? ?? ''),
                    selected: _category == c['key'],
                    onSelected: (_) => setState(() => _category = c['key'] as String?),
                  ),
                ),
            ],
          ),
        ),
      Expanded(
        child: PagedList(
          key: ValueKey('$_query|$_category'),
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          load: (page) async {
            final response = await api.get('/documents', query: {if (_query.isNotEmpty) 'q': _query, 'categoria': ?_category, 'page': page});
            final categories = (response['categories'] as List? ?? const []).cast<Map<String, dynamic>>();
            if (_categories.isEmpty && categories.isNotEmpty && mounted) setState(() => _categories = categories);
            return response;
          },
          empty: EmptyState(icon: Icons.folder_open_outlined, text: _query.isEmpty && _category == null ? t.noDocuments : t.noResults),
          itemBuilder: (context, doc) => _DocumentTile(doc: doc),
        ),
      ),
    ]);
  }
}

class _DocumentTile extends ConsumerWidget {
  const _DocumentTile({required this.doc});

  final Map<String, dynamic> doc;

  IconData get _icon {
    final mime = doc['mime_type'] as String? ?? '';
    if (mime.contains('pdf')) return Icons.picture_as_pdf_outlined;
    if (mime.startsWith('image/')) return Icons.image_outlined;
    if (mime.contains('sheet') || mime.contains('excel')) return Icons.table_chart_outlined;
    if (mime.contains('word') || mime.contains('document')) return Icons.article_outlined;
    return Icons.insert_drive_file_outlined;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final employee = doc['employee'] as Map<String, dynamic>?;
    final expires = doc['expires_at'] as String?;
    final expired = expires != null && (parseDate(expires)?.isBefore(DateTime.now()) ?? false);
    final size = doc['size_kb'] as int? ?? 0;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Card(
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          leading: CircleAvatar(backgroundColor: JorniaColors.indigo.withValues(alpha: 0.1), child: Icon(_icon, color: JorniaColors.indigo)),
          title: Text(doc['title'] as String? ?? '', style: const TextStyle(fontWeight: FontWeight.w600)),
          subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            if ((doc['description'] as String?)?.isNotEmpty ?? false) Text(doc['description'] as String, maxLines: 2, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 4),
            Wrap(spacing: 6, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
              StatusChip(label: doc['category_label'] as String? ?? '', color: JorniaColors.indigo),
              if (doc['is_confidential'] == true) StatusChip(label: t.confidential, color: JorniaColors.rose),
              if (employee != null) Text('${employee['full_name']}', style: const TextStyle(fontSize: 12)),
              Text(size >= 1024 ? '${(size / 1024).toStringAsFixed(1)} MB' : '$size KB', style: const TextStyle(fontSize: 12, color: Colors.black45)),
              if (expires != null)
                Text(
                  expired ? t.expiredOn(fmtDate(context, expires)) : t.expiresOn(fmtDate(context, expires)),
                  style: TextStyle(fontSize: 12, color: expired ? JorniaColors.rose : Colors.black45),
                ),
            ]),
          ]),
          trailing: const Icon(Icons.download_outlined),
          onTap: () => downloadAndOpen(context, ref.read(apiProvider), '/documents/${doc['id']}/download', fallbackName: doc['original_name'] as String?),
        ),
      ),
    );
  }
}
