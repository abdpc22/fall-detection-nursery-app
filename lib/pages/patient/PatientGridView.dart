import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:senior/Services/auth/auth_services.dart';
import 'package:senior/pages/patient/PatientInfo.dart';
import '../../Services/search/SearchService.dart';
import '../AddEventPage.dart';

class PatientGridView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthService>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Patients List'),
        actions: [
          IconButton(
            onPressed: () {
              showSearch(context: context, delegate: CustomSearchDelegate());
            },
            icon: const Icon(Icons.search),
          ),
        ],
      ),
      body: FutureBuilder<List<DocumentSnapshot>>(
        future: _fetchPatients(auth), // Function to fetch patients
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No patients found.'));
          } else {
            return GridView.builder(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: MediaQuery.of(context).size.width / 0.6 / (MediaQuery.of(context).size.height / 1.5)
              ),
              itemCount: snapshot.data!.length,
              itemBuilder: (context, index) {
                final patient = snapshot.data![index];
                final hasAssignedDoctor = patient['assignedDoctor'] != null;
                return GestureDetector(
                  onTap: () async {

                    final role = await auth.getCurrentUserRole();
                    if (role == 'admin') {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => PatientInfo(uid: patient.id),
                        ),
                      );
                    } else if (role == 'doctor') {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => AddEventPage(patientUid: patient.id),
                        ),
                      );
                    } else {
                      // Handle other roles or errors
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Access denied for role: $role')),
                      );
                    }
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
                    child: GridTile(
                      footer: GridTileBar(
                        backgroundColor: Colors.black45,
                        title: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              patient['displayName'] ?? 'no name',
                              textAlign: TextAlign.center,
                            ),
                            if (hasAssignedDoctor)
                              const Icon(Icons.check_circle, color: Colors.green, size: 20),
                          ],
                        ),
                      ),
                      child: CircleAvatar(
                        backgroundImage: patient['photoUrl'] != null
                            ? NetworkImage(patient['photoUrl'])
                            : const AssetImage('assets/img/defaultpic.jpg'),
                        radius: 8,
                      ),
                    ),
                  ),
                );
              },
            );
          }
        },
      ),
    );
  }

  Future<List<DocumentSnapshot>> _fetchPatients(AuthService auth) async {
    try {
      final currentUser = auth.currentUser;
      if (currentUser != null) {
        final role = await auth.getCurrentUserRole();
        if (role == 'doctor') {
          final supervisedPatients = await auth.getSupervisedPatients(currentUser.uid);
          if (supervisedPatients != null && supervisedPatients.isNotEmpty) {
            final querySnapshot = await FirebaseFirestore.instance
                .collection('users')
                .where(FieldPath.documentId, whereIn: supervisedPatients)
                .get();
            return querySnapshot.docs;
          }
        } else {
          // If not a doctor, fetch all patients (optional: this block can be removed if not needed)
          final querySnapshot = await FirebaseFirestore.instance
              .collection('users')
              .where('role', isEqualTo: 'patient')
              .get();
          return querySnapshot.docs;
        }
      }
      return [];
    } catch (e) {
      throw Exception('Error fetching patients: $e');
    }
  }
}
