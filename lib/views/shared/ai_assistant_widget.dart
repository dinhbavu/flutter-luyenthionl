import 'package:flutter/material.dart';
import '../../constants/app_theme.dart';
import '../../controllers/ai_controller.dart';
import '../../services/auth_service.dart';
import '../../services/subject_service.dart';
import '../../models/subject_model.dart';
import '../../models/chapter_model.dart';

class AiAssistantWidget extends StatefulWidget {
  const AiAssistantWidget({super.key});

  @override
  State<AiAssistantWidget> createState() => _AiAssistantWidgetState();
}

class _AiAssistantWidgetState extends State<AiAssistantWidget> {
  bool _isOpen = false;
  final _ctrl = AiController();
  final _msgController = TextEditingController();
  final _scrollController = ScrollController();

  List<SubjectModel> _subjects = [];
  SubjectModel? _selectedSubject;
  List<ChapterModel> _chapters = [];
  ChapterModel? _selectedChapter;

  @override
  void initState() {
    super.initState();
    _loadSubjects();
    _msgController.addListener(() => setState(() {}));
  }

  Future<void> _loadSubjects() async {
    try {
      final list = await SubjectService.fetchSubjects();
      setState(() {
        _subjects = list;
        // Nếu môn học đang chọn không còn trong danh sách mới (bị xóa), reset về null
        if (_selectedSubject != null && !list.contains(_selectedSubject)) {
          _selectedSubject = null;
          _chapters = [];
          _selectedChapter = null;
        }
      });
    } catch (e) {
      debugPrint('Lỗi tải môn học cho AI: $e');
    }
  }

