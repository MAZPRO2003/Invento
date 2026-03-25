import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:invento/features/inventory/domain/warehouse.dart';

final warehouseProvider = StateNotifierProvider<WarehouseNotifier, List<Warehouse>>((ref) {
  final box = Hive.box<Warehouse>('warehouses');
  return WarehouseNotifier(box);
});

class WarehouseNotifier extends StateNotifier<List<Warehouse>> {
  final Box<Warehouse> _box;

  WarehouseNotifier(this._box) : super(_box.values.toList());

  void addWarehouse(Warehouse warehouse) {
    _box.put(warehouse.id, warehouse);
    state = _box.values.toList();
  }

  void updateWarehouse(Warehouse warehouse) {
    _box.put(warehouse.id, warehouse);
    state = _box.values.toList();
  }

  void deleteWarehouse(String id) {
    _box.delete(id);
    state = _box.values.toList();
  }

  Warehouse? getWarehouse(String id) {
    return _box.get(id);
  }
}
