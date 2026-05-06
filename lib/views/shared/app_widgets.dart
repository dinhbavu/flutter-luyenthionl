// ============================================================
// LAYER: View – Shared Widgets (GUI)
// FILE:  lib/views/shared/app_widgets.dart
// Các widget dùng chung cho toàn bộ 3 vai trò
// ============================================================

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../constants/app_theme.dart';

// ---------- Stat Card ----------
class StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final Color bgColor;

  const StatCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    required this.bgColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.nenTrang,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.vien.withOpacity(0.5)),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(children: [
        Container(
          width: 48, height: 48,
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(icon, color: color, size: 24),
        ),
        const SizedBox(width: 14),
        Expanded(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(label,
                style: const TextStyle(fontSize: 12, color: AppColors.chuPhu, fontWeight: FontWeight.w600, letterSpacing: 0.3)),
            ),
            const SizedBox(height: 2),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(value,
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: color, height: 1.1)),
            ),
          ],
        )),
      ]),
    );
  }
}

// ---------- Section Header ----------
class SectionHeader extends StatelessWidget {
  final String title;
  final IconData icon;
  final String? actionLabel;
  final VoidCallback? onAction;

  const SectionHeader({super.key, required this.title, required this.icon, this.actionLabel, this.onAction});

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Icon(icon, color: AppColors.xanhChinh, size: 18),
      const SizedBox(width: 8),
      Expanded(child: Text(title, 
        maxLines: 1, overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, color: AppColors.chu))),
      if (actionLabel != null)
        TextButton(
          onPressed: onAction,
          style: TextButton.styleFrom(visualDensity: VisualDensity.compact),
          child: Text(actionLabel!, style: const TextStyle(fontSize: 12, color: AppColors.xanhChinh, fontWeight: FontWeight.w600)),
        ),
    ]);
  }
}

// ---------- Badge ----------
class AppBadge extends StatelessWidget {
  final String label;
  final Color color;
  final Color bgColor;

  const AppBadge({super.key, required this.label, required this.color, required this.bgColor});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(20)),
      child: Text(label, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: color)),
    );
  }
}

// ---------- Avatar ----------
class AvatarWidget extends StatelessWidget {
  final String initials;
  final double size;
  final Color? bgColor;

  const AvatarWidget({super.key, required this.initials, this.size = 36, this.bgColor});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size, height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: bgColor != null ? [bgColor!, bgColor!] : [AppColors.xanhChinh, const Color(0xFF60A5FA)],
          begin: Alignment.topLeft, end: Alignment.bottomRight,
        ),
        shape: BoxShape.circle,
      ),
      child: Center(child: Text(initials,
        style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: size * .36))),
    );
  }
}

// ---------- Exam Card ----------
class ExamCard extends StatelessWidget {
  final String title;
  final int soCau;
  final int thoiGian;
  final String? monHoc;
  final VoidCallback? onTap;
  final String actionLabel;

  const ExamCard({
    super.key,
    required this.title,
    required this.soCau,
    required this.thoiGian,
    this.monHoc,
    this.onTap,
    this.actionLabel = 'Vào thi',
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.nenTrang,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.vien.withOpacity(0.6), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(children: [
              Container(
                width: 48, height: 48,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppColors.xanhChinh.withOpacity(0.1), AppColors.xanhChinh.withOpacity(0.05)],
                    begin: Alignment.topLeft, end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.assignment_outlined, color: AppColors.xanhChinh, size: 24),
              ),
              const SizedBox(width: 16),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.chu, letterSpacing: -0.2)),
                const SizedBox(height: 6),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(children: [
                    _infoTag(Icons.help_outline, '$soCau câu'),
                    const SizedBox(width: 12),
                    _infoTag(Icons.access_time, '$thoiGian phút'),
                    if (monHoc != null && monHoc!.isNotEmpty) ...[
                      const SizedBox(width: 12),
                      _infoTag(Icons.book_outlined, monHoc!),
                    ],
                  ]),
                ),
              ])),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.xanhChinh,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [
                    BoxShadow(color: AppColors.xanhChinh.withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 3))
                  ],
                ),
                child: Text(actionLabel, 
                  style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w700)),
              ),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _infoTag(IconData icon, String label) {
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, size: 14, color: AppColors.chuPhu),
      const SizedBox(width: 4),
      Text(label, style: const TextStyle(fontSize: 12, color: AppColors.chuPhu, fontWeight: FontWeight.w500)),
    ]);
  }
}

// ---------- Classroom Card ----------
class ClassroomCard extends StatelessWidget {
  final String tenLop;
  final String giaoVien;
  final int soHocSinh;
  final int soDeThis;
  final Color accentColor;
  final VoidCallback? onTap;
  final VoidCallback? onLeave;

