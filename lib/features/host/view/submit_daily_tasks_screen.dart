// submit_daily_task_screen.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:message_notifier/config/app_colors.dart';
import 'package:message_notifier/features/employees/controller/project_list_controller.dart';
import 'package:message_notifier/features/employees/model/submit_daily_task.dart';
import 'package:message_notifier/features/host/controller/submit_daily_tasks_controller.dart';

class SubmitDailyTaskScreens extends StatefulWidget {
  const SubmitDailyTaskScreens({super.key});

  @override
  State<SubmitDailyTaskScreens> createState() => _SubmitDailyTaskScreenState();
}

class _SubmitDailyTaskScreenState extends State<SubmitDailyTaskScreens> {
  final ProjectListController _projectListController = Get.put(
    ProjectListController(),
  );
  final SubmitDailyTasksController _submitDailyTasksController = Get.put(
    SubmitDailyTasksController(),
  );

  final List<ProjectSection> _projectSections = [];

  @override
  void initState() {
    super.initState();
    // _submitDailyTasksController.dailyTask;
    _projectListController.fetchProjectList();
    _projectSections.add(ProjectSection());
  }

  // @override
  // void dispose() {
  //   for (final section in _projectSections) {
  //     for (final c in section.controllers) {
  //       c.dispose();
  //     }
  //     for (final t in section.timeControllers) {
  //       t.dispose();
  //     }
  //   }
  //   super.dispose();
  // }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF2E8B7F), Color(0xFF1F5F5B), Color(0xFF0D4F47)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Custom AppBar
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(
                        Icons.arrow_back_ios,
                        color: AppColors.white,
                        size: 20,
                      ),
                    ),
                    const Expanded(
                      child: Text(
                        "Submit Daily Task",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppColors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                    Obx(
                      () => _submitDailyTasksController.isLoading.value
                          ? const SizedBox(
                              height: 22,
                              width: 22,
                              child: CircularProgressIndicator(
                                color: AppColors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : const SizedBox(width: 22),
                    ),
                  ],
                ),
              ),

              Expanded(
                child: Obx(
                  () => _projectListController.isLoading.value
                      ? const Center(
                          child: CircularProgressIndicator(
                            color: AppColors.white,
                          ),
                        )
                      : SingleChildScrollView(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            children: [
                              for (
                                int sectionIndex = 0;
                                sectionIndex < _projectSections.length;
                                sectionIndex++
                              )
                                _buildProjectSection(sectionIndex),

                              const SizedBox(height: 10),

                              // Add project button
                              TextButton.icon(
                                onPressed: () {
                                  setState(() {
                                    _projectSections.add(ProjectSection());
                                  });
                                },
                                style: TextButton.styleFrom(
                                  foregroundColor: AppColors.white,
                                ),
                                icon: const Icon(
                                  Icons.add,
                                  color: AppColors.white,
                                ),
                                label: const Text(
                                  "Add Another Project",
                                  style: TextStyle(fontWeight: FontWeight.w600),
                                ),
                              ),

                              const SizedBox(height: 20),

                              // Submit button
                              _buildGradientButton(
                                label: "Submit All Tasks",
                                icon: Icons.send,
                                onPressed: submitTasks,
                              ),
                            ],
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProjectSection(int sectionIndex) {
    final section = _projectSections[sectionIndex];

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.07),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with remove button
          Row(
            children: [
              Text(
                "Project ${sectionIndex + 1}",
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF2E8B7F),
                ),
              ),
              const Spacer(),
              if (_projectSections.length > 1)
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.redAccent),
                  onPressed: () {
                    setState(() {
                      _projectSections.removeAt(sectionIndex);
                    });
                  },
                ),
            ],
          ),

          const SizedBox(height: 16),

          // Project dropdown
          DropdownButtonFormField<int>(
            value: section.selectedProject,
            decoration: InputDecoration(
              labelText: 'Select Project',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              filled: true,
              fillColor: Colors.grey[50],
            ),
            items: _projectListController.projectname
                .asMap()
                .entries
                .map(
                  (entry) => DropdownMenuItem<int>(
                    value: _projectListController.projectid[entry.key],
                    child: Text(_projectListController.projectname[entry.key]),
                  ),
                )
                .toList(),
            onChanged: (value) {
              setState(() {
                section.selectedProject = value;
              });
            },
          ),

          const SizedBox(height: 16),

          // Task entries
          for (
            int taskIndex = 0;
            taskIndex < section.controllers.length;
            taskIndex++
          )
            _buildTaskEntry(section, taskIndex),

          // Add task button
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () {
                setState(() {
                  section.controllers.add(TextEditingController());
                  section.timeControllers.add(TextEditingController());
                  section.statusList.add("pending");
                });
              },
              icon: const Icon(Icons.add, size: 18, color: Color(0xFF2E8B7F)),
              label: const Text(
                "Add Task",
                style: TextStyle(
                  color: Color(0xFF2E8B7F),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTaskEntry(ProjectSection section, int taskIndex) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: TextFormField(
                  controller: section.controllers[taskIndex],
                  decoration: InputDecoration(
                    labelText: "Task description",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    filled: true,
                    fillColor: Colors.grey[50],
                    suffixIcon: section.controllers.length > 1
                        ? IconButton(
                            icon: const Icon(
                              Icons.delete,
                              size: 20,
                              color: Colors.redAccent,
                            ),
                            onPressed: () {
                              setState(() {
                                section.controllers.removeAt(taskIndex);
                                section.timeControllers.removeAt(taskIndex);
                              });
                            },
                          )
                        : null,
                  ),
                  maxLines: 1,
                ),
              ),

              // Time spent text field instead of picker
            ],
          ),
          SizedBox(height: 10),
          Row(
            children: [
              SizedBox(
                width: 150,
                child: TextFormField(
                  controller: section.timeControllers[taskIndex],
                  keyboardType: TextInputType.text,
                  decoration: InputDecoration(
                    labelText: "Time spent",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    filled: true,
                    fillColor: Colors.grey[50],
                  ),
                ),
              ),
              SizedBox(width: 5),
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: section.statusList[taskIndex],
                  style: TextStyle(
                    fontWeight: FontWeight.w400,
                    color: const Color.fromARGB(249, 0, 0, 0),
                  ),
                  items: const [
                    DropdownMenuItem(value: "pending", child: Text("Pending")),
                    DropdownMenuItem(
                      value: "completed",
                      child: Text("Completed"),
                    ),
                    DropdownMenuItem(
                      value: "in-progress",
                      child: Text("In Progress"),
                    ),
                  ],
                  onChanged: (val) {
                    setState(() {
                      section.statusList[taskIndex] = val!;
                    });
                  },
                  decoration: InputDecoration(
                    labelText: "Status",

                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    filled: true,
                    fillColor: Colors.grey[50],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void submitTasks() async {
    List<SubmitDailyTaskModel> tasks = [];

    for (final section in _projectSections) {
      for (final s in section.statusList) {
        print(s.runtimeType);
      }
      final projectId = section.selectedProject;

      if (projectId == null) {
        Get.snackbar(
          'Error',
          'Please select a project for all sections',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: AppColors.white,
        );
        return;
      }

      if (section.controllers.length != section.timeControllers.length) {
        Get.snackbar(
          'Error',
          'Tasks and time entries are mismatched, please recheck.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: AppColors.white,
        );
        return;
      }

      for (final c in section.controllers) {
        if (c.text.isEmpty) {
          Get.snackbar(
            'Error',
            'Please enter task description for all tasks',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.red,
            colorText: AppColors.white,
          );
          return;
        }
      }

      for (final t in section.timeControllers) {
        if (t.text.isEmpty) {
          Get.snackbar(
            'Error',
            'Please enter time spent for all tasks',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.red,
            colorText: AppColors.white,
          );
          return;
        }
      }

      final updates = section.controllers.map((c) => c.text).toList();
      final times = section.timeControllers.map((t) => t.text).toList();
      final status = section.statusList.map((s) => s.toString()).toList();

      tasks.add(
        SubmitDailyTaskModel(
          project: projectId,
          tasks_project: updates,
          time_taken: times,
          status: status,
        ),
      );
    }

    await _submitDailyTasksController.dailyTask(tasks);

    Get.snackbar(
      'Success',
      'Daily task submitted successfully',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.green,
      colorText: AppColors.white,
    );
  }

  Widget _buildGradientButton({
    required String label,
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    return Container(
      width: double.infinity,
      height: 54,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF2E8B7F), Color(0xFF1F5F5B)],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2E8B7F).withValues(alpha: 0.25),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ElevatedButton.icon(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        icon: Icon(icon, color: AppColors.white),
        label: Text(
          label,
          style: const TextStyle(
            fontSize: 16,
            color: AppColors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class ProjectSection {
  int? selectedProject;
  List<TextEditingController> controllers = [TextEditingController()];
  List<TextEditingController> timeControllers = [TextEditingController()];
  List<String> statusList = ['pending'];

  ProjectSection({this.selectedProject});
}
