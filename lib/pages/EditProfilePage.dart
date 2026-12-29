import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../Services/auth/auth_services.dart';
import '../Services/user/user_service.dart';
import '../component/UserAvatar.dart';
import '../models/app_user.dart';
import '../utils/helpers.dart';

/// Edit screen for doctors, caretakers and patients (replaces the three
/// near-identical edit pages). Which fields appear depends on the role:
///  - everyone:   name, profession, profile picture
///  - doctor/CT:  "about" text
///  - doctor:     degree pictures
///  - patient:    medical record pictures
/// Pictures are uploaded as soon as they are picked; text is saved on "Save".
class EditProfilePage extends StatefulWidget {
  final String uid;
  const EditProfilePage({super.key, required this.uid});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final _name = TextEditingController();
  final _profession = TextEditingController();
  final _about = TextEditingController();

  late final UserService _users = context.read<UserService>();
  AppUser? _user;
  String? _photoUrl;
  List<String> _images = [];
  bool _busy = false;

  /// Which image list this role edits (null = none).
  UserImages? get _imageKind => _user == null ? null : UserImages.forRole(_user!.role);

  bool get _hasAbout => _user != null && !_user!.isPatient;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final user = await _users.getUser(widget.uid);
    if (!mounted || user == null) return;
    setState(() {
      _user = user;
      _name.text = user.displayName;
      _profession.text = user.profession ?? '';
      _about.text = user.about ?? '';
      _photoUrl = user.photoUrl;
      _images = [...?UserImages.forRole(user.role)?.of(user)];
    });
  }

  /// Runs [action] with the screen locked and shows any error.
  Future<void> _run(Future<void> Function() action) async {
    setState(() => _busy = true);
    try {
      await action();
    } catch (e) {
      if (mounted) showSnack(context, 'Something went wrong: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<File?> _pickFile() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    return picked == null ? null : File(picked.path);
  }

  Future<void> _changeProfilePicture() async {
    final file = await _pickFile();
    if (file == null) return;
    await _run(() async {
      final url = await _users.uploadProfilePicture(widget.uid, file);
      setState(() => _photoUrl = url);
    });
  }

  Future<void> _addImage() async {
    final file = await _pickFile();
    if (file == null) return;
    await _run(() async {
      final url = await _users.addImage(widget.uid, _imageKind!, file);
      setState(() => _images.add(url));
    });
  }

  Future<void> _removeImage(String url) => _run(() async {
        await _users.removeImage(widget.uid, _imageKind!, url);
        setState(() => _images.remove(url));
      });

  Future<void> _save() => _run(() async {
        await _users.updateProfile(
          widget.uid,
          displayName: _name.text.trim(),
          profession: _profession.text.trim(),
          about: _hasAbout ? _about.text.trim() : null,
        );
        if (!mounted) return;
        await context.read<AuthService>().refreshProfile();
        if (mounted) Navigator.of(context).pop(true);
      });

  @override
  void dispose() {
    _name.dispose();
    _profession.dispose();
    _about.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = _user;
    if (user == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Edit Info')),
        body: const LoadingView(),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Edit Info')),
      body: AbsorbPointer(
        absorbing: _busy,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: ListView(
            children: [
              GestureDetector(
                onTap: _changeProfilePicture,
                child: Center(child: UserAvatar(photoUrl: _photoUrl, role: user.role, radius: 75)),
              ),
              if (_busy) const LinearProgressIndicator(),
              const SizedBox(height: 30),
              TextField(controller: _name, decoration: const InputDecoration(labelText: 'Name')),
              TextField(
                controller: _profession,
                decoration: const InputDecoration(labelText: 'Profession'),
              ),
              if (_hasAbout)
                TextField(
                  controller: _about,
                  decoration: const InputDecoration(labelText: 'About'),
                  maxLines: 3,
                ),
              if (_imageKind != null) ..._imageEditor(),
              const SizedBox(height: 20),
              ElevatedButton(onPressed: _save, child: const Text('Save')),
            ],
          ),
        ),
      ),
    );
  }

  /// Title + add button + thumbnails with a small "x" to delete each one.
  List<Widget> _imageEditor() {
    final title = _imageKind!.title;
    return [
      const SizedBox(height: 20),
      Row(
        children: [
          Text(title, style: const TextStyle(fontSize: 18)),
          const Spacer(),
          ElevatedButton(onPressed: _addImage, child: const Icon(Icons.add)),
        ],
      ),
      const SizedBox(height: 10),
      SizedBox(
        height: 100,
        child: ListView(
          scrollDirection: Axis.horizontal,
          children: [
            for (final url in _images)
              Stack(
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: Image.network(url),
                  ),
                  Positioned(
                    top: 0,
                    right: 8,
                    child: GestureDetector(
                      onTap: () => _removeImage(url),
                      child: const CircleAvatar(
                        radius: 12,
                        backgroundColor: Colors.black54,
                        child: Icon(Icons.close, size: 16, color: Colors.white),
                      ),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    ];
  }
}
