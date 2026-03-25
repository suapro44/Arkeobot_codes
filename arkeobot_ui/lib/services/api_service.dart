import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';
import '../models/sensor_data.dart';

class ApiService {
  // PI IP'sini buraya girmelisiniz, test icin varsayilan atandi
  static const String baseUrl = 'http://192.168.1.100:5000/api';

  Future<SensorData?> fetchSensorData() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/sensorler'));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return SensorData.fromJson(data);
      }
    } catch (e) {
      debugPrint('Hata verisi alirken: $e');
    }
    return null;
  }

  Future<bool> postRoute(List<LatLng> waypoints) async {
    try {
      List<Map<String, double>> routeData = waypoints.map((wp) => {
        'lat': wp.latitude,
        'lng': wp.longitude,
      }).toList();

      final response = await http.post(
        Uri.parse('$baseUrl/rota'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'waypoints': routeData}),
      );

      return response.statusCode == 200;
    } catch (e) {
      debugPrint('Rota gonderilirken hata: $e');
      return false;
    }
  }
}
