import 'package:flutter/material.dart';
import 'package:senior/style/AppColors.dart';

class ChatBubble extends StatelessWidget {
  final String message;
  final Color color;
  const ChatBubble({super.key, required this.message, required this.color});

  @override

  Widget build(BuildContext context) {
    return Container(
      padding:const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: color,
      ),
      child: Text(message,style: const TextStyle(fontSize: 24,color: AppColors.wt),),

    );
  }
}
