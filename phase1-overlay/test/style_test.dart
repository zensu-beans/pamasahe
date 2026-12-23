import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:pamasahe/map/style.dart';

void main() {
  test('style points at the given pmtiles url and keeps the credit', () {
    final style = jsonDecode(
      buildStyle(pmtilesUrl: 'pmtiles://file:///data/calamba.pmtiles'),
    ) as Map<String, dynamic>;

    final source = (style['sources'] as Map<String, dynamic>)['basemap']
        as Map<String, dynamic>;
    expect(source['url'], 'pmtiles://file:///data/calamba.pmtiles');
    expect(source['attribution'], contains('OpenStreetMap'));
  });

  test('every layer that reads data uses the basemap source', () {
    final style =
        jsonDecode(buildStyle(pmtilesUrl: 'pmtiles://x')) as Map<String, dynamic>;
    final layers = (style['layers'] as List).cast<Map<String, dynamic>>();
    for (final layer in layers.where((l) => l['type'] != 'background')) {
      expect(layer['source'], 'basemap', reason: 'layer ${layer['id']}');
    }
  });

  test('has no text layers, so no font server is needed offline', () {
    final style =
        jsonDecode(buildStyle(pmtilesUrl: 'pmtiles://x')) as Map<String, dynamic>;
    final types = (style['layers'] as List).map((l) => (l as Map)['type']);
    expect(types, isNot(contains('symbol')));
    expect(style.containsKey('glyphs'), isFalse);
  });
}
