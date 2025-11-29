// lib/services/api_service.dart
// ApiService versi stabil untuk SpaceflightNews API v4
// Mengambil 20 data terbaru + detail item

import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = "https://api.spaceflightnewsapi.net/v4";

  // ============================================================
  // GET LIST (20 data terbaru dari endpoint)
  // ============================================================
  static Future<dynamic> getList(String type) async {
    final url = Uri.parse("$baseUrl/$type/");

    try {
      final res = await http.get(url);

      if (res.statusCode == 200) {
        final decoded = jsonDecode(res.body);

        if (decoded is Map && decoded.containsKey("results")) {
          return decoded["results"];       // format standar API v4
        }

        return decoded; // fallback
      }

      return "Server error: ${res.statusCode}";
    } catch (e) {
      return "Gagal mengambil data: $e";
    }
  }

  // ============================================================
  // GET DETAIL
  // ============================================================
  static Future<dynamic> getDetail(String type, String id) async {
    final url = Uri.parse("$baseUrl/$type/$id/");

    try {
      final res = await http.get(url);

      if (res.statusCode == 200) {
        final decoded = jsonDecode(res.body);

        if (decoded is Map) {
          return decoded;  // detail selalu berbentuk Map
        }

        return "Format detail tidak valid.";
      }

      return "Server error: ${res.statusCode}";
    } catch (e) {
      return "Gagal memuat detail: $e";
    }
  }
}
