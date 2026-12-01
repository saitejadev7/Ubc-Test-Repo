import 'package:flutter/material.dart';
import 'package:elly_business_console/features/universal_generator/Home_Page.dart';
import 'package:elly_business_console/features/universal_generator/Side_Bar.dart'; 
import 'package:elly_business_console/features/universal_generator/Template_Creation.dart'; 
import 'package:elly_business_console/features/universal_generator/Invoice_Creation.dart';

import 'utils.dart'; 

class InvoiceHomePage extends StatefulWidget {

  final String idea; 

  const InvoiceHomePage({
    super.key, 
    required this.idea,
  }); 

  

  @override
  State<InvoiceHomePage> createState() => _InvoiceHomePageState();
}

class _InvoiceHomePageState extends State<InvoiceHomePage> {
  
  List<String> templates = ["Blank Template"]; 
  bool loading = false; 

  @override 
  void initState(){
    super.initState(); 
    reverseLoader(); 
    loadTemplates(); 
    reverseLoader(); 
    
  }

  void reverseLoader() {
    setState(() {
      loading = !loading; 
    });
  }

  Future<void> loadTemplates() async {
    print("Load templates activated"); 

    List<String> result = await BackEnd.getTemplates(widget.idea); 
    print("templates recieved:  $result"); 

    setState(() {
      print("(db to api) templates list: "); 
      print(result); 
      templates = result; 
    });
    print("templates set:  $templates"); 
  }

  Future<void> removeTemplate(String template) async {
    reverseLoader(); 
    await BackEnd.removeTemplate(widget.idea, template); 
    await loadTemplates(); 
    print("Remove template deactivated");
    reverseLoader(); 
  }

  Widget buildBackground({required Widget child}) {
    return Container(
      decoration: const BoxDecoration(
        gradient: RadialGradient(
          center: Alignment(0.0, -0.2),
          radius: 0.9,
          colors: [
            Color(0xFF280E52),
            Color(0xFF090414),
          ],
          stops: [0.0, 1.0],
        ),
      ),
      child: child,
    );
  }


  @override
  Widget build(BuildContext context) {

    return Stack(
      children: [
        Scaffold(

          appBar: 
            AppBar(title: Center(child: Text(widget.idea + ": Invoice Generator"))),
          
          drawer: 
            Drawer(
              child: Center(child:
                SideBar(idea: widget.idea)
              )
            ),

          body: 
            buildBackground(
              child: Column(
                children: [
                  Expanded(
                    child: ListView.builder( //make list of ideas
                      itemCount: templates.length,
                        itemBuilder: (context, index) {

                          //Display all templates (except for "Blank Template")
                          if (index > 0) {
                            return Padding( //include padding between items
                                padding: const EdgeInsetsGeometry.all(8.0), //specify amount of padding
                                child: Row( //Item specifications
                                  children: [
                              
                                    Expanded( //Big button
                                      child: ElevatedButton(
                                        onPressed: () {
                                          Navigator.pushAndRemoveUntil( //Navigate back to Home
                                            context,
                                            MaterialPageRoute(
                                              builder: (context) => InvoiceCreationPage(idea: widget.idea, template: templates[index],),
                                            ),
                                            (route) => false,
                                          );
                                        },
                                        child: Text(templates[index]),
                                      ),
                                    ),
                                    
                                    IconButton( // X button
                                      onPressed: () {removeTemplate(templates[index]);}, 
                                      icon: Icon(Icons.close),
                                    ),

                                
                                  ],
                                )
                              ); 
                          }

                          //Display "Blank Template" without the remove button
                          else {

                            return Padding( //include padding between items
                                padding: const EdgeInsetsGeometry.all(8.0), //specify amount of padding
                                child: Row( //Item specifications
                                  children: [
                              
                                    Expanded( //Big button
                                      child: ElevatedButton(
                                        onPressed: () {
                                          Navigator.pushAndRemoveUntil( //Navigate back to Home
                                            context,
                                            MaterialPageRoute(
                                              builder: (context) => InvoiceCreationPage(idea: widget.idea, template: templates[index],),
                                            ),
                                            (route) => false,
                                          );
                                        },
                                        child: Text(templates[index]),
                                      ),
                                    ),
                                  
                                  ],
                                )
                              );

                          }
                        },
                      )
                  ),

                ],

              ),
            ),
              

          bottomNavigationBar: 
              Container(
                  color: Theme.of(context).bottomAppBarTheme.color,
                  height: MediaQuery.of(context).size.height * 0.1,
                  child: Padding( padding: const EdgeInsets.all(10),
                    child: Row(children:[  
                      Expanded (
                        child: ElevatedButton(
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
                      
                      Expanded( 
                        child: ElevatedButton(
                          onPressed: () {

                            Navigator.pushAndRemoveUntil( //Navigate back to Home
                              context,
                              MaterialPageRoute(
                                builder: (context) => TemplateCreationPage(idea: widget.idea,),
                              ),
                              (route) => false,
                            );

                          },

                          style: ElevatedButton.styleFrom(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10)
                            )
                          ), 

                          child: Text("Create Templates"), 
                        )
                      ),
                    ]), 
                  ),
                )
        
        ), 

        if (loading) 
          Positioned.fill(
              child: Container(
                color: Colors.black54,
                child: Center(
                  child: CircularProgressIndicator(),
                ),
              ),
            ),
      ]
    ); 
      
  }
}