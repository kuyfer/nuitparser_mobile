import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'models/telex_model.dart';
import 'screens/telex_list_screen.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => TelexModel(),
      child: MaterialApp(
        title: 'Telex Messages',
        theme: ThemeData(
          primarySwatch: Colors.blue,
          visualDensity: VisualDensity.adaptivePlatformDensity,
        ),
        home: TelexListScreen(),
        debugShowCheckedModeBanner: false,
      ),
    );
  }
}