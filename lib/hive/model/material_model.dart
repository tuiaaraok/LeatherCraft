import 'package:hive/hive.dart';
part 'material_model.g.dart';

@HiveType(typeId: 2)
class MaterialModel {
  @HiveField(0)
  String skinName;
  @HiveField(1)
  int quantity;
  @HiveField(2)
  double pricePer;
  MaterialModel({
    required this.skinName,
    required this.quantity,
    required this.pricePer,
  });
}
