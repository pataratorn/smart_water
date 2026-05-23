import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class DataThreePage extends StatefulWidget {
  final String location;
  final String sampleDate;
  final String waterType;
  final String clarity;
  final List<String> imageUrls;
  final int total;
  final int pet;
  final int pp;
  final List<Map<String, dynamic>> perImage;

  const DataThreePage({
    super.key,
    required this.location,
    required this.sampleDate,
    required this.waterType,
    required this.clarity,
    required this.imageUrls,
    required this.total,
    required this.pet,
    required this.pp,
    required this.perImage,
  });

  @override
  State<DataThreePage> createState() => _DataThreePageState();
}

class _DataThreePageState extends State<DataThreePage> {
  bool _saving = false;
  int _currentImageIndex = 0;

  Future<void> _saveToSupabase() async {
    setState(() => _saving = true);

    try {
      final supabase = Supabase.instance.client;

      await supabase.from('detections').insert({
        'location':    widget.location,
        'sample_date': widget.sampleDate,
        'water_type':  widget.waterType,
        // ใช้รูปแรกเป็น thumbnail ใน history
        'image_url':   widget.imageUrls.isNotEmpty ? widget.imageUrls[0] : '',
        'result_json': {
          'PET':       widget.pet,
          'PP':        widget.pp,
          'total':     widget.total,
          'clarity':   widget.clarity,
          // เก็บ URL ทุกรูปไว้ด้วย
          'image_urls': widget.imageUrls,
          // เก็บผลแยกแต่ละรูป
          'per_image':  widget.perImage,
        },
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Saved successfully!')),
      );

      Navigator.of(context).pushNamedAndRemoveUntil('/home', (r) => false);
    } catch (e) {
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Save failed: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEAF3FF),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // BACK
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('← BACK',
                      style: TextStyle(color: Colors.black54)),
                ),
              ),

              const Icon(Icons.check_circle, size: 60, color: Colors.green),
              const SizedBox(height: 4),
              const Text('Detection complete',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),

              const SizedBox(height: 12),

              // รูปผลลัพธ์ (สลับดูได้)
              if (widget.imageUrls.isNotEmpty) ...[
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      widget.imageUrls[_currentImageIndex],
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) =>
                          const Icon(Icons.broken_image, size: 80),
                    ),
                  ),
                ),

                // ปุ่มสลับรูป (ถ้ามีมากกว่า 1)
                if (widget.imageUrls.length > 1)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      widget.imageUrls.length,
                      (i) => GestureDetector(
                        onTap: () => setState(() => _currentImageIndex = i),
                        child: Container(
                          margin: const EdgeInsets.all(4),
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
              ],

              const SizedBox(height: 12),

              // ผลลัพธ์รวม
              Container(
                padding: const EdgeInsets.all(16),
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.black12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _row('Site', widget.location),
                    _row('Date', widget.sampleDate),
                    _row('Water type', widget.waterType),
                    _row('Clarity', widget.clarity),
                    const Divider(),
                    _row('PET', '${widget.pet} particles'),
                    _row('PP',  '${widget.pp} particles'),
                    const Divider(),
                    _row('Total', '${widget.total} particles', bold: true),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // SAVE
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _saving ? null : _saveToSupabase,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1E40AF),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  child: _saving
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text('SAVE',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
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
                  fontWeight:
                      bold ? FontWeight.bold : FontWeight.normal)),
        ],
      ),
    );
  }
}