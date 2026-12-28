import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Picks photos and keeps a copy in the app's own folder. The database stores
/// only the file name.
class PhotoService {
  PhotoService._();

  static final PhotoService instance = PhotoService._();

  late Directory _folder;

  /// Called once from the splash screen, before any photo is shown.
  Future<void> init() async {
    final documents = await getApplicationDocumentsDirectory();
    _folder = Directory(p.join(documents.path, 'photos'));
    await _folder.create(recursive: true);
  }

  /// Opens the gallery. Returns the saved file name, or null if cancelled.
  Future<String?> pick() async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 1000,
      maxHeight: 1000,
      imageQuality: 85,
    );
    if (picked == null) return null;
    final name =
        '${DateTime.now().microsecondsSinceEpoch}${p.extension(picked.path)}';
    await File(picked.path).copy(p.join(_folder.path, name));
    return name;
  }

  ImageProvider<Object>? image(String? name) {
    if (name == null) return null;
    return FileImage(File(p.join(_folder.path, name)));
  }
}
