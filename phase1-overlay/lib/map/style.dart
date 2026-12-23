import 'dart:convert';

/// Credit that must stay visible wherever the map is shown.
const String kAttribution = '© OpenStreetMap contributors · Protomaps';

/// Builds the MapLibre style for a Protomaps-schema PMTiles archive.
///
/// [pmtilesUrl] is the full `pmtiles://...` source URL. The style has no text
/// layers on purpose, so it needs no font server and works fully offline.
String buildStyle({required String pmtilesUrl}) {
  const roadWidth = [
    'interpolate',
    ['linear'],
    ['zoom'],
    10,
    0.5,
    16,
    7,
  ];
  const casingWidth = [
    'interpolate',
    ['linear'],
    ['zoom'],
    10,
    1,
    16,
    10,
  ];

  final style = <String, Object?>{
    'version': 8,
    'name': 'Pamasahe light',
    'sources': {
      'basemap': {
        'type': 'vector',
        'url': pmtilesUrl,
        'attribution': kAttribution,
      },
    },
    'layers': [
      {
        'id': 'background',
        'type': 'background',
        'paint': {'background-color': '#F2EFE9'},
      },
      {
        'id': 'landuse',
        'type': 'fill',
        'source': 'basemap',
        'source-layer': 'landuse',
        'paint': {
          'fill-color': [
            'match',
            ['get', 'kind'],
            ['park', 'forest', 'wood', 'grass', 'garden', 'nature_reserve'],
            '#CDE9B8',
            '#EAE6DC',
          ],
        },
      },
      {
        'id': 'water',
        'type': 'fill',
        'source': 'basemap',
        'source-layer': 'water',
        'paint': {'fill-color': '#B5D8F0'},
      },
      {
        'id': 'buildings',
        'type': 'fill',
        'source': 'basemap',
        'source-layer': 'buildings',
        'minzoom': 14,
        'paint': {'fill-color': '#E7E2D8'},
      },
      {
        'id': 'roads-casing',
        'type': 'line',
        'source': 'basemap',
        'source-layer': 'roads',
        'layout': {'line-cap': 'round', 'line-join': 'round'},
        'paint': {'line-color': '#E0DACC', 'line-width': casingWidth},
      },
      {
        'id': 'roads-fill',
        'type': 'line',
        'source': 'basemap',
        'source-layer': 'roads',
        'layout': {'line-cap': 'round', 'line-join': 'round'},
        'paint': {'line-color': '#FFFFFF', 'line-width': roadWidth},
      },
    ],
  };
  return jsonEncode(style);
}
