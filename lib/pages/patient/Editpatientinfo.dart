import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:senior/Services/auth/auth_services.dart';

class EditPatientInfo extends StatefulWidget {
  final String uid;
  const EditPatientInfo({required this.uid, Key? key}) : super(key: key);

  @override
  _EditPatientInfoState createState() => _EditPatientInfoState();
}

class _EditPatientInfoState extends State<EditPatientInfo> {
  final AuthService _authService = AuthService();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _profession = TextEditingController();
  List<File> _medicalRecords = [];
  File? _profileImage;

  @override
  void initState() {
    super.initState();
    _loadProfileData();
  }

  Future<void> _loadProfileData() async {
    var userDoc = await _authService.getUserDocument(widget.uid);
    setState(() {
      _nameController.text = userDoc['displayName'] ?? '';
      _medicalRecords = List<File>.from(userDoc['medicalRecords'] ?? []);
      _profession.text = userDoc['profession'] ?? "unknown";
    });
  }

  Future<void> _pickImage(ImageSource source, bool isProfileImage) async {
    final pickedFile = await ImagePicker().pickImage(source: source);

    if (pickedFile != null) {
      setState(() {
        if (isProfileImage) {
          _profileImage = File(pickedFile.path);
        } else {
          _medicalRecords.add(File(pickedFile.path));
        }
      });

      if (isProfileImage) {
        await _authService.uploadProfilePicture(_profileImage!);
      } else {
        await _authService.updateMedicalRecords(widget.uid, [File(pickedFile.path)]);
      }
    }
  }

  Future<void> _saveProfile() async {
    await _authService.updateUserName(widget.uid, _nameController.text);
    await _authService.updateProfession(widget.uid, _profession.text);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Patient Info')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            const SizedBox(height: 20),
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Name'),
            ),
            TextField(
              controller: _profession,
              decoration: const InputDecoration(labelText: 'profession'),
            ),



            //---------------medic list
            const SizedBox(height: 20),
            const Text('Medical Records', style: TextStyle(fontSize: 18)),
            const SizedBox(height: 10),
            SizedBox(
              height: 100,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: _medicalRecords.map((file) {
                  return GestureDetector(
                    onLongPress: () {
                      setState(() {
                        _medicalRecords.remove(file);
                      });
                    },
                    child: Image.file(file),
                  );
                }).toList(),
              ),
            ),
            ElevatedButton(
              onPressed: () => _pickImage(ImageSource.gallery, false),
              child: const Text('Add Medical Record'),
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
