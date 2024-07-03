import 'package:flutter/material.dart';
import 'package:senior/component/MyTextField.dart';
import 'package:senior/style/AppColors.dart';
import '../../Services/auth/auth_services.dart';

class AddUserPage extends StatelessWidget {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController displayNameController = TextEditingController();

  final AuthService authService = AuthService();

  AddUserPage({super.key});

  void _showRoleDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: AppColors.dark,
          title: const Text("Select User Role",style: TextStyle(color: AppColors.bt,fontSize: 20),),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(

                children: [
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary
                    ),
                    onPressed: () {
                      _addUser(context, "doctor");
                    },
                    child: const Text("Doctor",style: TextStyle(color: AppColors.bt),),
                  ),
                  const SizedBox(width: 10,),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary
                    ),
                    onPressed: () {
                      _addUser(context, "caretaker");
                    },
                    child: const Text("Caretaker",style: TextStyle(color: AppColors.bt),),
                  ),
                ],
              ),
              Row(
                children: [
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary
                    ),
                    onPressed: () {
                      _addUser(context, "patient");
                    },
                    child: const Text("Patient",style: TextStyle(color: AppColors.bt),),
                  ),
                  const SizedBox(width: 10,),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary
                    ),
                    onPressed: () {
                      _addUser(context, "admin");
                    },
                    child: const Text("Admin",style: TextStyle(color: AppColors.bt),),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  void _addUser(BuildContext context, String role) async {
    print('Starting user creation');
    try {
      await authService.adminCreateUserWithEmailPassword(
        emailController.text.trim(),
        passwordController.text.trim(),
        displayNameController.text.trim(),
        role: role,
      );
      print('User created successfully');
      if (Navigator.canPop(context)) Navigator.pop(context); // Close the role selection dialog
      _showSuccessDialog(context); // Show success dialog
    } catch (e) {
      print('Error: $e'); // Print the error to the console for debugging
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Failed to create user: $e"),
        ),
      );
    }
  }

  void _showSuccessDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: AppColors.grayy,
          title: const Text("Success",style: TextStyle(color: Colors.black),),
          content: const Text("User account has been created successfully.",style: TextStyle(color: Colors.black),),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Close the success dialog
                if (Navigator.canPop(context)) Navigator.pop(context); // Close the add user page
              },
              child: const Text("OK"),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Add User"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            MyTextField(controller: displayNameController, hintText: "User Name", obscureText: false),
            const SizedBox(height: 16.0),
            MyTextField(controller: emailController, hintText: 'Email', obscureText: false),
            const SizedBox(height: 16.0),
            MyTextField(controller: passwordController, hintText: 'Password', obscureText: false),
            const SizedBox(height: 16.0),
            ElevatedButton(
              style:ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary
              ),
              onPressed: () => _showRoleDialog(context),
              child: const Text("Set User Role",style: TextStyle(color: AppColors.bt),),
            ),
          ],
        ),
      ),
    );
  }
}
