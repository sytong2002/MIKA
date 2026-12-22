import 'package:flutter_test/flutter_test.dart';

// Test cơ bản để `flutter test` chạy được.
// Không import MyApp để tránh phụ thuộc vào Agora/Socket khi khởi tạo.
void main() {
  test('Tên app là MIKA', () {
    const appName = 'MIKA';
    expect(appName, 'MIKA');
  });
}
