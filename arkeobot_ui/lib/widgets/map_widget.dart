import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class MapWidget extends StatefulWidget {
  final Future<bool> Function(List<LatLng>) onSendRoute;

  const MapWidget({Key? key, required this.onSendRoute}) : super(key: key);

  @override
  State<MapWidget> createState() => _MapWidgetState();
}

class _MapWidgetState extends State<MapWidget> {
  final List<LatLng> _waypoints = [];
  bool _isSending = false;

  void _addWaypoint(TapPosition tapPosition, LatLng point) {
    setState(() {
      _waypoints.add(point);
    });
  }

  void _clearWaypoints() {
    setState(() {
      _waypoints.clear();
    });
  }

  Future<void> _sendRoute() async {
    if (_waypoints.isEmpty) return;
    setState(() {
      _isSending = true;
    });
    
    bool success = await widget.onSendRoute(_waypoints);
    
    setState(() {
      _isSending = false;
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(success ? 'Rota başarıyla gönderildi!' : 'Rota gönderilirken hata oluştu.'),
          backgroundColor: success ? Colors.green : Colors.redAccent,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.5),
            offset: const Offset(0, 4),
            blurRadius: 10,
          )
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          FlutterMap(
            options: MapOptions(
              initialCenter: const LatLng(39.92077, 32.85411), // Default init location (Ankara)
              initialZoom: 15.0,
              onTap: _addWaypoint,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.arkeobot_ui',
              ),
              PolylineLayer(
                polylines: [
                  if (_waypoints.isNotEmpty)
                    Polyline(
                      points: _waypoints,
                      color: Colors.blueAccent,
                      strokeWidth: 4.0,
                    ),
                ],
              ),
              MarkerLayer(
                markers: _waypoints.map((point) => Marker(
                  point: point,
                  width: 40,
                  height: 40,
                  child: const Icon(Icons.location_on, color: Colors.amber, size: 30),
                )).toList(),
              ),
            ],
          ),
          Positioned(
            bottom: 16,
            right: 16,
            child: Row(
              children: [
                FloatingActionButton(
                  heroTag: 'clear_btn',
                  onPressed: _clearWaypoints,
                  backgroundColor: Colors.grey[800],
                  child: const Icon(Icons.clear, color: Colors.white),
                ),
                const SizedBox(width: 16),
                FloatingActionButton.extended(
                  heroTag: 'send_btn',
                  onPressed: _waypoints.isEmpty || _isSending ? null : _sendRoute,
                  backgroundColor: _waypoints.isEmpty ? Colors.grey[800] : const Color(0xFF0D47A1),
                  icon: _isSending 
                      ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : const Icon(Icons.send, color: Colors.white),
                  label: const Text('Rotayı Gönder', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
