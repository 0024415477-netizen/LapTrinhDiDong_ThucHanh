import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/user_service.dart';
import 'user_form_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final UserService _userService = UserService();
  final TextEditingController _searchController = TextEditingController();
  late final Stream<List<UserModel>> _usersStream;

  @override
  void initState() {
    super.initState();
    _usersStream = _userService.getUsersStream();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _openUserForm({UserModel? user}) async {
    final bool? saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => UserFormScreen(user: user),
      ),
    );

    if (saved == true && mounted) {
      _showSnackBar(
        user == null
            ? 'Đã thêm người dùng lên Firebase.'
            : 'Đã cập nhật thông tin người dùng.',
      );
    }
  }

  Future<void> _confirmDelete(UserModel user) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Xác nhận xóa'),
          content: Text('Bạn có chắc muốn xóa người dùng "${user.name}"?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Hủy'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text('Xóa'),
            ),
          ],
        );
      },
    );

    if (confirmed == true && user.id != null) {
      try {
        await _userService.deleteUser(user.id!);
        if (!mounted) return;
        _showSnackBar('Đã xóa người dùng khỏi Firebase.');
      } catch (e) {
        if (!mounted) return;
        _showSnackBar('Không thể xóa người dùng: $e');
      }
    }
  }

  List<UserModel> _filterUsers(List<UserModel> users) {
    final keyword = _searchController.text.trim().toLowerCase();
    if (keyword.isEmpty) return users;
    return users.where((user) {
      return user.name.toLowerCase().contains(keyword) ||
          user.email.toLowerCase().contains(keyword) ||
          user.phone.toLowerCase().contains(keyword);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final isSearching = _searchController.text.trim().isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Lab 6 - Firebase Users'),
        backgroundColor: Colors.deepOrange.shade600,
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: TextField(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Tìm theo tên, email hoặc số điện thoại...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    setState(() {});
                  },
                )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                isDense: true,
              ),
            ),
          ),
          Expanded(
            child: StreamBuilder<List<UserModel>>(
              stream: _usersStream,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        'Lỗi tải dữ liệu Firestore:\n${snapshot.error}\n\n'
                            'Kiểm tra lại kết nối mạng và Firestore Rules.',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.red),
                      ),
                    ),
                  );
                }

                final users = _filterUsers(snapshot.data ?? []);

                if (users.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isSearching
                                ? Icons.search_off
                                : Icons.people_outline,
                            size: 64,
                            color: Colors.grey.shade400,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            isSearching
                                ? 'Không tìm thấy người dùng phù hợp.'
                                : 'Chưa có người dùng nào trên Firestore.\n'
                                'Nhấn nút "Thêm user" để bắt đầu.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 15,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
                  itemCount: users.length,
                  itemBuilder: (context, index) {
                    final user = users[index];
                    final initial = user.name.trim().isNotEmpty
                        ? user.name.trim()[0].toUpperCase()
                        : '?';

                    return Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      elevation: 1.5,
                      child: ListTile(
                        onTap: () => _openUserForm(user: user),
                        leading: CircleAvatar(
                          backgroundColor: Colors.deepOrange.shade100,
                          foregroundColor: Colors.deepOrange.shade800,
                          child: Text(
                            initial,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                        title: Text(
                          user.name,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(user.email),
                              Text(
                                user.phone,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Colors.grey.shade700,
                                ),
                              ),
                            ],
                          ),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: Icon(
                                Icons.edit_outlined,
                                color: Colors.deepOrange.shade700,
                              ),
                              tooltip: 'Sửa',
                              onPressed: () => _openUserForm(user: user),
                            ),
                            IconButton(
                              icon: const Icon(
                                Icons.delete_outline,
                                color: Colors.red,
                              ),
                              tooltip: 'Xóa',
                              onPressed: () => _confirmDelete(user),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openUserForm(),
        backgroundColor: Colors.deepOrange.shade600,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.person_add),
        label: const Text('Thêm user'),
      ),
    );
  }
}