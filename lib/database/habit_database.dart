import 'package:flutter/material.dart';
import 'package:habit_tracker/models/app_settings.dart';
import 'package:habit_tracker/models/habit.dart';
import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';

class HabitDatabase with ChangeNotifier {
  static late Isar isar;

  //INITIALIZING THE DATABASE
  static Future<void> initialize() async {
    final dir = await getApplicationDocumentsDirectory();
    isar = await Isar.open([
      HabitSchema,
      AppSettingsSchema,
    ], directory: dir.path);
  }

  //SAVE THE FIRST DATE LAUNCH APP START UP (FOR THE HEAT MAP )
  Future<void> saveFirstLaunchDate() async {
    final existingSettings = await isar.appSettings.where().findFirst();
    if (existingSettings == null) {
      final settings = AppSettings()..firstLaunchDate = DateTime.now();
      await isar.writeTxn(() => isar.appSettings.put(settings));
    }
  }

  //GET THE FIRST DATE LAUNCH APP START UP (FOR THE HEAT MAP)
  Future<DateTime?> getFirstLaunchDate() async {
    final settings = await isar.appSettings.where().findFirst();
    return settings?.firstLaunchDate;
  }

  //LIST OF HABITS
  List<Habit> currentHabits = [];

  //CREATING THE HABIT AND SAVE IN THE DATABASE

  Future<void> addHabit(String habitName) async {
    //CREATING THE NEW HABIT OBJECT
    final newHabit = Habit()..name = habitName;

    //SAVE IN THE DATABASE
    await isar.writeTxn(() => isar.habits.put(newHabit));

    //RE-READ
    readHabits();
  }

  //READ THE HABIT
  Future<void> readHabits() async {
    //FETCHED ALL THE HABIT
    List<Habit> fetchedHabit = await isar.habits.where().findAll();
    //GET THE CURRENT HABITS
    currentHabits.clear();
    currentHabits.addAll(fetchedHabit);
    notifyListeners();
  }

  //UPDATE = CHECK THE HABIT ON  AND OFFF
  Future<void> updateHabitCompletion(int id, bool isCompleted) async {
    //GET THE INDIVIDUL HABIT
    final habit = await isar.habits.get(id);

    //CHECK THE COMPLETETION STATUS
    if (habit != null) {
      await isar.writeTxn(() async {
        //IF THE HABIT IS COMPLETED THEN ADD CURRENT DATES INTO THE COMPLETED DAY LIST
        if (isCompleted && !habit.completedDays.contains(DateTime.now())) {
          //TODAY
          final today = DateTime.now();

          //ADD THE CURRENT DATES IF ITS NOT IN THE LIST
          habit.completedDays.add(DateTime(today.year, today.month, today.day));
        }
        //IF THE HABIT IS NOT COMPLETED THEN REMOVE THE CURRENT DATES
        else {
          //REMOVE THE CURRENT DATES IF IT MARKED AS NOT COMPLETED
          habit.completedDays.removeWhere(
            (date) =>
                date.year == DateTime.now().year &&
                date.month == DateTime.now().month &&
                date.day == DateTime.now().day,
          );
        }
        //SAVE THE UPDATED DATES IN THE DATABASAE
        await isar.habits.put(habit);
      });
    }
    readHabits();
  }

  //UPDATE THE HABIT NAME

  Future<void> updateHabitName(int id, String newName) async {
    //GET THE INDIVIDUAL ID
    final habit = await isar.habits.get(id);

    //udpdate the habit

    if (habit != null) {
      await isar.writeTxn(() async {
        habit.name = newName;
        await isar.habits.put(habit);
      });
    }
    readHabits();
  }

  //DELETE THE HABIT
  Future<void> deleteHabit(int id) async {
    await isar.writeTxn(() async {
      await isar.habits.delete(id);
    });
    readHabits();
  }
}
