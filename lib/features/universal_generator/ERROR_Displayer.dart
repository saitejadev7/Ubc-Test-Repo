import 'package:flutter/material.dart';

Widget ERROR_Displayer(BuildContext context, String message, void Function() reverseDisplay) {
  return Container(
    color: Colors.black54,
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: AlertDialog(
          backgroundColor: const Color(0xFF150C2A),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: Colors.redAccent, width: 1.2),
          ),
          insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          title: const Center(
            child: Text(
              "ERROR",
              style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold),
            ),
          ),
          content: SingleChildScrollView(
            child: Text(
              message,
              style: const TextStyle(color: Colors.white, fontSize: 13.5),
            ),
          ),
          actions: [
            ElevatedButton(
              onPressed: () {
                reverseDisplay();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
              ),
              child: const Text("Exit"),
            ),
          ],
        ),
      ),
    ),
  );
}
