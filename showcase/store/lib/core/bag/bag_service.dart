import 'package:ag_flow/ag_flow.dart';
import 'package:ag_showcase_store/modules/product/models/product.dart';

/// One product in the bag, and how many of it.
typedef BagLine = ({Product product, int quantity});

/// The shopping bag, shared by every page.
///
/// An [AgStateService] holds app-wide state that no backend call loads. It
/// is registered once in `InitialBinding`, so it outlives the pages that
/// read it, and `AgBuilder` rebuilds whatever listens to it.
class BagService extends AgStateService {
  static BagService get instance => AgLocator.find<BagService>();

  final _lines = <int, BagLine>{};

  List<BagLine> get lines => List.unmodifiable(_lines.values);

  int get count => _lines.values.fold(0, (sum, line) => sum + line.quantity);

  double get total =>
      _lines.values.fold(0, (sum, line) => sum + line.product.price * line.quantity);

  void add(Product product) {
    final quantity = _lines[product.id]?.quantity ?? 0;
    _lines[product.id] = (product: product, quantity: quantity + 1);
    notifyListeners();
  }

  /// Takes one of [product] out; the last one removes its line.
  void removeOne(Product product) {
    final line = _lines[product.id];
    if (line == null) return;
    if (line.quantity == 1) {
      _lines.remove(product.id);
    } else {
      _lines[product.id] = (product: line.product, quantity: line.quantity - 1);
    }
    notifyListeners();
  }

  void clear() {
    _lines.clear();
    notifyListeners();
  }
}
