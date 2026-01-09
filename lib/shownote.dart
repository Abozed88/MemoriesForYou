import 'package:flutter/material.dart';
import 'editnote.dart';
import 'home.dart';
import 'package:http/http.dart' as http;
import 'dart:convert' as convert;
import 'package:encrypted_shared_preferences/encrypted_shared_preferences.dart';


class Shownote extends StatelessWidget {
  const Shownote({super.key});

  @override
  Widget build(BuildContext context) {
    double width = MediaQuery
        .of(context)
        .size
        .width;
    final BuildContext shownoteContext = context;

    final arguments = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
    // Extract the note and email from the Map
    final Note _note = arguments['note'] as Note;
    final String email = arguments['email'] as String;
    // The Scaffold and AppBar will correctly adapt to the theme
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
            onPressed: () {
              Navigator.pop(context, false);
            },
            // This icon correctly uses the AppBar's icon theme
            icon: const Icon(Icons.arrow_back_sharp)),
        actions: [
          IconButton(
              onPressed: () async {
                final result = await Navigator.of(context).push(
                    MaterialPageRoute(
                        builder: (context) => const Editnote(),
                        settings: RouteSettings(arguments: {'note' : _note, 'email' : email})));
                if (result == true) {
                  // Popping with context is fine, but make sure it's the right one
                  if (context.mounted) {
                    Navigator.pop(context, true);
                  }
                }
              },
              // This icon correctly uses the AppBar's icon theme
              icon: const Icon(Icons.edit)),
          IconButton(
              onPressed: () {
                showDialog(
                    context: context,
                    builder: (
                        BuildContext dialogContext) { // Use a different name for clarity
                      return AlertDialog(
                        // Optional: Add a shape for a modern look
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16)),
                        title: const Text("Delete"),
                        content: const Text(
                            "Are you sure you want to delete this note?"),
                        actions: [
                          TextButton(
                              onPressed: () {
                                Navigator.of(dialogContext).pop();
                              },
                              // FIXED: Removed hardcoded color
                              child: const Text('no', style: TextStyle(
                                  fontWeight: FontWeight.bold))),
                          TextButton(
                              onPressed: () async {
                                final scaffoldMessenger = ScaffoldMessenger.of(
                                    context);
                                // The original shownoteContext is the one we want to pop
                                bool success = await deletenote(_note.nid);

                                // Pop the dialog first
                                if (dialogContext.mounted) Navigator.of(
                                    dialogContext).pop();

                                if (success) {
                                  // If successful, pop the Shownote page
                                  if (shownoteContext.mounted) Navigator.pop(
                                      shownoteContext, true);
                                } else {
                                  // On failure, show snackbar
                                  scaffoldMessenger.showSnackBar(
                                    const SnackBar(content: Text(
                                        'Failed to delete note. Check connection.')),
                                  );
                                }
                              },
                              // FIXED: Removed hardcoded color
                              child: const Text('yes', style: TextStyle(
                                  fontWeight: FontWeight.bold))),
                        ],
                      );
                    });
              },
              // FIXED: Use theme's error color for the delete icon
              icon: Icon(Icons.delete_forever, color: Theme
                  .of(context)
                  .colorScheme
                  .error))
        ],
      ),
      body: SingleChildScrollView(
        child: Center(
          child: Column(
            children: [
              const SizedBox(height: 20),
              // Added some top padding
              SizedBox(
                height: 0.5 * width,
                width: 0.5 * width,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: _note.image.isNotEmpty
                      ? Image.network(
                    "http://mazabouzeid.atwebpages.com/public/getImage.php?nid=${_note.nid}&email=$email",
                    width: 50,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return const Icon(Icons.broken_image, size: 50);
                    },
                  )
                      : const Icon(Icons.image, size: 50),
                ),
              ),
              const SizedBox(height: 40),
              // These text styles will inherit color from the theme, which is correct
              Text(_note.title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 30,
                      fontFamily: 'Roboto Mono',
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 40),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                // Add horizontal padding
                child: Text(_note.description,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        fontSize: 20, fontFamily: 'Roboto Slab')),
              )
            ],
          ),
        ),
      ),
    );
  }
}

Future<bool> deletenote(int nid) async {
  try {
    final url = Uri.parse('http://mazabouzeid.atwebpages.com/public/deletenote.php');
    final response = await http
        .post(
      url,
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8'
      },
      body: convert.jsonEncode(<String, String>{'nid': nid.toString()}),
    )
        .timeout(const Duration(seconds: 15));
    if (response.statusCode == 200) return response.body == 'done';
    return false;
  } catch (e) {
    print(e);
    return false;
  }
}