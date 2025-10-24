import 'package:shared_preferences/shared_preferences.dart';
import '../models/grade_data.dart';

class PersistenceService {
  static const String _participationKey = 'participation';
  static const String _homeworksKey = 'homeworks';
  static const String _presentationKey = 'presentation';
  static const String _midterm1Key = 'midterm1';
  static const String _midterm2Key = 'midterm2';
  static const String _finalProjectKey = 'finalProject';

  Future<void> saveGrades(GradeData data) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setDouble(_participationKey, data.participation);
    await prefs.setDouble(_presentationKey, data.presentation);
    await prefs.setDouble(_midterm1Key, data.midterm1);
    await prefs.setDouble(_midterm2Key, data.midterm2);
    await prefs.setDouble(_finalProjectKey, data.finalProject);

    List<String> hwStrings = data.homeworks.map((e) => e.toString()).toList();
    await prefs.setStringList(_homeworksKey, hwStrings);
  }

  Future<GradeData> loadGrades() async {
    final prefs = await SharedPreferences.getInstance();
    GradeData data = GradeData();

    data.participation = prefs.getDouble(_participationKey) ?? 100.0;
    data.presentation = prefs.getDouble(_presentationKey) ?? 100.0;
    data.midterm1 = prefs.getDouble(_midterm1Key) ?? 100.0;
    data.midterm2 = prefs.getDouble(_midterm2Key) ?? 100.0;
    data.finalProject = prefs.getDouble(_finalProjectKey) ?? 100.0;

    List<String>? hwStrings = prefs.getStringList(_homeworksKey);
    if (hwStrings != null) {
      data.homeworks = hwStrings
          .map((e) => double.tryParse(e) ?? 100.0)
          .toList();
    }

    while (data.homeworks.length < 4) {
      data.homeworks.add(100.0);
    }

    return data;
  }
}