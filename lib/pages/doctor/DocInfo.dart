import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:senior/Services/auth/auth_services.dart';
import 'package:senior/pages/doctor/Editdocinfo.dart';
import 'package:senior/style/AppColors.dart';

class DoctorInfo extends StatefulWidget {
  final String uid;
  final bool isfromprofile;
  DoctorInfo({super.key, required this.uid, this.isfromprofile = false});

  @override
  State<DoctorInfo> createState() => _DoctorInfoState();
}

class _DoctorInfoState extends State<DoctorInfo> {
  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthService>(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('info page'),
        actions: [
          if (widget.isfromprofile)
            IconButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => EditDocInfo(uid: widget.uid),
                  ),
                );
              },
              icon: const Icon(Icons.edit),
            ),
        ],
      ),
      body: FutureBuilder<DocumentSnapshot>(
        future: auth.getUserDocument(widget.uid),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          } else {
            final data = snapshot.data!.data() as Map<String, dynamic>?;
            if (data == null) {
              return const Center(child: Text("No data found"));
            }
            final displayName = data['displayName'] ?? 'No name';
            final profession = data['profession'] ?? 'No profession';
            final photoURL = data['photoUrl'] ?? 'assets/img/doc2.jpg'; // Default pfp
            final about = data['about'] ?? '';
            final degrees = data['degrees'] as List<dynamic>? ?? [];

            return SingleChildScrollView(
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 15),
                            child: CircleAvatar(
                              radius: 70,
                              backgroundImage: photoURL.startsWith('http')
                                  ? NetworkImage(photoURL)
                                  : AssetImage(photoURL) as ImageProvider,
                            ),
                          ),
                        ],
                      ),
                      Column(
                        children: [
                          Text(
                            displayName,
                            style: const TextStyle(color: AppColors.txt, fontSize: 20),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            profession,
                            style: const TextStyle(color: AppColors.txt, fontSize: 16),
                          ),
                          const SizedBox(height: 10),
                        ],
                      ),
                    ],
                  ),
                  const Divider(thickness: 2, color: Colors.white),
                  const SizedBox(height: 10),
                  const Align(
                    alignment: Alignment.topLeft,
                    child: Text('About :', style: TextStyle(color: Colors.white, fontSize: 20)),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    child: Container(
                      constraints: const BoxConstraints(minWidth: double.infinity, minHeight: 150),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        color: Colors.white10,
                      ),
                      child: Text(
                        about, // Add any "About" information here if available
                        style: const TextStyle(fontSize: 20),
                      ),
                    ),
                  ),
                  const Align(
                    alignment: Alignment.topLeft,
                    child: Text('Degree :', style: TextStyle(fontSize: 20)),
                  ),
                  Container(
                    height: 200, // Adjust height as needed
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: degrees.length,
                      itemBuilder: (context, index) {
                        final record = degrees[index];
                        print('Medical Record URL: $record'); // Debugging line to check the URL

                        return Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Image.network(
                            record,
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) {
                              print('Error loading image: $error, $stackTrace'); // Debugging errors
                              return const Icon(Icons.error, color: Colors.red);
                            },
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          }
        },
      ),
    );
  }
}
