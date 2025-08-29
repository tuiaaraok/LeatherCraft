import 'package:hive/hive.dart';
import 'package:leather_craft/hive/model/material_model.dart';
part 'project_model.g.dart';

@HiveType(typeId: 3)
class ProjectModel {
  @HiveField(0)
  String projectName;
  @HiveField(1)
  String startDate;
  @HiveField(2)
  String status;
  @HiveField(3)
  List<MaterialModel> leather;
  ProjectModel({
    required this.leather,
    required this.projectName,
    required this.startDate,
    required this.status,
  });
}
