import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

/// Keeps map packs as plain files in the app's private storage.
///
/// The map engine reads a file from disk, not from the asset bundle, so a
/// bundled pack is copied out once. Later, downloaded packs will land in the
/// same folder.
class PackStore {
  /// Copies [assetPath] to storage as [fileName] unless an identical-size
  /// copy is already there. Returns the file.
  Future<File> installBundledPack(String assetPath, String fileName) async {
    final dir = await getApplicationSupportDirectory();
    final file = File('${dir.path}/$fileName');
    final data = await rootBundle.load(assetPath);
    final bytes = data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
    if (!await file.exists() || await file.length() != bytes.length) {
      await file.writeAsBytes(bytes, flush: true);
    }
    return file;
  }
}
