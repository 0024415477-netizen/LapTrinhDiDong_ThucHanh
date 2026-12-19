import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Lab 2 - Form & Điều hướng',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const Lab2MainScreen(),
    );
  }
}

class Lab2MainScreen extends StatefulWidget {
  const Lab2MainScreen({super.key});

  @override
  State<Lab2MainScreen> createState() => _Lab2MainScreenState();
}

class _Lab2MainScreenState extends State<Lab2MainScreen> {
  // Đổi thành họ tên thật của bạn
  static const String studentName = 'Lê Vũ Đăng Khoa';
  static const String studentEmail = '0024415477@student.dthu.edu.vn';

  int _currentIndex = 0;

  // Khai báo cho Form (Bước 3)
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _birthDateController = TextEditingController();

  String _gender = 'Nam';
  double _age = 20;

  @override
  void dispose() {
    _lastNameController.dispose();
    _firstNameController.dispose();
    _birthDateController.dispose();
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

  Future<void> _selectBirthDate() async {
    final DateTime now = DateTime.now();
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime(2005, 1, 1),
      firstDate: DateTime(now.year - 100),
      lastDate: now,
    );

    if (pickedDate != null && mounted) {
      final String day = pickedDate.day.toString().padLeft(2, '0');
      final String month = pickedDate.month.toString().padLeft(2, '0');
      final String year = pickedDate.year.toString();
      setState(() {
        _birthDateController.text = '$day/$month/$year';
      });
    }
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      final String lastName = _lastNameController.text.trim();
      final String firstName = _firstNameController.text.trim();
      final String birthDate = _birthDateController.text.trim();
      final String selectedGender = _gender;
      final int selectedAge = _age.round();

      showDialog(
        context: context,
        builder: (dialogContext) {
          return AlertDialog(
            title: const Row(
              children: [
                Icon(Icons.check_circle, color: Colors.green),
                SizedBox(width: 8),
                Text('Đăng ký thành công'),
              ],
            ),
            content: Text(
              'Chúc mừng $lastName $firstName!\n\n'
                  '• Giới tính: $selectedGender\n'
                  '• Độ tuổi: $selectedAge\n'
                  '• Ngày sinh: $birthDate',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('Đóng'),
              ),
            ],
          );
        },
      );

