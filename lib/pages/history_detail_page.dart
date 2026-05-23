import 'package:flutter/material.dart';

class HistoryDetailPage extends StatefulWidget {
  final Map<String, dynamic> item;

  const HistoryDetailPage({super.key, required this.item});

  @override
  State<HistoryDetailPage> createState() => _HistoryDetailPageState();
}

class _HistoryDetailPageState extends State<HistoryDetailPage> {
  int _currentImageIndex = 0;

  @override
  Widget build(BuildContext context) {
    final result    = widget.item['result_json'] ?? {};
    final imageUrls = List<String>.from(result['image_urls'] ?? []);

    // ถ้าไม่มี image_urls ใน result_json ให้ใช้ image_url เดิม
    if (imageUrls.isEmpty && widget.item['image_url'] != null) {
      imageUrls.add(widget.item['image_url']);
    }

    final date = DateTime.tryParse(widget.item['created_at'] ?? '') ??
        DateTime.now();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detection Detail'),
        backgroundColor: const Color(0xFF1E40AF),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // รูปผลลัพธ์
            if (imageUrls.isNotEmpty) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  imageUrls[_currentImageIndex],
                  width: double.infinity,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) =>
                      const Icon(Icons.broken_image, size: 100),
                ),
              ),

              // dot navigator ถ้ามีหลายรูป
              if (imageUrls.length > 1) ...[
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    imageUrls.length,
                    (i) => GestureDetector(
                      onTap: () => setState(() => _currentImageIndex = i),
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _currentImageIndex == i
                              ? const Color(0xFF1E40AF)
                              : Colors.black26,
                        ),
                      ),
                    ),
                  ),
                ),
                Text(
                  'Image ${_currentImageIndex + 1} of ${imageUrls.length}',
                  style: const TextStyle(fontSize: 12, color: Colors.black54),
                  textAlign: TextAlign.center,
                ),
              ],
            ],

            const SizedBox(height: 16),

            // ข้อมูลรายละเอียด
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.black12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _row('Date',
                      date.toLocal().toString().split('.')[0]),
                  _row('Site',
                      widget.item['location'] ?? '-'),
                  _row('Water type',
                      widget.item['water_type'] ?? '-'),
                  _row('Clarity',
                      result['clarity'] ?? '-'),
                  const Divider(),
                  _row('PET',  '${result['PET']   ?? 0} particles'),
                  _row('PP',   '${result['PP']    ?? 0} particles'),
                  const Divider(),
                  _row('Total', '${result['total'] ?? 0} particles',
                      bold: true),
                ],
              ),
            ),

            // per-image breakdown (ถ้ามีหลายรูป)
            if ((result['per_image'] as List?)?.isNotEmpty == true) ...[
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.black12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Per-image breakdown',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    ...List<Map<String, dynamic>>.from(result['per_image'])
                        .asMap()
                        .entries
                        .map((e) => Padding(
                              padding:
                                  const EdgeInsets.symmetric(vertical: 2),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text('Image ${e.key + 1}',
                                      style: const TextStyle(
                                          color: Colors.black54)),
                                  Text(
                                    'PET: ${e.value['PET']}  PP: ${e.value['PP']}  Total: ${e.value['subtotal']}',
                                    style: const TextStyle(fontSize: 13),
                                  ),
                                ],
                              ),
                            )),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _row(String label, String value, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.black54)),
          Text(value,
              style: TextStyle(
                  fontWeight: bold ? FontWeight.bold : FontWeight.normal)),
        ],
      ),
    );
  }
}