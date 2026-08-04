import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class signFirebase extends StatefulWidget {
  const signFirebase({super.key});

  @override
  State<signFirebase> createState() => _signFirebaseState();
}

class _signFirebaseState extends State<signFirebase> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: 
      Column(children: [

        ElevatedButton(onPressed: (){}, child: Text('sign in')
        
        ),
      ],)
      ,
    );
  }
}