      // Xóa dữ liệu form sau khi xác thực hợp lệ
      _lastNameController.clear();
      _firstNameController.clear();
      _birthDateController.clear();
      _formKey.currentState?.reset();
      setState(() {
        _gender = 'Nam';
        _age = 20;
      });
    }
  }

  // Bước 2: TabBarView du lịch
  Widget _buildTravelTabView() {
    return TabBarView(
      children: [
        _buildTravelPage(Icons.directions_car, 'Xe hơi', Colors.blue),
        _buildTravelPage(Icons.train, 'Tàu hỏa', Colors.teal),
        _buildTravelPage(Icons.directions_bike, 'Xe đạp', Colors.orange),
      ],
    );
  }

  Widget _buildTravelPage(IconData icon, String title, Color color) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 120, color: color),
          ),
          const SizedBox(height: 20),
          Text(
            title,
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Nhấn tab hoặc vuốt ngang để chuyển phương tiện',
            style: TextStyle(color: Colors.black54),
          ),
        ],
      ),
    );
  }

  // Bước 3: Biểu mẫu thu thập thông tin người dùng
  Widget _buildUserFormPage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Biểu mẫu thông tin người dùng',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            // Row chứa 2 ô Họ và Tên chia đều bằng Expanded
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _lastNameController,
                    decoration: const InputDecoration(
                      labelText: 'Họ',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.person_outline),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().length <= 3) {
                        return 'Nhập > 3 ký tự';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _firstNameController,
                    decoration: const InputDecoration(
                      labelText: 'Tên',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.badge_outlined),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().length <= 3) {
                        return 'Nhập > 3 ký tự';
                      }
                      return null;
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Nhóm RadioButton chọn Giới tính (Nam / Nữ)
            const Text(
              'Giới tính',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            Row(
              children: [
                Expanded(
                  child: RadioListTile<String>(
                    title: const Text('Nam'),
                    value: 'Nam',
                    groupValue: _gender,
                    contentPadding: EdgeInsets.zero,
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _gender = value);
                      }
                    },
                  ),
                ),
                Expanded(
                  child: RadioListTile<String>(
                    title: const Text('Nữ'),
                    value: 'Nữ',
                    groupValue: _gender,
                    contentPadding: EdgeInsets.zero,
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _gender = value);
                      }
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Slider chọn độ tuổi từ 0 đến 100
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Độ tuổi',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
                Text(
                  '${_age.round()} tuổi',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue.shade700,
                  ),
                ),
              ],
            ),
            Slider(
              value: _age,
              min: 0,
              max: 100,
              divisions: 100,
              label: _age.round().toString(),
              onChanged: (value) {
                setState(() => _age = value);
              },
            ),
            const SizedBox(height: 12),

            // Ô Ngày sinh mở showDatePicker()
            TextFormField(
              controller: _birthDateController,
              readOnly: true,
              onTap: _selectBirthDate,
              decoration: InputDecoration(
                labelText: 'Ngày sinh',
                hintText: 'Chọn ngày sinh (dd/MM/yyyy)',
                border: const OutlineInputBorder(),
                prefixIcon: const Icon(Icons.cake_outlined),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.calendar_month),
                  onPressed: _selectBirthDate,
                ),
              ),
              validator: (value) {
                if (value == null || value.trim().length <= 3) {
                  return 'Vui lòng chọn ngày sinh';
                }
                return null;
              },
            ),
            const SizedBox(height: 24),

            // Nút gửi thông tin
            SizedBox(
              height: 48,
              child: ElevatedButton.icon(
                onPressed: _submitForm,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue.shade700,
                  foregroundColor: Colors.white,
                ),
                icon: const Icon(Icons.send),
                label: const Text(
                  'Gửi thông tin',
                  style: TextStyle(fontSize: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Màn hình minh họa cho mục Chụp ảnh
  Widget _buildCameraPage() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.camera_alt_outlined,
            size: 100,
            color: Colors.blue.shade700,
          ),
          const SizedBox(height: 16),
          const Text(
            'Chức năng chụp ảnh',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: () => _showSnackBar('Đã nhấn nút mở Camera'),
            icon: const Icon(Icons.photo_camera),
            label: const Text('Mở Camera'),
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    switch (_currentIndex) {
      case 0:
        return _buildTravelTabView();
      case 1:
        return _buildUserFormPage();
      default:
        return _buildCameraPage();
    }
  }

  @override
  Widget build(BuildContext context) {
    // Bước 2: DefaultTabController gồm 3 tab
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        // Bước 1: AppBar hiển thị tên sinh viên
        appBar: AppBar(
          title: const Text(studentName),
          backgroundColor: Colors.blue.shade700,
          foregroundColor: Colors.white,
          bottom: _currentIndex == 0
              ? const TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            indicatorColor: Colors.amber,
            tabs: [
              Tab(icon: Icon(Icons.directions_car), text: 'Xe hơi'),
              Tab(icon: Icon(Icons.train), text: 'Tàu hỏa'),
              Tab(icon: Icon(Icons.directions_bike), text: 'Xe đạp'),
            ],
          )
              : null,
        ),

        // Bước 1: Drawer với UserAccountsDrawerHeader và 4 ListTile
        drawer: Drawer(
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              UserAccountsDrawerHeader(
                accountName: const Text(
                  studentName,
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                accountEmail: const Text(studentEmail),
                currentAccountPicture: CircleAvatar(
                  backgroundColor: Colors.white,
                  child: Icon(
                    Icons.person,
                    size: 40,
                    color: Colors.blue.shade700,
                  ),
                ),
                decoration: BoxDecoration(color: Colors.blue.shade700),
              ),
              ListTile(
                leading: const Icon(Icons.inbox),
                title: const Text('Hộp thư'),
                onTap: () {
                  Navigator.pop(context);
                  _showSnackBar('Bạn đã chọn: Hộp thư');
                },
              ),
              ListTile(
                leading: const Icon(Icons.star),
                title: const Text('Chính'),
                onTap: () {
                  Navigator.pop(context);
                  _showSnackBar('Bạn đã chọn: Chính');
                },
              ),
              ListTile(
                leading: const Icon(Icons.people),
                title: const Text('Mạng xã hội'),
                onTap: () {
                  Navigator.pop(context);
                  _showSnackBar('Bạn đã chọn: Mạng xã hội');
                },
              ),
              ListTile(
                leading: const Icon(Icons.local_offer),
                title: const Text('Khuyến mãi'),
                onTap: () {
                  Navigator.pop(context);
                  _showSnackBar('Bạn đã chọn: Khuyến mãi');
                },
              ),
            ],
          ),
        ),

        body: _buildBody(),

        // Bước 1: BottomNavigationBar gồm 3 mục
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _currentIndex,
          selectedItemColor: Colors.blue.shade700,
          onTap: (index) {
            setState(() => _currentIndex = index);
          },
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home),
              label: 'Trang chủ',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.search),
              label: 'Tìm kiếm',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.camera_alt),
              label: 'Chụp ảnh',
            ),
          ],
        ),
      ),
    );
  }
}