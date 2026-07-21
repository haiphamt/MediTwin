import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../widgets/lab_result_card.dart';

class LabResultsScreen extends StatefulWidget {
  const LabResultsScreen({super.key});

  @override
  State<LabResultsScreen> createState() => _LabResultsScreenState();
}

class _LabResultsScreenState extends State<LabResultsScreen> {
  final List<Map<String, String>> _mockData = [
    {
      'title': 'XÃ©t nghiá»‡m MÃ¡u ToÃ n Pháº§n',
      'date': '10/07/2026',
      'summary': 'Há»“ng cáº§u vÃ  báº¡ch cáº§u trong giá»›i háº¡n bÃ¬nh thÆ°á»ng. ÄÆ°á»ng huyáº¿t lÃºc Ä‘Ã³i hÆ¡i cao.',
      'status': 'Báº¥t thÆ°á»ng',
    },
    {
      'title': 'SiÃªu Ã¢m á»” Bá»¥ng',
      'date': '15/06/2026',
      'summary': 'Gan nhiá»…m má»¡ Ä‘á»™ 1. Tháº­n, tá»³, tá»¥y bÃ¬nh thÆ°á»ng.',
      'status': 'Báº¥t thÆ°á»ng',
    },
    {
      'title': 'KhÃ¡m sá»©c khá»e tá»•ng quÃ¡t',
      'date': '20/01/2026',
      'summary': 'Má»i chá»‰ sá»‘ sinh tá»“n vÃ  chá»©c nÄƒng cÃ¡c cÆ¡ quan Ä‘á»u bÃ¬nh thÆ°á»ng.',
      'status': 'BÃ¬nh thÆ°á»ng',
    }
  ];

  void _showAddOcrBottomSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 24),
              const Icon(Icons.document_scanner_rounded, size: 64, color: Color(0xFF8B5CF6)),
              const SizedBox(height: 16),
              Text(
                'QuÃ©t káº¿t quáº£ xÃ©t nghiá»‡m',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                'Sá»­ dá»¥ng AI OCR Ä‘á»ƒ Ä‘á»c káº¿t quáº£ tá»« áº£nh chá»¥p hoáº·c file PDF má»™t cÃ¡ch tá»± Ä‘á»™ng.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('TÃ­nh nÄƒng OCR Ä‘ang Ä‘Æ°á»£c mÃ´ phá»ng.')),
                    );
                  },
                  icon: const Icon(Icons.camera_alt_rounded),
                  label: const Text('Má»Ÿ MÃ¡y áº¢nh'),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: const Color(0xFF8B5CF6),
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Káº¿t quáº£ XÃ©t nghiá»‡m'),
        backgroundColor: AppColors.background,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.add_rounded),
            onPressed: _showAddOcrBottomSheet,
          ),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _mockData.length,
        itemBuilder: (context, index) {
          final item = _mockData[index];
          return LabResultCard(
            title: item['title']!,
            date: item['date']!,
            summary: item['summary']!,
            status: item['status']!,
          );
        },
      ),
    );
  }
}
