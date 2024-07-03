import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:senior/Services/auth/auth_services.dart';
import 'package:senior/style/AppColors.dart';
import 'DocInfo.dart';

class DocGridView extends StatelessWidget {
  final bool selectMode;
  final Function(String doctorUid)? onDoctorSelected;

  DocGridView({this.selectMode = false, this.onDoctorSelected});

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthService>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Doctors List'),
        actions: [
          if (!selectMode)
            IconButton(
              onPressed: () {
                // Add search functionality here if needed
              },
              icon: const Icon(Icons.search),
            ),
        ],
      ),
      body: FutureBuilder<List<DocumentSnapshot>>(
        future: _fetchDoctors(auth), // Function to fetch doctors
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No doctors found.'));
          } else {
            return GridView.builder(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: (MediaQuery.of(context).size.width/0.6) /
                    (MediaQuery.of(context).size.height/1.5),

              ),
              itemCount: snapshot.data!.length,
              itemBuilder: (context, index) {
                final doctor = snapshot.data![index].data() as Map<String, dynamic>;
                final doctorUid = snapshot.data![index].id;
                final doctorName = doctor['displayName'] ?? 'Doctor';
                final doctorPhoto = doctor['photoUrl'] ?? 'assets/img/doc2.jpg';

                return GestureDetector(
                  onTap: selectMode ? () {
                    Navigator.pop(context, doctorUid);
                  } : () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => DoctorInfo(uid: doctorUid),
                      ),
                    );
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20,vertical: 4),
                    child: Container(
                      decoration: BoxDecoration(borderRadius: BorderRadius.circular(30),color:AppColors.primary),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox(height: 10,),
                          CircleAvatar(
                            radius: 50,
                            backgroundImage: doctorPhoto.startsWith('http')
                                ? NetworkImage(doctorPhoto)
                                : AssetImage(doctorPhoto) as ImageProvider,
                          ),
                          const SizedBox(height: 10),
                          Text(doctorName,style: const TextStyle(color: AppColors.txt),),
                        ],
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

  Future<List<DocumentSnapshot>> _fetchDoctors(AuthService auth) async {
    final querySnapshot = await auth.getDoctors();
    return querySnapshot.docs;
  }
}
