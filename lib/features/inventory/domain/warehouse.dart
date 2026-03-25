import 'package:hive/hive.dart';

part 'warehouse.g.dart';

@HiveType(typeId: 3)
class Warehouse extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final String location;

  Warehouse({
    required this.id,
    required this.name,
    required this.location,
  });
}
