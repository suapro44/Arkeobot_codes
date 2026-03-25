import 'dart:async';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../services/api_service.dart';
import '../widgets/map_widget.dart';
import '../widgets/camera_stream_widget.dart';
import '../widgets/sensor_chart_widget.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final ApiService _apiService = ApiService();
  Timer? _timer;

  // X ekseninde zaman
  double _timeCounter = 0;

  final List<FlSpot> _tempSpots = [];
  final List<FlSpot> _humSpots = [];
  final List<FlSpot> _soilSpots = [];

  @override
  void initState() {
    super.initState();
    _startSensorTimer();
  }

  void _startSensorTimer() {
    // 2 saniyede bir cagir
    _timer = Timer.periodic(const Duration(seconds: 2), (timer) async {
      final sensorData = await _apiService.fetchSensorData();
      if (sensorData != null && mounted) {
        setState(() {
          _timeCounter += 2;
          _tempSpots.add(FlSpot(_timeCounter, sensorData.temperature));
          _humSpots.add(FlSpot(_timeCounter, sensorData.humidity));
          _soilSpots.add(FlSpot(_timeCounter, sensorData.soilMoisture));

          // Son 20 degeri tut (40 saniye max gosterim)
          if (_tempSpots.length > 20) _tempSpots.removeAt(0);
          if (_humSpots.length > 20) _humSpots.removeAt(0);
          if (_soilSpots.length > 20) _soilSpots.removeAt(0);
        });
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Ekran genisligine gore responsivity
    final isDesktop = MediaQuery.of(context).size.width > 900;

    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        title: const Text('Arkeobot Telemetri ve Kontrol', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.1)),
        centerTitle: false,
        backgroundColor: const Color(0xFF1E1E1E),
        elevation: 0,
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16, top: 10, bottom: 10),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.green.withOpacity(0.15),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.greenAccent.withOpacity(0.5)),
            ),
            child: const Row(
              children: [
                Icon(Icons.wifi, color: Colors.greenAccent, size: 16),
                SizedBox(width: 8),
                Text('BAĞLI', style: TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.bold, fontSize: 13)),
              ],
            ),
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Ust kisim: Harita ve Kamera
            if (isDesktop)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 5,
                    child: SizedBox(
                      height: 480,
                      child: MapWidget(onSendRoute: _apiService.postRoute),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    flex: 3,
                    child: SizedBox(
                      height: 480,
                      child: CameraStreamWidget(
                        streamUrl: ApiService.baseUrl.replaceAll('/api', '/kamera_yayin'),
                      ),
                    ),
                  ),
                ],
              )
            else
              Column(
                children: [
                  SizedBox(
                    height: 400,
                    child: MapWidget(onSendRoute: _apiService.postRoute),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 280,
                    child: CameraStreamWidget(
                      streamUrl: ApiService.baseUrl.replaceAll('/api', '/kamera_yayin'),
                    ),
                  ),
                ],
              ),

            const SizedBox(height: 32),
            const Text(
              'Sensör Verileri (Canlı)',
              style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            
            // Alt kisim: Grafikler
            if (isDesktop)
              Row(
                children: [
                  Expanded(child: SizedBox(height: 260, child: _buildTempChart())),
                  const SizedBox(width: 16),
                  Expanded(child: SizedBox(height: 260, child: _buildHumChart())),
                  const SizedBox(width: 16),
                  Expanded(child: SizedBox(height: 260, child: _buildSoilChart())),
                ],
              )
            else
              Column(
                children: [
                  SizedBox(height: 260, child: _buildTempChart()),
                  const SizedBox(height: 16),
                  SizedBox(height: 260, child: _buildHumChart()),
                  const SizedBox(height: 16),
                  SizedBox(height: 260, child: _buildSoilChart()),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTempChart() {
    return SensorChartWidget(
      title: 'Hava Sıcaklığı',
      color: Colors.orangeAccent,
      dataPoints: _tempSpots,
      minY: -10,
      maxY: 50,
      unit: '°C',
    );
  }

  Widget _buildHumChart() {
    return SensorChartWidget(
      title: 'Hava Nemi',
      color: Colors.lightBlueAccent,
      dataPoints: _humSpots,
      minY: 0,
      maxY: 100,
      unit: '%',
    );
  }

  Widget _buildSoilChart() {
    return SensorChartWidget(
      title: 'Toprak Nemi',
      color: Colors.brown[300]!,
      dataPoints: _soilSpots,
      minY: 0,
      maxY: 100,
      unit: '%',
    );
  }
}
