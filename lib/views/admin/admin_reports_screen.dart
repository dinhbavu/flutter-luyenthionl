// ============================================================
// LAYER: View – GUI (Admin – Báo cáo)
// FILE:  lib/views/admin/admin_reports_screen.dart
// ============================================================

import 'package:flutter/material.dart';
import '../../constants/app_theme.dart';
import '../../controllers/admin_controller.dart';
import '../shared/app_widgets.dart';

class AdminReportsScreen extends StatefulWidget {
  const AdminReportsScreen({super.key});
  @override
  State<AdminReportsScreen> createState() => _AdminReportsScreenState();
}

class _AdminReportsScreenState extends State<AdminReportsScreen> {
  final _ctrl = AdminController();

  @override
  void initState() {
    super.initState();
    _ctrl.loadReports();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _ctrl,
      builder: (context, _) {
        if (_ctrl.loading) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(100),
              child: CircularProgressIndicator(color: AppColors.xanhChinh),
            ),
          );
        }

        final stats = _ctrl.reportStats;
        final reportItems = [
          {
            'label': 'Tổng lượt thi hôm nay',
            'value': '${stats['today']}',
            'icon': Icons.today_outlined,
            'color': AppColors.xanhChinh
          },
          {
            'label': 'Lượt thi tuần này',
            'value': '${stats['week']}',
            'icon': Icons.calendar_view_week,
            'color': AppColors.tim
          },
          {
            'label': 'Tỷ lệ đạt trung bình',
            'value': '${stats['pass_rate']}%',
            'icon': Icons.check_circle_outline,
            'color': AppColors.xanhLa
          },
          {
            'label': 'Điểm TB toàn hệ thống',
            'value': (stats['avg_score'] as double).toStringAsFixed(1),
            'icon': Icons.star_outline,
            'color': AppColors.cam
          },
        ];

        return SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Báo cáo & Thống kê', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.chu)),
            const SizedBox(height: 4),
            const Text('Tổng quan hoạt động hệ thống', style: TextStyle(fontSize: 13, color: AppColors.chuPhu)),
            const SizedBox(height: 24),

            GridView.count(
              crossAxisCount: MediaQuery.of(context).size.width > 900 ? 4 : 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 14, mainAxisSpacing: 14,
              childAspectRatio: 1.8,
              children: reportItems.map((s) => StatCard(
                label: s['label'] as String,
                value: s['value'] as String,
                icon:  s['icon']  as IconData,
                color: s['color'] as Color,
                bgColor: (s['color'] as Color).withOpacity(.1),
              )).toList(),
            ),
            const SizedBox(height: 24),

            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.nenTrang,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.vien),
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const SectionHeader(title: 'Môn học phổ biến nhất', icon: Icons.trending_up),
                const SizedBox(height: 16),
                if (_ctrl.popularSubjects.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 40),
                    child: Center(child: Text('Chưa có dữ liệu thống kê môn học', style: TextStyle(color: AppColors.chuPhu))),
                  )
                else
                  ..._ctrl.popularSubjects.map((item) {
                    final color = _getSubjectColor(item['name']);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Row(children: [
                          Text(item['name'], style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.chu)),
                          const Spacer(),
                          Text('${item['percent']}%', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: color)),
                        ]),
                        const SizedBox(height: 6),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: LinearProgressIndicator(
                            value: (item['percent'] as int) / 100,
                            backgroundColor: AppColors.vien2,
                            color: color,
                            minHeight: 8,
                          ),
                        ),
                      ]),
                    );
                  }),
              ]),
            ),
          ]),
        );
      },
    );
  }

  Color _getSubjectColor(String name) {
    if (name.contains('Toán')) return AppColors.xanhChinh;
    if (name.contains('Anh')) return AppColors.tim;
    if (name.contains('Lý')) return AppColors.cam;
    if (name.contains('Hoá')) return AppColors.xanhLa;
    return AppColors.chuPhu;
  }
}
