import 'dart:convert';
import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

import '../models/app_appearance.dart';
import '../models/business_profile.dart';

abstract class SettingsRepository {
  Future<BusinessProfile> loadProfile(String uid);
  Future<void> saveProfile(String uid, BusinessProfile profile);
  Future<String> saveAvatar(String uid, XFile photo);
  Future<AppAppearance> loadAppearance();
  Future<void> saveAppearance(AppAppearance appearance);
}

/// Almacenamiento local independiente de SQLite, reemplazable por un backend.
class FileSettingsRepository implements SettingsRepository {
  FileSettingsRepository({this.rootDirectory});

  final Directory? rootDirectory;

  Future<Directory> _root() async =>
      rootDirectory ?? await getApplicationDocumentsDirectory();

  String _safeUid(String uid) {
    if (uid.isEmpty) {
      throw ArgumentError('Usuario no válido.');
    }
    return base64Url.encode(utf8.encode(uid)).replaceAll('=', '');
  }

  Future<Directory> _userFolder(String uid) async {
    final root = await _root();
    return Directory(path.join(root.path, 'stockly_profiles', _safeUid(uid)));
  }

  Future<File> _profileFile(String uid) async =>
      File(path.join((await _userFolder(uid)).path, 'profile.json'));

  @override
  Future<BusinessProfile> loadProfile(String uid) async {
    final file = await _profileFile(uid);
    if (!await file.exists()) {
      return const BusinessProfile();
    }
    final json = jsonDecode(await file.readAsString()) as Map<String, dynamic>;
    return BusinessProfile.fromJson(json);
  }

  @override
  Future<void> saveProfile(String uid, BusinessProfile profile) async {
    final file = await _profileFile(uid);
    await file.parent.create(recursive: true);
    await file.writeAsString(jsonEncode(profile.toJson()), flush: true);
  }

  @override
  Future<String> saveAvatar(String uid, XFile photo) async {
    final folder = await _userFolder(uid);
    await folder.create(recursive: true);
    final extension = path.extension(photo.name).toLowerCase();
    final safeExtension = ['.png', '.jpg', '.jpeg', '.webp'].contains(extension)
        ? extension
        : '.jpg';
    final file = File(
      path.join(
        folder.path,
        'avatar_${DateTime.now().microsecondsSinceEpoch}$safeExtension',
      ),
    );
    await file.writeAsBytes(await photo.readAsBytes(), flush: true);
    return file.path;
  }

  Future<File> _appearanceFile() async =>
      File(path.join((await _root()).path, 'stockly_appearance.json'));

  @override
  Future<AppAppearance> loadAppearance() async {
    final file = await _appearanceFile();
    if (!await file.exists()) {
      return const AppAppearance();
    }
    final json = jsonDecode(await file.readAsString()) as Map<String, dynamic>;
    return AppAppearance.fromJson(json);
  }

  @override
  Future<void> saveAppearance(AppAppearance appearance) async {
    final file = await _appearanceFile();
    await file.parent.create(recursive: true);
    await file.writeAsString(jsonEncode(appearance.toJson()), flush: true);
  }
}
