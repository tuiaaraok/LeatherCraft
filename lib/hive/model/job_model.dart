import 'package:leather_craft/hive/model/project_model.dart';
import 'package:hive/hive.dart';
part 'job_model.g.dart';

@HiveType(typeId: 1)
class JobModel {
  @HiveField(0)
  ProjectModel project;
  @HiveField(1)
  String dateTime;
  @HiveField(2)
  String stage;
  @HiveField(3)
  double costOfWork;
  JobModel({
    required this.costOfWork,
    required this.dateTime,
    required this.project,
    required this.stage,
  });
}
