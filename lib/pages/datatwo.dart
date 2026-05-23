import 'dart:typed_data';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:http/http.dart' as http;

import '../config.dart';
import 'datathree.dart';

class DataTwoPage extends StatefulWidget {
  final String location;
  final String sampleDate;
  final String waterType;
  final String clarity;

  const DataTwoPage({
    super.key,
    required this.location,
    required this.sampleDate,
    required this.waterType,
    required this.clarity,
  });

  @override
  State<DataTwoPage> createState() => _DataTwoPageState();
}

class _DataTwoPageState extends State<DataTwoPage> {
  // เก็บรูปสูงสุด 4 ใบ (แต่ละมุม)
  final List<Uint8List?> _images = [null, null, null, null];
  final List<String> _angleLabels = ['0°', '45°', '90°', '135°'];
  bool _loading = false;

  // เลือกรูปสำหรับ slot ที่ idx
  Future<void> _pickImage(int idx) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      withData: true,
    );
    if (result != null && result.files.single.bytes != null) {
      setState(() => _images[idx] = result.files.single.bytes!);
    }
  }

  // ลบรูปออกจาก slot
  void _removeImage(int idx) => setState(() => _images[idx] = null);

  // จำนวนรูปที่เลือกแล้ว
  int get _selectedCount => _images.where((b) => b != null).length;

  // Upload และ detect
  Future<void> _uploadAndDetect() async {
    if (_selectedCount == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select at least 1 image.')),
      );
      return;
    }

    setState(() => _loading = true);

    try {
      final request = http.MultipartRequest(
        'POST',
        Uri.parse(AppConfig.detectMultiEndpoint),
      );

      // ส่งเฉพาะ slot ที่มีรูป
      for (int i = 0; i < 4; i++) {
        if (_images[i] != null) {
          request.files.add(
            http.MultipartFile.fromBytes(
              'files',
              _images[i]!,
              filename: 'image_${_angleLabels[i]}.jpg',
            ),
          );
        }
      }

      final response = await request.send();
      final body    = await response.stream.bytesToString();

      if (response.statusCode != 200) throw Exception(body);

      final data = jsonDecode(body);

      if (!mounted) return;

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => DataThreePage(
            location:   widget.location,
            sampleDate: widget.sampleDate,
            waterType:  widget.waterType,
            clarity:    widget.clarity,
            imageUrls:  List<String>.from(data['image_urls']),
            total:      data['total'],
            pet:        data['PET'],
            pp:         data['PP'],
            perImage:   List<Map<String, dynamic>>.from(data['per_image']),
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Upload error: $e')),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE9F2FF),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header
              Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E40AF),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: const Text(
                    'Upload Images',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 8),

              const Text(
                'Select up to 4 images (one per polarizer angle)',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.black54, fontSize: 13),
              ),

              const SizedBox(height: 16),

              // 2x2 grid ของรูป — ความสูงคงที่ให้ scroll ได้
              GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.0,
                  ),
                  itemCount: 4,
                  itemBuilder: (context, idx) {
                    final bytes = _images[idx];
                    return GestureDetector(
                      onTap: () => _pickImage(idx),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: bytes != null
                                ? const Color(0xFF1E40AF)
                                : Colors.black26,
                            width: bytes != null ? 2 : 1,
                          ),
                        ),
                        child: Stack(
                          children: [
                            // รูปหรือ placeholder
                            ClipRRect(
                              borderRadius: BorderRadius.circular(11),
                              child: bytes != null
                                  ? Image.memory(bytes,
                                      fit: BoxFit.cover,
                                      width: double.infinity,
                                      height: double.infinity)
                                  : Center(
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          const Icon(Icons.add_photo_alternate,
                                              size: 36, color: Colors.black26),
                                          const SizedBox(height: 4),
                                          Text(
                                            _angleLabels[idx],
                                            style: const TextStyle(
                                                color: Colors.black38,
                                                fontSize: 12),
                                          ),
                                        ],
                                      ),
                                    ),
                            ),

                            // label มุม (ซ้ายบน)
                            Positioned(
                              top: 6,
                              left: 6,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF1E40AF),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  _angleLabels[idx],
                                  style: const TextStyle(
                                      color: Colors.white, fontSize: 11),
                                ),
                              ),
                            ),

                            // ปุ่มลบ (ขวาบน) ถ้ามีรูป
                            if (bytes != null)
                              Positioned(
                                top: 4,
                                right: 4,
                                child: GestureDetector(
                                  onTap: () => _removeImage(idx),
                                  child: Container(
                                    decoration: const BoxDecoration(
                                      color: Colors.red,
                                      shape: BoxShape.circle,
                                    ),
                                    padding: const EdgeInsets.all(3),
                                    child: const Icon(Icons.close,
                                        size: 14, color: Colors.white),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    );
                  },
              ),

              // จำนวนรูปที่เลือก
              Text(
                '$_selectedCount / 4 images selected',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.black54, fontSize: 13),
              ),

              const SizedBox(height: 12),

              if (_loading)
                const Center(child: CircularProgressIndicator()),

              const SizedBox(height: 8),

              // Navigation
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text(
                      '← BACK',
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.black54),
                    ),
                  ),
                  TextButton(
                    onPressed: _loading ? null : _uploadAndDetect,
                    child: Text(
                      'DETECT →',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: _loading ? Colors.black26 : const Color(0xFF1E40AF),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}