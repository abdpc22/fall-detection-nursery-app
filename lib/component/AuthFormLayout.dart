import '../utils/helpers.dart';
import 'package:flutter/material.dart';
import '../style/AppColors.dart';

/// Layout shared by the login and sign-up screens: title, a column of fields,
/// the main button and a "switch to the other screen" link at the bottom.
class AuthFormLayout extends StatelessWidget {
  final String title;
  final double titleSize;
  final List<Widget> fields;
  final Widget button;
  final String switchPrompt;
  final String switchLabel;
  final VoidCallback? onSwitch;
  final bool isLoading;

  const AuthFormLayout({
    super.key,
    required this.title,
    required this.fields,
    required this.button,
    required this.switchPrompt,
    required this.switchLabel,
    required this.onSwitch,
    this.titleSize = 30,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: isLoading
          ? const LoadingView()
          : SingleChildScrollView(
              child: SizedBox(
                height: MediaQuery.of(context).size.height,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      const Spacer(),
                      Text(title, style: TextStyle(color: AppColors.bt, fontSize: titleSize)),
                      const Spacer(),
                      for (var i = 0; i < fields.length; i++) ...[
                        if (i > 0) const SizedBox(height: 16),
                        fields[i],
                      ],
                      const SizedBox(height: 25),
                      SizedBox(width: 250, child: button),
                      const Spacer(),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(switchPrompt, style: const TextStyle(color: AppColors.wt)),
                          const SizedBox(width: 5),
                          GestureDetector(
                            onTap: onSwitch,
                            child: Text(
                              switchLabel,
                              style: const TextStyle(color: AppColors.bt, letterSpacing: 1),
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}
