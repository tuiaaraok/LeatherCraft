import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:leather_craft/hive/hive_boxes.dart';
import 'package:leather_craft/hive/model/job_model.dart';
import 'package:leather_craft/hive/model/material_model.dart';
import 'package:leather_craft/hive/model/project_model.dart';
import 'package:leather_craft/widgets/widget.dart';

class AnalyticsPage extends StatefulWidget {
  const AnalyticsPage({super.key});

  @override
  State<AnalyticsPage> createState() => _AnalyticsPageState();
}

class _AnalyticsPageState extends State<AnalyticsPage> {
  String currentView = "Income by projects";

  // Метод для расчета дохода по всем проектам
  List<Map<String, String>> _calculateIncomeByProjects() {
    final projectsBox = Hive.box<ProjectModel>(HiveBoxes.projectModel);
    final jobsBox = Hive.box<JobModel>(HiveBoxes.jobModel);
    final List<Map<String, String>> incomeList = [];

    // Создаем карты для хранения доходов
    final Map<String, double> jobIncome = {}; // Доход от работ
    final Map<String, double> materialIncome =
        {}; // Доход от материалов (только завершенные проекты)

    // Считаем доход от JobModel
    for (final job in jobsBox.values) {
      final projectName = job.project.projectName;
      jobIncome.update(
        projectName,
        (value) => value + job.costOfWork,
        ifAbsent: () => job.costOfWork,
      );
    }

    // Считаем стоимость материалов для завершенных проектов
    for (final project in projectsBox.values) {
      if (project.status == "Completed") {
        double materialCost = 0;
        for (final material in project.leather) {
          materialCost += material.quantity * material.pricePer;
        }
        materialIncome[project.projectName] = materialCost;
      }
    }

    // Объединяем доходы
    final allProjectNames = {...jobIncome.keys, ...materialIncome.keys};

    for (final projectName in allProjectNames) {
      final jobEarnings = jobIncome[projectName] ?? 0;
      final materialCost = materialIncome[projectName] ?? 0;
      final total = jobEarnings + materialCost;

      String subtitle;
      if (jobEarnings > 0 && materialCost > 0) {
        subtitle =
            '\$${total.toStringAsFixed(2)} (job: \$${jobEarnings.toStringAsFixed(2)} + materials: \$${materialCost.toStringAsFixed(2)})';
      } else if (jobEarnings > 0) {
        subtitle = '\$${total.toStringAsFixed(2)} (job only)';
      } else {
        subtitle = '\$${total.toStringAsFixed(2)} (materials only)';
      }

      incomeList.add({
        "title": 'Project: $projectName',
        "subtitle": total.toStringAsFixed(2),
      });
    }

    return incomeList;
  }

  // Метод для расчета общего дохода
  double _calculateTotalIncome() {
    final incomeByProjects = _calculateIncomeByProjects();
    double total = 0;

    for (final project in incomeByProjects) {
      // Извлекаем числовое значение из строки (убираем $ и текст в скобках)
      final subtitle = project["subtitle"]!;
      final match = RegExp(r'\$([\d.]+)').firstMatch(subtitle);
      if (match != null) {
        total += double.parse(match.group(1)!);
      }
    }

    return total;
  }

