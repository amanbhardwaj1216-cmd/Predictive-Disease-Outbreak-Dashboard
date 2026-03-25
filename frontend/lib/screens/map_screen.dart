import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:outbreak_dashboard/theme/app_theme.dart';

/// Hotspot map using OpenStreetMap tiles via flutter_map.
/// Shows demo hotspots with color-coded risk markers.
class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final MapController _mapController = MapController();

  // Demo hotspot data — in production, fetch from /api/data/hospital-data
  final List<_Hotspot> _hotspots = [
    _Hotspot('Delhi', 28.6139, 77.2090, 'High', 142, 0.78),
    _Hotspot('Mumbai', 19.0760, 72.8777, 'Medium', 67, 0.45),
    _Hotspot('Chennai', 13.0827, 80.2707, 'Low', 18, 0.15),
    _Hotspot('Kolkata', 22.5726, 88.3639, 'High', 98, 0.72),
    _Hotspot('Bangalore', 12.9716, 77.5946, 'Low', 12, 0.12),
    _Hotspot('Hyderabad', 17.3850, 78.4867, 'Medium', 53, 0.41),
    _Hotspot('Pune', 18.5204, 73.8567, 'Medium', 44, 0.38),
    _Hotspot('Jaipur', 26.9124, 75.7873, 'High', 110, 0.68),
  ];

  _Hotspot? _selectedHotspot;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // ── Map ──────────────────────────────────────────────────────────
        FlutterMap(
          mapController: _mapController,
          options: MapOptions(
            initialCenter: const LatLng(22.0, 78.0), // India center
            initialZoom: 4.5,
            onTap: (_, __) => setState(() => _selectedHotspot = null),
          ),
          children: [
            TileLayer(
              urlTemplate:
                  'https://{s}.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}{r}.png',
              subdomains: const ['a', 'b', 'c', 'd'],
              userAgentPackageName: 'com.outbreak.dashboard',
            ),
            // Hotspot circles
            CircleLayer(
              circles: _hotspots.map((h) {
                return CircleMarker(
                  point: LatLng(h.lat, h.lng),
                  radius: _radiusForCases(h.cases),
                  color: AppTheme.riskColor(h.risk).withOpacity(0.3),
                  borderColor: AppTheme.riskColor(h.risk),
                  borderStrokeWidth: 2,
                );
              }).toList(),
            ),
            // Marker layer for tapping
            MarkerLayer(
              markers: _hotspots.map((h) {
                return Marker(
                  point: LatLng(h.lat, h.lng),
                  width: 40,
                  height: 40,
                  child: GestureDetector(
                    onTap: () => setState(() => _selectedHotspot = h),
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppTheme.riskColor(h.risk),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.riskColor(h.risk).withOpacity(0.5),
                            blurRadius: 8,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: const Icon(Icons.location_on,
                          color: Colors.white, size: 20),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),

        // ── Legend ───────────────────────────────────────────────────────
        Positioned(
          top: 16,
          right: 16,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: AppTheme.card.withOpacity(0.92),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.divider),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Risk Level',
                    style: TextStyle(
                        color: AppTheme.textPrimary,
                        fontWeight: FontWeight.w700,
                        fontSize: 12)),
                const SizedBox(height: 8),
                _legendRow(AppTheme.riskHigh, 'High Risk'),
                const SizedBox(height: 4),
                _legendRow(AppTheme.riskMedium, 'Medium Risk'),
                const SizedBox(height: 4),
                _legendRow(AppTheme.riskLow, 'Safe / Low'),
              ],
            ),
          ),
        ),

        // ── Selected Hotspot Info Card ──────────────────────────────────
        if (_selectedHotspot != null)
          Positioned(
            bottom: 24,
            left: 20,
            right: 20,
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppTheme.card.withOpacity(0.95),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: AppTheme.riskColor(_selectedHotspot!.risk)
                      .withOpacity(0.5),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.4),
                    blurRadius: 20,
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.location_on,
                          color: AppTheme.riskColor(_selectedHotspot!.risk)),
                      const SizedBox(width: 8),
                      Text(
                        _selectedHotspot!.name,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 5),
                        decoration: BoxDecoration(
                          color: AppTheme.riskColor(_selectedHotspot!.risk)
                              .withOpacity(0.15),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: AppTheme.riskColor(_selectedHotspot!.risk)
                                .withOpacity(0.4),
                          ),
                        ),
                        child: Text(
                          _selectedHotspot!.risk,
                          style: TextStyle(
                            color: AppTheme.riskColor(_selectedHotspot!.risk),
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      _infoChip(Icons.people, '${_selectedHotspot!.cases} cases'),
                      const SizedBox(width: 16),
                      _infoChip(Icons.water_drop,
                          'CI: ${_selectedHotspot!.contaminationIndex.toStringAsFixed(2)}'),
                    ],
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _legendRow(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label,
            style: const TextStyle(color: AppTheme.textSecondary, fontSize: 11)),
      ],
    );
  }

  Widget _infoChip(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: AppTheme.textSecondary),
        const SizedBox(width: 4),
        Text(text,
            style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
      ],
    );
  }

  double _radiusForCases(int cases) {
    if (cases > 100) return 35;
    if (cases > 50) return 25;
    return 18;
  }
}

class _Hotspot {
  final String name;
  final double lat;
  final double lng;
  final String risk;
  final int cases;
  final double contaminationIndex;

  _Hotspot(this.name, this.lat, this.lng, this.risk, this.cases,
      this.contaminationIndex);
}
