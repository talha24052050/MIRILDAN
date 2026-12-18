import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../data/models/entry.dart';

/// Kayıtları JSON olarak dışa aktarır (PRD: veri dışa aktarma).
/// Ses dosyaları dosyaya gömülmez; yalnızca kayıt bilgileri yazılır.
class DataExportService {
  const DataExportService._();

  static const int formatVersion = 1;

  /// Saf fonksiyon: kayıtlardan okunabilir JSON metni üretir.
  static String buildJson(List<Entry> entries, {DateTime? exportedAt}) {
    final data = {
      'app': 'mirildan',
      'formatVersion': formatVersion,
      'exportedAt': (exportedAt ?? DateTime.now()).toUtc().toIso8601String(),
      'entryCount': entries.length,
      'entries': entries
          .map(
            (e) => {
              'createdAt': e.createdAt.toUtc().toIso8601String(),
              'type': e.type.name,
              'color': e.color.name,
              'text': e.text,
              'note': e.note,
              'audioDurationMs': e.audioDurationMs,
              'playCount': e.playCount,
            },
          )
          .toList(),
    };
    return const JsonEncoder.withIndent('  ').convert(data);
  }

  /// JSON dosyasını geçici klasöre yazar ve paylaşım sayfasını açar.
  static Future<void> shareAsFile(List<Entry> entries) async {
    final dir = await getTemporaryDirectory();
    final stamp = DateTime.now().millisecondsSinceEpoch;
    final file = File('${dir.path}/mirildan_export_$stamp.json');
    await file.writeAsString(buildJson(entries));
    await SharePlus.instance.share(
      ShareParams(files: [XFile(file.path, mimeType: 'application/json')]),
    );
  }
}
