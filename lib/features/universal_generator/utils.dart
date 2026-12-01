

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:file_selector/file_selector.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/config/backend_url.dart';

class ApiConfig {
  static const String _urlOverride = String.fromEnvironment('UNIVERSAL_GEN_API_URL');

  static String get baseUrl => resolveBackendUrl(8003, override: _urlOverride);
}


class BackEnd {

  static final Dio dio = Dio();

  static String getFileLink(String idea, String file, {String type="default"}) {
    final baseUri = Uri.parse(ApiConfig.baseUrl);
    final segments = <String>[
      ...baseUri.pathSegments.where((s) => s.isNotEmpty),
      'files',
      idea,
      if (type == "invoice") 'Invoices',
      '$file.pdf',
    ];
    return baseUri.replace(pathSegments: segments).toString();
  }

  static Future<List<String>> getIdeaList() async {

    String link = ApiConfig.baseUrl + "/ideas"; 
    final response =  await dio.get(
      link,
    );
    
    Map<String, dynamic> data = response.data; 
    print("IdeaList from db: $data"); 
    bool result = data["Result"]; 

    if (result == false) {
      final message = data["Message"]; 
      print("warning db error: $message"); 
      return []; 
    }
    else {
      return List<String>.from(data["Message"]); 
    }

  }

  static Future<List<String>> getInvoices(String idea) async {
    String link = ApiConfig.baseUrl + "/invoice"; 
    final response =  await dio.get(
      link,
      queryParameters: {
        "idea": idea, 
      }
    );
 
    Map<String, dynamic> data = response.data; 
    print("Invoice List  from db: $data"); 
    bool result = data["Result"]; 

    if (result == false) {
      final message = data["Message"]; 
      print("warning db error: $message"); 
      return []; 
    }
    else {
      return List<String>.from(data["Message"]); 
    }
  } 

  static Future<List<String>> getPowerPoints(String idea) async {
    String link = ApiConfig.baseUrl + "/PowerPoints"; 
    final response =  await dio.get(
      link,
      queryParameters: {
        "input": idea, 
      }
    );

    print("Powerpoint List  from db: ${response.data}"); 
    return List<String>.from(response.data); 

  } 

  static Future<List<String>> getTemplates(String idea) async {
    String link = ApiConfig.baseUrl + "/Invoice_Templates"; 
    final response =  await dio.get(
      link,
      queryParameters: {
        "input": idea, 
      }
    );

    List<String> dbList = List<String>.from(response.data); 

    print("Templates List  from db: ${dbList}"); 

    List<String> finalList = ["Blank Template"]; 
    finalList.addAll(dbList); 

    return finalList; 
  }

  static Future<Map<String, dynamic>> getTemplateData(String idea, String template) async {
    String link = ApiConfig.baseUrl + "/Invoice_Template"; 
    final response =  await dio.get(
      link,
      queryParameters: {
        "idea": idea, 
        "template": template,
      }
    );

    Map<String, dynamic> contents = response.data; 

    print("response from backend: ${contents}");

    if (contents["Result"] == false) {
      print("Warning getTemplateData failed");
      print(contents["Message"]);  

      Map<String, dynamic> invoice = {
        "Sender Name": "", 
        "Sender Address": "", 
        "Sender City": "", 
        "Sender Email": "", 
        "Sender Phone": "", 
        "Sender ABN": "", 
        "Client Name": "", 
        "Client Company": "", 
        "Client Address": "", 
        "Client City": "", 
        "Client Email": "", 
        "Invoice Number": "1", 
        "Issue Date": "", 
        "Due Date": "", 
        "Currency": "\$", 
        "Tax Rate": "0", 
        "Line Items": [], 
        "Notes": ""

      };
      return invoice; 
    } 
    else {
      Map<String, dynamic> data = contents["Message"];
      print("Doing main points...");
      Map<String, dynamic> invoice = {
        "Sender Name": data["sender"]["name"], 
        "Sender Address": data["sender"]["address"], 
        "Sender City": data["sender"]["city"], 
        "Sender Email": data["sender"]["email"], 
        "Sender Phone": data["sender"]["phone"], 
        "Sender ABN": data["sender"]["abn"], 
        "Client Name": data["client"]["name"], 
        "Client Company": data["client"]["company"], 
        "Client Address": data["client"]["address"], 
        "Client City": data["client"]["city"], 
        "Client Email": data["client"]["email"], 
        "Invoice Number": data["invoice_number"].substring(4), 
        "Issue Date": data["issue_date"], 
        "Due Date": data["due_date"], 
        "Currency": data["currency"], 
        "Tax Rate": data["tax_rate"].substring(0, data["tax_rate"].length - 1), 
        "Line Items": [], 
        "Notes": data["notes"]

      }; 
      
      for (int i = 0; i < data["line_items"].length; ++i) {
        int itemIndex = i+1; 
        print("Doing item $itemIndex ...");
        Map<String, TextEditingController> item = {
          "Description": TextEditingController(text: data["line_items"][i]["description"]),
          "Quantity": TextEditingController(text: data["line_items"][i]["qty"].toString()),
          "Price": TextEditingController(text: data["line_items"][i]["unit_price"].toString()),
        };

        invoice["Line Items"].add(item); 
      }

      print("utils getTemplateData function done!!!");

      return invoice; 
    }

  }

