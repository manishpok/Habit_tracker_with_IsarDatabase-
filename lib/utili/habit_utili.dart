//GIVEN THE HABIT LIST OF COMPLETEION DAYS
//IS HABIT COMPELTED TODAY

import 'package:habit_tracker/models/habit.dart';

bool isHabitCompletedToday(List<DateTime> completedDays) {
  //TODAY
  final today = DateTime.now();

  return completedDays.any(
    (date) =>
        date.year == today.year &&
        date.month == today.month &&
        date.day == today.day,
  );
}

//PREPARE THE HEAT MAP DATASETS

Map<DateTime, int> prepHeatMapDataset(List<Habit> habits) {
  Map<DateTime, int> datasets = {};

  for (var habit in habits) {
    for (var date in habit.completedDays) {
      //NORMALIZED THE DATE TO AVOID TIME MISMATCHED
      final normalizedDate = DateTime(date.year, date.month, date.day);
      //IF THE DATE IS ALREADY EXIST IN THE DATASET INCREMENT THE COUNT
      if (datasets.containsKey(normalizedDate)) {
        datasets[normalizedDate] = datasets[normalizedDate]! + 1;
      } else {
        //else initialized the counter by 1
        datasets[normalizedDate] = 1;
      }
    }
  }
  return datasets;
}
