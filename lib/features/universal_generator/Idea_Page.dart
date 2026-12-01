import 'package:flutter/material.dart';
import 'package:elly_business_console/features/universal_generator/Home_Page.dart';
import 'package:elly_business_console/features/universal_generator/Side_Bar.dart';
import 'package:elly_business_console/features/universal_generator/utils.dart'; 
import 'package:elly_business_console/features/universal_generator/PDF_Displayer.dart'; 

class IdeaPage extends StatefulWidget {

  final String idea; 

  const IdeaPage({
    super.key, 
    required this.idea,
  }); 

  @override
  State<IdeaPage> createState() => _MyIdeaPageState();
}

class _MyIdeaPageState extends State<IdeaPage> {
  
  List<String> defaultDocuments = ["business_model", "business_plan"];
  List<String> invoices = []; 
  List<String> powerpoints = []; 
  bool loading = false; 


  @override 
  void initState(){
    super.initState(); 
    loadDocuments(); 
   
  }

  void reverseLoader() {
    setState(() {
      loading = !loading; 
    });
  }

  void loadDocuments() async {
    
    reverseLoader(); 

    print("Idea page InitState activated"); 
    await loadInvoices(); 
    await loadPowerPoints(); 

    reverseLoader(); 
  }

  Future<void> loadInvoices() async {
    print("Load Invoices activated"); 

    List<String> result = await BackEnd.getInvoices(widget.idea); 
    print("Invoices recieved:  $result"); 

    setState(() {
      print("(db to api) Invoice List: "); 
      print(result); 
      invoices = result; 
    });
    print("Invoices set:  $invoices"); 
  }

  Future<void> loadPowerPoints() async {
    print("Load Ideas activated"); 

    List<String> result = await BackEnd.getPowerPoints(widget.idea); 
    print("PowerPoints recieved:  $result"); 

    setState(() {
      print("(db to api) PowerPoint list: "); 
      print(result); 
      powerpoints = result; 
    });
    print("PointPoints set:  $powerpoints"); 
  }

  Future<void> removeInvoice(String invoiceNumber) async {

    reverseLoader(); 

    await BackEnd.removeInvoice(widget.idea, invoiceNumber); 
    await loadInvoices(); 

    reverseLoader(); 
  }

  Future<void> removePowerPoint(String powerpoint) async {

    reverseLoader(); 
    await BackEnd.removePowerPoint(widget.idea, powerpoint); 
    await loadPowerPoints(); 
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
            AppBar(title: Center(child: Text(widget.idea))),
          
          drawer: 
            Drawer(
              child: Center(child: SideBar(idea: widget.idea,)),
              backgroundColor: Theme.of(context).drawerTheme.backgroundColor,
            ),

          body:
            //This column is used to display all documents. 
            buildBackground( 
              child: Column(
                children: [
                  
                  Expanded(
                    child: ListView.builder( //make list of ideas
                      itemCount: defaultDocuments.length + invoices.length + powerpoints.length,
                        itemBuilder: (context, index) {
                          
                          //Display default documents. 
                          if (index < defaultDocuments.length) {
                            return Padding( //include padding between items
                                  padding: const EdgeInsetsGeometry.all(8.0), //specify amount of padding
                                  child: Row( //Item specifications
                                    children: [
                                      Expanded( //Big button
                                        child: ElevatedButton(
                                          onPressed: () {PDF_Displayer(context, defaultDocuments[index], widget.idea, document_type: "default"); },
                                          child: Text(defaultDocuments[index])
                                        ),
                                      ),

                                    ],
                                  )
                                ); 
                          }

                          //display invoices
                          else if (index < (defaultDocuments.length + invoices.length)) {
                            return Padding( //include padding between items
                                  padding: const EdgeInsetsGeometry.all(8.0), //specify amount of padding
                                  child: Row( //Item specifications
                                    children: [
                                      Expanded( //Big button
                                        child: ElevatedButton(
                                          onPressed: () {PDF_Displayer(context, "INV-" + invoices[index - defaultDocuments.length], widget.idea, document_type: "invoice");},
                                          child: Text("INV-" + invoices[index - defaultDocuments.length])
                                        ),
                                      ),

                                      IconButton( // X button
                                        onPressed: () {removeInvoice(invoices[index - defaultDocuments.length]);}, 
                                        icon: Icon(Icons.close),
                                      ),

                                    ],
                                  )
                                ); 
                          }

                          //Display powerpoints
                          else {
                            return Padding( //include padding between items
                                  padding: const EdgeInsetsGeometry.all(8.0), //specify amount of padding
                                  child: Row( //Item specifications
                                    children: [
                                      Expanded( //Big button
                                        child: ElevatedButton(
                                          onPressed: () {PDF_Displayer(context, powerpoints[index - (defaultDocuments.length + invoices.length)], widget.idea, document_type: "powerpoint");},
                                          child: Text(powerpoints[index - (defaultDocuments.length + invoices.length)])
                                        ),
                                      ),

                                      IconButton( // X button
                                        onPressed: () {removePowerPoint(powerpoints[index - (defaultDocuments.length + invoices.length)]); }, 
                                        icon: Icon(Icons.close),
                                      ),

                                    ],
                                  )
                                ); 
                          }


                        },
                      )
                    
                  ),


                ]
              )
            ),  

          bottomNavigationBar: 
              Container(
                  color: Theme.of(context).bottomAppBarTheme.color,
                  height: MediaQuery.of(context).size.height * 0.1,
                  child: Padding( padding: const EdgeInsets.all(10),
                    child: Row(children: [
                        Expanded(
                            child: ElevatedButton(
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

                              child: Text("Return")), 
                          
                        ),
                    ],)
                  )
                ), 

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