import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';

import '../models/app_appearance.dart';
import '../models/business_profile.dart';
import '../services/product_image_service.dart';
import 'settings_repository.dart';

class FirestoreSettingsRepository implements SettingsRepository {
  FirestoreSettingsRepository(
    this.db,
    this.auth, {
    FileSettingsRepository? legacy,
  }) : legacy = legacy ?? FileSettingsRepository();

  final FirebaseFirestore db;
  final FirebaseAuth auth;
  final FileSettingsRepository legacy;

  DocumentReference<Map<String, dynamic>> _settings(String uid) =>
      db.collection('users').doc(uid).collection('meta').doc('settings');

  @override
  Future<BusinessProfile> loadProfile(String uid) async {
    final doc = await _settings(uid).get();
    if (doc.data()?['profile'] case final Map<String, dynamic> data) {
      return BusinessProfile.fromJson(data);
    }
    final old = await legacy.loadProfile(uid);
    if (old.ownerName.isEmpty &&
        old.businessName.isEmpty &&
        old.avatarPath == null) {
      return old;
    }
    var avatar = old.avatarPath;
    if (avatar != null &&
        !avatar.startsWith('users/') &&
        await File(avatar).exists()) {
      avatar = await uploadUserImage(uid, File(avatar));
    }
    final migrated = old.copyWith(avatarPath: avatar);
    await saveProfile(uid, migrated);
    return migrated;
  }

  @override
  Future<void> saveProfile(String uid, BusinessProfile profile) =>
      _settings(uid)
          .set({'profile': profile.toJson()}, SetOptions(merge: true));

  @override
  Future<String> saveAvatar(String uid, XFile photo) =>
      uploadUserImage(uid, File(photo.path));

  @override
  Future<AppAppearance> loadAppearance() async {
    final uid = auth.currentUser?.uid;
    if (uid == null) return const AppAppearance();
    final doc = await _settings(uid).get();
    if (doc.data()?['appearance'] case final Map<String, dynamic> data) {
      return AppAppearance.fromJson(data);
    }
    final old = await legacy.loadAppearance();
    await saveAppearance(old);
    return old;
  }

  @override
  Future<void> saveAppearance(AppAppearance appearance) async {
    final uid = auth.currentUser?.uid;
    if (uid == null) {
      throw StateError('Inicia sesión para guardar preferencias.');
    }
    await _settings(uid)
        .set({'appearance': appearance.toJson()}, SetOptions(merge: true));
  }
}
