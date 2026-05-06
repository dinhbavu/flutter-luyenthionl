import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../constants/app_theme.dart';
import '../../controllers/teacher_controller.dart';
import '../../models/classroom_model.dart';
import '../../models/subject_model.dart';
import '../shared/app_widgets.dart';

class TeacherExamFormScreen extends StatefulWidget {
  final TeacherController controller;
  final VoidCallback onBack;
  const TeacherExamFormScreen({super.key, required this.controller, required this.onBack});

  @override
  State<TeacherExamFormScreen> createState() => _TeacherExamFormScreenState();
}

class _TeacherExamFormScreenState extends State<TeacherExamFormScreen> {
  final _formKey = GlobalKey<FormState>();
  
  // Controllers
  final _tieuDeCtrl = TextEditingController();
  final _moTaCtrl = TextEditingController();
  final _soCauCtrl = TextEditingController(text: '20');
  final _thoiGianCtrl = TextEditingController(text: '60');
  final _diemDatCtrl = TextEditingController(text: '50');
  final _soLanThiCtrl = TextEditingController(text: '0');

  // State
  SubjectModel? _selectedSubject;
  String _selectedType = 'Random từ ngân hàng';
  String _initialState = 'Nháp';
  
  final List<int> _selectedClasses = [];
  
  DateTime? _startDate;
  DateTime? _endDate;
  
  bool _shuffleQuest = true;
  bool _shuffleAns = true;
  bool _showResult = true;
  
  double _ratioEasy = 30;
  double _ratioMedium = 40;
  double _ratioHard = 30;

  bool _loading = false;

  @override
  void initState() {
    super.initState();
    widget.controller.loadSubjects();
    widget.controller.loadDashboard();
  }

  @override
  void dispose() {
    _tieuDeCtrl.dispose();
    _moTaCtrl.dispose();
    _soCauCtrl.dispose();
    _thoiGianCtrl.dispose();
    _diemDatCtrl.dispose();
    _soLanThiCtrl.dispose();
    super.dispose();
  }

