import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:senior/Services/auth/auth_services.dart';


class EditDocInfo extends StatefulWidget {
  final String uid;
  const EditDocInfo({required this.uid, Key? key}) : super(key: key);

  @override
  _EditDocInfoState createState() => _EditDocInfoState();
}

class _EditDocInfoState extends State<EditDocInfo> {
  final AuthService _authService = AuthService();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _professionController = TextEditingController();
  final TextEditingController _aboutController = TextEditingController();
  File? _profileImage;
  List<File> _degreeImages = [];
  String? _profileImageUrl;

  @override
  void initState() {
    super.initState();
    _loadProfileData();
  }

  Future<void> _loadProfileData() async {
    var userDoc = await _authService.getUserDocument(widget.uid);
    setState(() {
      _nameController.text = userDoc['displayName'] ?? '';
      _professionController.text = userDoc['profession'] ?? '';
      _aboutController.text = userDoc['about'] ?? '';
      _profileImageUrl = userDoc['photoUrl'];
      _degreeImages = List<File>.from(userDoc['degree'] ?? []);
    });
  }

  Future<void> _pickImage(ImageSource source, bool isProfileImage) async {
    final pickedFile = await ImagePicker().pickImage(source: source);

    if (pickedFile != null) {
      setState(() {
        if (isProfileImage) {
          _profileImage = File(pickedFile.path);
        } else {
          _degreeImages.add(File(pickedFile.path));
        }
      });

      if (isProfileImage) {
        await _authService.uploadProfilePicture(_profileImage!);
      } else {
        await _authService.uploadDegreePicture(File(pickedFile.path), widget.uid);
      }
    }
  }

  Future<void> _saveProfile() async {
    await _authService.updateUserName(widget.uid, _nameController.text);
    await _authService.updateProfession(widget.uid, _professionController.text);
    await _authService.updateUserAbout(widget.uid, _aboutController.text);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Doctor Info')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            GestureDetector(
              onTap: () => _pickImage(ImageSource.gallery, true),
              child: CircleAvatar(
                radius: 75,
                backgroundImage: _profileImageUrl != null
                    ? NetworkImage(_profileImageUrl!)
                    : const AssetImage('assets/img/doc2.jpg') as ImageProvider,
              ),
            ),
            const SizedBox(height: 30),
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Name'),
            ),
            TextField(
              controller: _professionController,
              decoration: const InputDecoration(labelText: 'Profession'),
            ),
            TextField(
              controller: _aboutController,
              decoration: const InputDecoration(labelText: 'About'),
              maxLines: 3,
            ),
            const SizedBox(height: 20),
             Row(
               children: [
                 const Text('Degrees', style: TextStyle(fontSize: 18)),
                 const Spacer(),
                 ElevatedButton(
                   onPressed: () => _pickImage(ImageSource.gallery, false),
                   child: const Icon(Icons.add),
                 ),
               ],
             ),
            const SizedBox(height: 10),
            SizedBox(
              height: 100,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: _degreeImages.map((file) {
                  return GestureDetector(
                    onDoubleTap: () async {
                      await _authService.deleteDegreePicture(widget.uid, file.path);
                      setState(() {
                        _degreeImages.remove(file);
                      });
                    },
                    child: Image.file(file),
                  );
                }).toList(),
              ),
            ),

            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _saveProfile,
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }
}
