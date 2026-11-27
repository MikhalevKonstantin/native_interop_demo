import 'package:test/test.dart';

import 'package:native_interop_demo/native_interop_demo.dart';

void main() {
  test('invoke native function', () {
    expect(sum(24, 18), 42);
  });

  test('invoke async native callback', () async {
    expect(await sumAsync(24, 18), 42);
  });

  test('struct passed by value', () {
    expect(distance((0, 0), (3, 4)), closeTo(5, 1e-9));
  });

  test('string passed to C', () {
    expect(countVowels('Flutter FFI'), 3);
    expect(countVowels(''), 0);
  });

  test('add_one', () {
    expect(addOne(41), 42);
  });
}
