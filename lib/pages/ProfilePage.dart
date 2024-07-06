import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:senior/Services/auth/auth_services.dart';
import 'patient/PatientInfo.dart';
import 'package:senior/style/AppColors.dart';
import 'doctor/DocInfo.dart';


class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  _ProfilePageState createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final AuthService _authService = AuthService();
  File? _image;
  String? _imageUrl;

  @override
  void initState() {
    super.initState();
    _loadProfileImage();
  }
  //simply gets the profile image url from the firebase document
  Future<void> _loadProfileImage() async {
    User? user = _authService.currentUser;
    if (user != null) {
      DocumentSnapshot userDoc = await _authService.getUserDocument(user.uid);
      setState(() {
        _imageUrl = userDoc['photoUrl'] ;
      });
    }
  }

  //a way for user to take a photo for his profile picture (the ratio is bad on the emulator but it works if u decide to install the app on phone)
  Future<void> _pickImage(ImageSource source) async {
    final pickedFile = await ImagePicker().pickImage(source: source);

    if (pickedFile != null) {
      setState(() {
        _image = File(pickedFile.path);
      });
      await _uploadImage();
    }
  }

  // uploading image from device storage to use as a profile picture
  Future<void> _uploadImage() async {
    try {
      if (_image == null) return;

      await _authService.uploadProfilePicture(_image!);

      setState(() {
        _imageUrl = _authService.currentUser!.photoURL;
      });
    } catch (e) {
      print('Error uploading image: $e');
    }
  }

  void _showImageSourceSelection() {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return SafeArea(
          child: Wrap(
            children: <Widget>[
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('Gallery'),
                onTap: () {
                  Navigator.of(context).pop();
                  _pickImage(ImageSource.gallery);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_camera),
                title: const Text('Camera'),
                onTap: () {
                  Navigator.of(context).pop();
                  _pickImage(ImageSource.camera);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _navigateToInfoPage() async {
    User? user = _authService.currentUser;
    if (user != null) {
      DocumentSnapshot userDoc = await _authService.getUserDocument(user.uid);
      final role = userDoc['role'];
      //simply to link the info thats on the screen depending on if the user is a doctor / patient
      if (role == 'doctor') {
        Navigator.of(context).push(MaterialPageRoute(builder: (context) => DoctorInfo(uid: _authService.currentUser!.uid,isfromprofile: true,)));
      } else {
        Navigator.of(context).push(MaterialPageRoute(builder: (context) => PatientInfo(uid: _authService.currentUser!.uid,isfromprofile: true,)));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text("Profile",style: TextStyle(color: AppColors.bt),),
      ),
      body: Center(
        child: Column(
          children: [
            const SizedBox(height: 20),
            GestureDetector(
              onTap: _showImageSourceSelection,
              child: CircleAvatar(
                radius: 75,
                backgroundImage: _imageUrl != null
                    ? NetworkImage(_imageUrl!)
                    : const AssetImage("assets/img/ogskel2.png") as ImageProvider,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              _authService.currentUser?.displayName ?? '',
              style: const TextStyle(color: AppColors.wt, fontSize: 20),
            ),
            const Divider(thickness: 2, color: AppColors.primary),
            const SizedBox(height: 20),
            ListTile(
              onTap: _navigateToInfoPage,
              title: const Text('Info', style: TextStyle(color: Colors.white, fontSize: 18)),
              leading: const Icon(Icons.person),
            ),
            ListTile(
              onTap: () {
                _authService.logout();
              },
              title: const Text('Logout', style: TextStyle(color: Colors.white, fontSize: 18)),
              leading: const Icon(Icons.logout),
            )
          ],
        ),
      ),
    );
  }
}