  const ClassroomCard({
    super.key,
    required this.tenLop,
    required this.giaoVien,
    required this.soHocSinh,
    required this.soDeThis,
    this.accentColor = AppColors.xanhChinh,
    this.onTap,
    this.onLeave,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.nenTrang,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.vien.withOpacity(0.6)),
        boxShadow: [
          BoxShadow(
            color: accentColor.withOpacity(0.06),
            blurRadius: 15,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(12), // Giảm padding một chút để thêm không gian
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Container(
                    width: 40, height: 40, // Giảm kích thước icon một chút
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [accentColor, accentColor.withOpacity(0.7)],
                        begin: Alignment.topLeft, end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.school_rounded, color: Colors.white, size: 20),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(color: AppColors.xanhNhat, borderRadius: BorderRadius.circular(6)),
                    child: Text('Đang học', style: TextStyle(color: accentColor, fontSize: 9, fontWeight: FontWeight.w700)),
                  ),
                  if (onLeave != null) ...[
                    const SizedBox(width: 8),
                    InkWell(
                      onTap: onLeave,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(color: AppColors.doNhat, borderRadius: BorderRadius.circular(6)),
                        child: const Icon(Icons.logout_rounded, color: AppColors.doMau, size: 14),
                      ),
                    ),
                  ],
                ]),
                const SizedBox(height: 12),
                Text(tenLop,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.chu, height: 1.2)),
                const SizedBox(height: 2),
                Text('GV: $giaoVien',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 11, color: AppColors.chuPhu, fontWeight: FontWeight.w500)),
                const Spacer(),
                const Divider(height: 16, color: AppColors.vien2),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(child: _statItem(Icons.people_outline, '$soHocSinh')),
                    Expanded(child: _statItem(Icons.description_outlined, '$soDeThis đề')),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _statItem(IconData icon, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: AppColors.chuNhat),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 11, color: AppColors.chuPhu, fontWeight: FontWeight.w600)),
      ],
    );
  }
}

// ---------- Empty State Widget ----------
class EmptyStateWidget extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final String? buttonLabel;
  final VoidCallback? onButtonPressed;

  const EmptyStateWidget({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    this.buttonLabel,
    this.onButtonPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 24),
        decoration: BoxDecoration(
          color: AppColors.nenTrang,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.vien.withOpacity(0.5)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.xanhNhat,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 48, color: AppColors.xanhChinh.withOpacity(0.6)),
            ),
            const SizedBox(height: 20),
            Text(title, 
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: AppColors.chu)),
            const SizedBox(height: 8),
            Text(subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, color: AppColors.chuPhu, height: 1.5)),
            if (buttonLabel != null) ...[
              const SizedBox(height: 24),
              ElevatedButton.icon(
                icon: const Icon(Icons.add, size: 18),
                label: Text(buttonLabel!),
                onPressed: onButtonPressed,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 0,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ---------- Loading Overlay ----------
class LoadingOverlay extends StatelessWidget {
  const LoadingOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black12,
      child: const Center(child: CircularProgressIndicator(color: AppColors.xanhChinh)),
    );
  }
}

// ---------- History Card ----------
class HistoryCard extends StatelessWidget {
  final String title;
  final double score;
  final DateTime date;
  final bool isPass;
  final VoidCallback? onTap;

  const HistoryCard({
    super.key,
    required this.title,
    required this.score,
    required this.date,
    required this.isPass,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('dd/MM/yyyy HH:mm');
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.nenTrang,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.vien.withOpacity(0.6)),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 4))
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(children: [
              Container(
                width: 48, height: 48,
                decoration: BoxDecoration(
                  color: isPass ? AppColors.xanhLaNhat : AppColors.doNhat,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  isPass ? Icons.check_circle_rounded : Icons.cancel_rounded,
                  color: isPass ? AppColors.xanhLa : AppColors.doMau,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title,
                  maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, color: AppColors.chu)),
                const SizedBox(height: 6),
                Row(children: [
                  const Icon(Icons.calendar_today_rounded, size: 12, color: AppColors.chuNhat),
                  const SizedBox(width: 4),
                  Text(dateFormat.format(date), style: const TextStyle(fontSize: 12, color: AppColors.chuPhu)),
                ]),
              ])),
              const SizedBox(width: 12),
              Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Text(score.toStringAsFixed(1),
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: isPass ? AppColors.xanhLa : AppColors.doMau)),
                Text(isPass ? 'Đạt' : 'Chưa đạt',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: isPass ? AppColors.xanhLa : AppColors.doMau)),
              ]),
            ]),
          ),
        ),
      ),
    );
  }
}
