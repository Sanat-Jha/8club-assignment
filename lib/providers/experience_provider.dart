import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/experience.dart';
import '../services/api_service.dart';

final experienceProvider = FutureProvider<List<Experience>>((ref) async {
	final api = ApiService();
	return await api.fetchExperiences();
});
