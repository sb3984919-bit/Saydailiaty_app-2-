import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// شاشة مؤقتة لأي شاشة لم تُبنَ بعد. تُستبدل بالشاشة الحقيقية في خطوتها.
class ComingSoonScreen extends StatelessWidget {
  const ComingSoonScreen({super.key, required this.title, this.details});

  final String title;
  final String? details;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        backgroundColor: AppColors.navy,
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.construction, size: 48, color: AppColors.teal),
              const SizedBox(height: 12),
              const Text('هذه الشاشة ستُبنى في الخطوة القادمة',
                  textAlign: TextAlign.center),
              if (details != null) ...[
                const SizedBox(height: 8),
                Text(details!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: AppColors.note)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
