import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

class LocalProfile {
  const LocalProfile({required this.name, required this.email});

  final String name;
  final String email;

  Map<String, String> toJson() => {'name': name, 'email': email};

  factory LocalProfile.fromJson(Map<String, dynamic> json) => LocalProfile(
    name: json['name'] as String,
    email: json['email'] as String,
  );
}

abstract class PreviewAuthStore {
  Future<LocalProfile?> loadProfile();
  Future<void> saveProfile(LocalProfile profile);
}

class FilePreviewAuthStore implements PreviewAuthStore {
  const FilePreviewAuthStore({this.directory});

  final Directory? directory;

  Future<File> _profileFile() async {
    final folder = directory ?? await getApplicationDocumentsDirectory();
    return File(
      '${folder.path}${Platform.pathSeparator}tripcircle_profile.json',
    );
  }

  @override
  Future<LocalProfile?> loadProfile() async {
    final file = await _profileFile();
    if (!await file.exists()) return null;
    return LocalProfile.fromJson(
      jsonDecode(await file.readAsString()) as Map<String, dynamic>,
    );
  }

  @override
  Future<void> saveProfile(LocalProfile profile) async {
    final file = await _profileFile();
    await file.writeAsString(jsonEncode(profile.toJson()), flush: true);
  }
}
