import 'package:dio/dio.dart';
import '../models/experience.dart';

class ApiService {
	static const String baseUrl = 'https://staging.chamberofsecrets.8club.co/v1/';
	final Dio _dio = Dio();

	Future<List<Experience>> fetchExperiences() async {
		final response = await _dio.get('${baseUrl}experiences?active=true');
		final data = response.data['data'];
		final experiences = data['experiences'] as List<dynamic>?;
		if (experiences == null) return [];
		return experiences.map((e) => Experience.fromJson(e)).toList();
	}
}
