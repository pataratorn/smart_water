// ===================================================
// config.dart
// แก้แค่ไฟล์นี้ที่เดียวเวลา URL เปลี่ยน
// ===================================================

class AppConfig {
  // ตอน dev รันบน localhost → ใช้อันนี้
  // static const String baseUrl = 'http://localhost:8000';

  // ตอน deploy บน Railway → เปลี่ยนเป็น URL ที่ได้จาก Railway
  // static const String baseUrl = 'https://your-app.railway.app';

  // ตอนใช้ cloudflared tunnel → ใส่ URL tunnel ตรงนี้
  static const String baseUrl = 'https://web-production-efef4.up.railway.app';

  static const String detectEndpoint      = '$baseUrl/detect';
  static const String detectMultiEndpoint = '$baseUrl/detect-multi';
  static const String healthEndpoint      = '$baseUrl/health';
}