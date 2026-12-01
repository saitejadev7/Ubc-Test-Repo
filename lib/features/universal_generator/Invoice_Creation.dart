// import 'dart:nativewrappers/_internal/vm/lib/ffi_native_type_patch.dart';

import 'package:flutter/material.dart';
import 'package:elly_business_console/features/universal_generator/Invoice_Home.dart'; 
import 'package:elly_business_console/features/universal_generator/Side_Bar.dart'; 
import 'package:elly_business_console/features/universal_generator/ERROR_Displayer.dart'; 
import "utils.dart"; 

class InvoiceCreationPage extends StatefulWidget {

  final String idea; 
  final String template; 

  const InvoiceCreationPage({
    super.key, 
    required this.idea,
    required this.template,
  }); 

  @override
  State<InvoiceCreationPage> createState() => _InvoiceCreationPageState();
}

class _InvoiceCreationPageState extends State<InvoiceCreationPage> {

  List<dynamic> itemList = [
    {
      "Description": TextEditingController(),
      "Quantity": TextEditingController(text: "0"),
      "Price": TextEditingController(text: "0"),
    }
  ];
  TextEditingController busienssName = TextEditingController(); 
  TextEditingController senderAddress = TextEditingController(); 
  TextEditingController senderCity = TextEditingController(); 
  TextEditingController senderEmail = TextEditingController(); 
  TextEditingController senderPhone = TextEditingController(); 
  TextEditingController abn = TextEditingController();

  TextEditingController recieverName = TextEditingController();
  TextEditingController companyName = TextEditingController();
  TextEditingController recieverAddress = TextEditingController();
  TextEditingController recieverCity = TextEditingController();
  TextEditingController recieverEmail = TextEditingController();

  TextEditingController invoiceNumber = TextEditingController();
  TextEditingController invoiceIssueDate = TextEditingController();
  TextEditingController invoiceDueDate = TextEditingController();
  // TextEditingController currency = TextEditingController();
  String? currency = "\$";
  TextEditingController taxRate = TextEditingController(text: "0");
  TextEditingController notes = TextEditingController(); 

  bool loading = false; 

  String errorMessage = "";
  bool showError = false; 


  @override 
  void initState(){
    super.initState(); 
    reverseloader();
    _loadTemplate(); 
    reverseloader(); 
    
  }

