import 'package:flutter/material.dart';
import 'add_Idea.dart'; 
import 'Idea_Page.dart'; 
import 'utils.dart'; 
import 'package:elly_business_console/features/universal_generator/ERROR_Displayer.dart'; 

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title, this.onReturn});

  final String title;
  final VoidCallback? onReturn;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  List<String> ideas = [];
  bool loading = false;

  String errorMessage = "";
  bool showError = false; 

  @override 
  void initState() {
    super.initState(); 

    print("Home page InitState activated"); 

    loadIdeas(); 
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
  
  Future<void> loadIdeas() async {
    print("Load Ideas activated"); 

    try {
      List<String> result = await BackEnd.getIdeaList(); 
      print("Ideas recieved:  $result"); 

      if (!mounted) return;
      setState(() {
        print("(db to api) ideaList: "); 
        print(result); 
        ideas = result; 
      });
      print("Ideas set:  $ideas"); 
    } catch (e) {
      print("Warning: failed to load ideas: $e");
    }
  }

  void _removeIdea(String idea) async{
    print("Remove idea activated"); 
    await BackEnd.removeIdea(idea); 
    await loadIdeas(); 
  }

  void _addIdea(String idea) async{
    setState(() {
      loading = true;
    });
    print("Add Ideas activated"); 
    try {
      Map<String, dynamic> response = await BackEnd.addIdea(idea); 
      await loadIdeas(); 
      if (!mounted) return;
      if (response["Result"] == false) {
        setErrorMessage(response["Message"]?.toString() ?? "Failed to create idea."); 
        reverseError(); 
      }
    } catch (e) {
      if (!mounted) return;
      setErrorMessage("Failed to create idea: $e");
      reverseError();
    } finally {
      if (mounted) {
        setState(() {
          loading = false;
        });
      }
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

    double screenHeight = MediaQuery.of(context).size.height;

    return Stack( 
      children: [ 
        Scaffold(
          appBar: AppBar(
            // TRY THIS: Try changing the color here to a specific color (to
            // Colors.amber, perhaps?) and trigger a hot reload to see the AppBar
            // change color while the other colors stay the same.

            // backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
            // foregroundColor: Theme.of(context).appBarTheme.foregroundColor,

            // Here we take the value from the MyHomePage object that was created by
            // the App.build method, and use it to set our appbar title.
            title: Text(widget.title),
            centerTitle: true,
          ),
          body: buildBackground(
            child:  Center(
            // Center is a layout widget. It takes a single child and positions it
            // in the middle of the parent.
              child: Column(
                // Column is also a layout widget. It takes a list of children and
                // arranges them vertically. By default, it sizes itself to fit its
                // children horizontally, and tries to be as tall as its parent.
                //
                // Column has various properties to control how it sizes itself and
                // how it positions its children. Here we use mainAxisAlignment to
                // center the children vertically; the main axis here is the vertical
                // axis because Columns are vertical (the cross axis would be
                // horizontal).
                //
                // TRY THIS: Invoke "debug painting" (choose the "Toggle Debug Paint"
                // action in the IDE, or press "p" in the console), to see the
                // wireframe for each widget.
                mainAxisAlignment: .center,

                children: [

                  Expanded(
                    child: ListView.builder( //make list of ideas
                      itemCount: ideas.length,
                        itemBuilder: (context, index) {
                          return Padding( //include padding between items
                                  padding: const EdgeInsetsGeometry.all(8.0), //specify amount of padding
                                  child: Row( //Item specifications
                                    children: [
                                
                                      Expanded( //Big button
                                        child: ElevatedButton(
                                          onPressed: () {
                                            Navigator.pushAndRemoveUntil(
                                              context,
                                              MaterialPageRoute(
                                                builder: (context) => IdeaPage(
                                                  idea: ideas[index], 
                                                ),
                                              ),
                                              (route) => false,
                                            );
                                          },
                                          child: Text(ideas[index])
                                        ),
                                      ),

                                      IconButton( // X button
                                        onPressed: () {
                                          _removeIdea(ideas[index]); 
                                        }, 
                                        icon: Icon(Icons.close),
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
            height: screenHeight * 0.1,
            child: Padding( padding: const EdgeInsets.all(10),
                    child: Row(children: [
                  
                      Expanded(
                        child: ElevatedButton(
                          onPressed: widget.onReturn ?? () => Navigator.of(context, rootNavigator: true).maybePop(), 
                          style: ElevatedButton.styleFrom(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10)
                            )
                          ), 
                          child: Text("Return"), 
                        )
                      ),

                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {add_Idea_Popup(context, ideas, _addIdea);}, 
                          style: ElevatedButton.styleFrom(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10)
                            )
                          ), 
                          child: Text("Add Idea"), 
                        )
                      ),
                        
                      ])
                    ),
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
        
      if (showError) 
          ERROR_Displayer(context, errorMessage, reverseError)

      ]
    );
    
  }
}
