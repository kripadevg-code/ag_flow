import 'package:ag_flow_cli/src/naming/case_convert.dart';
import 'package:test/test.dart';

void main() {
  test('typeName keeps PascalCase and accepts snake_case', () {
    expect(typeName('ManagedDevice'), 'ManagedDevice');
    expect(typeName('managed_device'), 'ManagedDevice');
    expect(typeName('product'), 'Product');
    expect(typeName('URLConfig'), 'URLConfig');
    expect(() => typeName('managed-device'), throwsFormatException);
    expect(() => typeName(''), throwsFormatException);
  });

  test('typeFileBase treats a run of capitals as one word', () {
    expect(typeFileBase('ManagedDevice'), 'managed_device');
    expect(typeFileBase('URLConfig'), 'url_config');
    expect(typeFileBase('Product'), 'product');
  });
}
