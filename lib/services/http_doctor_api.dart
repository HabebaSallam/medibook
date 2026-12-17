import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/doctor.dart';
import '../contract/services.dart';

class HttpDoctorApi implements DoctorApi{
  HttpDoctorApi({http.Client? client})
    :_client = client ?? http.Client();

  final http.Client _client;

  @override
  Future<List<Doctor>> fetchDoctors() async {
    final response = await _client.get(
      Uri.parse('https://jsonplaceholder.typicode.com/users'),
    );

    if (response.statusCode != 200) {
      throw Exception(
        'Failed to load doctors: ${response.statusCode}',
      );
    }

    final List<dynamic> data = jsonDecode(response.body);

    return data
        .map(
          (json) => Doctor. fromJson(
            json as Map<String, dynamic>,
          ),
        )
        .toList();
  }
}