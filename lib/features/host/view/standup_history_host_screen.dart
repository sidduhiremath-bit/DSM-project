import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:message_notifier/config/app_colors.dart';
import 'package:message_notifier/features/host/controller/standup_history_controller.dart';

class StandupHistoryHostScreen extends StatefulWidget {
  const StandupHistoryHostScreen({super.key});

  @override
  State<StandupHistoryHostScreen> createState() =>
      _StandupHistoryHostScreenState();
}

class _StandupHistoryHostScreenState extends State<StandupHistoryHostScreen> {
  final StandupHistoryHostController _controller = Get.put(
    StandupHistoryHostController(),
  );

  @override
  void initState() {
    super.initState();
    _controller.standuphistory();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text(
          'Standup History',
          style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.white),
        ),
        centerTitle: true,
        flexibleSpace: const _GradientAppBar(),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: AppColors.white),
            onPressed: () => _controller.standuphistory(),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const _SummaryCard(),
            const SizedBox(height: 20),
            Expanded(
              child: Obx(() {
                if (_controller.isLoading.value) {
                  return const Center(
                    child: CircularProgressIndicator(color: Color(0xFF2E8B7F)),
                  );
                }

                if (_controller.history.isEmpty) {
                  return const _EmptyHistoryWidget();
                }

                final sortedHistory = [..._controller.history]
                  ..sort(
                    (a, b) => DateTime.parse(
                      b.taskDate,
                    ).compareTo(DateTime.parse(a.taskDate)),
                  );

                return ListView.builder(
                  itemCount: sortedHistory.length,
                  itemBuilder: (context, index) {
                    final data = sortedHistory[index];
                    return _StandupItemCard(data: data);
                  },
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}

class _GradientAppBar extends StatelessWidget {
  const _GradientAppBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF2E8B7F), Color(0xFF1F5F5B)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({super.key});

  @override
  Widget build(BuildContext context) {
    final _controller = Get.find<StandupHistoryHostController>();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF2E8B7F).withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.history,
              color: Color(0xFF2E8B7F),
              size: 26,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Your Reports',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1F2937),
                  ),
                ),
                const SizedBox(height: 4),
                Obx(
                  () => Text(
                    '${_controller.history.length} total reports',
                    style: const TextStyle(
                      fontSize: 14,
                      color: Color(0xFF6B7280),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyHistoryWidget extends StatelessWidget {
  const _EmptyHistoryWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.history_outlined, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            'No History Found',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Your standup reports will appear here',
            style: TextStyle(fontSize: 14, color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }
}

class _StandupItemCard extends StatelessWidget {
  final dynamic data;
  const _StandupItemCard({required this.data, super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            " ${data.projectname}",
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1F2937),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(
                Icons.work_outline,
                size: 16,
                color: Color(0xFF2E8B7F),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Project: ${data.discription}',
                  style: TextStyle(fontSize: 14, color: Colors.grey[700]),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(
                Icons.calendar_today,
                size: 16,
                color: Color(0xFF1F5F5B),
              ),
              const SizedBox(width: 8),
              Text(
                'Date: ${data.taskDate}',
                style: TextStyle(fontSize: 14, color: Colors.grey[700]),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
