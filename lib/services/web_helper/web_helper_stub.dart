//this is a class for non-Web platforms
//to avoid import errors:
//if is not a web app, don't use it
import 'dart:typed_data';
import 'package:firebase_storage/firebase_storage.dart';

class WebHelper {
  static void openPdf(String url) {
    throw UnsupportedError("Opening PDFs in a new tab is not supported on this platform.");
  }
  static UploadTask uploadPdf(Reference ref, Uint8List fileBytes, String fileName) {
    throw UnsupportedError("Web-specific upload is not available on this platform.");
  }
}
