import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:chat_gpt_sdk/chat_gpt_sdk.dart';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

import 'dart:io';


class MyApp1 extends StatelessWidget {
  const MyApp1({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Photo Analysis App',
      theme: ThemeData(
        // This is the theme of your application.
        //
        // TRY THIS: Try running your application with "flutter run". You'll see
        // the application has a purple toolbar. Then, without quitting the app,
        // try changing the seedColor in the colorScheme below to Colors.green
        // and then invoke "hot reload" (save your changes or press the "hot
        // reload" button in a Flutter-supported IDE, or press "r" if you used
        // the command line to start the app).
        //
        // Notice that the counter didn't reset back to zero; the application
        // state is not lost during the reload. To reset the state, use hot
        // restart instead.
        //
        // This works for code too, not just values: Most code changes can be
        // tested with just a hot reload.
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const MyHome1Page(title: 'Flutter Demo Home Page'),
    );
  }
}

class MyHome1Page extends StatefulWidget {
  const MyHome1Page({super.key, required this.title});

  // This widget is the home page of your application. It is stateful, meaning
  // that it has a State object (defined below) that contains fields that affect
  // how it looks.

  // This class is the configuration for the state. It holds the values (in this
  // case the title) provided by the parent (in this case the App widget) and
  // used by the build method of the State. Fields in a Widget subclass are
  // always marked "final".

  final String title;

  @override
  State<MyHome1Page> createState() => _MyHome1PageState();
}


class _MyHome1PageState extends State<MyHome1Page> {
  XFile? _image;
  String? _response;
  final imagePicker = ImagePicker();
  late OpenAI _openAI;

  @override
  void initState(){
    super.initState();
    _openAI = OpenAI.instance.build(
      token:"My Token",
      baseOption: HttpSetup(receiveTimeout: const Duration(seconds: 5)),
      enableLog:true,
    );
  }





Future<void> imageInput() async {
  if (_image == null) return;

  setState(() {
    _response = "Analyzing..."; // analysis pciture
  });

  final imageInBytes = await File(_image!.path).readAsBytes();
  final base64Image = base64Encode(imageInBytes);

  const String apiKey = 'API_KEY'; 
  const String endpoint = 'https://api.openai.com/v1/chat/completions';

  final headers = {
    'Authorization': 'Bearer $apiKey',
    'Content-Type': 'application/json',
  };

  final body = jsonEncode({
    "model": "gpt-4.1-mini",
    "messages": [
      {
        "role": "user",
        "content": [
          {"type": "text", "text": "What’s in this image?"},
          {
            "type": "image_url",
            "image_url": {
              "url": "data:image/jpeg;base64,$base64Image"
            }
          }
        ]
      }
    ],
    "max_tokens": 200,
  });

  try {
    final resp = await http.post(
      Uri.parse(endpoint),
      headers: headers,
      body: body,
    );

    if (resp.statusCode == 200) {
      final data = jsonDecode(resp.body);
      final content = data["choices"][0]["message"]["content"];
      setState(() {
        _response = content;
      });
    } else {
      setState(() {
        _response = "Error ${resp.statusCode}: ${resp.body}";
      });
    }
  } catch (e) {
    setState(() {
      _response = "Exception: $e";
    });
  }
}


  //method to get image from camera
  Future getImageFromCamera() async{
    final pickedFile = await imagePicker.pickImage(source:ImageSource.camera);
    setState((){
      if(pickedFile != null){
        _image = XFile(pickedFile.path);
      }
    });
    await imageInput();
  }
  //method to get image from gallery
  Future getImageFromGallery() async {
    final pickedFile = await imagePicker.pickImage(source: ImageSource.gallery);
    setState((){
      if(pickedFile !=null){
        _image = XFile(pickedFile.path);
      }
    });
    await imageInput();
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),
      // prevent overflow and scrolling
      body: SingleChildScrollView(
  child: Column(
    mainAxisAlignment: MainAxisAlignment.center,
    children: <Widget>[
      if (_image != null) Image.file(File(_image!.path)),
      const SizedBox(height: 20),
      if (_response != null)
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Text(
            _response!,
            style: const TextStyle(fontSize: 16),
          ),
        )
      else
        const Text('Choose a photo', style: TextStyle(fontSize: 18)),
    ],
  ),
),
      floatingActionButton: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          FloatingActionButton(
            onPressed: getImageFromCamera,
            child: const Icon(Icons.photo_camera),
          ),
          FloatingActionButton(
            onPressed: getImageFromGallery,
            child: const Icon(Icons.photo_album),
          ),
        ],
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}