import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'ground_water_data.dart';
import 'water_saving_page.dart';  // Import the new page

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final MapController _mapController = MapController();
  List<Marker> _markers = [];
  LatLng? _mylocation;
  TextEditingController _searchController = TextEditingController();
  List<dynamic> _searchResults = [];

  Future<Position> _determinePosition() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return Future.error("Location services are disabled");
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return Future.error("Location permissions are denied");
      }
    }
    if (permission == LocationPermission.deniedForever) {
      return Future.error("Location permissions are permanently denied");
    }
    return await Geolocator.getCurrentPosition();
  }

  void _showCurrentLocation() async {
    try {
      Position position = await _determinePosition();
      LatLng currentLatLng = LatLng(position.latitude, position.longitude);
      _mapController.move(currentLatLng, 15.0);
      setState(() {
        _mylocation = currentLatLng;
      });
    } catch (e) {
      print(e);
    }
  }

  Future<void> _searchPlaces(String query) async {
    if (query.isEmpty) {
      setState(() {
        _searchResults = [];
      });
      return;
    }

    final url = 'https://nominatim.openstreetmap.org/search?q=$query&format=json&limit=5';
    final response = await http.get(Uri.parse(url));
    final data = json.decode(response.body);

    setState(() {
      _searchResults = data.isNotEmpty ? data : [];
    });
  }

  GroundWaterData? _getGroundWaterDataByFirstWord(String searchQuery) {
    final firstWord = searchQuery.split(',')[0].trim().toLowerCase();
    try {
      return GroundWaterData.groundWaterDataList.firstWhere(
        (data) => data.name.toLowerCase() == firstWord,
      );
    } catch (e) {
      return null;
    }
  }

  void _moveToLocation(double lat, double lon, String locationName) {
    LatLng location = LatLng(lat, lon);
    _mapController.move(location, 12.0);

    setState(() {
      _searchResults = [];
      _markers.clear();

      _markers.add(
        Marker(
          point: location,
          width: 80,
          height: 80,
          child: GestureDetector(
            onTap: () {
              _showBottomSheet(locationName, location);
            },
            child: Icon(
              Icons.location_on,
              color: Colors.red,
              size: 40,
            ),
          ),
        ),
      );
    });
  }

  void _showBottomSheet(String locationName, LatLng location) {
  GroundWaterData? groundWaterData = _getGroundWaterDataByFirstWord(locationName);

  showModalBottomSheet(
    context: context,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    isScrollControlled: true,
    builder: (BuildContext context) {
      return Container(
        width: double.infinity,
        padding: EdgeInsets.all(16),
        height: 300,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              children: [
                Text(
                  "Ground Water Report of '${groundWaterData?.name ?? locationName}'",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: 10),
                _getGroundWaterCategoryIcon(groundWaterData?.stageOfGroundWaterDevelopment ?? 0),
                SizedBox(height: 10),
                Text(
                  "Annual Replenishable Groundwater: ${groundWaterData?.annualReplenishable ?? 'N/A'} m³",
                  style: TextStyle(fontSize: 14),
                  textAlign: TextAlign.center,
                ),
                Text(
                  "Net Groundwater Availability: ${groundWaterData?.netGroundWaterAvailability ?? 'N/A'} m³",
                  style: TextStyle(fontSize: 14),
                  textAlign: TextAlign.center,
                ),
                Text(
                  "Stage of Groundwater Development: ${groundWaterData?.stageOfGroundWaterDevelopment ?? 'N/A'}%",
                  style: TextStyle(fontSize: 14),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => WaterSavingPage()),
                );
              },
              style: ElevatedButton.styleFrom(
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                backgroundColor: Colors.blue,
              ),
              child: Text(
                "See Water Saving Tips",
                style: TextStyle(fontSize: 16, color: Colors.white),
              ),
            ),
          ],
        ),
      );
    },
  );
}

  Widget _getGroundWaterCategoryIcon(double stage) {
  if (stage <= 70) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.check_circle, color: Colors.green, size: 24),
        SizedBox(width: 5),
        Text(
          "Safe",
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.green),
        ),
      ],
    );
  } else if (stage <= 90) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.warning, color: Colors.orange, size: 24),
        SizedBox(width: 5),
        Text(
          "Semi-Critical",
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.orange),
        ),
      ],
    );
  } else if (stage <= 100) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.error, color: Colors.red, size: 24),
        SizedBox(width: 5),
        Text(
          "Critical",
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.red),
        ),
      ],
    );
  } else {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.dangerous, color: Colors.pink, size: 24),
        SizedBox(width: 5),
        Text(
          "Over Exploited",
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.pink),
        ),
      ],
    );
  }
}


  Color _getGroundWaterCategoryColor(double stage) {
    if (stage <= 70) {
      return Colors.green;
    } else if (stage <= 90) {
      return Colors.orange;
    } else if (stage <= 100) {
      return Colors.red;
    } else {
      return Colors.pink;
    }
  }

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      _searchPlaces(_searchController.text);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Map View'),
        actions: [
          IconButton(
            icon: Icon(Icons.info),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => WaterSavingPage()),
              );
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(initialZoom: 5.0),
            children: [
              TileLayer(
                urlTemplate: "https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png",
              ),
              MarkerLayer(
                markers: _markers,
              ),
              if (_mylocation != null)
                MarkerLayer(
                  markers: [
                    Marker(
                      point: _mylocation!,
                      width: 80,
                      height: 80,
                      child: Icon(
                        Icons.location_on,
                        color: Colors.indigo,
                        size: 40,
                      ),
                    )
                  ],
                ),
            ],
          ),
          Positioned(
            top: 40,
            left: 15,
            right: 15,
            child: Column(
              children: [
                SizedBox(
                  height: 55,
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: "Search place...",
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(50),
                        borderSide: BorderSide.none,
                      ),
                      prefixIcon: Icon(Icons.search),
                    ),
                  ),
                ),
                if (_searchResults.isNotEmpty)
                  ListView.builder(
                    shrinkWrap: true,
                    itemCount: _searchResults.length,
                    itemBuilder: (context, index) {
                      return ListTile(
                        title: Text(_searchResults[index]['display_name']),
                        onTap: () {
                          _moveToLocation(
                            double.parse(_searchResults[index]['lat']),
                            double.parse(_searchResults[index]['lon']),
                            _searchResults[index]['display_name'],
                          );
                        },
                      );
                    },
                  ),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showCurrentLocation,
        child: Icon(Icons.my_location),
      ),
    );
  }
}