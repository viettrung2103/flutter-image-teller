import 'package:flutter/material.dart';

class IntroductoryPage extends StatelessWidget{
  const IntroductoryPage({super.key});

  @override
  Widget build(BuildContext context){
    return Scaffold(
      appBar: AppBar(
        title: const Text("Introductory"),
      ),
      body: Center(
        child: Column(
          children:[
          SizedBox(
            height:200,
            width: 200,
            child:
          ClipOval(
            child: Image.asset('assets/ai-image.png',fit: BoxFit.cover),
            
          )),
          //      SizedBox(
          //   height: 50,
          //   width: 50,
          //   child: ClipOval(
          //     child: Image.asset('assets/ai-image.png', fit: BoxFit.cover),
          //   ),
          // ),
          const Text("Welcome to Photo Analisys")
          ]

        )
      )
    );
  }
}