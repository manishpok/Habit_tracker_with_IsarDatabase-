import 'package:isar/isar.dart';

//THIS LINE IS CRUCIAL TO GENERATE THE FILE
//THEN RUN THIS COMMAND = DART RUN BUILD_RUNNER BUILD

part 'habit.g.dart';

@Collection()
class Habit {
  //HABIT ID
  Id id = Isar.autoIncrement;

  //HABIT NAME
  late String name;

  //COMPLETED DAYS

  List<DateTime> completedDays = [
    //(year/months/day)
  ];
}
