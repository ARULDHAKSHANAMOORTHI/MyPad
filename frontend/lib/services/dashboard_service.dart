import 'dart:convert';
import 'package:http/http.dart' as http;
import '../constants.dart';
import '../models/dashboard_data.dart';

class DashboardService {
  Future<DashboardData> fetchDashboard() async {
    final response = await http.get(Uri.parse(ApiConstants.dashboard));
    if (response.statusCode == 200) {
      return DashboardData.fromJson(jsonDecode(response.body));
    }
    throw Exception('Failed to load dashboard');
  }
}
