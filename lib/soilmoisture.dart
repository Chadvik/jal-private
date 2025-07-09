import 'dart:convert';
import 'package:http/http.dart' as http;

class SoilMoistureService {
  final String _url = 'https://soilmodel-38ac7693929c.herokuapp.com/predict';

  Future<Map<String, dynamic>> getSoilMoisture(
      String district, int day, int month, int year) async {
    final requestData = {
      "District": district,
      "Day": day,
      "Month": month,
      "Year": year,
    };

    try {
      final response = await http.post(
        Uri.parse(_url),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(requestData),
      );

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception('Error ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to fetch soil moisture data: $e');
    }
  }
}