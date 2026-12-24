import 'package:flutter_test/flutter_test.dart';
import 'package:techshop/widgets/product_tile.dart';

void main() {
  test('tenge uses nonbreaking digit groups without decimals', () {
    expect(price(499990), '499\u00a0990 ₸');
    expect(price(25990), '25\u00a0990 ₸');
    expect(price(1250000), '1\u00a0250\u00a0000 ₸');
    expect(price(0), '0 ₸');
  });
}
