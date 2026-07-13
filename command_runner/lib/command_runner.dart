/// Support for doing something awesome.
///
/// More dartdocs go here.
library;

import 'dart:io';
import 'package:http/http.dart' as http;
export 'src/command_runner_base.dart';

const version = '0.1.0';

class CommandRunner {
  Future<void> run(List<String> arguments) async {
    if (arguments.isEmpty || arguments.first == 'help') {
      printUsage();
    }
    else if (arguments.first == 'version') {
      print('Dartpedia CLI version $version');
    } else if (arguments.first == 'wikipedia') {
      final inputArgs = arguments.length > 1 ? arguments.sublist(1) : null;
      searchWikipedia(inputArgs);
    } else {
      printUsage();
    }
  }

  void searchWikipedia(List<String>? arguments) async {
    final String articleTitle;

    // If the user didn't pass in arguments, request an article title.
    if(arguments == null || arguments.isEmpty) {
      print("Please provide an article title.");
      final inputFromStdIn = stdin.readLineSync();
      if (inputFromStdIn == null || inputFromStdIn.isEmpty) {
        print ("No article title provided. Exiting.");
        return;
      }
      articleTitle = inputFromStdIn;
    } else {
      articleTitle = arguments.join(' ');
    }
    print('Looking up articles about "$articleTitle". Please wait.');
    var articleContent = await getWikipediaArticle(articleTitle);
    print(articleContent);
  }

  Future<String> getWikipediaArticle(String articleTitle) async {
    final url = Uri.https(
      'en.wikipedia.org',
      '/api/rest_v1/page/summary/$articleTitle',
    );
    final response = await http.get(url);
    if (response.statusCode == 200) {
      return response.body;
    }
    return 'Error: failed to fetch article "$articleTitle". Status code: ${response.statusCode}';
  }

  void printUsage() {
    print("The following commands are valid: 'help', 'version', 'wikipedia <ARTICLE-TITLE>'");
  }
}