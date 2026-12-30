import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/app_constants.dart';
import '../../core/lexora_theme.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/lexora_components.dart';

class _MapPlace {
  final String name;
  final String typeLabel;
  final LatLng point;
  final double distanceKm;

  const _MapPlace({
    required this.name,
    required this.typeLabel,
    required this.point,
    required this.distanceKm,
  });
}

/// Free OpenStreetMap Nearby Lawyers & Courts screen (Option 1 — no API key needed).
/// Handles GPS denial, disabled services, and Overpass timeouts cleanly without crashing.
class NearbyLawyersScreen extends StatefulWidget {
  const NearbyLawyersScreen({super.key});

  @override
  State<NearbyLawyersScreen> createState() => _NearbyLawyersScreenState();
}

class _NearbyLawyersScreenState extends State<NearbyLawyersScreen> {
  final _mapController = MapController();
  LatLng _center = kCityCoordinates['Islamabad']!;
  bool _usingGps = false;
  bool _loading = true;
  String? _banner;
  List<_MapPlace> _places = [];
  _MapPlace? _selected;

  @override
  void initState() {
    super.initState();
    _initLocationAndSearch();
  }

  Future<void> _initLocationAndSearch() async {
    setState(() {
      _loading = true;
      _banner = null;
      _selected = null;
    });

    final userCity = context.read<AuthProvider>().user?.city;
    LatLng target = fallbackCityLatLng(userCity);
    bool gpsOk = false;

    try {
      final enabled = await Geolocator.isLocationServiceEnabled();
      if (enabled) {
        var perm = await Geolocator.checkPermission();
        if (perm == LocationPermission.denied) {
          perm = await Geolocator.requestPermission();
        }
        if (perm == LocationPermission.whileInUse || perm == LocationPermission.always) {
          final pos = await Geolocator.getCurrentPosition(
            locationSettings: const LocationSettings(
              accuracy: LocationAccuracy.medium,
              timeLimit: Duration(seconds: 7),
            ),
          );
          target = LatLng(pos.latitude, pos.longitude);
          gpsOk = true;
        }
      }
    } catch (_) {
      // Safe fallback to selected city center — never crash!
      gpsOk = false;
    }

    if (!mounted) return;
    setState(() {
      _center = target;
      _usingGps = gpsOk;
      if (!gpsOk) {
        final label = (userCity != null && userCity.isNotEmpty) ? userCity : 'Islamabad';
        _banner = 'Showing $label area (enable GPS permission for exact nearby location).';
      }
    });

    try {
      _mapController.move(target, 12.5);
    } catch (_) {}

    await _fetchNearbyOverpass(target);
  }

