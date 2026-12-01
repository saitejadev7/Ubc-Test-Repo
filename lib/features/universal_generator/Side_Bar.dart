import 'package:flutter/material.dart';
import 'package:elly_business_console/features/universal_generator/Presentation_Home.dart'; 
import 'package:elly_business_console/features/universal_generator/Idea_Page.dart'; 
import 'package:elly_business_console/features/universal_generator/Invoice_Home.dart'; 
import 'package:elly_business_console/features/universal_generator/Excel_Home.dart';

class SideBar extends StatefulWidget {

  final String idea; 

  const SideBar({
    super.key, 
    required this.idea,
  }); 

  @override
  State<SideBar> createState() => _SideBarPageState();
}

class _SideBarPageState extends State<SideBar> {
  


  @override
  Widget build(BuildContext context) {

    
      
    return Container(
      child: Padding(  
        padding: EdgeInsets.all(10), 
        child: Center(
        child: ListView(
          children: [

            Padding(  
              padding: EdgeInsets.all(10), 
              child: ElevatedButton(
                onPressed: () { //button to home page. 

                  Navigator.pushAndRemoveUntil( //Navigate back to presentation page 
                    context,
                    MaterialPageRoute(
                      builder: (context) => IdeaPage(idea: widget.idea,),
                    ),
                    (route) => false,
                  ); }, 

                child: Text("Documents")
              )
            ), 

            Padding(  
              padding: EdgeInsets.all(10), 
              child: ElevatedButton(
                onPressed: () { //button to home page. 

                  Navigator.pushAndRemoveUntil( //Navigate back to presentation page 
                    context,
                    MaterialPageRoute(
                      builder: (context) => PresentationPage(idea: widget.idea,),
                    ),
                    (route) => false,
                  ); }, 

                child: Text("Generate Presentation")
              )
            ), 


            Padding(  
              padding: EdgeInsets.all(10), 
              child: ElevatedButton(
                onPressed: () { //button to home page. 

                  Navigator.pushAndRemoveUntil( //Navigate back to presentation page 
                    context,
                    MaterialPageRoute(
                      builder: (context) => InvoiceHomePage(idea: widget.idea,),
                    ),
                    (route) => false,
                  ); }, 

                child: Text("Generate Invoice")
              )
            ), 

            Padding(  
              padding: EdgeInsets.all(10), 
              child: ElevatedButton(
                onPressed: () { //button to home page. 

                  Navigator.pushAndRemoveUntil( //Navigate back to presentation page 
                    context,
                    MaterialPageRoute(
                      builder: (context) => ExcelHomePage(idea: widget.idea,),
                    ),
                    (route) => false,
                  ); }, 

                child: Text("Generate Excel")
              )
            ), 

            ],
          )
        )
      )
    );
  }
}