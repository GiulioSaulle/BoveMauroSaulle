//this is only used for
//Web to open PDFs in a new tab
//by being called from his stub method
import 'dart:html' as html;
import 'dart:typed_data';
import 'package:firebase_storage/firebase_storage.dart';

class WebHelper {
  static void openPdf(String url) {
    html.window.open(url, "_blank");
  }

  static UploadTask uploadPdf(Reference ref, Uint8List fileBytes, String fileName) {
    html.File blob = html.File([fileBytes], fileName, {"type": "application/pdf"});
    return ref.putBlob(blob);
  }
}