  Future<void> _save({String? forceStatus}) async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedSubject == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Vui lòng chọn môn học')));
      return;
    }

    setState(() => _loading = true);
    try {
      final int totalQuestions = int.tryParse(_soCauCtrl.text) ?? 20;
      
      // Determine status: priority to forceStatus, then dropdown
      String status = forceStatus ?? (_initialState == 'Nháp' ? 'nhap' : 'dang_mo');

      final data = {
        'tieu_de': _tieuDeCtrl.text.trim(),
        'mo_ta': _moTaCtrl.text.trim(),
        'mon_hoc_id': _selectedSubject!.id,
        'loai': _selectedType.contains('Random') ? 'ngau_nhien' : 'tu_chon',
        'so_cau_hoi': totalQuestions,
        'thoi_gian': int.tryParse(_thoiGianCtrl.text) ?? 60,
        'diem_dat': int.tryParse(_diemDatCtrl.text) ?? 50,
        'so_lan_thi': int.tryParse(_soLanThiCtrl.text) ?? 0,
        'trang_thai': status,
        'mo_luc': _startDate?.toUtc().toIso8601String(),
        'dong_luc': _endDate?.toUtc().toIso8601String(),
        'xao_tron_cau_hoi': _shuffleQuest ? 1 : 0,
        'xao_tron_dap_an': _shuffleAns ? 1 : 0,
        'hien_ket_qua_ngay': _showResult ? 1 : 0,
        'so_cau_de': (totalQuestions * _ratioEasy / 100).round(),
        'so_cau_tb': (totalQuestions * _ratioMedium / 100).round(),
        'so_cau_kho': (totalQuestions * _ratioHard / 100).round(),
        'lop_hoc_ids': _selectedClasses,
        'tao_boi': widget.controller.userId,
      };

      await widget.controller.createExam(data);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(status == 'dang_mo' 
              ? 'Đã tạo và mở đề thi thành công! Học sinh đã có thể thấy đề.' 
              : 'Đã lưu bản nháp đề thi thành công!'),
            backgroundColor: AppColors.xanhLa,
          ),
        );
        widget.onBack();
      }
    } catch (e) {
      debugPrint('Error creating exam: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Lỗi hệ thống: $e. Hãy kiểm tra lại các trường dữ liệu.'), 
            backgroundColor: Colors.red
          )
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Screen Title with Back Button
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: widget.onBack,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  splashRadius: 24,
                ),
                const SizedBox(width: 16),
                const Text('Tạo đề thi mới',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.chu)),
              ],
            ),
            const SizedBox(height: 24),
            // Breadcrumb
            Row(
              children: [
                const Text('Đề thi', style: TextStyle(color: AppColors.chuPhu, fontSize: 13)),
                const Icon(Icons.chevron_right, size: 16, color: AppColors.chuPhu),
                const Text('Tạo mới', style: TextStyle(color: AppColors.xanhChinh, fontSize: 13, fontWeight: FontWeight.w600)),
              ],
            ),
            const SizedBox(height: 20),
            
            OutlinedButton.icon(
              onPressed: widget.onBack,
              icon: const Icon(Icons.arrow_back, size: 16),
              label: const Text('Quay lại'),
              style: OutlinedButton.styleFrom(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                foregroundColor: AppColors.chu,
                backgroundColor: Colors.white,
                side: const BorderSide(color: AppColors.vien),
              ),
            ),
              const SizedBox(height: 24),

              // --- THÔNG TIN CƠ BẢN ---
              _buildCard(
                title: 'Thông tin cơ bản',
                icon: Icons.assignment_outlined,
                children: [
                  _buildLabel('Tên đề thi *'),
                  _buildTextField(_tieuDeCtrl, 'VD: Kiểm tra Toán học Chương 3...'),
                  const SizedBox(height: 20),
                  _buildLabel('Môn học *'),
                  _buildSubjectDropdown(),
                  const SizedBox(height: 20),
                  _buildLabel('Loại đề *'),
                  _buildTypeDropdown(),
                  const SizedBox(height: 20),
                  _buildLabel('Mô tả (không bắt buộc)'),
                  _buildTextArea(_moTaCtrl, 'Mô tả nội dung đề thi...'),
                ],
              ),
              const SizedBox(height: 24),

              // --- THÊM VÀO LỚP HỌC ---
              _buildCard(
                title: 'Thêm vào lớp học',
                icon: Icons.people_outline,
                children: [
                  _buildClassList(),
                  const SizedBox(height: 16),
                  _buildInfoBox('Chọn lớp học để học sinh trong lớp có thể nhìn thấy đề thi này'),
                ],
              ),
              const SizedBox(height: 24),

              // --- CẤU HÌNH THI ---
              _buildCard(
                title: 'Cấu hình thi',
                icon: Icons.settings_outlined,
                children: [
                  _buildLabel('Số câu hỏi *'),
                  _buildTextField(_soCauCtrl, '', isNumber: true),
                  const SizedBox(height: 20),
                  _buildLabel('Thời gian (phút) *'),
                  _buildTextField(_thoiGianCtrl, '', isNumber: true),
                  const SizedBox(height: 20),
                  _buildLabel('Điểm đạt (%)'),
                  _buildTextField(_diemDatCtrl, '', isNumber: true),
                  const SizedBox(height: 20),
                  _buildLabel('Giới hạn số lần thi'),
                  _buildTextField(_soLanThiCtrl, '', isNumber: true),
                  const Text('0 = không giới hạn', style: TextStyle(fontSize: 12, color: AppColors.chuPhu)),
                  const SizedBox(height: 20),
                  _buildLabel('Trạng thái ban đầu'),
                  _buildStateDropdown(),
                ],
              ),
              const SizedBox(height: 24),

              // --- THỜI GIAN MỞ / ĐÓNG ---
              _buildCard(
                title: 'Thời gian mở / đóng',
                icon: Icons.calendar_today_outlined,
                children: [
                  _buildLabel('Mở lúc'),
                  _buildDatePicker(true),
                  const SizedBox(height: 20),
                  _buildLabel('Đóng lúc'),
                  _buildDatePicker(false),
                ],
              ),
              const SizedBox(height: 24),

              // --- CÀI ĐẶT NÂNG CAO ---
              _buildCard(
                title: 'Cài đặt nâng cao',
                icon: Icons.tune_outlined,
                children: [
                  _buildSwitch('Xáo trộn thứ tự câu hỏi', _shuffleQuest, (v) => setState(() => _shuffleQuest = v)),
                  _buildSwitch('Xáo trộn thứ tự đáp án', _shuffleAns, (v) => setState(() => _shuffleAns = v)),
                  _buildSwitch('Hiển thị kết quả ngay sau nộp', _showResult, (v) => setState(() => _showResult = v)),
                ],
              ),
              const SizedBox(height: 24),

              // --- PHÂN BỔ ĐỘ KHÓ ---
              _buildCard(
                title: 'Phân bổ độ khó',
                icon: Icons.bar_chart_outlined,
                children: [
                  _buildSlider('Dễ', _ratioEasy, AppColors.xanhLa, (v) => setState(() => _ratioEasy = v)),
                  _buildSlider('Trung bình', _ratioMedium, AppColors.cam, (v) => setState(() => _ratioMedium = v)),
                  _buildSlider('Khó', _ratioHard, Colors.redAccent, (v) => setState(() => _ratioHard = v)),
                  const SizedBox(height: 12),
                  const Text('ⓘ Chỉ áp dụng cho đề random. Để 0 không lọc theo độ khó.', style: TextStyle(fontSize: 12, color: AppColors.chuPhu)),
                ],
              ),
              const SizedBox(height: 32),

              // --- ACTIONS ---
              SizedBox(
                width: double.infinity,
                child: Column(
                  children: [
                    ElevatedButton.icon(
                      onPressed: _loading ? null : () => _save(forceStatus: 'dang_mo'),
                      icon: _loading ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) : const Icon(Icons.check_circle_outline),
                      label: const Text('Tạo & Mở thi ngay'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.xanhChinh,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        minimumSize: const Size(double.infinity, 50),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        textStyle: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: _loading ? null : () => _save(forceStatus: 'nhap'),
                      icon: const Icon(Icons.save_alt_outlined),
                      label: const Text('Lưu nháp'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        minimumSize: const Size(double.infinity, 50),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        side: const BorderSide(color: AppColors.vien),
                        foregroundColor: AppColors.chu,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: widget.onBack,
                      child: const Text('Hủy bỏ', style: TextStyle(color: AppColors.chuPhu)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  // --- WIDGET HELPERS ---

  Widget _buildCard({required String title, required IconData icon, required List<Widget> children}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.nenTrang,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.vien),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppColors.xanhChinh, size: 20),
              const SizedBox(width: 10),
              Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.chu)),
            ],
          ),
          const Divider(height: 32, color: AppColors.vien),
          ...children,
        ],
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(text, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.chu)),
    );
  }

  Widget _buildTextField(TextEditingController ctrl, String hint, {bool isNumber = false}) {
    return TextFormField(
      controller: ctrl,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      decoration: InputDecoration(
        hintText: hint,
        contentPadding: const EdgeInsets.all(16),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.vien)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.vien)),
      ),
      validator: (v) => (v == null || v.isEmpty) ? 'Trường này là bắt buộc' : null,
    );
  }

  Widget _buildTextArea(TextEditingController ctrl, String hint) {
    return TextFormField(
      controller: ctrl,
      maxLines: 4,
      decoration: InputDecoration(
        hintText: hint,
        contentPadding: const EdgeInsets.all(16),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.vien)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.vien)),
      ),
    );
  }

  Widget _buildSubjectDropdown() {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final subs = widget.controller.subjectList;
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.vien),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<SubjectModel>(
              isExpanded: true,
              value: _selectedSubject,
              hint: const Text('Chọn môn học...', style: TextStyle(fontSize: 14)),
              items: subs.map((s) => DropdownMenuItem(value: s, child: Text(s.ten, style: const TextStyle(fontSize: 14)))).toList(),
              onChanged: (v) => setState(() => _selectedSubject = v),
            ),
          ),
        );
      },
    );
  }

  Widget _buildTypeDropdown() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.vien),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          isExpanded: true,
          value: _selectedType,
          items: ['Random từ ngân hàng', 'Tự chọn câu hỏi']
              .map((e) => DropdownMenuItem(value: e, child: Row(children: [const Icon(Icons.shuffle, size: 18, color: AppColors.xanhChinh), const SizedBox(width: 10), Text(e, style: const TextStyle(fontSize: 14))]))).toList(),
          onChanged: (v) => setState(() => _selectedType = v!),
        ),
      ),
    );
  }

  Widget _buildStateDropdown() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.vien),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          isExpanded: true,
          value: _initialState,
          items: ['Nháp', 'Mở ngay']
              .map((e) => DropdownMenuItem(value: e, child: Text(e, style: const TextStyle(fontSize: 14)))).toList(),
          onChanged: (v) => setState(() => _initialState = v!),
        ),
      ),
    );
  }

  Widget _buildClassList() {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final classes = widget.controller.lopHocList;
        if (classes.isEmpty) return const Text('Không có lớp học nào', style: TextStyle(color: AppColors.chuPhu));
        
        return Column(
          children: classes.map((c) => Container(
            margin: const EdgeInsets.only(bottom: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.vien),
            ),
            child: CheckboxListTile(
              title: Text(c.tenLop, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
              subtitle: Text('Mã: ${c.maLop} - ${c.soHocSinh} học sinh', style: const TextStyle(fontSize: 12)),
              value: _selectedClasses.contains(c.id),
              onChanged: (v) {
                setState(() {
                  if (v == true) _selectedClasses.add(c.id);
                  else _selectedClasses.remove(c.id);
                });
              },
              controlAffinity: ListTileControlAffinity.leading,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              activeColor: AppColors.xanhChinh,
            ),
          )).toList(),
        );
      },
    );
  }

  Widget _buildDatePicker(bool isStart) {
    final date = isStart ? _startDate : _endDate;
    final formatter = DateFormat('dd/MM/yyyy HH:mm');
    return InkWell(
      onTap: () async {
        final d = await showDatePicker(context: context, initialDate: DateTime.now(), firstDate: DateTime.now(), lastDate: DateTime(2100));
        if (d != null) {
          final t = await showTimePicker(context: context, initialTime: TimeOfDay.now());
          if (t != null) {
            setState(() {
              final dt = DateTime(d.year, d.month, d.day, t.hour, t.minute);
              if (isStart) _startDate = dt; else _endDate = dt;
            });
          }
        }
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.vien),
        ),
        child: Row(
          children: [
            Text(date == null ? 'dd/mm/yyyy --:-- --' : formatter.format(date), 
              style: TextStyle(fontSize: 14, color: date == null ? AppColors.chuPhu : AppColors.chu)),
            const Spacer(),
            const Icon(Icons.calendar_month_outlined, size: 20, color: AppColors.chuNhat),
          ],
        ),
      ),
    );
  }

  Widget _buildSwitch(String label, bool value, Function(bool) onChanged) {
    return Row(
      children: [
        Expanded(child: Text(label, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500))),
        Switch(value: value, onChanged: onChanged, activeColor: AppColors.xanhChinh),
      ],
    );
  }

  Widget _buildSlider(String label, double value, Color color, Function(double) onChanged) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.chuPhu)),
            Text(value.toInt().toString(), style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: color)),
          ],
        ),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            trackHeight: 6,
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
          ),
          child: Slider(
            value: value,
            min: 0, max: 100,
            activeColor: color,
            inactiveColor: color.withOpacity(0.1),
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }

  Widget _buildInfoBox(String text) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.xanhNhat.withOpacity(0.3),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.lightbulb_outline, size: 18, color: AppColors.xanhChinh),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 12, color: AppColors.chuPhu, height: 1.4))),
        ],
      ),
    );
  }
}
