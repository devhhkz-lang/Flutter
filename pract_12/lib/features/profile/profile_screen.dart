import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';

import '../settings/settings_model.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _busy = false;

  void _message(String text) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
    }
  }

  Future<void> _showCameraSettings() async {
    final open = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Camera access is off'),
        content: const Text(
          'Allow camera access in Settings, or choose a photo from your gallery.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Open settings'),
          ),
        ],
      ),
    );
    if (open == true && mounted && !await openAppSettings()) {
      _message('Could not open Settings.');
    }
  }

  Future<bool> _requestCamera() async {
    // Разрешение запрашиваем только по нажатию Take photo.
    final status = await Permission.camera.request();
    if (!mounted) return false;
    switch (status) {
      case PermissionStatus.granted:
        return true;
      case PermissionStatus.denied:
        _message('Camera access denied. You can still choose a photo.');
      case PermissionStatus.permanentlyDenied:
        await _showCameraSettings();
      case PermissionStatus.restricted:
      case PermissionStatus.limited:
      case PermissionStatus.provisional:
        _message('Camera access is restricted on this device.');
    }
    return false;
  }

  Future<void> _pick(ImageSource source) async {
    if (_busy) return;
    final settings = context.read<SettingsModel>();
    setState(() => _busy = true);

    try {
      if (source == ImageSource.camera && !await _requestCamera()) return;
      if (!mounted) return;
      final photo = await ImagePicker().pickImage(
        source: source,
        maxWidth: 1024,
        imageQuality: 85,
      );
      if (photo == null || !mounted) return;

      // ImagePicker может вернуть временный файл. Копируем его в Documents.
      final directory = await getApplicationDocumentsDirectory();
      final avatar = FileImage(File('${directory.path}/avatar.jpg'));
      await File(photo.path).copy(avatar.file.path);
      await avatar.evict(); // Путь остаётся тем же при замене фотографии.
      await settings.setAvatar(avatar.file.path);
    } on Exception {
      _message('Could not save the photo.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final path = context.watch<SettingsModel>().avatarPath;
    final avatar = path == null ? null : File(path);

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 54,
              foregroundImage: avatar == null ? null : FileImage(avatar),
              child: const Text('U', style: TextStyle(fontSize: 32)),
            ),
            const SizedBox(height: 24),
            OutlinedButton(
              onPressed: _busy ? null : () => _pick(ImageSource.gallery),
              child: const Text('Choose photo'),
            ),
            FilledButton(
              onPressed: _busy ? null : () => _pick(ImageSource.camera),
              child: const Text('Take photo'),
            ),
          ],
        ),
      ),
    );
  }
}
