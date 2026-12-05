import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';

import 'profile_state.dart';

/// Фотография из временной папки камеры копируется в документы приложения.
Future<void> takePhoto(BuildContext context) async {
  final status = await Permission.camera.request();
  if (!context.mounted) return;
  if (status.isPermanentlyDenied) {
    final open = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Разрешить камеру в настройках?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Отмена')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Открыть')),
        ],
      ),
    );
    if (open == true) await openAppSettings();
    return;
  }
  if (!status.isGranted) {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Доступ к камере закрыт')));
    return;
  }
  final photo = await ImagePicker().pickImage(source: ImageSource.camera);
  if (photo == null) return;
  final dir = await getApplicationDocumentsDirectory();
  final file = await File(photo.path)
      .copy('${dir.path}/profile-${DateTime.now().millisecondsSinceEpoch}.jpg');
  if (context.mounted) await context.read<ProfileState>().setPhoto(file.path);
}