  // Метод для расчета остатков материалов
  List<Map<String, String>> _calculateSkinReserves() {
    final materialsBox = Hive.box<MaterialModel>(HiveBoxes.materialModel);
    final projectsBox = Hive.box<ProjectModel>(HiveBoxes.projectModel);
    final List<Map<String, String>> reservesList = [];

    // Создаем карту для хранения общего количества каждого материала
    final Map<String, int> totalMaterials = {};
    final Map<String, int> usedMaterials = {};

    // Считаем общее количество каждого материала
    for (final material in materialsBox.values) {
      totalMaterials.update(
        material.skinName,
        (value) => value + material.quantity,
        ifAbsent: () => material.quantity,
      );
    }

    // Считаем использованное количество каждого материала во всех проектах
    for (final project in projectsBox.values) {
      for (final material in project.leather) {
        usedMaterials.update(
          material.skinName,
          (value) => value + material.quantity,
          ifAbsent: () => material.quantity,
        );
      }
    }

    // Рассчитываем остатки для каждого материала
    for (final materialName in totalMaterials.keys) {
      final int total = totalMaterials[materialName]!;
      final int used = usedMaterials[materialName] ?? 0;
      final int remaining = total - used;

      reservesList.add({
        "title": materialName,
        "subtitle": '$used out of $total units remaining',
      });
    }

    return reservesList;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ValueListenableBuilder<Box<dynamic>>(
        valueListenable: Hive.box<JobModel>(HiveBoxes.jobModel).listenable(),
        builder: (context, jobBox, _) {
          return ValueListenableBuilder<Box<dynamic>>(
            valueListenable:
                Hive.box<ProjectModel>(HiveBoxes.projectModel).listenable(),
            builder: (context, projectBox, _) {
              return ValueListenableBuilder<Box<dynamic>>(
                valueListenable:
                    Hive.box<MaterialModel>(
                      HiveBoxes.materialModel,
                    ).listenable(),
                builder: (context, materialBox, _) {
                  final incomeByProjects = _calculateIncomeByProjects();
                  final skinReservesProjects = _calculateSkinReserves();
                  final totalIncome = _calculateTotalIncome();

                  return SingleChildScrollView(
                    child: Column(
                      children: [
                        MainAppBar(title: "Analytics"),
                        SizedBox(height: 24.h),

                        // Показываем общий доход
                        if (currentView == "Income by projects")
                          SizedBox(
                            width: 365.w,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children:
                                  ["Income by projects", "Skin reserves"].map((
                                    toElement,
                                  ) {
                                    return GestureDetector(
                                      onTap: () {
                                        setState(() {
                                          currentView = toElement;
                                        });
                                      },
                                      child: Container(
                                        width: 177.w,
                                        height: 40.h,
                                        decoration:
                                            currentView == toElement
                                                ? BoxDecoration(
                                                  color: containerMainColor,
                                                  border: Border.all(
                                                    color: containerBorderColor,
                                                    width: 2.w,
                                                  ),
                                                  borderRadius:
                                                      BorderRadius.all(
                                                        Radius.circular(8.r),
                                                      ),
                                                )
                                                : BoxDecoration(
                                                  color: Colors.white,
                                                  border: Border.all(
                                                    color: containerBorderColor,
                                                    width: 2.w,
                                                  ),
                                                  borderRadius:
                                                      BorderRadius.all(
                                                        Radius.circular(8.r),
                                                      ),
                                                ),
                                        child: Center(
                                          child: Text(
                                            toElement,
                                            style: GoogleFonts.commissioner(
                                              fontSize: 16.sp,
                                              color:
                                                  currentView == toElement
                                                      ? Colors.white
                                                      : Colors.black,
                                            ),
                                          ),
                                        ),
                                      ),
                                    );
                                  }).toList(),
                            ),
                          ),
                        SizedBox(height: 20.h),

                        if (currentView == "Income by projects") ...[
                          if (incomeByProjects.isEmpty)
                            Padding(
                              padding: EdgeInsets.only(top: 50.h),
                              child: Column(
                                children: [
                                  Text(
                                    "No projects with income data",
                                    style: GoogleFonts.commissioner(
                                      fontSize: 18.sp,
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                  SizedBox(height: 10.h),
                                  Text(
                                    "Add jobs to projects to see income data",
                                    style: GoogleFonts.commissioner(
                                      fontSize: 14.sp,
                                      fontWeight: FontWeight.w400,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          else
                            ...incomeByProjects.map((toElement) {
                              return AnalyticsElemWidget(
                                title: toElement["title"] ?? "",
                                subtitle: toElement["subtitle"] ?? "",
                              );
                            }),
                        ] else ...[
                          if (skinReservesProjects.isEmpty)
                            Padding(
                              padding: EdgeInsets.only(top: 50.h),
                              child: Text(
                                "No materials data available",
                                style: GoogleFonts.commissioner(
                                  fontSize: 18.sp,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            )
                          else
                            ...skinReservesProjects.map((toElement) {
                              return AnalyticsElemWidget(
                                title: toElement["title"] ?? "",
                                subtitle: toElement["subtitle"] ?? "",
                              );
                            }),
                        ],
                      ],
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}

class AnalyticsElemWidget extends StatelessWidget {
  const AnalyticsElemWidget({
    super.key,
    required this.title,
    required this.subtitle,
  });

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 365.w,
      margin: EdgeInsets.only(top: 16.h),
      padding: EdgeInsets.symmetric(
        horizontal: 11.w,
        vertical: 15.h,
      ).copyWith(right: 13.w),
      decoration: cardConainerDecoration,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Text(
              title,
              style: GoogleFonts.commissioner(
                fontSize: 18.sp,
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
          Flexible(
            child: Text(
              subtitle,
              style: GoogleFonts.commissioner(
                fontSize: 18.sp,
                fontWeight: FontWeight.w400,
              ),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }
}
