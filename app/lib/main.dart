import 'package:flutter/cupertino.dart';

import 'spike/map_spike_page.dart';

void main() {
  runApp(const PamasaheApp());
}

class PamasaheApp extends StatelessWidget {
  const PamasaheApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const CupertinoApp(
      title: 'Pamasahe',
      debugShowCheckedModeBanner: false,
      home: MapSpikePage(),
    );
  }
}
