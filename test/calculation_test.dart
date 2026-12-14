import 'package:flutter_test/flutter_test.dart';

double add(double a, double b) {
  return a + b;
}

void main() {
  test('Two numbers should be added', () {
    final result = add(2, 3);

    expect(result, 5);
  });
}