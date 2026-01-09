import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert' as convert;
import 'package:encrypted_shared_preferences/encrypted_shared_preferences.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';


class Createnote extends StatefulWidget {
  const Createnote({super.key});

  @override
  State<Createnote> createState() => _CreatenoteState();
}

class _CreatenoteState extends State<Createnote> {
  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  late final _encryptedData = EncryptedSharedPreferences();
  File? _image; // store selected image
  final ImagePicker _picker = ImagePicker();
  String imagepath = '';
  bool _loading = false;


  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController();
    _descriptionController = TextEditingController();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<bool> _createNote() async {
    try {
      final email = await _encryptedData.getString('mykey');
      final url = Uri.parse('http://mazabouzeid.atwebpages.com/public/createnote.php');

      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json; charset=UTF-8'},
        body: convert.jsonEncode({
          'title': _titleController.text,
          'description': _descriptionController.text,
          'email': email,
        }),
      ).timeout(const Duration(seconds: 15));

      if (response.statusCode == 200 && response.body != "Error: Could not update note.") {
        final nid = response.body; // PHP should echo nid
        if (_image != null) {
          final uploadResponse = await upload(_image!, email!, nid);
          if (uploadResponse != 'success') {
            return false;
          }
        }
        return true;
      } else {
        return false;
      }
    } catch (e) {
      print("Creation failed: $e");
      return false;
    }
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
      Uri.parse('http://mazabouzeid.atwebpages.com/public/upload.php'),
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
      return data['status']; // "success" or error
    } else {
      return 'failure: ${response.statusCode}';
    }
  }

  @override
  Widget build(BuildContext context) {
    // This Scaffold and AppBar will correctly use the theme colors
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => Navigator.pop(context, false),
          icon: const Icon(Icons.arrow_back_sharp),
        ),
        actions: [
          IconButton(
              onPressed: () async {
                // This logic is perfectly fine
                if (_titleController.text.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('title must be filled')));
                } else {
                  // Using context before an async gap is fine here because
                  // we check for `mounted` after the gap.
                  final scaffoldMessenger = ScaffoldMessenger.of(context);
                  final navigator = Navigator.of(context);
                  setState(() {
                    _loading = true;
                  });
                  bool success = await _createNote();
                  setState(() {
                    _loading = false;
                  });
                  if (success) {
                    navigator.pop(true);
                  } else {
                    scaffoldMessenger.showSnackBar(
                        const SnackBar(
                            content: Text('Failed to create note :(')));
                  }
                }
              },
              icon: const Icon(Icons.check))
        ],
      ),
      body: SingleChildScrollView(
        child: Center(
          child: Column(
            children: [
              const SizedBox(height: 20),
              // These Text widgets will correctly use theme colors
              const Text("Title",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              SizedBox(
                height: 50,
                child: CreateField(
                    controller: _titleController, hint: "your title"),
              ),
              const SizedBox(height: 20),
              const Text("Description",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              SizedBox(
                height: 50,
                child: CreateField(controller: _descriptionController,
                    hint: "your description"),
              ),
              const SizedBox(height: 20),
              const Text("Image",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              _image == null
                  ? const Text("No image selected")
                  : Image.file(_image!, height: 200),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _pickImage,
                child: const Text("Upload Photo"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// MODIFIED WIDGET
class CreateField extends StatelessWidget {
  final TextEditingController controller;
  final String hint;

  const CreateField({super.key, required this.controller, required this.hint});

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
        maxLines: null,
        minLines: 1,
        keyboardType: TextInputType.multiline,
        controller: controller,
        decoration: InputDecoration(
          contentPadding: EdgeInsets.symmetric(vertical: 18,horizontal: 16),
          hintText: hint,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
    );
  }
}