import 'package:flutter/material.dart';
import 'home.dart';
import 'package:http/http.dart' as http;
import 'dart:convert' as convert;
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:encrypted_shared_preferences/encrypted_shared_preferences.dart';

class Editnote extends StatefulWidget {
  const Editnote({super.key});

  @override
  State<Editnote> createState() => _EditnoteState();
}

class _EditnoteState extends State<Editnote> {
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  File? _image; // store selected image
  final ImagePicker _picker = ImagePicker();
  String imagepath = '';
  late final Note _note;
  late final email;
  bool _isInitialized = false;
  EncryptedSharedPreferences _encryptedData =EncryptedSharedPreferences();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isInitialized) {
      final arguments = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;
      // Extract the note and email from the Map
      _note = arguments['note'] as Note;
      email = arguments['email'] as String;
      _titleController = TextEditingController(text: _note.title);
      _descriptionController = TextEditingController(text: _note.description);
      if(_note.image.isNotEmpty){
        imagepath = _note.image;
      }
      _isInitialized = true;
    }
  }

  Future<bool> _updateNote() async {
    try {
      final email = await _encryptedData.getString('mykey');
      final url = Uri.parse('http://mazabouzeid.atwebpages.com/public/updatenote.php');

      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json; charset=UTF-8'},
        body: convert.jsonEncode({
          'nid': _note.nid.toString(),
          'title': _titleController.text,
          'description': _descriptionController.text,
          'email': email, // include email for auth
        }),
      ).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200 && response.body == 'done') {
        if (imagepath.isNotEmpty) {
          final uploadResponse = await upload(_image!, email!, _note.nid.toString());
          if (uploadResponse != 'success') {
            print("uploading image failed");
            return false;
          }
        }
        return true;
      } else {
        print(response.body);
        return false;
      }
    } catch (e) {
      print("Update failed: $e");
      return false;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final XFile? pickedFile =
    await _picker.pickImage(source: ImageSource.gallery); // or .camera

    if (pickedFile != null) {
      setState(() {
        imagepath = pickedFile.path;
        _image = File(imagepath);
      });
    }
  }

  Future<String> upload(File image, String email, String nid) async {
    var request = http.MultipartRequest(
      'POST',
      Uri.parse('http://mazabouzeid.atwebpages.com/public/upateImage.php'),
    );

    // Fields
    request.fields['nid'] = nid;
    request.fields['email'] = email;

    // File
    request.files.add(await http.MultipartFile.fromPath('image', image.path));

    // Send
    var response = await request.send();
    final resBody = await response.stream.bytesToString();

    if (response.statusCode == 200) {
      final data = convert.jsonDecode(resBody);
      return data['status']; // "success"
    } else {
      return 'failure: ${response.statusCode} - $resBody';
    }
  }


  @override
  Widget build(BuildContext context) {
    // This Scaffold and AppBar will correctly use theme colors
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => Navigator.pop(context, false),
          icon: const Icon(Icons.arrow_back_sharp),
        ),
        actions: [
          IconButton(
            onPressed: () async {
              if (_titleController.text.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('title must be filled')));
              } else {
                // This async/await logic is well-handled with `mounted` checks
                final scaffoldMessenger = ScaffoldMessenger.of(context);
                final navigator = Navigator.of(context);
                bool success = await _updateNote();
                if (success) {
                  navigator.pop(true);
                } else {
                  scaffoldMessenger.showSnackBar(
                      const SnackBar(
                          content: Text('Failed to update data :(')));
                }
              }
            },
            icon: const Icon(Icons.check,),
          )
        ],
      ),
        body: SingleChildScrollView(
          child: Center(
            child: Column(
              children: [
                const SizedBox(height: 20),
                const Text("Edit your title", style: TextStyle(fontSize: 20,
                  fontWeight: FontWeight.bold,)),
                const SizedBox(height: 8),
                SizedBox(
                  height: 50,
                  child: EditField(
                      controller: _titleController, hint: "Edit the title"),
                ),
                const SizedBox(height: 20),
                const Text("Edit your description", style: TextStyle(fontSize: 20,
                  fontWeight: FontWeight.bold,)),
                const SizedBox(height: 8),
                SizedBox(
                  height: 50,
                  child: EditField(controller: _descriptionController,
                      hint: "Edit the description"),
                ),
                const SizedBox(height: 20),
                const Text("Change your image", style: TextStyle(fontSize: 20,
                    fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),

                _image != null
                    ? Image.file(
                  _image!,
                  width: 50,
                  fit: BoxFit.cover,
                )
                    : imagepath.isNotEmpty
                    ? Image.network(
                  "http://mazabouzeid.atwebpages.com/public/getImage.php?nid=${_note.nid}&email=$email",
                  key: ValueKey(_note.nid),
                  width: 50,
                  fit: BoxFit.cover,
                  loadingBuilder: (BuildContext context, Widget child, ImageChunkEvent? loadingProgress) {
                    if (loadingProgress == null) {
                      return child;
                    }
                    return SizedBox(
                      width: 50,
                      height: 50,
                      child: Center(
                        child: CircularProgressIndicator(
                          strokeWidth: 2.0, // Make the spinner a bit thinner
                          value: loadingProgress.expectedTotalBytes != null
                              ? loadingProgress.cumulativeBytesLoaded / loadingProgress.expectedTotalBytes!
                              : null,
                          color: Color.fromRGBO(0, 250, 229, 1),
                        ),
                      ),
                    );
                  },
                  errorBuilder: (context, error, stackTrace) {
                    print("Error loading image for nid ${_note.nid}: $error");
                    return const Icon(Icons.broken_image, size: 50);
                  },
                )
                    : const Icon(Icons.image, size: 50),

                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: _pickImage,
                  child: const Text("Change Image"),
                ),
              ],
            ),
          ),
        ),
    );
  }
}

// MODIFIED WIDGET
class EditField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;

  const EditField({
    super.key,
    required this.controller,
    required this.hint,
  });

  @override
  Widget build(BuildContext context) {
    double width = MediaQuery
        .of(context)
        .size
        .width;
    return SizedBox(
      height: 70,
      width: width * 0.8,
      child: TextField(
        textAlignVertical: TextAlignVertical.center,
        expands: true,
        maxLines: null,
        minLines: null,
        controller: controller,
        decoration: InputDecoration(
          contentPadding: EdgeInsets.symmetric(vertical: 18,horizontal: 16),
          hintText: hint,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            // REMOVED `borderSide: BorderSide.none` to allow theme-based border
          ),
        ),
      ),
    );
  }
}
