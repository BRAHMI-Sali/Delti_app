 import'package:flutter/material.dart';

import'core/widgets/ClientProfile.dart';
import 'core/widgets/Splash_screen.dart';
import 'core/widgets/my_tickets_screen.dart';
 void main() {
   runApp(const DeltiApp());
 }

 class DeltiApp extends StatelessWidget {
     const DeltiApp({super.key});
   
   @override
   Widget build(BuildContext context) {
     return MaterialApp(
       title: 'Delti',
       debugShowCheckedModeBanner: false,
     
       home:  DeltiSplashScreen(nextScreen: ClientProfile( )),
       routes: {
        'Client':(context)=> DeltiSplashScreen(nextScreen: ClientProfile()),
       },
     );
   }
 }

