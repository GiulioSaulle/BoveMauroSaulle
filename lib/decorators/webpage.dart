import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher_string.dart';

//called when a webpage has to be shown
  class WebpageHyperlink extends StatelessWidget {
  final String webpage;

  const WebpageHyperlink({Key? key, required this.webpage}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return webpageRow(webpage);
  }

  Widget webpageRow(String webpage) {
    return Row(
      children: [
        const Text(
          'Webpage: ',
          style: TextStyle(fontSize: 16),
        ),
        InkWell(
          child: Text(
            //if the webpage is null show a message of not availability
            webpage == "Unknown" ? "Webpage not available" :
            webpage,
            style: const TextStyle(
              color: Colors.blue,
              decoration: TextDecoration.underline,
            ),
          ),
          onTap: () => _launchWebpage(webpage),
        ),
      ],
    );
  }

  void _launchWebpage(String webpage) async {
    final url = webpage.startsWith('http') ? webpage : 'https://$webpage';
    if (await canLaunchUrlString(url)) {
      await launchUrlString(url);
    } else {
      //error message
      debugPrint('Could not launch $url');
    }
  }
}
