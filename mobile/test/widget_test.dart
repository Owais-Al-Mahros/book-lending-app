import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/models/user.dart';

void main() {
  test('User.fromJson يقرأ رد الباك الحقيقي', () {
    final json = {'name': 'RslanNW', 'phone': '0921234589', 'id': 3};

    // لاحظ: منمرر data['user'] فقط
    final user = User.fromJson(json);

    expect(user.id, 3);
    expect(user.name, 'RslanNW');
    expect(user.email, isNull);
  });
}
