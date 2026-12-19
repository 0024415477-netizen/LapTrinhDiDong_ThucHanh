import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/container_dimension_controller.dart';

class Page3 extends StatelessWidget {
  const Page3({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Page 3 - Trang cuối'),
        backgroundColor: Colors.deepOrange.shade600,
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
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
                            color: Colors.deepOrange.shade300,
                            border: Border.all(
                              color: Colors.deepOrange.shade800,
                              width: 3,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Bán kính hiện tại: ${controller.radius.toInt()} px',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 20),
            OutlinedButton.icon(
              onPressed: () {
                context.read<ContainerDimensionController>().updateRadius(50.0);
              },
              icon: const Icon(Icons.restore),
              label: const Text('Đặt lại bán kính mặc định (50 px)'),
            ),
            const SizedBox(height: 24),
            const Divider(),
            const SizedBox(height: 12),

            // Lùi về trang trước trong stack (Page 2)
            SizedBox(
              height: 48,
              child: ElevatedButton.icon(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepOrange.shade600,
                  foregroundColor: Colors.white,
                ),
                icon: const Icon(Icons.arrow_back),
                label: const Text('Quay lại trang trước (Navigator.pop)'),
              ),
            ),
            const SizedBox(height: 12),

            // Quay thẳng về Page 1 (route '/')
            SizedBox(
              height: 48,
              child: OutlinedButton.icon(
                onPressed: () {
                  Navigator.popUntil(context, ModalRoute.withName('/'));
                },
                icon: const Icon(Icons.home),
                label: const Text('Về thẳng Page 1 (popUntil)'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}