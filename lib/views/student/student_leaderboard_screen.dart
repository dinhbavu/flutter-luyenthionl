// ============================================================
// LAYER: View – GUI (Học sinh – Bảng xếp hạng)
// FILE:  lib/views/student/student_leaderboard_screen.dart
// ============================================================

import 'package:flutter/material.dart';
import '../../constants/app_theme.dart';
import '../../controllers/student_controller.dart';
import '../../services/auth_service.dart';
import '../shared/app_widgets.dart';

class StudentLeaderboardScreen extends StatefulWidget {
  const StudentLeaderboardScreen({super.key});

  @override
  State<StudentLeaderboardScreen> createState() => _StudentLeaderboardScreenState();
}

class _StudentLeaderboardScreenState extends State<StudentLeaderboardScreen> {
  final _ctrl = StudentController();

  static const _rankColors = [Color(0xFFF59E0B), Color(0xFF94A3B8), Color(0xFFB45309)];
  static const _rankEmoji  = ['🥇', '🥈', '🥉'];
  static const _avatarColors = [
    Color(0xFF2563EB), Color(0xFF7C3AED), Color(0xFF059669),
    Color(0xFFF97316), Color(0xFF0891B2), Color(0xFFDC2626), Color(0xFF8B5CF6),
  ];

  @override
  void initState() {
    super.initState();
    _ctrl.loadLeaderboard();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.nen,
      body: ListenableBuilder(
        listenable: _ctrl,
        builder: (context, _) {
          final list = _ctrl.leaderboardList;
          if (_ctrl.loading && list.isEmpty) return const Center(child: CircularProgressIndicator());
          
          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    const Text('🏆', style: TextStyle(fontSize: 18)),
                    const SizedBox(width: 10),
                    const Text('Bảng xếp hạng', 
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF0F172A), letterSpacing: -0.6)),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text('Top học sinh xuất sắc nhất hệ thống', 
                        style: TextStyle(fontSize: 12, color: Color(0xFF64748B), fontWeight: FontWeight.w400)),
                    ),
                  ],
                ),
                const SizedBox(height: 32),
                
                if (list.isEmpty)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 80),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.leaderboard_outlined, size: 48, color: AppColors.chuNhat),
                          SizedBox(height: 16),
                          Text('Chưa có dữ liệu xếp hạng', style: TextStyle(color: AppColors.chuPhu, fontWeight: FontWeight.w500)),
                        ],
                      ),
                    ),
                  )
                else ...[
                  _buildPodium(list),
                  const SizedBox(height: 32),
                  _buildRankList(list),
                ],
              ],
            ),
          );
        }
      ),
    );
  }

  Widget _buildPodium(List<Map<String, dynamic>> list) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        if (list.length > 1) _podiumItem(1, list[1], 60),
        const SizedBox(width: 12),
        if (list.isNotEmpty) _podiumItem(0, list[0], 85),
        const SizedBox(width: 12),
        if (list.length > 2) _podiumItem(2, list[2], 45),
      ],
    );
  }

  Widget _podiumItem(int rank, Map item, double height) {
    final name   = (item['name'] as String?) ?? 'Không Rõ';
    final initials = name.split(' ').map((p) => p.isNotEmpty ? p[0] : '').take(2).join().toUpperCase();
    final diem   = (item['average_score'] as double).toStringAsFixed(1);
    final color  = _rankColors[rank];

    return Column(
      children: [
        AvatarWidget(initials: initials, size: rank == 0 ? 56 : 46, bgColor: _avatarColors[rank]),
        const SizedBox(height: 8),
        Text(name.split(' ').last, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Container(
          width: 70, height: height,
          decoration: BoxDecoration(
            color: color.withOpacity(0.15),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(_rankEmoji[rank], style: const TextStyle(fontSize: 16)),
              Text(diem, style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: color)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRankList(List<Map<String, dynamic>> list) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10)],
      ),
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: list.length,
        separatorBuilder: (_, __) => const Divider(height: 1, indent: 60),
        itemBuilder: (context, i) {
          final item = list[i];
          final name = item['name'] ?? 'Ẩn danh';
          final score = (item['average_score'] as double).toStringAsFixed(1);
          final isMe = item['id'] == AuthService.currentUser?.id;
          
          return ListTile(
            leading: i < 3 
              ? Text(_rankEmoji[i], style: const TextStyle(fontSize: 18))
              : CircleAvatar(radius: 12, backgroundColor: AppColors.nen, child: Text('${i+1}', style: const TextStyle(fontSize: 11))),
            title: Text(name, style: TextStyle(fontSize: 14, fontWeight: isMe ? FontWeight.bold : FontWeight.normal, color: isMe ? AppColors.xanhChinh : AppColors.chu)),
            trailing: Text(score, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
          );
        },
      ),
    );
  }
}
