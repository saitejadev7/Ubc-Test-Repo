import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import 'utils.dart';

void PDF_Displayer(BuildContext context, String file_name, String idea, {String document_type = "default"}) {
  final fileLocation = BackEnd.getFileLink(idea, file_name, type: document_type);
  final PdfViewerController controller = PdfViewerController();

  Widget displayContent(void Function(String) onError, String? errorText) {
    if (errorText != null) {
      return SizedBox(
        height: MediaQuery.of(context).size.height * 0.4,
        width: double.maxFinite,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'Could not render PDF inline:\n$errorText\n\nUse Download below to view it directly.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Color(0xFFD6CEE3), fontSize: 13),
            ),
          ),
        ),
      );
    }

    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.72,
      width: double.maxFinite,
      child: GestureDetector(
        onDoubleTap: () {
          if (controller.zoomLevel < 2.5) {
            controller.zoomLevel = 2.5;
          } else {
            controller.zoomLevel = 1.0;
          }
        },
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: SfPdfViewer.network(
            fileLocation,
            controller: controller,
            maxZoomLevel: 100,
            enableDoubleTapZooming: false,
            initialZoomLevel: 1.0,
            onDocumentLoaded: (details) {
              print("PDF LOADED");
            },
            onDocumentLoadFailed: (details) {
              print("PDF LOAD FAILED: ${details.error} - ${details.description}");
              onError(details.description);
            },
          ),
        ),
      ),
    );
  }

  showDialog(
    context: context,
    barrierColor: Colors.black.withOpacity(0.65),
    builder: (context) {
      String? loadError;
      return StatefulBuilder(
        builder: (context, setDialogState) {
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 380),
              child: AlertDialog(
                backgroundColor: const Color(0xFF150C2A),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: const BorderSide(color: Color(0xFF402E6E), width: 1.2),
                ),
                insetPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 20),
                title: Text(
                  file_name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold),
                ),
                content: displayContent(
                  (msg) => setDialogState(() => loadError = msg),
                  loadError,
                ),
                actions: [
                  TextButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    child: const Text("Exit", style: TextStyle(color: Color(0xFF9A91A8))),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      BackEnd.downloadPDF(idea, document_type, file_name);
                    },
                    child: const Text("Download"),
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}