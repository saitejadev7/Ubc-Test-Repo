import 'package:flutter/material.dart';
import 'package:elly_business_console/features/universal_generator/Home_Page.dart';
import 'package:elly_business_console/features/universal_generator/Side_Bar.dart'; 
import 'package:elly_business_console/features/universal_generator/utils.dart'; 
import 'package:elly_business_console/features/universal_generator/ERROR_Displayer.dart'; 

class PresentationPage extends StatefulWidget {

  final String idea;
  final List<String> styles = const ["creative", "ocean"]; 
  

  const PresentationPage({
    super.key, 
    required this.idea,
  }); 

  @override
  State<PresentationPage> createState() => _MyPresentationPageState();
}

class _MyPresentationPageState extends State<PresentationPage> {
  
  String selectedStyle = "ocean"; 
  bool loading = false; 

  String errorMessage = "";
  bool showError = false; 

  void _selectStyle(String style) {
    reverseLoader();
    setState(() {
      selectedStyle = style; 
    });
    reverseLoader(); 
  }

  void reverseLoader() {
    setState(() {
      loading = !loading; 
    });
  }

  void reverseError() {
    setState(() {
      showError = !showError; 
    });
  }

  void setErrorMessage(String message) {
    setState(() {
      errorMessage = message; 
    });
  }

  void _addPowerPoint(String idea, String Style) async{
    reverseLoader(); 
    print("Add powerpoint activated"); 
    Map<String, dynamic> response = await BackEnd.addPowerPoint(idea, Style);  
    reverseLoader(); 

    if (response["Result"] == false) {
      setErrorMessage(response["Message"]); 
      reverseError(); 
    }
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

    return Stack (
      children: [
        Scaffold(

          appBar: 
            AppBar(title: Center(child: Text(widget.idea + ": PowerPoint Generator"))),
          
          drawer: 
            Drawer(
              child: Center(child:
                SideBar(idea: widget.idea)
              )
            ),

          body: 
            

                //Displayer different selectable powerpoint style options
              buildBackground(
                child:Center(
                  child: Column(
                    children: [
                      Expanded(
                        child: ListView.builder( //make list of ideas
                          itemCount: widget.styles.length,
                            itemBuilder: (context, index) {
                              return Padding( //include padding between items
                                      padding: const EdgeInsetsGeometry.all(8.0), //specify amount of padding
                                      child: Row( //Item specifications
                                        children: [
                                    
                                          Expanded( //Big button
                                            child: ElevatedButton(
                                              onPressed: () {_selectStyle(widget.styles[index]);},
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: (widget.styles[index] == selectedStyle) ? Colors.green : Colors.grey,
                                              ),
                                              child: Text(widget.styles[index]),
                                            ),
                                          ),

                                        ],
                                      )
                                    ); 
                            },
                          )
                      ),

                    ],

                  ),
                ),  
              ),
              
                    

          bottomNavigationBar: Container(
                  color: Theme.of(context).bottomAppBarTheme.color,
                  height: MediaQuery.of(context).size.height * 0.1,
                  child: Padding( padding: const EdgeInsets.all(10),
                    child: Row(
                      children: [  

                        Expanded(child: 
                          ElevatedButton(
                            onPressed: () { //button to home page. 

                              Navigator.pushAndRemoveUntil( //Navigate back to Home
                                context,
                                MaterialPageRoute(
                                  builder: (context) => MyHomePage(title: "Home Page",),
                                ),
                                (route) => false,
                              ); 
                            }, 

                            style: ElevatedButton.styleFrom(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10)
                              )
                            ), 


                            child: Text("Return")
                          ),
                        ),
                        
                        Expanded(child:
                          ElevatedButton(
                            onPressed: () {_addPowerPoint(widget.idea, selectedStyle);},

                            style: ElevatedButton.styleFrom(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10)
                              )
                            ), 

                            child: Text("Generate Presentation")
                          )
                        ),
                      ]
                    )
                  )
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
          
        
        if (showError) 
          ERROR_Displayer(context, errorMessage, reverseError)
        
           
      ]
    ); 
      
  }
}