  void reverseloader() {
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

  Future<void> _loadTemplate() async{
    Map<String, dynamic> invoiceData = await BackEnd.getTemplateData(widget.idea, widget.template); 

    setState(() {
      itemList = invoiceData["Line Items"]; 
      busienssName = TextEditingController(text: invoiceData["Sender Name"]); 
      senderAddress = TextEditingController(text: invoiceData["Sender Address"]); 
      senderCity = TextEditingController(text: invoiceData["Sender City"]); 
      senderEmail = TextEditingController(text: invoiceData["Sender Email"]); 
      senderPhone = TextEditingController(text: invoiceData["Sender Phone"]); 
      abn = TextEditingController(text: invoiceData["Sender ABN"]);

      recieverName = TextEditingController(text: invoiceData["Client Name"]);
      companyName = TextEditingController(text: invoiceData["Client Company"]);
      recieverAddress = TextEditingController(text: invoiceData["Client Address"]);
      recieverCity = TextEditingController(text: invoiceData["Client City"]);
      recieverEmail = TextEditingController(text: invoiceData["Client Email"]);

      invoiceNumber = TextEditingController(text: invoiceData["Invoice Number"]);
      invoiceIssueDate = TextEditingController(text: invoiceData["Issue Date"]);
      invoiceDueDate = TextEditingController(text: invoiceData["Due Date"]);
      print(invoiceData["Currency"]); 
      currency = invoiceData["Currency"];
      taxRate = TextEditingController(text: invoiceData["Tax Rate"]);
      notes = TextEditingController(text: invoiceData["Notes"]); 
    });
  }

  void _addItem() {
    setState(() {
      itemList.add(
        {
          "Description": TextEditingController(),
          "Quantity": TextEditingController(text: "0"),
          "Price": TextEditingController(text: "0"),
        }

      ); 
    });
  }

  Future<String> _saveInvoice() async{

    reverseloader(); 
    print("Starting _saveInvoice function"); 

    if (double.tryParse(taxRate.text) == null) {
      print("Warning: Tax rate input invalid");
      print("Deactivating _saveInvoice function"); 
      reverseloader(); 

      setErrorMessage("Warning: Tax rate input invalid"); 
      reverseError(); 

      return "";
    } 

    if (double.tryParse(invoiceNumber.text) == null) {
      print("Warning: Invoice number input invalid");
      print("Deactivating _saveInvoice function"); 
      reverseloader(); 

      setErrorMessage("Warning: Invoice number input invalid"); 
      reverseError(); 
      return "";
    } 
    

    Map<String, dynamic> invoice = {
        "Sender Name": busienssName.text, 
        "Sender Address": senderAddress.text, 
        "Sender City": senderCity.text, 
        "Sender Email": senderEmail.text, 
        "Sender Phone": senderPhone.text, 
        "Sender ABN": abn.text, 
        "Client Name": recieverName.text, 
        "Client Company": companyName.text, 
        "Client Address": recieverAddress.text, 
        "Client City": recieverCity.text, 
        "Client Email": recieverEmail.text, 
        "Invoice Number": invoiceNumber.text, 
        "Issue Date": invoiceIssueDate.text, 
        "Due Date": invoiceDueDate.text, 
        "Currency": currency, 
        "Tax Rate": double.parse(taxRate.text), 
        "Line Item": [], 
        "Notes": notes.text

    }; 

    for (int i = 0; i < itemList.length; ++i) {
      print("going through items..."); 
      try {

        int itemIndex = i+1; 
        print("item $itemIndex"); 

        if (int.tryParse(itemList[i]["Quantity"]?.text ?? "0") == null) {
          print("Warning: Invalid quantity for item $itemIndex");  
          print("Deactivating _saveInvoice function"); 
          reverseloader(); 

          setErrorMessage("Warning: Invalid quantity for item $itemIndex"); 
          reverseError(); 

          return "";
        }

        if (double.tryParse(itemList[i]["price"]?.text ?? "0") == null) {
          print("Warning: Invalid price for item $itemIndex");  
          print("Deactivating _saveInvoice function"); 
          reverseloader(); 

          setErrorMessage("Warning: Invalid price for item $itemIndex"); 
          reverseError(); 
          return "";
        }
        

        String description = itemList[i]["Description"]?.text ?? ""; 
        int quantity = int.parse(itemList[i]["Quantity"]?.text ?? "0"); 
        double unitPrice = double.parse(itemList[i]["Price"]?.text ?? "0"); 

        if ((description.trim() != "") && (quantity != 0)) {

          invoice["Line Item"].add({
            "id": itemIndex, 
            "description": description,
            "quantity": quantity, 
            "unit_price": unitPrice 
          }); 
        }
        else if ((description.trim() != "") && (quantity == 0)) {
          print("Warning: Quantity of 0 for item '$description' is invalid.");
          print("To remove item please leave item description and quantity blank");
          reverseloader(); 

          setErrorMessage("Warning: Quantity of 0 for item '$description' is invalid.\nTo remove item please leave item description and quantity blank"); 
          reverseError(); 
          return ""; 
        }
        else if ((description.trim() == "") && (quantity != 0)) {
          print("Warning: Please provide a description for item $itemIndex.");
          print("To remove item please leave item description and quantity blank.");
          reverseloader(); 

          setErrorMessage("Warning: Please provide a description for item $itemIndex.\nTo remove item please leave item description and quantity blank."); 
          reverseError();
          return ""; 
        }

      }
      catch (e) {
        print("Warning failed to save invoice:"); 
        print(e); 
        reverseloader();

        String message = "Warning failed to save invoice: $e"; 
        setErrorMessage(message); 
        reverseError();
        return ""; 

      }
      
    }

    if (invoice["Line Item"].isEmpty) {
      print("Warning: invoice must contain at least one item"); 
      reverseloader(); 

      String message = "Warning: invoice must contain at least one item"; 
      setErrorMessage(message); 
      reverseError();
      return ""; 
    }
    else {
      print("List not empty");
      print(invoice["Line Item"]);
    }
    
    Map<String, dynamic> response = await BackEnd.addInvoice(invoice, widget.idea); 

    if (response["Result"] == false){
      print("Error found"); 
      setErrorMessage(response["Message"]); 
      reverseError();
    }

    print("_saveInvoice function successful"); 
    reverseloader(); 
    return "";


  }

  Widget _buildField({
    required TextEditingController controller,
    required String label,
    TextInputType? keyboardType,
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      style: const TextStyle(fontSize: 12, color: Colors.white),
      decoration: InputDecoration(
        isDense: true,
        labelText: label,
        labelStyle: const TextStyle(fontSize: 11, color: Colors.white70),
        contentPadding: const EdgeInsets.symmetric(horizontal: 9, vertical: 8),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.2)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFF6366F1), width: 1.5),
        ),
      ),
    );
  }

  Widget _buildSectionCard({
    required String title,
    required List<Widget> children,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1B2E),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: Color(0xFF818CF8),
            ),
          ),
          const SizedBox(height: 6),
          ...children,
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    return Stack(
      children: [
        Scaffold(
          appBar: AppBar(
            toolbarHeight: 44,
            title: Center(
              child: Text(
                "${widget.idea}: Invoice Creation",
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              ),
            ),
          ),
          
          drawer: 
            Drawer(
              child: Center(child:
                SideBar(idea: widget.idea)
              )
            ),          body: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Business Details
                _buildSectionCard(
                  title: "Business Details",
                  children: [
                    _buildField(controller: busienssName, label: "Business / Your Name"),
                    const SizedBox(height: 6),
                    _buildField(controller: senderAddress, label: "Address", keyboardType: TextInputType.streetAddress),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(child: _buildField(controller: senderCity, label: "City, State, ZIP")),
                        const SizedBox(width: 6),
                        Expanded(child: _buildField(controller: senderPhone, label: "Phone", keyboardType: TextInputType.phone)),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(child: _buildField(controller: senderEmail, label: "Email", keyboardType: TextInputType.emailAddress)),
                        const SizedBox(width: 6),
                        Expanded(child: _buildField(controller: abn, label: "ABN / Tax ID (optional)", keyboardType: TextInputType.number)),
                      ],
                    ),
                  ],
                ),

                // Client Details
                _buildSectionCard(
                  title: "Client Details",
                  children: [
                    Row(
                      children: [
                        Expanded(child: _buildField(controller: recieverName, label: "Client Name")),
                        const SizedBox(width: 6),
                        Expanded(child: _buildField(controller: companyName, label: "Company (optional)")),
                      ],
                    ),
                    const SizedBox(height: 6),
                    _buildField(controller: recieverAddress, label: "Address", keyboardType: TextInputType.streetAddress),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(child: _buildField(controller: recieverCity, label: "City, State, ZIP")),
                        const SizedBox(width: 6),
                        Expanded(child: _buildField(controller: recieverEmail, label: "Email", keyboardType: TextInputType.emailAddress)),
                      ],
                    ),
                  ],
                ),

                // Invoice Details
                _buildSectionCard(
                  title: "Invoice Details",
                  children: [
                    Row(
                      children: [
                        Expanded(
                          flex: 4,
                          child: _buildField(controller: invoiceNumber, label: "Invoice #", keyboardType: TextInputType.number),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          flex: 3,
                          child: DropdownButtonFormField<String>(
                            decoration: InputDecoration(
                              isDense: true,
                              labelText: "Currency",
                              labelStyle: const TextStyle(fontSize: 10.5, color: Colors.white70),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: BorderSide(color: Colors.white.withOpacity(0.2)),
                              ),
                            ),
                            dropdownColor: const Color(0xFF1E1B2E),
                            value: currency,
                            style: const TextStyle(fontSize: 12, color: Colors.white),
                            items: const [
                              DropdownMenuItem(value: "\$", child: Text("\$")),
                              DropdownMenuItem(value: "€", child: Text("€")),
                              DropdownMenuItem(value: "£", child: Text("£")),
                              DropdownMenuItem(value: "¥", child: Text("¥")),
                              DropdownMenuItem(value: "₹", child: Text("₹")),
                              DropdownMenuItem(value: "₩", child: Text("₩")),
                              DropdownMenuItem(value: "₫", child: Text("₫")),
                            ],
                            onChanged: (value) => setState(() => currency = value),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          flex: 3,
                          child: _buildField(controller: taxRate, label: "Tax %", keyboardType: TextInputType.number),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(child: _buildField(controller: invoiceIssueDate, label: "Issue (YYYY-MM-DD)")),
                        const SizedBox(width: 6),
                        Expanded(child: _buildField(controller: invoiceDueDate, label: "Due (YYYY-MM-DD)")),
                      ],
                    ),
                  ],
                ),

                // Line Items
                _buildSectionCard(
                  title: "Line Items",
                  children: [
                    ...List.generate(itemList.length, (index) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Row(
                          children: [
                            Expanded(
                              flex: 5,
                              child: _buildField(
                                controller: itemList[index]["Description"],
                                label: "Item ${index + 1} - Description",
                              ),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              flex: 2,
                              child: _buildField(
                                controller: itemList[index]["Quantity"],
                                label: "Qty",
                                keyboardType: TextInputType.number,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              flex: 3,
                              child: _buildField(
                                controller: itemList[index]["Price"],
                                label: "Unit Price",
                                keyboardType: TextInputType.number,
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        onPressed: _addItem,
                        icon: const Icon(Icons.add, size: 14),
                        label: const Text("Add New Item", style: TextStyle(fontSize: 11)),
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                      ),
                    ),
                  ],
                ),

                // Notes
                _buildSectionCard(
                  title: "Notes / Payment Instructions (optional)",
                  children: [
                    _buildField(controller: notes, label: "Notes", maxLines: 2),
                  ],
                ),
              ],
            ),
          ),

              

          bottomNavigationBar: Container(
            color: Theme.of(context).bottomAppBarTheme.color,
            height: 48,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(
                          builder: (context) => InvoiceHomePage(idea: widget.idea),
                        ),
                        (route) => false,
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    child: const Text("Return", style: TextStyle(fontSize: 12)),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _saveInvoice,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    child: const Text("Save Invoice", style: TextStyle(fontSize: 12)),
                  ),
                ),
              ],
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