  Future<void> _loadChapters(int subjectId) async {
    try {
      final list = await SubjectService.fetchChapters(subjectId);
      setState(() {
        _chapters = list;
        _selectedChapter = list.isNotEmpty ? list.first : null;
      });
    } catch (e) {
      debugPrint('Lỗi tải chương cho AI: $e');
    }
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Nút bấm nổi
        Positioned(
          bottom: 20,
          right: 20,
          child: FloatingActionButton(
            onPressed: () {
              setState(() => _isOpen = !_isOpen);
              if (_isOpen) {
                _loadSubjects(); // Tự động làm mới danh sách môn học khi mở
              }
            },
            backgroundColor: AppColors.tim,
            child: Icon(_isOpen ? Icons.close : Icons.smart_toy, color: Colors.white),
          ),
        ),

        // Cửa sổ Chat
        if (_isOpen)
          Positioned(
            bottom: 90,
            right: 20,
            child: Container(
              width: MediaQuery.of(context).size.width * 0.9,
              constraints: const BoxConstraints(maxWidth: 380),
              height: MediaQuery.of(context).size.height * 0.65,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.15), blurRadius: 20, offset: const Offset(0, 5)),
                ],
              ),
              child: Column(
                children: [
                  // Header
                  _buildHeader(),
                  
                  // Message List
                  Expanded(child: _buildChatList()),
                  
                  // Input
                  _buildInput(),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        gradient: LinearGradient(colors: [AppColors.tim, Color(0xFF9333EA)]),
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          Row(children: [
            const CircleAvatar(backgroundColor: Colors.white24, child: Icon(Icons.smart_toy, color: Colors.white, size: 20)),
            const SizedBox(width: 12),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Trợ lý AI', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                Text('Soạn đề thi thông minh', style: TextStyle(color: Colors.white70, fontSize: 11)),
              ],
            ),
            const Spacer(),
            IconButton(
              icon: const Icon(Icons.close, color: Colors.white70, size: 20),
              onPressed: () => setState(() => _isOpen = false),
            ),
          ]),
          const SizedBox(height: 10),
          // Dropdown chọn môn & chương
          Row(children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(color: Colors.white12, borderRadius: BorderRadius.circular(8)),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<SubjectModel>(
                    value: _selectedSubject,
                    hint: const Text('Chọn môn...', style: TextStyle(color: Colors.white70, fontSize: 12)),
                    dropdownColor: AppColors.tim,
                    icon: const Icon(Icons.arrow_drop_down, color: Colors.white70),
                    items: _subjects.map((s) => DropdownMenuItem(
                      value: s,
                      child: Text(s.ten, style: const TextStyle(color: Colors.white, fontSize: 12)),
                    )).toList(),
                    onChanged: (val) {
                      setState(() => _selectedSubject = val);
                      if (val != null) _loadChapters(val.id);
                    },
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(color: Colors.white12, borderRadius: BorderRadius.circular(8)),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<ChapterModel>(
                    value: _selectedChapter,
                    hint: const Text('Chọn chương...', style: TextStyle(color: Colors.white70, fontSize: 12)),
                    dropdownColor: AppColors.tim,
                    icon: const Icon(Icons.arrow_drop_down, color: Colors.white70),
                    items: _chapters.map((c) => DropdownMenuItem(
                      value: c,
                      child: Text(c.tieuDe, style: const TextStyle(color: Colors.white, fontSize: 12), overflow: TextOverflow.ellipsis),
                    )).toList(),
                    onChanged: (val) => setState(() => _selectedChapter = val),
                  ),
                ),
              ),
            ),
          ]),
        ],
      ),
    );
  }

  Widget _buildChatList() {
    return ListenableBuilder(
      listenable: _ctrl,
      builder: (context, _) {
        if (_ctrl.messages.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.chat_bubble_outline, color: AppColors.vien, size: 50),
                const SizedBox(height: 10),
                const Text('Hãy thử: "Tạo 5 câu về đại số"', style: TextStyle(color: AppColors.chuPhu, fontSize: 13)),
              ],
            ),
          );
        }

        return ListView.builder(
          controller: _scrollController,
          padding: const EdgeInsets.all(16),
          itemCount: _ctrl.messages.length,
          itemBuilder: (context, index) {
            final msg = _ctrl.messages[index];
            return Column(
              crossAxisAlignment: msg.isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
              children: [
                _buildMessageBubble(msg),
                if (msg.questions != null) ...[
                  const SizedBox(height: 10),
                  ...msg.questions!.map((q) => _buildQuestionCard(Map<String, dynamic>.from(q))),
                ],
                const SizedBox(height: 12),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildMessageBubble(AiMessage msg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: msg.isUser ? AppColors.tim : AppColors.vien2,
        borderRadius: BorderRadius.only(
          topLeft: const Radius.circular(12),
          topRight: const Radius.circular(12),
          bottomLeft: Radius.circular(msg.isUser ? 12 : 0),
          bottomRight: Radius.circular(msg.isUser ? 0 : 12),
        ),
      ),
      child: Text(
        msg.text,
        style: TextStyle(color: msg.isUser ? Colors.white : AppColors.chu, fontSize: 13.5),
      ),
    );
  }

  Widget _buildQuestionCard(Map<String, dynamic> qData) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.timNhat,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.tim.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(qData['noi_dung'] ?? '', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
          const SizedBox(height: 8),
          ...(qData['answers'] as List).map((a) => Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Row(children: [
              Icon(a['la_dung'] == 1 ? Icons.check_circle : Icons.circle_outlined, 
                   color: a['la_dung'] == 1 ? AppColors.xanhLa : AppColors.chuNhat, size: 14),
              const SizedBox(width: 8),
              Expanded(child: Text(a['noi_dung'] ?? '', style: const TextStyle(fontSize: 12))),
            ]),
          )),
          const Divider(),
          Row(children: [
            Text('Độ khó: ${qData['do_kho'] == 1 ? "Dễ" : qData['do_kho'] == 2 ? "Trung bình" : "Khó"}', 
                 style: const TextStyle(fontSize: 11, color: AppColors.chuPhu)),
            const Spacer(),
            TextButton.icon(
              onPressed: () => _saveQuestion(qData),
              icon: const Icon(Icons.save, size: 16),
              label: const Text('Lưu vào kho', style: TextStyle(fontSize: 12)),
              style: TextButton.styleFrom(visualDensity: VisualDensity.compact),
            ),
          ]),
        ],
      ),
    );
  }

  Widget _buildInput() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppColors.vien)),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _msgController,
              decoration: InputDecoration(
                hintText: 'Nhập yêu cầu tạo đề...',
                fillColor: AppColors.vien2,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(25), borderSide: BorderSide.none),
              ),
              style: const TextStyle(fontSize: 13.5),
              onSubmitted: (_) => _handleSend(),
            ),
          ),
          const SizedBox(width: 8),
          ListenableBuilder(
            listenable: _ctrl,
            builder: (context, _) => IconButton(
              onPressed: _ctrl.loading ? null : _handleSend,
              icon: _ctrl.loading 
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.send, color: AppColors.tim),
            ),
          ),
        ],
      ),
    );
  }

  void _handleSend() async {
    if (_msgController.text.isEmpty) return;
    if (_selectedSubject == null) {
      _ctrl.addMessage("Vui lòng chọn môn học trước khi bắt đầu!", false);
      return;
    }
    
    final prompt = _msgController.text;
    _msgController.clear();
    await _ctrl.sendMessage(prompt, _selectedSubject!.ten);
    _scrollToBottom();

    // TỰ ĐỘNG LƯU: Sau khi AI trả về kết quả, lấy tin nhắn cuối cùng để lưu hàng loạt
    final lastMsg = _ctrl.messages.last;
    if (lastMsg.questions != null && lastMsg.questions!.isNotEmpty) {
      final teacher = AuthService.currentUser;
      if (teacher != null && _selectedChapter != null) {
        final count = await _ctrl.saveMultipleQuestions(
          teacherId: teacher.id,
          chuongId: _selectedChapter!.id,
          questions: lastMsg.questions!,
        );
        if (mounted && count > 0) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Đã tự động lưu thành công $count câu hỏi mới!'),
              backgroundColor: AppColors.xanhLa,
              duration: const Duration(seconds: 2),
            ),
          );
        }
      }
    }
  }

  void _saveQuestion(Map<String, dynamic> qData) async {
    final teacher = AuthService.currentUser;
    if (teacher == null) return;
    if (_selectedChapter == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Vui lòng chọn chương để lưu câu hỏi!')));
      return;
    }

    final success = await _ctrl.saveQuestionToDb(
      teacherId: teacher.id,
      chuongId: _selectedChapter!.id,
      qData: qData,
    );

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Đã lưu câu hỏi thành công!'), backgroundColor: AppColors.xanhLa));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Lưu thất bại. Vui lòng thử lại!'), backgroundColor: AppColors.doMau));
    }
  }
}
