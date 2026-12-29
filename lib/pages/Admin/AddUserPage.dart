import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../Services/auth/auth_services.dart';
import '../../component/MyTextField.dart';
import '../../models/app_user.dart';
import '../../style/AppColors.dart';
import '../../utils/helpers.dart';

/// Admin screen: type name / email / password, pick a role, create the account.
class AddUserPage extends StatefulWidget {
  const AddUserPage({super.key});

  @override
  State<AddUserPage> createState() => _AddUserPageState();
}

class _AddUserPageState extends State<AddUserPage> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _creating = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  /// Asks which role the new account gets, then creates it.
  Future<void> _chooseRoleAndCreate() async {
    final role = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.dark,
        title: const Text('Select User Role', style: TextStyle(color: AppColors.bt, fontSize: 20)),
        content: Wrap(
          spacing: 10,
          children: [
            for (final role in Roles.all)
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
                onPressed: () => Navigator.pop(context, role),
                child: Text(
                  role[0].toUpperCase() + role.substring(1),
                  style: const TextStyle(color: AppColors.bt),
                ),
              ),
          ],
        ),
      ),
    );
    if (role == null || !mounted) return;

    setState(() => _creating = true);
    try {
      await context.read<AuthService>().adminCreateUser(
            _email.text.trim(),
            _password.text.trim(),
            _name.text.trim(),
            role: role,
          );
      _name.clear();
      _email.clear();
      _password.clear();
      if (mounted) showSnack(context, 'User account has been created successfully.');
    } catch (e) {
      if (mounted) showSnack(context, 'Failed to create user: $e');
    } finally {
      if (mounted) setState(() => _creating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add User')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            MyTextField(controller: _name, hintText: 'User Name', obscureText: false),
            const SizedBox(height: 16),
            MyTextField(controller: _email, hintText: 'Email', obscureText: false),
            const SizedBox(height: 16),
            MyTextField(controller: _password, hintText: 'Password', obscureText: false),
            const SizedBox(height: 16),
            _creating
                ? const CircularProgressIndicator()
                : ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
                    onPressed: _chooseRoleAndCreate,
                    child: const Text('Set User Role', style: TextStyle(color: AppColors.bt)),
                  ),
          ],
        ),
      ),
    );
  }
}
