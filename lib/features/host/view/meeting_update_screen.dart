import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:message_notifier/config/app_colors.dart';
import 'package:message_notifier/features/host/controller/meeting_update_host_controller.dart';
import 'package:message_notifier/features/host/view/create_project_screen.dart';
import 'package:message_notifier/features/host/view/schedule_meeting_screen.dart';
import 'package:url_launcher/url_launcher.dart';

class MeetingUpdateScreen extends StatefulWidget {
  const MeetingUpdateScreen({super.key});

  @override
  State<MeetingUpdateScreen> createState() => _MeetingUpdateScreenState();
}

class _MeetingUpdateScreenState extends State<MeetingUpdateScreen> {
  final MeetingUpdateHostController _meetingUpdateController = Get.put(
    MeetingUpdateHostController(),
  );
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => CreateProjectScreen()),
              );
            },
            icon: Icon(Icons.add),
          ),
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ScheduleMeetingScreen(),
                ),
              );
            },
            icon: Icon(Icons.schedule),
          ),
          SizedBox(width: 20),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async => await _meetingUpdateController.meetingupdates(),
        child: Obx(
          () => SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "📌Daily Standup Meeting Updates",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _meetingUpdateController.meetings.length,
                  itemBuilder: (context, index) {
                    final meeting = _meetingUpdateController.meetings[index];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [AppColors.rich_teal, AppColors.dark_teal, AppColors.darkest_teal],
                          stops:  [0.0, 0.6, 1.0]
                        ),
                        borderRadius: BorderRadius.circular(15),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 6,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(16),
                        title: Text(
                          meeting.about,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppColors.white,
                          ),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                const Icon(
                                  Icons.access_time,
                                  size: 16,
                                  color: AppColors.white,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  meeting.meeting_time,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: AppColors.white,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                const Icon(
                                  Icons.calendar_today,
                                  size: 16,
                                  color: AppColors.white,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  meeting.meeting_date,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: AppColors.white,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                const Icon(
                                  Icons.group,
                                  size: 16,
                                  color: AppColors.white,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  "${meeting.participants.length} participants",
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: AppColors.white,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                IconButton(
                                  onPressed: () async {
                                    if (meeting.link != null &&
                                        meeting.link!.isNotEmpty) {
                                      final Uri url = Uri.parse(meeting.link!);
                                      if (await canLaunchUrl(url)) {
                                        await launchUrl(
                                          url,
                                          mode: LaunchMode.externalApplication,
                                        );
                                      } else {
                                        print("Could not launch $url");
                                      }
                                    } else {
                                      print("Meeting link is empty");
                                    }
                                  },
                                  // tooltip: "meeting link",
                                  icon: const Icon(
                                    Icons.link,
                                    size: 25,
                                    color: AppColors.white,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        trailing: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.white.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            meeting.host,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppColors.white,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),

                SizedBox(height: 24),
                Text(
                  "📌 Meeting Updates",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
