import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert' as convert;
import 'package:encrypted_shared_preferences/encrypted_shared_preferences.dart';
import 'package:notes_for_you/login.dart';
import 'package:notes_for_you/shownote.dart';
import 'createnote.dart';
import 'package:provider/provider.dart';
import 'theme.dart';

final EncryptedSharedPreferences _encryptedData = EncryptedSharedPreferences();

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  List<Note> _notes = [];
  bool _loaded = false;
  String _userName = ''; // Manage user name inside the state
  bool _isExpanded = false;
  String _email = "";

  @override
  void initState() {
    super.initState();
    getNotes();
  }

  void getNotes() async {
    if (mounted) {
      setState(() {
        _loaded = false;
      });
    }

    try {
      _email = await _encryptedData.getString('mykey');
      final url = Uri.parse('http://mazabouzeid.atwebpages.com/public/getNotes.php?email=$_email');
      final response = await http.get(url).timeout(const Duration(seconds: 15));

      if (mounted) {
        if (response.statusCode == 200) {
          final jsonResponse = convert.jsonDecode(response.body);
          if (jsonResponse['success'] == true) {
            final notesList = jsonResponse['notes'] as List;
            _notes.clear();
            for (var row in notesList) {
              final n = Note.fromJson(row);
              _notes.add(n);
            }
            if (_notes.isNotEmpty) {
              final jsonResponse = convert.jsonDecode(response.body);
              _userName = jsonResponse['notes'][0]['uname'] ?? ''; // Safely get the name
            }
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Failed to load data :(')));
          }
        }
        setState(() {
          _loaded = true;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Failed to load data :(')));
        setState(() {
          _loaded = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // FIXED: Removed hardcoded background colors to allow theme to apply
    return Scaffold(
      appBar: AppBar(
        // FIXED: Removed hardcoded background color
        title: const Text("Memories For You", style: TextStyle(
            fontWeight: FontWeight.bold, fontFamily: 'Caveat')),
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(color: Colors.black87), // This can be themed later if needed
              child: Icon(Icons.menu_open, color: Colors.white),
            ),
            ListTile(
                leading: const Icon(Icons.brush),
                title: const Text("Theme"),
                trailing: Icon(
                  _isExpanded
                      ? Icons.keyboard_arrow_down
                      : Icons.keyboard_arrow_right,
                ),
                onTap: () {
                  setState(() {
                    _isExpanded = !_isExpanded;
                  });
                }
            ),
            // FIXED: Removed the empty else{}
            if(_isExpanded)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // FIXED: Changed logic to set a specific theme, not just toggle
                    Radio(value: AppTheme.light,
                        groupValue: Provider.of<ThemeProvider>(context).themeType,
                        onChanged: (value) {
                          Provider.of<ThemeProvider>(context, listen: false).setTheme(AppTheme.light);
                        }
                    ),
                    const Text("Light"),
                    Radio(value: AppTheme.dark,
                        groupValue: Provider.of<ThemeProvider>(context).themeType,
                        onChanged: (value) {
                          Provider.of<ThemeProvider>(context, listen: false).setTheme(AppTheme.dark);
                        }
                    ),
                    const Text("Dark"),
                  ],
                ),
              ),
            ListTile(
                leading: const Icon(Icons.logout),
                title: const Text("Log out"),
                onTap: () {
                  showDialog(context: context, builder: (BuildContext context){
                    return AlertDialog(
                      title: const Text("Log out"),
                      content: const Text("Are you sure you want to log out?"),
                      actions: [
                        TextButton(
                            onPressed: (){
                              Navigator.of(context).pop();
                            },
                            child: const Text('no', style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold),)
                        ),
                        TextButton(
                            onPressed: (){
                              _encryptedData.remove('mykey');
                              Navigator.of(context).pushAndRemoveUntil(
                                MaterialPageRoute(builder: (context) => Login()),
                                    (Route<dynamic> route) => false,
                              );
                            },
                            child: const Text('yes', style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold),)
                        ),
                      ],
                    );
                  });
                }
            )
          ],
        ),
      ),
      body: Center(
        child: Column(
          children: [
            SizedBox(height: 20,),
            // Use the state variable for name and apply a theme-aware text style
            Text("Welcome $_userName", style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 20,),
            ElevatedButton(
              onPressed: () async {
                final result = await Navigator.of(context).push(
                    MaterialPageRoute(
                        builder: (context) => const Createnote())
                );
                if (result == true) {
                  getNotes();
                }
              },
              // Let the button be styled by the theme
              child: const Icon(Icons.add,),
            ),
            const SizedBox(height: 20,),
            Expanded(child: Shownotes(
              notes: _notes,
              loaded: _loaded,
              onRefresh: getNotes,
              email: _email,
            ),)
          ],
        ),
      ),
    );
  }
}

class Shownotes extends StatelessWidget {
  // Can be converted to StatelessWidget
  final List<Note> notes;
  final bool loaded;
  final VoidCallback onRefresh; // Callback to refresh
  final String email;

  const Shownotes({
    required this.notes,
    required this.loaded,
    required this.onRefresh,
    required this.email,
    super.key
  });

  @override
  Widget build(BuildContext context) {
    // If not loaded, show one centered loading circle.
    if (!loaded) {
      return const Center(child: CircularProgressIndicator());
    }

    // If loaded but no notes, show a message.
    if (notes.isEmpty) {
      return const Center(
        child: Text(
          "You have no notes.",
        ),
      );
    }
    // If loaded and we have notes, build the list.
    return ListView.builder(
      itemCount: notes.length,
      itemBuilder: (context, index) {
        return Card( // Using a Card for better UI
          margin: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
          child: ListTile(
            onTap: () async {
              final result = await Navigator.of(context).push(
                  MaterialPageRoute(builder: (context) => const Shownote(),
                      settings: RouteSettings(arguments: {'note' : notes[index], 'email' : email}))
              );
              if (result == true) {
                onRefresh(); // Use the passed callback
              }
            },
            leading: notes[index]._image.isNotEmpty
                ? Image.network(
              "http://mazabouzeid.atwebpages.com/public/getImage.php?nid=${notes[index].nid}&email=$email",
              key: ValueKey(notes[index].nid),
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
                print("Error loading image for nid ${notes[index].nid}: $error");
                return const Icon(Icons.broken_image, size: 50);
              },
            )
                : const Icon(Icons.image, size: 50),
            title: Text(notes[index].title),
            subtitle: Text(notes[index].description),
            // Use the corrected name
          ),
        );
      },
    );
  }
}

final id = 0;

class Note {
  int _nid;
  String _title;
  String _description;
  String _image;

  Note.init()
      : _nid = 0,
        _title = '',
        _description = '',
        _image = 'https://media.istockphoto.com/id/1222357475/vector/image-preview-icon-picture-placeholder-for-website-or-ui-ux-design-vector-illustration.jpg?s=612x612&w=0&k=20&c=KuCo-dRBYV7nz2gbk4J9w1WtTAgpTdznHu55W9FjimE=';

  Note(this._nid, this._title, this._description, this._image);

  int get nid => _nid;

  String get title => _title;

  String get description => _description;

  String get image => _image;

  set title(String title) => _title = title;

  set description(String description) => _description = description;

  set image(String image) => _image = image;

  factory Note.fromJson(Map<String, dynamic> json) {
    return Note(
      int.tryParse(json['nid'].toString()) ?? 0,
      json['title'] ?? '',
      json['description'] ?? '',
      json['image'] ?? '',
    );
  }
}