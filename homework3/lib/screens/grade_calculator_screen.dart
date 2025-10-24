import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/grade_data.dart';
import '../services/persistence_service.dart';

class GradeCalculatorScreen extends StatefulWidget {
  const GradeCalculatorScreen({super.key});

  @override
  State<GradeCalculatorScreen> createState() => _GradeCalculatorScreenState();
}

class _GradeCalculatorScreenState extends State<GradeCalculatorScreen> {
  GradeData _gradeData = GradeData();
  final Map<String, TextEditingController> _controllers = {};
  final List<TextEditingController> _homeworkControllers = [];
  final PersistenceService _persistenceService = PersistenceService();

  @override
  void initState() {
    super.initState();
    _initializeControllers();
    _loadData();
  }

  @override
  void dispose() {
    _controllers.values.forEach((controller) => controller.dispose());
    _homeworkControllers.forEach((controller) => controller.dispose());
    super.dispose();
  }

  void _initializeControllers() {
    _controllers['participation'] = TextEditingController(text: '100.0');
    _controllers['presentation'] = TextEditingController(text: '100.0');
    _controllers['midterm1'] = TextEditingController(text: '100.0');
    _controllers['midterm2'] = TextEditingController(text: '100.0');
    _controllers['finalProject'] = TextEditingController(text: '100.0');

    _gradeData.homeworks.forEach((grade) {
      _homeworkControllers.add(TextEditingController(text: grade.toString()));
    });
  }

  Future<void> _loadData() async {
    _gradeData = await _persistenceService.loadGrades();

    setState(() {
      _controllers['participation']!.text = _gradeData.participation.toString();
      _controllers['presentation']!.text = _gradeData.presentation.toString();
      _controllers['midterm1']!.text = _gradeData.midterm1.toString();
      _controllers['midterm2']!.text = _gradeData.midterm2.toString();
      _controllers['finalProject']!.text = _gradeData.finalProject.toString();

      _homeworkControllers.clear();
      for (var grade in _gradeData.homeworks) {
        _homeworkControllers.add(TextEditingController(text: grade.toString()));
      }

      _calculateGrade();
    });
  }

  void _updateGradeModel() {
    double safeParse(TextEditingController controller) {
      String text = controller.text.trim();
      double? value = double.tryParse(text);
      if (value == null) return 100.0;
      return value.clamp(0.0, 100.0);
    }

    _gradeData.participation = safeParse(_controllers['participation']!);
    _gradeData.presentation = safeParse(_controllers['presentation']!);
    _gradeData.midterm1 = safeParse(_controllers['midterm1']!);
    _gradeData.midterm2 = safeParse(_controllers['midterm2']!);
    _gradeData.finalProject = safeParse(_controllers['finalProject']!);

    _gradeData.homeworks = _homeworkControllers.map((c) => safeParse(c)).toList();

    _persistenceService.saveGrades(_gradeData);
  }

  void _calculateGrade() {
    _updateGradeModel();

    double avgHomework = 100.0;
    if (_gradeData.homeworks.isNotEmpty) {
      double sum = _gradeData.homeworks.reduce((a, b) => a + b);
      avgHomework = sum / _gradeData.homeworks.length;
    }

    double finalGrade =
        (_gradeData.participation * 0.10) +
            (avgHomework * 0.20) +
            (_gradeData.presentation * 0.10) +
            (_gradeData.midterm1 * 0.10) +
            (_gradeData.midterm2 * 0.20) +
            (_gradeData.finalProject * 0.30);

    setState(() {
      _gradeData.finalGrade = finalGrade;
    });
  }


  void _addHomework() {
    if (_gradeData.homeworks.length < 10) {
      setState(() {
        _gradeData.homeworks.add(100.0);
        _homeworkControllers.add(TextEditingController(text: '100.0'));
        _persistenceService.saveGrades(_gradeData);
      });
    }
  }

  void _removeHomework(int index) {
    if (_gradeData.homeworks.length > 1) {
      setState(() {
        _homeworkControllers[index].dispose();
        _homeworkControllers.removeAt(index);
        _gradeData.homeworks.removeAt(index);
        _persistenceService.saveGrades(_gradeData);
      });
    }
  }


  Widget _buildGradeInput(String title, String key, double weight) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: TextFormField(
        controller: _controllers[key],
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
        ],
        decoration: InputDecoration(
          labelText: '$title (Weight: ${weight.toStringAsFixed(0)}%)',
          border: const OutlineInputBorder(),
          suffixText: 'Grade',
        ),
        onChanged: (value) {
          _updateGradeModel();
        },
      ),
    );
  }

  Widget _buildHomeworkSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Homework Grades (Total Weight: 20%)',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),

        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: _homeworkControllers.length,
          itemBuilder: (context, index) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 8.0),
              child: Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _homeworkControllers[index],
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
                      ],
                      decoration: InputDecoration(
                        labelText: 'Homework ${index + 1}',
                        border: const OutlineInputBorder(),
                        suffixText: 'Grade',
                      ),
                      onChanged: (value) {
                        _updateGradeModel();
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: const Icon(Icons.remove_circle_outline, color: Colors.red),
                    onPressed: _homeworkControllers.length > 1 ? () => _removeHomework(index) : null,
                  ),
                ],
              ),
            );
          },
        ),

        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            ElevatedButton.icon(
              onPressed: _addHomework,
              icon: const Icon(Icons.add),
              label: const Text('Add HW'),
            ),
          ],
        ),
        const Divider(height: 30),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Weighted Grade Calculator'),
        backgroundColor: Colors.pink,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.pink.shade100,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.pink.shade700, width: 2),
              ),
              child: Text(
                'Final Grade: ${_gradeData.finalGrade.toStringAsFixed(2)} / 100',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: _gradeData.finalGrade >= 90
                      ? Colors.pink.shade800
                      : Colors.red.shade800,                ),
                textAlign: TextAlign.center,
              ),
            ),
            const Divider(height: 30),

            _buildGradeInput('Participation & Attendance', 'participation', 10),
            _buildGradeInput('Group Presentation', 'presentation', 10),
            _buildGradeInput('Midterm Exam 1', 'midterm1', 10),
            _buildGradeInput('Midterm Exam 2', 'midterm2', 20),
            _buildGradeInput('Final Project', 'finalProject', 30),

            _buildHomeworkSection(),

            const SizedBox(height: 16),

            ElevatedButton.icon(
              onPressed: _calculateGrade,
              icon: const Icon(Icons.calculate),
              label: const Text('CALCULATE RESULT', style: TextStyle(fontSize: 18)),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 15),
                backgroundColor: Colors.pink.shade700,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}