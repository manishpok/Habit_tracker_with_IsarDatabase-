import 'package:flutter/material.dart';
import 'package:habit_tracker/component/my_drawer.dart';
import 'package:habit_tracker/component/my_heat_map.dart';
import 'package:habit_tracker/component/my_list_tile.dart';
import 'package:habit_tracker/database/habit_database.dart';
import 'package:habit_tracker/models/habit.dart';
import 'package:habit_tracker/utili/habit_utili.dart';
import 'package:provider/provider.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  void initState() {
    //READ THE EXISTING HABIT WHEN APP START UP
    Provider.of<HabitDatabase>(context, listen: false).readHabits();

    super.initState();
  }
  //GET THE ACCESS OF THE TEXTCONTROLLER

  final textController = TextEditingController();

  //CREATING NEW HABIT
  void createNewHabit() {
    //SHOW DIALOG BOX
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        content: TextField(
          controller: textController,
          decoration: InputDecoration(
            border: OutlineInputBorder(),
            hintText: "Add new Habit",
          ),
        ),
        actions: [
          //CANCEL
          MaterialButton(
            onPressed: () {
              //POP THE BOX
              Navigator.pop(context);

              //CLEAR THE TEXT CONTROLLER
              textController.clear();
            },
            child: Text("Cancel"),
          ),

          //CREATE BUTTON
          MaterialButton(
            onPressed: () {
              //CREATE NEW HABIT
              String addNewHabit = textController.text;
              //RETURN IF USER TRYNA CREATE EMPTY HABIT
              if (addNewHabit.isEmpty) {
                return;
              }

              //ADD THE NEW HABIT
              context.read<HabitDatabase>().addHabit(addNewHabit);

              //POP THE BOX
              Navigator.pop(context);

              //CLEAR THE CONTROLLER
              textController.clear();
            },
            child: Text("Create"),
          ),
        ],
      ),
    );
  }

  //CHECK THE HABIT ON AND OFF

  void checkHabitOnOff(bool? value, Habit habit) {
    if (value != null) {
      context.read<HabitDatabase>().updateHabitCompletion(habit.id, value);
    }
  }

  //EDIT THE HABIT BOX

  void editHabitBox(Habit habit) {
    textController.text = habit.name;

    //SHOW DAILOG BOX
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        content: TextField(
          controller: textController,
          decoration: InputDecoration(border: OutlineInputBorder()),
        ),
        actions: [
          //CANCEL
          MaterialButton(
            onPressed: () {
              //POP THE BOX
              Navigator.pop(context);

              //CLEAR THE CONTROLLER
              textController.clear();
            },
            child: Text("Cancel"),
          ),

          //EDIT
          MaterialButton(
            onPressed: () {
              //ADD NEW NAME
              String addNewName = textController.text;

              //UPDATE THE NAME
              context.read<HabitDatabase>().updateHabitName(
                habit.id,
                addNewName,
              );
              //POP THE BOX
              Navigator.pop(context);

              //clear the controller
              textController.clear();
            },

            child: Text("Edit"),
          ),
        ],
      ),
    );
  }

  //DELETE THE HABIT
  void deleteHabitBox(Habit habit) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        content: Text("Do you want to delete ?"),
        actions: [
          //CANCEL
          MaterialButton(
            onPressed: () {
              //POP THE BOX
              Navigator.pop(context);
            },
            child: Text("Cancel"),
          ),

          //REMOVE THE HABIT
          MaterialButton(
            onPressed: () {
              context.read<HabitDatabase>().deleteHabit(habit.id);
              //pop the box
              Navigator.pop(context);
            },
            child: Text("Remove"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      drawer: MyDrawer(),
      floatingActionButton: FloatingActionButton(
        onPressed: createNewHabit,
        child: Icon(Icons.add),
      ),

      body: ListView(
        children: [
          //HEAT MAP
          _buildHeatMap(),

          //BUILD HABIT LIST
          _buildHabitList(),
        ],
      ),
    );
  }

  //HEAT MAP UI
  Widget _buildHeatMap() {
    //GET THE DATABASE
    final habitDatabase = context.watch<HabitDatabase>();

    //GIVE TO THE CURRENT HABITS
    List<Habit> currentHabits = habitDatabase.currentHabits;

    //FUTURE BUILDER

    return FutureBuilder<DateTime?>(
      future: habitDatabase.getFirstLaunchDate(),
      builder: (context, snapshot) {
        //ONCE THE DATA IS AVAILABLE BUILD THE HEAT MAP
        if (snapshot.hasData) {
          return MyHeatMap(
            startDate: snapshot.data!,
            datasets: prepHeatMapDataset(currentHabits),
          );
        } else {
          //HANDEL WHERE DATA IS NOT AVAILABLE

          return Container();
        }
      },
    );
  }

  //HABIT LIST UI
  Widget _buildHabitList() {
    //GET THE HABIT DATABASE
    final habitDatabase = context.watch<HabitDatabase>();

    //GET THE CURRENT HABITS
    List<Habit> currentHabits = habitDatabase.currentHabits;

    //RETUEN THE LIST VIEW BUILDER
    return ListView.builder(
      physics: NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      itemCount: currentHabits.length,
      itemBuilder: (context, index) {
        //GET THE INDIVIDUAL HABIT
        final habit = currentHabits[index];

        //check if the habit is completed today
        bool isCompletedToday = isHabitCompletedToday(habit.completedDays);

        //RETURN THE LIST TILE UI
        return MyListTile(
          isCompleted: isCompletedToday,
          text: habit.name,
          onChanged: (value) => checkHabitOnOff(value, habit),
          editHabit: (context) => editHabitBox(habit),
          deleteHabit: (context) => deleteHabitBox(habit),
        );
      },
    );
  }
}