  Future<void> _fetchNearbyOverpass(LatLng center) async {
    final query = '[out:json][timeout:10];('
        'node["office"="lawyer"](around:8000,${center.latitude},${center.longitude});'
        'way["office"="lawyer"](around:8000,${center.latitude},${center.longitude});'
        'node["amenity"="courthouse"](around:8000,${center.latitude},${center.longitude});'
        'way["amenity"="courthouse"](around:8000,${center.latitude},${center.longitude});'
        ');out center 30;';

    try {
      final dio = Dio(BaseOptions(
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 12),
        headers: {'User-Agent': 'LexoraLegalTechApp/1.0'},
      ));
      final res = await dio.post<String>(
        'https://overpass-api.de/api/interpreter',
        data: 'data=${Uri.encodeQueryComponent(query)}',
        options: Options(contentType: 'application/x-www-form-urlencoded'),
      );
      final raw = jsonDecode(res.data ?? '{}') as Map<String, dynamic>;
      final elements = (raw['elements'] as List?) ?? [];
      final dist = const Distance();

      final parsed = <_MapPlace>[];
      for (final e in elements) {
        if (e is! Map) continue;
        final tags = (e['tags'] as Map?)?.cast<String, dynamic>() ?? {};
        final lat = (e['lat'] as num?)?.toDouble() ?? ((e['center'] as Map?)?['lat'] as num?)?.toDouble();
        final lon = (e['lon'] as num?)?.toDouble() ?? ((e['center'] as Map?)?['lon'] as num?)?.toDouble();
        if (lat == null || lon == null) continue;
        final pt = LatLng(lat, lon);
        final isCourt = tags['amenity'] == 'courthouse';
        final rawName = tags['name']?.toString().trim() ?? '';
        final name = rawName.isNotEmpty ? rawName : (isCourt ? 'Courthouse' : 'Law Office');
        parsed.add(
          _MapPlace(
            name: name,
            typeLabel: isCourt ? 'Court' : 'Law Office',
            point: pt,
            distanceKm: dist.as(LengthUnit.Kilometer, center, pt),
          ),
        );
      }

      parsed.sort((a, b) => a.distanceKm.compareTo(b.distanceKm));

      if (mounted) {
        setState(() {
          _places = parsed;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _loading = false;
          _banner = 'Could not reach OpenStreetMap directory right now. Tap refresh to try again.';
        });
      }
    }
  }

  Future<void> _openDirections(_MapPlace place) async {
    final uri = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=${place.point.latitude},${place.point.longitude}',
    );
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open Maps app on this device.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: LexoraColors.canvas,
      appBar: AppBar(
        title: const Text('Nearby Lawyers'),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: _loading ? null : _initLocationAndSearch,
            icon: const Icon(Icons.my_location_rounded, color: LexoraColors.goldBright),
          ),
        ],
      ),
      body: Column(
        children: [
          // Honest public-data label
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
            color: LexoraColors.goldSoft,
            child: Text(
              'Public OpenStreetMap listings · Not affiliated with or verified by Lexora',
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(fontSize: 11, color: LexoraColors.goldBright, fontWeight: FontWeight.w600),
            ),
          ),
          if (_banner != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
              child: LexoraFeedbackBanner.info(_banner!),
            ),
          Expanded(
            child: Stack(
              children: [
                FlutterMap(
                  mapController: _mapController,
                  options: MapOptions(
                    initialCenter: _center,
                    initialZoom: 12.5,
                    onTap: (_, __) => setState(() => _selected = null),
                  ),
                  children: [
                    ColorFiltered(
                      colorFilter: const ColorFilter.matrix([
                        -0.8, 0, 0, 0, 215,
                        0, -0.8, 0, 0, 215,
                        0, 0, -0.78, 0, 222,
                        0, 0, 0, 1, 0,
                      ]),
                      child: TileLayer(
                        urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                        userAgentPackageName: 'com.lexora.lexora_app',
                      ),
                    ),
                    MarkerLayer(
                      markers: [
                        Marker(
                          point: _center,
                          width: 28,
                          height: 28,
                          child: Container(
                            decoration: BoxDecoration(
                              color: LexoraColors.goldBright,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.black, width: 2.5),
                            ),
                            child: Icon(
                              _usingGps ? Icons.person_pin_circle_rounded : Icons.location_city_rounded,
                              size: 16,
                              color: LexoraColors.onGold,
                            ),
                          ),
                        ),
                        ..._places.map(
                          (p) => Marker(
                            point: p.point,
                            width: 36,
                            height: 36,
                            child: GestureDetector(
                              onTap: () => setState(() => _selected = p),
                              child: Container(
                                decoration: BoxDecoration(
                                  color: _selected == p ? LexoraColors.gold : LexoraColors.surface,
                                  shape: BoxShape.circle,
                                  border: Border.all(color: LexoraColors.gold, width: 1.6),
                                ),
                                child: Icon(
                                  p.typeLabel == 'Court' ? Icons.account_balance_rounded : Icons.gavel_rounded,
                                  size: 17,
                                  color: _selected == p ? LexoraColors.onGold : LexoraColors.goldBright,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                if (_loading)
                  const Positioned(
                    top: 12,
                    right: 12,
                    child: Card(
                      color: LexoraColors.surface,
                      child: Padding(
                        padding: EdgeInsets.all(10),
                        child: SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2, color: LexoraColors.gold),
                        ),
                      ),
                    ),
                  ),
                if (_selected != null)
                  Positioned(
                    left: 14,
                    right: 14,
                    bottom: 14,
                    child: LexoraSurfaceBox(
                      radius: 16,
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: LexoraColors.goldSoft,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              _selected!.typeLabel == 'Court'
                                  ? Icons.account_balance_rounded
                                  : Icons.gavel_rounded,
                              color: LexoraColors.goldBright,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  _selected!.name,
                                  style: GoogleFonts.manrope(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: LexoraColors.obsidian,
                                  ),
                                ),
                                Text(
                                  '${_selected!.typeLabel} · ${_selected!.distanceKm.toStringAsFixed(1)} km away',
                                  style: GoogleFonts.inter(fontSize: 11.5, color: LexoraColors.textMuted),
                                ),
                              ],
                            ),
                          ),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              minimumSize: const Size(92, 38),
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                            ),
                            onPressed: () => _openDirections(_selected!),
                            child: const Text('Directions'),
                          ),
                        ],
                      ),
                    ),
                  )
                else if (!_loading && _places.isEmpty)
                  Positioned(
                    left: 14,
                    right: 14,
                    bottom: 14,
                    child: LexoraSurfaceBox(
                      radius: 14,
                      padding: const EdgeInsets.all(14),
                      child: Text(
                        'No public law offices or courts found within 8 km on OpenStreetMap. Try refreshing or zooming out.',
                        style: GoogleFonts.inter(fontSize: 12.5, color: LexoraColors.textMuted),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
