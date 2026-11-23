import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models/business_profile.dart';
import '../repositories/settings_repository.dart';
import '../services/auth_error_message.dart';
import '../services/auth_service.dart';
import 'profile_avatar.dart';
import 'profile_security_actions.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, required this.auth, required this.settings});

  final AuthService auth;
  final SettingsRepository settings;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _form = GlobalKey<FormState>();
  final _owner = TextEditingController();
  final _business = TextEditingController();
  BusinessProfile _profile = const BusinessProfile();
  XFile? _picked;
  bool _loading = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final value = await widget.settings.loadProfile(widget.auth.userId!);
      if (!mounted) {
        return;
      }
      _profile = value;
      _owner.text = widget.auth.userName ?? value.ownerName;
      _business.text = value.businessName;
    } catch (_) {
      if (mounted) {
        _message('No se pudo cargar el perfil.');
      }
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  void _message(String value) =>
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(value)));

  Future<void> _save() async {
    if (_saving || !_form.currentState!.validate()) {
      return;
    }
    setState(() => _saving = true);
    try {
      final uid = widget.auth.userId!;
      final avatar = _picked == null
          ? _profile.avatarPath
          : await widget.settings.saveAvatar(uid, _picked!);
      final updated = BusinessProfile(
        ownerName: _owner.text.trim(),
        businessName: _business.text.trim(),
        avatarPath: avatar,
      );
      await widget.auth.updateName(updated.ownerName);
      await widget.settings.saveProfile(uid, updated);
      if (!mounted) {
        return;
      }
      _message('Perfil guardado.');
      Navigator.pop(context);
    } catch (error) {
      if (mounted) {
        _message(
          error is StateError ? error.message : authErrorMessage(error),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  @override
  void dispose() {
    _owner.dispose();
    _business.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Mi perfil')),
    body: _loading
        ? const Center(child: CircularProgressIndicator())
        : Form(
            key: _form,
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                ProfileAvatar(
                  imagePath: _picked?.path ?? _profile.avatarPath,
                  enabled: !_saving,
                  onPhotoSelected: (photo) => setState(() => _picked = photo),
                  onRemove: () => setState(() {
                    _picked = null;
                    _profile = _profile.copyWith(removeAvatar: true);
                  }),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  key: const Key('profile-name'),
                  controller: _owner,
                  decoration: const InputDecoration(labelText: 'Tu nombre'),
                  validator: (value) => (value?.trim().isEmpty ?? true)
                      ? 'Introduce tu nombre.'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  key: const Key('business-name'),
                  controller: _business,
                  decoration: const InputDecoration(
                    labelText: 'Nombre del negocio',
                  ),
                  validator: (value) => (value?.trim().isEmpty ?? true)
                      ? 'Introduce el nombre de tu negocio.'
                      : null,
                ),
                const SizedBox(height: 12),
                ProfileSecurityActions(auth: widget.auth, enabled: !_saving),
                const SizedBox(height: 12),
                FilledButton(
                  key: const Key('save-profile'),
                  onPressed: _saving ? null : _save,
                  child: Text(_saving ? 'Guardando…' : 'Guardar perfil'),
                ),
              ],
            ),
          ),
  );
}
