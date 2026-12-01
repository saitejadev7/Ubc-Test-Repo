import 'package:flutter/material.dart';

void add_Idea_Popup(BuildContext context, List<String> ideas, void Function(String) addIdea) {
  TextEditingController controller = TextEditingController();

  showDialog(
    context: context,
    barrierColor: Colors.black.withOpacity(0.65),
    builder: (context) {
      return Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: AlertDialog(
            backgroundColor: const Color(0xFF150C2A),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: const BorderSide(color: Color(0xFF402E6E), width: 1.2),
            ),
            insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
            title: const Text(
              "New Idea",
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
            content: TextField(
              controller: controller,
              autofocus: true,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                hintText: "Enter idea name...",
                hintStyle: TextStyle(color: Color(0xFF9A91A8)),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: const Text("Exit", style: TextStyle(color: Color(0xFF9A91A8))),
              ),
              ElevatedButton(
                onPressed: () {
                  String idea = controller.text.trim();
                  if (idea.isNotEmpty) {
                    addIdea(idea);
                  }
                  Navigator.pop(context);
                },
                child: const Text("Add"),
              ),
            ],
          ),
        ),
      );
    },
  );
}