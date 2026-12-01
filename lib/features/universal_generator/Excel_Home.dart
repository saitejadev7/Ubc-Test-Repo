import 'package:flutter/material.dart';
import 'package:elly_business_console/features/universal_generator/Home_Page.dart';
import 'package:elly_business_console/features/universal_generator/Side_Bar.dart'; 

import 'package:elly_business_console/features/universal_generator/excelGenMain.dart';

class ExcelHomePage extends StatefulWidget {

  final String idea; 

  const ExcelHomePage({
    super.key, 
    required this.idea,
  }); 

  @override
  State<ExcelHomePage> createState() => _ExcelHomePageState();
}

class _ExcelHomePageState extends State<ExcelHomePage> {
  


  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: 
        AppBar(title: Center(child: Text(widget.idea + ": Excel Generator"))),
      
      drawer: 
        Drawer(
          child: Center(child:
            SideBar(idea: widget.idea)
          )
        ),

      body: 
        Center(child: ExcelGenApp()),
          

      bottomNavigationBar: 
          Container(
            color: Theme.of(context).bottomAppBarTheme.color,
            height: MediaQuery.of(context).size.height * 0.1,
            child: Padding( padding: const EdgeInsets.all(10),
              child: Center(child: 
                ElevatedButton(
                  onPressed: () { //button to home page. 

                    Navigator.pushAndRemoveUntil( //Navigate back to Home
                      context,
                      MaterialPageRoute(
                        builder: (context) => MyHomePage(title: "Home Page",),
                      ),
                      (route) => false,
                    ); }, 

                  style: ElevatedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)
                    )
                  ), 

                  child: Text("Return")
                )
              ), 
            )
          ),
    
    ); 
      
  }
}