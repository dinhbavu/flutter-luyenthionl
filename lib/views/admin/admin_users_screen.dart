// ============================================================
// LAYER: View – GUI (Admin – Người dùng)
// FILE:  lib/views/admin/admin_users_screen.dart
// ============================================================

import 'package:flutter/material.dart';
import '../../constants/app_theme.dart';
import '../../controllers/admin_controller.dart';
import '../../utils/snackbar_helper.dart';

class AdminUsersScreen extends StatefulWidget {
  final AdminController controller;
  const AdminUsersScreen({super.key, required this.controller});
  @override
  State<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends State<AdminUsersScreen> {
  // Use the controller passed from the dashboard
  late final AdminController _ctrl;
  String _filterRole = 'all';
  String _filterStatus = 'all';
  String _searchQuery = '';
  final _searchCtrl = TextEditingController();

  bool _showAddForm = false;
  final _addNameCtrl = TextEditingController();
  final _addEmailCtrl = TextEditingController();
  final _addPassCtrl = TextEditingController();
  String _addRole = 'teacher';
  bool _isAdding = false;

  @override
  void initState() { 
    super.initState(); 
    _ctrl = widget.controller;
    _ctrl.loadDashboard(); 
  }

  @override
  void dispose() { 
    _searchCtrl.dispose(); 
    _addNameCtrl.dispose();
    _addEmailCtrl.dispose();
    _addPassCtrl.dispose();
    super.dispose(); 
  }

  @override
  Widget build(BuildContext context) {
    if (_showAddForm) return _buildAddUserForm();

    return ListenableBuilder(
      listenable: _ctrl,
      builder: (_, __) {
        final allUsers = _ctrl.userList;

        // Apply filters
        var filtered = allUsers.where((u) {
          if (_filterRole != 'all' && u.role != _filterRole) return false;
          if (_searchQuery.isNotEmpty) {
            final q = _searchQuery.toLowerCase();
            if (!u.name.toLowerCase().contains(q) && !u.email.toLowerCase().contains(q)) return false;
          }
          return true;
        }).toList();

        return SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

            // ── Header ──
            Text('Quản lý người dùng',
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.chu)),
            const SizedBox(height: 4),
            Text('${allUsers.length} tài khoản',
              style: const TextStyle(fontSize: 13, color: AppColors.chuPhu)),
            const SizedBox(height: 16),

            // ── Add button ──
            ElevatedButton.icon(
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Thêm giáo viên / học sinh'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.xanhChinh,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                elevation: 0,
              ),
              onPressed: () {
                setState(() {
                  _addNameCtrl.clear();
                  _addEmailCtrl.clear();
                  _addPassCtrl.clear();
                  _addRole = 'teacher';
                  _showAddForm = true;
                });
              },
            ),
            const SizedBox(height: 20),

            // ── Filters section ──
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.nenTrang,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.vien.withOpacity(0.6)),
              ),
              child: Column(children: [
                // Row 1: Search + Role dropdown
                Row(children: [
                  Expanded(
                    flex: 3,
                    child: TextField(
                      controller: _searchCtrl,
                      style: const TextStyle(fontSize: 13),
                      decoration: InputDecoration(
                        hintText: 'Tìm tên hoặc email...',
                        hintStyle: const TextStyle(fontSize: 13, color: AppColors.chuNhat),
                        prefixIcon: const Icon(Icons.search, size: 18, color: AppColors.chuNhat),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        filled: true, fillColor: AppColors.nen,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.vien)),
                        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.vien)),
                        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: AppColors.xanhChinh, width: 1.5)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: AppColors.nen,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.vien),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _filterRole,
                          isExpanded: true,
                          icon: const Icon(Icons.keyboard_arrow_down, size: 18, color: AppColors.chuPhu),
                          style: const TextStyle(fontSize: 13, color: AppColors.chu),
                          items: const [
                            DropdownMenuItem(value: 'all',     child: Text('Tất cả vai trò')),
                            DropdownMenuItem(value: 'student', child: Text('Học sinh')),
                            DropdownMenuItem(value: 'teacher', child: Text('Giáo viên')),
                            DropdownMenuItem(value: 'admin',   child: Text('Admin')),
                          ],
                          onChanged: (v) { if (v != null) setState(() => _filterRole = v); },
                        ),
                      ),
                    ),
                  ),
                ]),
                const SizedBox(height: 10),
                // Row 2: Status dropdown + Lọc button + Đặt lại
                Row(children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: AppColors.nen,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.vien),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _filterStatus,
                          isExpanded: true,
                          icon: const Icon(Icons.keyboard_arrow_down, size: 18, color: AppColors.chuPhu),
                          style: const TextStyle(fontSize: 13, color: AppColors.chu),
                          items: const [
                            DropdownMenuItem(value: 'all',      child: Text('Trạng thái')),
                            DropdownMenuItem(value: 'active',   child: Text('Hoạt động')),
                            DropdownMenuItem(value: 'inactive', child: Text('Tạm khoá')),
                          ],
                          onChanged: (v) { if (v != null) setState(() => _filterStatus = v); },
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.filter_list, size: 16),
                    label: const Text('Lọc'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.xanhChinh,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      elevation: 0,
                    ),
                    onPressed: () {
                      setState(() {
                        _searchQuery = _searchCtrl.text;
                      });
                    },
                  ),
                  const SizedBox(width: 8),
                  TextButton(
                    onPressed: () {
                      setState(() {
                        _filterRole = 'all';
                        _filterStatus = 'all';
                        _searchQuery = '';
                        _searchCtrl.clear();
                      });
                    },
                    child: const Text('Đặt lại', style: TextStyle(fontSize: 13, color: AppColors.chuPhu, fontWeight: FontWeight.w600)),
                  ),
                ]),
              ]),
            ),
            const SizedBox(height: 20),

            // ── Users table ──
            Container(
              decoration: BoxDecoration(
                color: AppColors.nenTrang,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.vien.withOpacity(0.6)),
                boxShadow: [
                  BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 12, offset: const Offset(0, 4)),
                ],
              ),
              child: Column(children: [
                // Table header
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                  decoration: const BoxDecoration(
                    color: AppColors.vien2,
                    borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
                    border: Border(bottom: BorderSide(color: AppColors.vien)),
                  ),
                  child: const Row(children: [
                    Expanded(flex: 3, child: Text('Tên',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.chuPhu))),
                    Expanded(flex: 3, child: Text('Email',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.chuPhu))),
                    Expanded(flex: 2, child: Text('Vai trò',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.chuPhu))),
                    Expanded(flex: 2, child: Text('Ngày tạo',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.chuPhu))),
                  ]),
                ),

                // Loading
                if (_ctrl.loading)
                  const Padding(
                    padding: EdgeInsets.all(40),
                    child: Center(child: CircularProgressIndicator(color: AppColors.xanhChinh)),
                  )
                // Empty
                else if (filtered.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(32),
                    child: Center(child: Text('Không có người dùng nào', style: TextStyle(color: AppColors.chuNhat))),
                  )
                // Rows
                else
                  ...filtered.asMap().entries.map((entry) {
                    final i    = entry.key;
                    final user = entry.value;
                    return InkWell(
                      onTap: () => _showEditUserDialog(context, user),
                      onLongPress: () => _showDeleteConfirmDialog(context, user.id, user.name),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                        decoration: BoxDecoration(
                          border: i < filtered.length - 1
                              ? const Border(bottom: BorderSide(color: AppColors.vien2))
                              : null,
                        ),
                        child: Row(children: [
                          // Name only
                          Expanded(flex: 3, child: Text(user.name,
                            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: AppColors.chu),
                            maxLines: 1, overflow: TextOverflow.ellipsis,
                          )),
                          // Email
                          Expanded(flex: 3, child: Text(user.email,
                            style: const TextStyle(fontSize: 13, color: AppColors.chuPhu),
                            maxLines: 1, overflow: TextOverflow.ellipsis,
                          )),
                          // Role (Text only)
                          Expanded(flex: 2, child: Text(
                            user.role == 'admin' ? 'Admin' : user.role == 'teacher' ? 'GV' : 'HS',
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.chu),
                          )),
                          // Created At
                          Expanded(flex: 2, child: Text(
                            user.createdAt?.toString().split(' ')[0] ?? '--',
                            style: const TextStyle(fontSize: 12, color: AppColors.chuNhat),
                          )),
                        ]),
                      ),
                    );
                  }),
              ]),
            ),
          ]),
        );
      },
    );
  }

  // ── Avatar with role-based color ──
  Widget _userAvatar(String initials, String role) {
    Color bg;
    switch (role) {
      case 'admin':   bg = AppColors.xanhChinh; break;
      case 'teacher': bg = AppColors.tim;       break;
      default:        bg = AppColors.cam;       break;
    }
    return Container(
      width: 36, height: 36,
      decoration: BoxDecoration(
        color: bg.withOpacity(0.15),
        shape: BoxShape.circle,
      ),
      child: Center(child: Text(initials,
        style: TextStyle(color: bg, fontWeight: FontWeight.w700, fontSize: 14))),
    );
  }



  // ── Add User UI ──
  Widget _buildAddUserForm() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          const Text('Thêm giáo viên / học sinh',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.chu)),
          const SizedBox(height: 4),
          const Text('Người dùng / Thêm mới',
            style: TextStyle(fontSize: 13, color: AppColors.chuPhu)),
          const SizedBox(height: 20),

          // Back button
          OutlinedButton.icon(
            icon: const Icon(Icons.arrow_back, size: 18, color: AppColors.chu),
            label: const Text('Quay lại', style: TextStyle(color: AppColors.chu, fontWeight: FontWeight.w600)),
            style: OutlinedButton.styleFrom(
              backgroundColor: Colors.white,
              side: BorderSide(color: AppColors.vien.withOpacity(0.6)),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () => setState(() => _showAddForm = false),
          ),
          const SizedBox(height: 24),

          // Form Card
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.nenTrang,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.vien.withOpacity(0.6)),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4)),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  const Icon(Icons.person_add_alt_1, size: 20, color: AppColors.xanhChinh),
                  const SizedBox(width: 8),
                  const Text('Thông tin tài khoản', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.chu)),
                ]),
                const SizedBox(height: 24),

                _fieldLabel('Tên', true),
                const SizedBox(height: 8),
                TextField(
                  controller: _addNameCtrl,
                  style: const TextStyle(fontSize: 14),
                  decoration: _inputDecoration('Nhập họ và tên'),
                ),
                const SizedBox(height: 16),

                _fieldLabel('Email', true),
                const SizedBox(height: 8),
                TextField(
                  controller: _addEmailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  style: const TextStyle(fontSize: 14),
                  decoration: _inputDecoration('email@example.com'),
                ),
                const SizedBox(height: 16),

                _fieldLabel('Mật khẩu', true),
                const SizedBox(height: 8),
                TextField(
                  controller: _addPassCtrl,
                  obscureText: true,
                  style: const TextStyle(fontSize: 14),
                  decoration: _inputDecoration('Tối thiểu 6 ký tự'),
                ),
                const SizedBox(height: 16),

                _fieldLabel('Vai trò', true),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: _addRole,
                  decoration: _inputDecoration(''),
                  icon: const Icon(Icons.keyboard_arrow_down, size: 20, color: AppColors.chuPhu),
                  items: const [
                    DropdownMenuItem(value: 'teacher', child: Text('Giáo viên')),
                    DropdownMenuItem(value: 'student', child: Text('Học sinh')),
                    DropdownMenuItem(value: 'admin', child: Text('Admin')),
                  ],
                  onChanged: (v) { if (v != null) setState(() => _addRole = v); },
                ),
                const SizedBox(height: 32),

                // Buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        side: BorderSide(color: AppColors.vien.withOpacity(0.6)),
                        backgroundColor: Colors.white,
                      ),
                      onPressed: _isAdding ? null : () => setState(() => _showAddForm = false),
                      child: const Text('Hủy', style: TextStyle(color: AppColors.chu, fontWeight: FontWeight.w600)),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton.icon(
                      icon: _isAdding
                          ? const SizedBox(width: 16, height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                          : const Icon(Icons.check, size: 18),
                      label: Text(_isAdding ? 'Đang tạo...' : 'Tạo tài khoản'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.xanhChinh,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        elevation: 0,
                      ),
                      onPressed: _isAdding ? null : _handleAddUser,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _handleAddUser() async {
    final name = _addNameCtrl.text.trim();
    final email = _addEmailCtrl.text.trim();
    final pass = _addPassCtrl.text;

    if (name.isEmpty || email.isEmpty || pass.isEmpty) {
      SnackBarHelper.showWarning(context, 'Vui lòng điền đầy đủ thông tin!');
      return;
    }
    if (pass.length < 6) {
      SnackBarHelper.showWarning(context, 'Mật khẩu phải có ít nhất 6 ký tự!');
      return;
    }

    setState(() => _isAdding = true);
    final error = await _ctrl.addUser(name, email, _addRole, pass);
    if (!mounted) return;
    setState(() => _isAdding = false);

    if (error == null) {
      SnackBarHelper.showSuccess(context, 'Tạo tài khoản thành công!');
      setState(() => _showAddForm = false);
    } else {
      SnackBarHelper.showError(context, 'Tạo tài khoản thất bại: $error');
    }
  }

  Widget _fieldLabel(String text, bool required) {
    return RichText(text: TextSpan(children: [
      TextSpan(text: text, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.chu)),
      if (required) const TextSpan(text: ' *', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColors.doMau)),
    ]));
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(fontSize: 13, color: AppColors.chuNhat),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      filled: true, fillColor: AppColors.nenTrang,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.vien)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.vien)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppColors.xanhChinh, width: 1.5)),
    );
  }



  void _showEditUserDialog(BuildContext ctx, var user) {
    final nameCtrl = TextEditingController(text: user.name);
    final emailCtrl = TextEditingController(text: user.email);
    String role = user.role;
    if (role != 'student' && role != 'teacher' && role != 'admin') role = 'student';

    showDialog(context: ctx, builder: (context) => StatefulBuilder(
      builder: (context, setDialogState) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Chỉnh sửa người dùng', style: TextStyle(fontWeight: FontWeight.w700)),
        content: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Họ và tên')),
          const SizedBox(height: 12),
          TextField(controller: emailCtrl, decoration: const InputDecoration(labelText: 'Email'), keyboardType: TextInputType.emailAddress),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            value: role,
            decoration: const InputDecoration(labelText: 'Vai trò'),
            items: const [
              DropdownMenuItem(value: 'student', child: Text('Học sinh')),
              DropdownMenuItem(value: 'teacher', child: Text('Giáo viên')),
              DropdownMenuItem(value: 'admin',   child: Text('Admin')),
            ],
            onChanged: (v) { if(v != null) setDialogState(() => role = v); },
          ),
        ])),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Huỷ')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.xanhChinh),
            onPressed: () async {
              if (nameCtrl.text.isNotEmpty && emailCtrl.text.isNotEmpty) {
                Navigator.pop(context);
                final error = await _ctrl.editUser(user.id, nameCtrl.text, emailCtrl.text, role);
                if (!mounted) return;
                if (error == null) {
                  SnackBarHelper.showSuccess(context, 'Cập nhật người dùng thành công!');
                } else {
                  SnackBarHelper.showError(context, 'Cập nhật thất bại: $error');
                }
              }
            },
            child: const Text('Cập nhật'),
          ),
        ],
      ),
    ));
  }

  void _showDeleteConfirmDialog(BuildContext ctx, int userId, String name) {
    showDialog(context: ctx, builder: (context) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Row(children: [
        Container(
          width: 40, height: 40,
          decoration: BoxDecoration(
            color: AppColors.doNhat,
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(Icons.warning_amber_rounded, color: AppColors.doMau, size: 22),
        ),
        const SizedBox(width: 12),
        const Text('Xác nhận xoá', style: TextStyle(fontWeight: FontWeight.w700)),
      ]),
      content: Text('Bạn có chắc chắn muốn xoá người dùng "$name" khỏi hệ thống không?\n\nHành động này không thể hoàn tác.',
        style: const TextStyle(fontSize: 14, color: AppColors.chuPhu, height: 1.5)),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Huỷ')),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: AppColors.doMau),
          onPressed: () async {
            Navigator.pop(context);
            final error = await _ctrl.deleteUser(userId);
            if (!mounted) return;
            if (error == null) {
              SnackBarHelper.showSuccess(context, 'Xóa người dùng "$name" thành công!');
            } else {
              SnackBarHelper.showError(context, 'Xóa thất bại: $error');
            }
          },
          child: const Text('Xoá', style: TextStyle(color: Colors.white)),
        ),
      ],
    ));
  }
}