  static addIdea(String Idea) async {
    print("Add Idea activated"); 
    String link = ApiConfig.baseUrl + "/BusinessModel&PlanGen"; 
    Response response = await dio.post(
      link,
      data: {
        "name": Idea,
      },
    );

    print("Response: $response"); 

    final data = response.data; 
    if (data["Result"] == false) {
      String message = data["Message"]; 
      print("Warning from untils.dart: $message"); 
      print("Returning $data"); 
      return data; 
    }
    else {
      link = ApiConfig.baseUrl + "/ideas"; 
      String ideaName = data["Idea"]; 
      Response ideaResponse = await dio.post(
        link,
        data: {
          "name": ideaName
        },
      );

      final ideaResult = ideaResponse.data;
      if (ideaResult is Map<String, dynamic> && ideaResult["Result"] == false) {
        return ideaResult;
      }
      Map<String, dynamic> output = Map<String, dynamic>.from(data);
      return output; 
      
    }
    
    // dynamic output = {"Result": true}; 
    // print("Returning $output"); 
    // return output; 

  }

  static addPowerPoint(String Idea, String Style) async {

    print("Add powerpoint activated"); 
    String link = ApiConfig.baseUrl + "/PowerPointGen"; 
    Response response = await dio.post(
      link,
      data: {
        "name": Idea,
        "style": Style, 
      },
    );

    final data = response.data; 
    if (data["Result"] == false) {
      String message = data["Message"]; 
      print("Warning from untils.dart: $message");
      return data;  
    }

    print("Add Powerpoint deactivated");

    return {"Result": true}; 

  }

  static addTemplate(Map<String, dynamic> templateData, String idea) async {

    print("Add template activated"); 
    String link = ApiConfig.baseUrl + "/Invoice_Templates"; 
    Response response = await dio.post(
      link,
      data: {
        "data": templateData, 
        "name": idea
      },
    );

    final data = response.data; 
    if (data["Result"] == false) {
      String message = data["Message"]; 
      print("Warning from untils.dart: $message"); 
      return data; 

    }
    print("Add template deactivated");

    return {"Result": true}; 

  }

  static addInvoice(Map<String, dynamic> invoiceData, String idea) async {

    print("Add invoice activated"); 
    String link = ApiConfig.baseUrl + "/Invoice"; 
    Response response = await dio.post(
      link,
      data: {
        "data": invoiceData, 
        "name": idea
      },
    );

    final data = response.data; 
    if (data["Result"] == false) {
      String message = data["Message"]; 
      print("Warning from untils.dart: $message"); 
      return data; 
    }
    print("Add Invoice deactivated");
    return {"Result": true}; 

  }

  

  static removeIdea(String Idea) async {
    print("Remove Idea activated"); 
    String link = ApiConfig.baseUrl + "/deleteIdea"; 
    Response response = await dio.post(
      link,
      data: {
        "name": Idea,
      },
    );

    final data = response.data; 
    if (data["Result"] == false) {
      String message = data["Message"]; 
      print("Warning from untils.dart: $message"); 
    }
  }

  static removeInvoice(String Idea, String invoiceNumber) async {
    print("Remove Invoice activated"); 
    String link = ApiConfig.baseUrl + "/deleteInvoice"; 
    Response response = await dio.post(
      link,
      data: {
        "idea": Idea,
        "invoice": invoiceNumber
      },
    );

    final data = response.data; 
    if (data["Result"] == false) {
      String message = data["Message"]; 
      print("Warning from untils.dart: $message"); 
    }
  }

  static removePowerPoint(String idea, String powerpoint) async {
    print("Remove powerpoint activated"); 
    String link = ApiConfig.baseUrl + "/deletePowerPoint"; 
    Response response = await dio.post(
      link,
      data: {
        "idea": idea,
        "powerpoint": powerpoint
      },
    );

    final data = response.data; 
    if (data["Result"] == false) {
      String message = data["Message"]; 
      print("Warning from untils.dart: $message"); 
    }

  }

  static removeTemplate(String idea, String template) async {
    print("Remove Template activated"); 
    String link = ApiConfig.baseUrl + "/deleteTemplate"; 
    Response response = await dio.post(
      link,
      data: {
        "idea": idea,
        "template": template
      },
    );

    final data = response.data; 
    if (data["Result"] == false) {
      String message = data["Message"]; 
      print("Warning from untils.dart: $message"); 
    }

  }

  static Future<void> downloadPDF(String idea, String type, String doc) async {
    String base = ApiConfig.baseUrl; 

    if (kIsWeb) {

      final link = "$base/documents/$type/$idea/$doc";

      await launchUrl(
        Uri.parse(link),
        webOnlyWindowName: '_blank',
      );
    
    
    }
    else if (defaultTargetPlatform == TargetPlatform.android) {

      final directory = await getTemporaryDirectory();

      final filePath = '${directory.path}/$doc.pdf';
      String link = "$base/documents/$type/$idea/$doc"; 

      await Dio().download(
        link,
        filePath,
      );

      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(filePath)],
          text: 'Report PDF',
        ),
      );
      
    }

    else {
      final location = await getSaveLocation(
        suggestedName: '$doc.pdf',
        acceptedTypeGroups: [
          XTypeGroup(
            label: 'PDF files',
            extensions: ['pdf'],
          ),
        ],
      );

      if (location == null) {
        return;
      }

      String link = "$base/documents/$type/$idea/$doc"; 

      await Dio().download(
        link,
        location.path,
      );
    }
    

  }

}