import 'package:flutter_test/flutter_test.dart';

import 'package:kampus_bulur/sabitler.dart';

void main() {
  test('Sadece Beykent e-postaları kabul edilir', () {
    expect(beykentEpostasiMi('2303022032@student.beykent.edu.tr'), isTrue);
    expect(beykentEpostasiMi('ali@gmail.com'), isFalse);
  });

  test('Öğrenci numarası kısmen gizlenir', () {
    expect(numarayiGizle('2303022032'), '2303****32');
  });
}
