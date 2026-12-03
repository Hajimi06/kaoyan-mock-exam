import 'dart:io';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

const launchQuotes = [
  ('不积跬步，无以至千里。', '《荀子·劝学》'),
  ('锲而不舍，金石可镂。', '《荀子·劝学》'),
  ('学而不思则罔，思而不学则殆。', '《论语·为政》'),
  ('学而时习之，不亦说乎？', '《论语·学而》'),
  ('学然后知不足。', '《礼记·学记》'),
];
int nextQuoteIndex(int? previous, Random random) {
  final choices = [
    for (var i = 0; i < launchQuotes.length; i++)
      if (i != previous) i,
  ];
  return choices[random.nextInt(choices.length)];
}

final launchQuoteProvider = Provider<int>((ref) => 0);
Future<int> loadLaunchQuote() async {
  try {
    final dir = await getApplicationSupportDirectory();
    await dir.create(recursive: true);
    final file = File('${dir.path}/launch-quote.txt');
    final previous = await file.exists()
        ? int.tryParse(await file.readAsString())
        : null;
    final selected = nextQuoteIndex(previous, Random());
    await file.writeAsString('$selected', flush: true);
    return selected;
  } catch (_) {
    return nextQuoteIndex(null, Random());
  }
}
