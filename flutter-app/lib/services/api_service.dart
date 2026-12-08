import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/exercise.dart';

class ApiService {
  static const base = 'http://10.0.2.2:8000/api'; // Laravel local

  Future<List<Exercise>> getExercises({String? location, String? goal, String? level, List<String>? equipment}) async {
    final eq = equipment?.join(',') ?? '';
    final uri = Uri.parse('$base/exercises?location=$location&goal=$goal&level=$level&equipment=$eq');
    final res = await http.get(uri);
    if(res.statusCode==200){
      final data = jsonDecode(res.body);
      final list = data['ready_to_start'] ?? data;
      return (list as List).map((e)=>Exercise.fromJson(e)).toList();
    }
    return [];
  }

  // Substitution Engine
  Map<String,String> getSubstitution(String missing){
    const map={'Barbell':'Dumbbells','Bench':'Floor Mat','Cable Machine':'Resistance Bands'};
    return {'original':missing,'alternative':map[missing]??'Bodyweight'};
  }

  // Progressive Overload
  Future<void> logProgress({required String exerciseId, double? weight, int? reps, int? seconds, required String location}) async {
    await http.post(Uri.parse('$base/progress'), body:{'exercise_id':exerciseId,'weight':weight.toString(),'reps':reps.toString(),'seconds':seconds.toString(),'location':location});
  }
}