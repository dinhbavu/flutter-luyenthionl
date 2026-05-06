import 'package:flutter/material.dart';
import '../../constants/app_theme.dart';
import '../../models/exam_model.dart';
import 'quiz_screen.dart';

class ExamInfoScreen extends StatelessWidget {
  final ExamModel exam;

  const ExamInfoScreen({super.key, required this.exam});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.nen,
      appBar: AppBar(
        title: const Text('Thông tin đề thi'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 800),
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header Card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(32),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.xanhDam, AppColors.xanhChinh],
                      begin: Alignment.topLeft, end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(color: AppColors.xanhChinh.withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 10))
                    ],
                  ),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    if (exam.monHoc != null)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), borderRadius: BorderRadius.circular(8)),
                        child: Text(exam.monHoc!, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700)),
                      ),
                    const SizedBox(height: 16),
                    Text(exam.tieuDe, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: Colors.white, height: 1.2)),
                    const SizedBox(height: 12),
                    Text('Vui lòng kiểm tra kỹ các thông tin dưới đây trước khi bắt đầu bài thi.',
                      style: TextStyle(fontSize: 14, color: Colors.white.withOpacity(0.8), height: 1.5)),
                  ]),
                ),

                const SizedBox(height: 32),
                const Text('Chi tiết bài thi', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.chu)),
                const SizedBox(height: 16),

                // Info Grid
                GridView(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: MediaQuery.of(context).size.width < 500 ? 1 : 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    mainAxisExtent: 100,
                  ),

                  children: [
                    _buildInfoCard(Icons.help_rounded, 'Số câu hỏi', '${exam.soCauHoi} câu', AppColors.xanhChinh),
                    _buildInfoCard(Icons.timer_rounded, 'Thời gian', '${exam.thoiGian} phút', AppColors.cam),
                    _buildInfoCard(Icons.star_rounded, 'Điểm đạt', '${exam.diemDat}/100', AppColors.xanhLa),
                    _buildInfoCard(Icons.history_rounded, 'Lượt thi', exam.soLanThi == 0 ? 'Vô hạn' : '${exam.soLanThi} lần', AppColors.tim),
                  ],
                ),
                
                const SizedBox(height: 40),
                
                // Instructions
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.camNhat,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.cam.withOpacity(0.2)),
                  ),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Icon(Icons.info_outline_rounded, color: AppColors.cam, size: 24),
                    const SizedBox(width: 14),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const Text('Lưu ý quan trọng', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.cam)),
                      const SizedBox(height: 4),
                      Text('Sau khi bắt đầu, thời gian sẽ được tính ngược. Vui lòng đảm bảo kết nối internet ổn định trong suốt quá trình làm bài.',
                        style: TextStyle(fontSize: 13, color: AppColors.cam.withOpacity(0.8), height: 1.5)),
                    ])),
                  ]),
                ),

                const SizedBox(height: 48),

                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      elevation: 8,
                      shadowColor: AppColors.xanhChinh.withOpacity(0.5),
                    ),
                    onPressed: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (_) => QuizScreen(exam: exam)),
                      );
                    },
                    child: const Text('BẮT ĐẦU LÀM BÀI NGAY', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, letterSpacing: 1)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoCard(IconData icon, String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.nenTrang,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.vien.withOpacity(0.5)),
      ),
      child: Row(children: [
        Container(
          width: 44, height: 44,
          decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
          child: Icon(icon, color: color, size: 22),
        ),
        const SizedBox(width: 12),
        Expanded(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(label, style: const TextStyle(fontSize: 12, color: AppColors.chuPhu, fontWeight: FontWeight.w600)),
            const SizedBox(height: 2),
            Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.chu, height: 1.1)),
          ],
        )),
      ]),
    );
  }
}
