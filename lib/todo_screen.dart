import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app_assets.dart';
import 'colors.dart';
import 'model/todo_model.dart';
import 'controller/todo_controller.dart';

class TodoScreen extends StatefulWidget {
  final String userEmailKey;

  const TodoScreen({super.key,required this.userEmailKey,});
  @override
  State<TodoScreen> createState() => _TodoScreenState();
}

class _TodoScreenState extends State<TodoScreen> {
  int currentIndex = 0;
  List<Todo> taskList = [];

  final TextEditingController searchController = TextEditingController();
  final FocusNode searchFocus = FocusNode();
  final TodoController todoController = TodoController();

  @override
  void initState() {
    super.initState();
    onInitCalled();
  }

  Future<void> onInitCalled() async {
    await todoController.convertStringListIntoTodoList(userEmailKey: widget.userEmailKey,);

    taskList = todoController.taskList;
    if (mounted) {
      setState(() {});}}

  List<String> convertTodoListIntoStringList() {
    List<Map<String, dynamic>> todoMapList =taskList.map((item) => item.toMap()).toList();

    List<String> jsonTodoList = todoMapList.map((item) => jsonEncode(item)).toList();

    return jsonTodoList;
  }

  Future<void> saveTodoListInPref() async {
    List<String> jsonTodoList = convertTodoListIntoStringList();

    SharedPreferences prefs = await SharedPreferences.getInstance();

    await prefs.setStringList(widget.userEmailKey,jsonTodoList,);

    todoController.taskList = taskList;
  }

