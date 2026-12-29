import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../Services/user/user_service.dart';
import '../../component/UserGridView.dart';
import '../../models/app_user.dart';
import 'DocInfo.dart';

/// List of all doctors. With [selectMode] it returns the tapped doctor's uid.
class DocGridView extends StatelessWidget {
  final bool selectMode;
  const DocGridView({super.key, this.selectMode = false});

  @override
  Widget build(BuildContext context) {
    final users = context.read<UserService>();
    return UserGridView(
      title: 'Doctors List',
      emptyText: 'No doctors found.',
      selectMode: selectMode,
      loader: () => users.getUsersByRole(Roles.doctor),
      infoBuilder: (u) => DoctorInfo(uid: u.uid),
    );
  }
}
