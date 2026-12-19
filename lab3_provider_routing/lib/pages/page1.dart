import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../controllers/container_dimension_controller.dart';

class Page1 extends StatefulWidget {
  const Page1({super.key});

  @override
  State<Page1> createState() => _Page1State();
}

class _Page1State extends State<Page1> {
  final TextEditingController _radiusController = TextEditingController();
  String? _errorText;

  @override
  void dispose() {
    _radiusController.dispose();
    super.dispose();
  }

  void _handleUpdateRadius() {
    final String rawText = _radiusController.text.trim();
    final double? parsedValue = double.tryParse(rawText);

    if (rawText.isEmpty || parsedValue == null) {
      setState(() {
        _errorText = 'Vui lòng nhập bán kính từ 10 đến 200 pixel';
      });
      return;
    }

    if (parsedValue < 10 || parsedValue > 200) {
      setState(() {
        _errorText = 'Bán kính phải nằm trong khoảng từ 10 đến 200 pixel';
      });
      return;
    }

    setState(() {
      _errorText = null;
    });
    context.read<ContainerDimensionController>().updateRadius(parsedValue);
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Page 1 - Provider & Điều hướng'),
        backgroundColor: Colors.blue.shade700,
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Consumer tự vẽ lại hình tròn ngay khi _radius thay đổi
            Consumer<ContainerDimensionController>(
              builder: (context, controller, child) {
                final double diameter = controller.radius * 2;
                return Column(
                  children: [
                    Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Container(
                          width: diameter,
                          height: diameter,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.blue.shade400,
                            border: Border.all(
                              color: Colors.blue.shade800,
                              width: 3,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.blue.withValues(alpha: 0.25),
                                blurRadius: 12,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Bán kính hiện tại: ${controller.radius.toInt()} px '
                          '(Đường kính: ${diameter.toInt()} px)',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 24),

            // Ô nhập chỉ cho phép ký tự số 0–9
            TextField(
              controller: _radiusController,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              onSubmitted: (_) => _handleUpdateRadius(),
              decoration: InputDecoration(
                labelText: 'Bán kính mới (10 - 200 px)',
                hintText: 'Chỉ nhập số từ 0 đến 9',
                border: const OutlineInputBorder(),
                prefixIcon: const Icon(Icons.straighten),
                errorText: _errorText,
              ),
            ),
            const SizedBox(height: 16),

            SizedBox(
              height: 48,
              child: ElevatedButton.icon(
                onPressed: _handleUpdateRadius,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue.shade700,
                  foregroundColor: Colors.white,
                ),
                icon: const Icon(Icons.refresh),
                label: const Text('Cập nhật', style: TextStyle(fontSize: 16)),
              ),
            ),
            const SizedBox(height: 24),
            const Divider(),
            const SizedBox(height: 12),

            SizedBox(
              height: 48,
              child: OutlinedButton.icon(
                onPressed: () {
                  Navigator.pushNamed(context, '/second');
                },
                icon: const Icon(Icons.arrow_forward),
                label: const Text('Sang Page 2 (pushNamed)'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}