  @override
  void dispose() {searchController.dispose();searchFocus.dispose();super.dispose();}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgColor,
      appBar: AppBar(
        backgroundColor: AppColors.appbarColor,
        elevation: 0,
        title: const Text('My Todo',style: TextStyle(fontWeight: FontWeight.w600,
            color: AppColors.primaryText,
          ),
        ),
        centerTitle: true,
      ),

      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(controller: searchController,focusNode: searchFocus,
              style: const TextStyle(color: AppColors.primaryText, ),

              onChanged: (value) {
                todoController.searchList =todoController.taskList.where((item) => item.title
                              .toLowerCase().contains(value.toLowerCase()),).toList();
                setState(() {});
              },

              decoration: InputDecoration(hintText: 'Search task...',
                hintStyle: const TextStyle(
                  color: AppColors.inputHintTextColor,),

                prefixIcon: const Icon(Icons.search,color: AppColors.inputHintTextColor,),

                suffixIcon: searchController.text.isNotEmpty? IconButton(
                        onPressed: () {searchController.clear();todoController.searchList = [];
                          setState(() {});},
                        icon: const Icon(Icons.close,color: AppColors.inputHintTextColor,
                        ),): null,
                filled: true,fillColor: AppColors.taskCardBgColor,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,vertical: 14,),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.taskCardBorderColor,),),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.fabColor,
                  ),
                ),
              ),
            ),
          ),

          Expanded(
            child: (searchController.text.isEmpty? todoController.taskList: todoController.searchList).isEmpty? Center(child: Lottie.asset( AppAssets.noDataAnimation,
                      height: 200,
                    ),
                  ): ListView.builder(
                    itemCount: searchController.text.isEmpty? todoController.taskList.length
                        : todoController.searchList.length,
                    itemBuilder: (context, index) {
                      Todo myTodo = searchController.text.isEmpty ? todoController.taskList[index] : todoController.searchList[index];

                      return Padding(padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 6,),
                        child: Container( padding: const EdgeInsets.all(12),

                          decoration: BoxDecoration(
                            color: AppColors.taskCardBgColor,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all( color: AppColors.taskCardBorderColor,
                            ),
                          ),

                          child: Row(
                            children: [
                              Checkbox( value: myTodo.isCompleted ?? false,
                                activeColor:  AppColors.activeCheckboxColor,
                                checkColor: Colors.white,
                                side: const BorderSide(
                                  color: AppColors.inactiveCheckboxBorderColor,
                                ),

                                onChanged: (value) {
                                  setState(() {
                                    myTodo.isCompleted = value;
                                  });
                                  saveTodoListInPref();
                                },
                              ),

                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text( myTodo.title,
                                      style: TextStyle( fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.primaryText,
                                        decoration: (myTodo.isCompleted ?? false)? TextDecoration.lineThrough : TextDecoration.none,

                                        decorationColor: AppColors.completedText,
                                      ),
                                    ),

                                    if (myTodo.description != null && myTodo.description!.isNotEmpty)
                                      Text(myTodo.description!,

                                        style: const TextStyle(fontSize: 13,
                                          color: AppColors.secondaryText,
                                        ),
                                      ),

                                    if (myTodo.dateTime != null)
                                      Text(
                                        '${myTodo.dateTime!.day}/'
                                        '${myTodo.dateTime!.month}/'
                                        '${myTodo.dateTime!.year} '
                                        '${TimeOfDay.fromDateTime( myTodo.dateTime!, ).format(context)}',

                                        style: const TextStyle( fontSize: 12,
                                          color: AppColors.secondaryText,
                                        ),
                                      ),
                                  ],
                                ),
                              ),

                              IconButton(
                                onPressed: () {
                                  setState(() {
                                    todoController.taskList.remove(myTodo);
                                    taskList = todoController.taskList;
                                  });
                                  saveTodoListInPref();
                                },

                                icon: const Icon( Icons.delete,
                                  color: AppColors.cancelIconColor,
                                ),
                              ),

                              IconButton(
                                onPressed: () {
                                  TextEditingController editTitleController =
                                      TextEditingController(text: myTodo.title, );

                                  TextEditingController editDescriptionController =
                                      TextEditingController(text: myTodo.description ?? '',
                                  );

                                  DateTime selectedDateTime = myTodo.dateTime ?? DateTime.now();

                                  showModalBottomSheet(
                                    context: context,
                                    isScrollControlled: true,
                                    backgroundColor:  AppColors.bottomSheetBgColor,

                                    shape: const RoundedRectangleBorder(
                                      borderRadius: BorderRadius.vertical(
                                        top: Radius.circular(20),
                                      ),
                                    ),

                                    builder: (context) {
                                      return StatefulBuilder(
                                        builder: ( context, setSheetState,) {
                                          return Padding(
                                            padding: EdgeInsets.only(
                                              left: 20,
                                              right: 20,
                                              top: 20,
                                              bottom: MediaQuery.of(context).viewInsets.bottom +20),

                                            child: SingleChildScrollView(
                                              child: Column(
                                                mainAxisSize:MainAxisSize.min,

                                                children: [
                                                  Row(
                                                    children: [
                                                      const Expanded(
                                                        child: Text('Edit Task',
                                                          style: TextStyle(fontSize: 18,
                                                            fontWeight: FontWeight.w600,
                                                            color: AppColors .primaryText,
                                                          ),
                                                        ),
                                                      ),

                                                      IconButton(
                                                        onPressed: () {
                                                          Navigator.pop(context, );},
                                                        icon: const Icon(Icons.close,
                                                          color: Colors.red,size: 26,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                  const SizedBox(height: 12),
                                                  TextField(
                                                    controller:editTitleController,
                                                    style: const TextStyle(color: AppColors
                                                          .primaryText,
                                                    ),

                                                    decoration:
                                                        InputDecoration(
                                                      labelText: 'Task title',
                                                      labelStyle:
                                                          const TextStyle(
                                                        color: AppColors
                                                            .inputHintTextColor,
                                                      ),
                                                      filled: true,
                                                      fillColor: AppColors
                                                          .inputFieldBgColor,
                                                      border:
                                                          OutlineInputBorder(
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(10),
                                                      ),
                                                      enabledBorder:
                                                          OutlineInputBorder(
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(10),
                                                        borderSide:
                                                            const BorderSide(
                                                          color: AppColors
                                                              .taskCardBorderColor,
                                                        ),
                                                      ),
                                                      focusedBorder:
                                                          OutlineInputBorder(
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(10),
                                                        borderSide:
                                                            const BorderSide(
                                                          color: AppColors
                                                              .fabColor,
                                                        ),
                                                      ),
                                                    ),
                                                  ),

                                                  const SizedBox(height: 12),

                                                  TextField(
                                                    controller:
                                                        editDescriptionController,

                                                    maxLines: 3,

                                                    style: const TextStyle(
                                                      color: AppColors
                                                          .primaryText,
                                                    ),

                                                    decoration:
                                                        InputDecoration(
                                                      labelText:
                                                          'Description (optional)',
                                                      labelStyle:
                                                          const TextStyle(
                                                        color: AppColors
                                                            .inputHintTextColor,
                                                      ),
                                                      filled: true,
                                                      fillColor: AppColors
                                                          .inputFieldBgColor,
                                                      border:
                                                          OutlineInputBorder(
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(10),
                                                      ),
                                                      enabledBorder:
                                                          OutlineInputBorder(
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(10),
                                                        borderSide:
                                                            const BorderSide(
                                                          color: AppColors
                                                              .taskCardBorderColor,
                                                        ),
                                                      ),
                                                      focusedBorder:
                                                          OutlineInputBorder(
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(10),
                                                        borderSide:
                                                            const BorderSide(
                                                          color: AppColors
                                                              .fabColor,
                                                        ),
                                                      ),
                                                    ),
                                                  ),

                                                  const SizedBox(height: 16),

                                                  Row(
                                                    children: [
                                                      Expanded(
                                                        child: OutlinedButton.icon(
                                                          onPressed: () async {
                                                            DateTime? pickedDate =
                                                                await showDatePicker(
                                                              context: context,
                                                              initialDate:
                                                                  selectedDateTime,
                                                              firstDate:
                                                                  DateTime(2020),
                                                              lastDate:
                                                                  DateTime(2100),
                                                              builder: (
                                                                context,
                                                                child,
                                                              ) {
                                                                return Theme(
                                                                  data: Theme.of(
                                                                    context,
                                                                  ).copyWith(
                                                                    colorScheme:
                                                                        const ColorScheme.dark(
                                                                      primary:
                                                                          AppColors
                                                                              .fabColor,
                                                                      surface:
                                                                          AppColors
                                                                              .bottomSheetBgColor,
                                                                    ),
                                                                  ),
                                                                  child: child!,
                                                                );
                                                              },
                                                            );

                                                            if (pickedDate !=
                                                                null) {
                                                              setSheetState(() {
                                                                selectedDateTime =
                                                                    DateTime(
                                                                  pickedDate
                                                                      .year,
                                                                  pickedDate
                                                                      .month,
                                                                  pickedDate
                                                                      .day,
                                                                  selectedDateTime
                                                                      .hour,
                                                                  selectedDateTime
                                                                      .minute,
                                                                );
                                                              });
                                                            }
                                                          },

                                                          icon: const Icon(
                                                            Icons.calendar_month,
                                                            size: 18,
                                                          ),

                                                          label: const Text(
                                                            'Date',
                                                            overflow:
                                                                TextOverflow
                                                                    .ellipsis,
                                                          ),

                                                          style:
                                                              OutlinedButton
                                                                  .styleFrom(
                                                            foregroundColor:
                                                                AppColors
                                                                    .primaryBtnTextColor,
                                                            backgroundColor:
                                                                AppColors
                                                                    .fabColor,
                                                            side:
                                                                BorderSide.none,
                                                            padding:
                                                                const EdgeInsets
                                                                    .symmetric(
                                                              vertical: 12,
                                                              horizontal: 8,
                                                            ),
                                                          ),
                                                        ),
                                                      ),

                                                      const SizedBox(width: 12),

                                                      Expanded(
                                                        child: OutlinedButton.icon(
                                                          onPressed: () async {
                                                            TimeOfDay? pickedTime =
                                                                await showTimePicker(
                                                              context: context,
                                                              initialTime:
                                                                  TimeOfDay
                                                                      .fromDateTime(
                                                                selectedDateTime,
                                                              ),
                                                              builder: (
                                                                context,
                                                                child,
                                                              ) {
                                                                return Theme(
                                                                  data: Theme.of(
                                                                    context,
                                                                  ).copyWith(
                                                                    colorScheme:
                                                                        const ColorScheme.dark(
                                                                      primary:
                                                                          AppColors
                                                                              .fabColor,
                                                                      surface:
                                                                          AppColors
                                                                              .bottomSheetBgColor,
                                                                    ),
                                                                  ),
                                                                  child: child!,
                                                                );
                                                              },
                                                            );

                                                            if (pickedTime !=
                                                                null) {
                                                              setSheetState(() {
                                                                selectedDateTime =
                                                                    DateTime(
                                                                  selectedDateTime
                                                                      .year,
                                                                  selectedDateTime
                                                                      .month,
                                                                  selectedDateTime
                                                                      .day,
                                                                  pickedTime
                                                                      .hour,
                                                                  pickedTime
                                                                      .minute,
                                                                );
                                                              });
                                                            }
                                                          },

                                                          icon: const Icon(
                                                            Icons.access_time,
                                                            size: 18,
                                                          ),

                                                          label: const Text(
                                                            'Time',
                                                            overflow:
                                                                TextOverflow
                                                                    .ellipsis,
                                                          ),

                                                          style:
                                                              OutlinedButton
                                                                  .styleFrom(
                                                            foregroundColor:
                                                                AppColors
                                                                    .primaryBtnTextColor,
                                                            backgroundColor:
                                                                AppColors
                                                                    .fabColor,
                                                            side:
                                                                BorderSide.none,
                                                            padding:
                                                                const EdgeInsets
                                                                    .symmetric(
                                                              vertical: 12,
                                                              horizontal: 8,
                                                            ),
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),

                                                  const SizedBox(height: 20),

                                                  SizedBox(
                                                    width: double.infinity,
                                                    child: ElevatedButton(
                                                      onPressed: () {
                                                        if (editTitleController
                                                            .text
                                                            .trim()
                                                            .isEmpty) {
                                                          return;
                                                        }

                                                        setState(() {
                                                          int taskIndex =
                                                              todoController
                                                                  .taskList
                                                                  .indexOf(
                                                                      myTodo);

                                                          if (taskIndex != -1) {
                                                            todoController
                                                                    .taskList[
                                                                taskIndex] =
                                                                Todo(
                                                              title:
                                                                  editTitleController
                                                                      .text
                                                                      .trim(),
                                                              description:
                                                                  editDescriptionController
                                                                      .text
                                                                      .trim(),
                                                              dateTime:
                                                                  selectedDateTime,
                                                              isCompleted:
                                                                  myTodo
                                                                      .isCompleted,
                                                            );

                                                            taskList =
                                                                todoController
                                                                    .taskList;
                                                          }
                                                        });

                                                        saveTodoListInPref();

                                                        Navigator.pop(
                                                          context,
                                                        );
                                                      },

                                                      style: ElevatedButton
                                                          .styleFrom(
                                                        backgroundColor:
                                                            AppColors
                                                                .primaryBtnColor,
                                                        foregroundColor:
                                                            AppColors
                                                                .primaryBtnTextColor,
                                                        padding:
                                                            const EdgeInsets
                                                                .symmetric(
                                                          vertical: 14,
                                                        ),
                                                      ),

                                                      child: const Text(
                                                        'Update Task',
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          );
                                        },
                                      );
                                    },
                                  );
                                },

                                icon: const Icon(
                                  Icons.edit,
                                  color: AppColors.fabColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primaryBtnColor,

        onPressed: () {
          TextEditingController titleController =
              TextEditingController();

          TextEditingController descriptionController =
              TextEditingController();

          DateTime selectedDateTime = DateTime.now();

          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            backgroundColor: AppColors.bottomSheetBgColor,

            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(20),
              ),
            ),

            builder: (context) {
              return StatefulBuilder(
                builder: (context, setSheetState) {
                  return Padding(
                    padding: EdgeInsets.only(
                      left: 20,
                      right: 20,
                      top: 20,
                      bottom:
                          MediaQuery.of(context).viewInsets.bottom + 20,
                    ),

                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,

                        children: [
                          Row(
                            children: [
                              const Expanded(
                                child: Text(
                                  'Add New Task',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.primaryText,
                                  ),
                                ),
                              ),

                              IconButton(
                                onPressed: () {
                                  Navigator.pop(context);
                                },
                                icon: const Icon(
                                  Icons.close,
                                  color: Colors.red,
                                  size: 26,
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 12),

                          TextField(
                            controller: titleController,

                            style: const TextStyle(
                              color: AppColors.primaryText,
                            ),

                            decoration: InputDecoration(
                              labelText: 'Task title',

                              labelStyle: const TextStyle(
                                color: AppColors.inputHintTextColor,
                              ),

                              filled: true,
                              fillColor: AppColors.inputFieldBgColor,

                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),

                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: const BorderSide(
                                  color: AppColors.taskCardBorderColor,
                                ),
                              ),

                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: const BorderSide(
                                  color: AppColors.fabColor,
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(height: 12),

                          TextField(
                            controller: descriptionController,

                            maxLines: 3,

                            style: const TextStyle(
                              color: AppColors.primaryText,
                            ),

                            decoration: InputDecoration(
                              labelText: 'Description (optional)',

                              labelStyle: const TextStyle(
                                color: AppColors.inputHintTextColor,
                              ),

                              filled: true,
                              fillColor: AppColors.inputFieldBgColor,

                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),

                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: const BorderSide(
                                  color: AppColors.taskCardBorderColor,
                                ),
                              ),

                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                                borderSide: const BorderSide(
                                  color: AppColors.fabColor,
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(height: 16),

                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () async {
                                    DateTime? pickedDate =
                                        await showDatePicker(
                                      context: context,
                                      initialDate: selectedDateTime,
                                      firstDate: DateTime(2020),
                                      lastDate: DateTime(2100),

                                      builder: (context, child) {
                                        return Theme(
                                          data: Theme.of(context).copyWith(
                                            colorScheme:
                                                const ColorScheme.dark(
                                              primary: AppColors.fabColor,
                                              surface: AppColors
                                                  .bottomSheetBgColor,
                                            ),
                                          ),
                                          child: child!,
                                        );
                                      },
                                    );

                                    if (pickedDate != null) {
                                      setSheetState(() {
                                        selectedDateTime = DateTime(
                                          pickedDate.year,
                                          pickedDate.month,
                                          pickedDate.day,
                                          selectedDateTime.hour,
                                          selectedDateTime.minute,
                                        );
                                      });
                                    }
                                  },

                                  icon: const Icon(
                                    Icons.calendar_month,
                                    size: 18,
                                  ),

                                  label: const Text(
                                    'Date',
                                    overflow: TextOverflow.ellipsis,
                                  ),

                                  style: OutlinedButton.styleFrom(
                                    foregroundColor:
                                        AppColors.primaryBtnTextColor,
                                    backgroundColor: AppColors.fabColor,
                                    side: BorderSide.none,
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 12,
                                      horizontal: 8,
                                    ),
                                  ),
                                ),
                              ),

                              const SizedBox(width: 12),

                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () async {
                                    TimeOfDay? pickedTime =
                                        await showTimePicker(
                                      context: context,
                                      initialTime:
                                          TimeOfDay.fromDateTime(
                                        selectedDateTime,
                                      ),

                                      builder: (context, child) {
                                        return Theme(
                                          data: Theme.of(context).copyWith(
                                            colorScheme:
                                                const ColorScheme.dark(
                                              primary: AppColors.fabColor,
                                              surface: AppColors
                                                  .bottomSheetBgColor,
                                            ),
                                          ),
                                          child: child!,
                                        );
                                      },
                                    );

                                    if (pickedTime != null) {
                                      setSheetState(() {
                                        selectedDateTime = DateTime(
                                          selectedDateTime.year,
                                          selectedDateTime.month,
                                          selectedDateTime.day,
                                          pickedTime.hour,
                                          pickedTime.minute,
                                        );
                                      });
                                    }
                                  },

                                  icon: const Icon(
                                    Icons.access_time,
                                    size: 18,
                                  ),

                                  label: const Text(
                                    'Time',
                                    overflow: TextOverflow.ellipsis,
                                  ),

                                  style: OutlinedButton.styleFrom(
                                    foregroundColor:
                                        AppColors.primaryBtnTextColor,
                                    backgroundColor: AppColors.fabColor,
                                    side: BorderSide.none,
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 12,
                                      horizontal: 8,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 20),

                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: () {
                                if (titleController.text.trim().isEmpty) {
                                  return;
                                }

                                Todo newTask = Todo(
                                  title: titleController.text.trim(),
                                  description:
                                      descriptionController.text.trim(),
                                  dateTime: selectedDateTime,
                                  isCompleted: false,
                                );

                                setState(() {
                                  todoController.taskList.add(newTask);

                                  taskList = todoController.taskList;

                                  todoController.searchList = [];

                                  searchController.clear();
                                });

                                saveTodoListInPref();

                                Navigator.pop(context);
                              },

                              style: ElevatedButton.styleFrom(
                                backgroundColor:
                                    AppColors.primaryBtnColor,
                                foregroundColor:
                                    AppColors.primaryBtnTextColor,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                              ),

                              child: const Text('Add Task'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          );
        },

        child: const Icon(
          Icons.add,
          color: AppColors.fabIconColor,
        ),
      ),
    );
  }
}
