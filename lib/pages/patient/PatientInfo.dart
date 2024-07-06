import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:senior/Services/auth/auth_services.dart';
import 'package:senior/pages/patient/Editpatientinfo.dart';
import 'package:senior/style/AppColors.dart';
import 'package:senior/pages/doctor/DocGridView.dart'; // Import the DocGridView

class PatientInfo extends StatefulWidget {
  final String uid;
  final bool isfromprofile;
  PatientInfo({super.key, required this.uid, this.isfromprofile = false});

  @override
  State<PatientInfo> createState() => _PatientInfoState();
}
class _PatientInfoState extends State<PatientInfo> {
  String? curruserrole;

  @override
  void initState() {
    super.initState();
    _getrole();
  }

  Future<void> _getrole() async{
    final auth = Provider.of<AuthService>(context,listen: false);
    String? role = await auth.getCurrentUserRole();
    setState(() {
      curruserrole = role;
    });

  }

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
                    builder: (context) => EditPatientInfo(uid: widget.uid),
                  ),
                );
              },
              icon: const Icon(Icons.edit),
            ),
          // Add "Assign" button for admin
          if (curruserrole == "admin") // Replace with your admin check logic
            IconButton(
              onPressed: () async {
                final selectedDoctorUid = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => DocGridView(selectMode: true),
                  ),
                );
                if (selectedDoctorUid != null) {
                  await _confirmAndAssignPatientToDoctor(context, auth, selectedDoctorUid);
                }
              },
              icon: const Icon(Icons.assignment_ind),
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
            final photoURL = data['photoUrl'] ?? 'assets/img/defaultpic.jpg';
            final medicals = data['medicalRecords'] as List<dynamic>? ?? [];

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
                  const Divider(thickness: 2, color: AppColors.primary),
                  const SizedBox(height: 10),
                  const Align(
                    alignment: Alignment.topLeft,
                    child: Text('Medical Records:', style: TextStyle(fontSize: 20)),
                  ),
                  Container(
                    height: 200, // Adjust height as needed
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: medicals.length,
                      itemBuilder: (context, index) {
                        final record = medicals[index];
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

  Future<void> _confirmAndAssignPatientToDoctor(
      BuildContext context, AuthService auth, String doctorUid) async {
    final patientSnapshot = await auth.getUserDocument(widget.uid);
    final doctorSnapshot = await auth.getUserDocument(doctorUid);

    final patientData = patientSnapshot.data() as Map<String, dynamic>;
    final doctorData = doctorSnapshot.data() as Map<String, dynamic>;

    final patientName = patientData['displayName'] ?? 'Patient';
    final doctorName = doctorData['displayName'] ?? 'Doctor';

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.primary,
        title: const Text('Confirm Assignment',style: TextStyle(color: AppColors.txt),),
        content: Text('Are you sure you want to assign $patientName to Dr. $doctorName?',style: const TextStyle(color: AppColors.txt),),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel',style: TextStyle(color: AppColors.txt),),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Assign',style: TextStyle(color: AppColors.txt),),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await auth.assignPatientToDoctor(widget.uid, doctorUid);
    }
  }
}
