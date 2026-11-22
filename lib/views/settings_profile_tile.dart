import 'dart:io';

import 'package:flutter/material.dart';

import '../models/business_profile.dart';
import '../services/auth_service.dart';

class SettingsProfileTile extends StatelessWidget {
  const SettingsProfileTile({
    super.key,
    required this.profile,
    required this.auth,
    required this.english,
    required this.onTap,
  });

  final Future<BusinessProfile> profile;
  final AuthService auth;
  final bool english;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => FutureBuilder<BusinessProfile>(
    future: profile,
    builder: (context, snapshot) {
      final value = snapshot.data ?? const BusinessProfile();
      return ListTile(
        key: const Key('settings-profile'),
        leading: CircleAvatar(
          backgroundColor: const Color(0xFFE9F4EF),
          child: value.avatarPath == null
              ? const Icon(Icons.person_outline)
              : ClipOval(
                  child: Image.file(
                    File(value.avatarPath!),
                    width: 42,
                    height: 42,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => const Icon(Icons.person_outline),
                  ),
                ),
        ),
        title: Text(
          value.businessName.isEmpty
              ? (english ? 'My business' : 'Mi negocio')
              : value.businessName,
        ),
        subtitle: Text(
          value.ownerName.isEmpty
              ? (auth.userName ?? (english ? 'My profile' : 'Mi perfil'))
              : value.ownerName,
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      );
    },
  );
}
