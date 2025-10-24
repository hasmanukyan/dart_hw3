class GradeData {

  double participation = 100.0;
  List<double> homeworks = [100.0, 100.0, 100.0, 100.0];
  double presentation = 100.0;
  double midterm1 = 100.0;
  double midterm2 = 100.0;
  double finalProject = 100.0;
  double finalGrade = 100.0;

  GradeData();

  void resetAll() {
    participation = 100.0;
    homeworks = [100.0, 100.0, 100.0, 100.0];
    presentation = 100.0;
    midterm1 = 100.0;
    midterm2 = 100.0;
    finalProject = 100.0;
    finalGrade = 100.0;
  }
}