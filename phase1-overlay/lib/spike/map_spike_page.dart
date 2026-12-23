import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:maplibre_gl/maplibre_gl.dart';

import '../map/pack_store.dart';
import '../map/style.dart';

/// Phase 1 risk test. Question it answers: can MapLibre draw a province map
/// from a file on the phone with no signal?
///
/// This page is a throwaway diagnostic. It is replaced by the real map screen
/// once the test passes.
enum UrlVariant { fileScheme, barePath }

class MapSpikePage extends StatefulWidget {
  const MapSpikePage({super.key});

  @override
  State<MapSpikePage> createState() => _MapSpikePageState();
}

class _MapSpikePageState extends State<MapSpikePage> {
  static const _assetPath = 'assets/packs/calamba.pmtiles';
  static const _fileName = 'calamba.pmtiles';
  static const _calamba = LatLng(14.2117, 121.1653);

  late final Future<File> _pack;
  UrlVariant _variant = UrlVariant.fileScheme;
  bool _styleLoaded = false;

  @override
  void initState() {
    super.initState();
    _pack = PackStore().installBundledPack(_assetPath, _fileName);
  }

  String _urlFor(File file) {
    switch (_variant) {
      case UrlVariant.fileScheme:
        return 'pmtiles://file://${file.path}';
      case UrlVariant.barePath:
        return 'pmtiles://${file.path}';
    }
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      child: FutureBuilder<File>(
        future: _pack,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return _Message(
              title: 'Map pack not found',
              body: 'Put calamba.pmtiles in app/assets/packs/ and run again.\n\n'
                  '${snapshot.error}',
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: CupertinoActivityIndicator());
          }
          final file = snapshot.data!;
          return Stack(
            children: [
              Positioned.fill(
                child: MapLibreMap(
                  key: ValueKey(_variant),
                  styleString: buildStyle(pmtilesUrl: _urlFor(file)),
                  initialCameraPosition:
                      const CameraPosition(target: _calamba, zoom: 12),
                  compassEnabled: false,
                  onStyleLoadedCallback: () {
                    if (mounted) setState(() => _styleLoaded = true);
                  },
                ),
              ),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: _StatusCard(
                    variant: _variant,
                    styleLoaded: _styleLoaded,
                    sizeMb: file.lengthSync() / (1024 * 1024),
                    onVariant: (v) => setState(() {
                      _variant = v;
                      _styleLoaded = false;
                    }),
                  ),
                ),
              ),
              const Positioned(
                left: 12,
                bottom: 24,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: Color(0xCCFFFFFF),
                    borderRadius: BorderRadius.all(Radius.circular(6)),
                  ),
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    child: Text(
                      kAttribution,
                      style: TextStyle(
                        fontSize: 11,
                        color: Color(0xFF3C3C43),
                        decoration: TextDecoration.none,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({
    required this.variant,
    required this.styleLoaded,
    required this.sizeMb,
    required this.onVariant,
  });

  final UrlVariant variant;
  final bool styleLoaded;
  final double sizeMb;
  final ValueChanged<UrlVariant> onVariant;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xEBFFFFFF),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Phase 1: offline map test',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1C1C1E),
                decoration: TextDecoration.none,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Pack ${sizeMb.toStringAsFixed(1)} MB · '
              'style ${styleLoaded ? "loaded" : "loading"}',
              style: const TextStyle(
                fontSize: 13,
                color: Color(0xFF3C3C43),
                decoration: TextDecoration.none,
              ),
            ),
            const SizedBox(height: 8),
            CupertinoSlidingSegmentedControl<UrlVariant>(
              groupValue: variant,
              onValueChanged: (v) {
                if (v != null) onVariant(v);
              },
              children: const {
                UrlVariant.fileScheme: Text('file://'),
                UrlVariant.barePath: Text('plain path'),
              },
            ),
            const SizedBox(height: 6),
            const Text(
              'Turn on airplane mode. Do you see roads and water?',
              style: TextStyle(
                fontSize: 12,
                color: Color(0xFF3C3C43),
                decoration: TextDecoration.none,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1C1C1E),
                decoration: TextDecoration.none,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              body,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                color: Color(0xFF3C3C43),
                decoration: TextDecoration.none,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
