import 'dart:io';

import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';

import '../l10n/app_localizations.dart';
import 'api_client.dart';
import 'ui.dart';

/// Descarga un fichero de la API y lo abre con la app del sistema
/// (visor de PDF, fotos…). Se guarda en la carpeta temporal del móvil.
Future<void> downloadAndOpen(BuildContext context, ApiClient api, String path, {String? fallbackName}) async {
  final t = AppLocalizations.of(context);
  showSnack(context, t.downloading);
  try {
    final file = await api.download(path);
    final name = _safeName(file.filename ?? fallbackName ?? 'documento');
    final dir = await getTemporaryDirectory();
    final target = File('${dir.path}/$name');
    await target.writeAsBytes(file.bytes, flush: true);
    final result = await OpenFilex.open(target.path);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    if (result.type != ResultType.done) showSnack(context, t.cannotOpenFile, error: true);
  } on ApiException catch (e) {
    if (context.mounted) showSnack(context, e.message, error: true);
  }
}

String _safeName(String name) => name.replaceAll(RegExp(r'[\\/:*?"<>|]'), '_');

/// Elige un justificante (PDF, JPG o PNG) y lo prepara para enviarlo.
/// Devuelve null si se cancela.
Future<MultipartFile?> pickAttachment() async {
  final file = await FilePicker.pickFile(type: FileType.custom, allowedExtensions: const ['pdf', 'jpg', 'jpeg', 'png']);
  if (file == null) return null;
  return MultipartFile.fromBytes(await file.readAsBytes(), filename: file.name);
}
