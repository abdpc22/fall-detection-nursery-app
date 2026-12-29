import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../Services/auth/auth_services.dart';
import '../../Services/user/user_service.dart';
import '../../component/UserGridView.dart';
import 'PatientInfo.dart';

/// Patients the signed-in user may see: all of them for an admin, only their
/// own patients for a doctor or caretaker. A green check means the patient
/// already has a doctor.
class PatientGridView extends StatelessWidget {
  const PatientGridView({super.key});

  @override
  Widget build(BuildContext context) {
    final users = context.read<UserService>();
    final me = context.read<AuthService>().profile;
    return UserGridView(
      title: 'Patients List',
      emptyText: 'No patients found.',
      loader: () => users.getPatientsFor(me),
      infoBuilder: (u) => PatientInfo(uid: u.uid),
      showCheck: (u) => u.doctorId != null,
    );
  }
}
