import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../Services/user/user_service.dart';
import '../../component/UserGridView.dart';
import '../../models/app_user.dart';
import 'CTInfo.dart';

/// List of all caretakers. With [selectMode] it returns the tapped uid.
class CTGridView extends StatelessWidget {
  final bool selectMode;
  const CTGridView({super.key, this.selectMode = false});

  @override
  Widget build(BuildContext context) {
    final users = context.read<UserService>();
    return UserGridView(
      title: 'CareTaker List',
      emptyText: 'No CareTakers found.',
      selectMode: selectMode,
      loader: () => users.getUsersByRole(Roles.caretaker),
      infoBuilder: (u) => CTInfo(uid: u.uid),
    );
  }
}
