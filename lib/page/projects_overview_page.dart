import 'dart:math' as math;
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:leather_craft/hive/hive_boxes.dart';
import 'package:leather_craft/hive/model/project_model.dart';
import 'package:leather_craft/page/add_project_page.dart';
import '../widgets/widget.dart';

class ProjectsOverviewPage extends StatefulWidget {
  const ProjectsOverviewPage({super.key});

  @override
  State<ProjectsOverviewPage> createState() => _ProjectsOverviewPageState();
}

class _ProjectsOverviewPageState extends State<ProjectsOverviewPage> {
  final MenuElem<String> filterMenu = MenuElem<String>(
    selectedElem: "Filter by",
    listElements: [
      "Filter by",
      "Planned",
      "In Progress",
      "Under Review",
      "Completed",
      "Canceled",
      "Paused",
      "Pending",
      "Archived",
    ],
  );

  // Ключи для каждого проекта (для сохранения состояния)
  final Map<int, GlobalKey> _projectKeys = {};

  Widget _buildDropdown(
    MenuElem<String> elem, {
    double widthText = 18,
    VoidCallback? onChanged,
  }) {
    return DropdownButtonHideUnderline(
      child: DropdownButton2<String>(
        value: elem.selectedElem,
        onChanged: (value) {
          if (value != null) {
            setState(() => elem.selectedElem = value);
            onChanged?.call(); // Вызываем callback при изменении
          }
        },
        onMenuStateChange: (isOpen) => setState(() => elem.isOpen = isOpen),
        customButton: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                elem.selectedElem.toString(),
                style: GoogleFonts.commissioner(
                  fontSize: widthText.sp,
                  fontWeight: FontWeight.w400,
                  color: Colors.black,
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.only(top: 5.h),
              child: Transform.rotate(
                angle: elem.isOpen ? math.pi : 0,
                child: SvgPicture.asset(
                  "assets/icons/arrow-down.svg",
                  width: 24.w,
                ),
              ),
            ),
          ],
        ),
        items:
            elem.listElements.map((item) {
              return DropdownMenuItem<String>(
                value: item,
                child: SizedBox(
                  width: 355.w,
                  height: 50.h,
                  child: Center(
                    child: Text(
                      item,
                      style: TextStyle(color: Colors.black, fontSize: 18.sp),
                    ),
                  ),
                ),
              );
            }).toList(),
        dropdownStyleData: DropdownStyleData(
          width: 361.w,
          maxHeight: 300.h,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(4),
            color: Colors.white,
          ),
          offset: Offset(-15.w, 0),
        ),
        menuItemStyleData: MenuItemStyleData(
          customHeights: List.filled(elem.listElements.length, 50.h),
          padding: EdgeInsets.only(top: 5.h, left: 10.w, right: 10.w),
        ),
      ),
    );
  }

  // Метод для обновления статуса проекта в Hive
  void _updateProjectStatus(int index, String newStatus) {
    final box = Hive.box<ProjectModel>(HiveBoxes.projectModel);
    final project = box.getAt(index);
    if (project != null) {
      final updatedProject = ProjectModel(
        leather: project.leather,
        projectName: project.projectName,
        startDate: project.startDate,
        status: newStatus,
      );
      box.putAt(index, updatedProject);
    }
  }

  // Метод для фильтрации проектов
  List<ProjectModel> _filterProjects(List<ProjectModel> allProjects) {
    if (filterMenu.selectedElem == "Filter by") {
      return allProjects; // Показываем все проекты
    }

    // Фильтруем проекты по выбранному статусу
    return allProjects
        .where((project) => project.status == filterMenu.selectedElem)
        .toList();
  }

  Widget _buildProjectCard(ProjectModel project, int index) {
    // Создаем ключ для каждого проекта, если его еще нет
    _projectKeys.putIfAbsent(index, () => GlobalKey());

    // Calculate total leather quantity and price
    double totalQuantity = 0;
    double totalPrice = 0;

    for (final material in project.leather) {
      totalQuantity += material.quantity.toDouble();
      totalPrice += material.quantity * material.pricePer;
    }

    // Создаем MenuElem для статуса этого конкретного проекта
    final statusMenu = MenuElem<String>(
      selectedElem: project.status,
      listElements: [
        "Planned",
        "In Progress",
        "Under Review",
        "Completed",
        "Canceled",
        "Paused",
        "Pending",
        "Archived",
      ],
    );

    return Container(
      key: _projectKeys[index],
      width: 365.w,
      margin: EdgeInsets.only(top: 20.h),
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 15.h),
      decoration: cardConainerDecoration,
      child: Column(
        children: [
          ProjectElementWidget(
            title: "Project:",
            subTitle: project.projectName,
          ),
          SizedBox(height: 3.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Status:",
                style: GoogleFonts.commissioner(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w400,
                ),
              ),
              Flexible(
                child: _buildDropdown(
                  statusMenu,
                  onChanged: () {
                    // Обновляем статус проекта в Hive
                    _updateProjectStatus(
                      index,
                      statusMenu.selectedElem.toString(),
                    );
                  },
                ),
              ),
            ],
          ),
          SizedBox(height: 3.h),
          ProjectElementWidget(
            title: "Leather:",
            subTitle: '${totalQuantity.toStringAsFixed(0)}m²',
          ),
          SizedBox(height: 3.h),
          ProjectElementWidget(
            title: "Price:",
            subTitle: '\$${totalPrice.toStringAsFixed(2)}',
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: GestureDetector(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute<void>(
              builder: (BuildContext context) => const AddProjectPage(),
            ),
          );
        },
        child: Container(
          width: 60.w,
          height: 61.h,
          decoration: BoxDecoration(
            color: containerMainColor,
            shape: BoxShape.circle,
          ),
          child: Center(child: SvgPicture.asset("assets/icons/add.svg")),
        ),
      ),
      body: ValueListenableBuilder<Box<ProjectModel>>(
        valueListenable:
            Hive.box<ProjectModel>(HiveBoxes.projectModel).listenable(),
        builder: (context, box, _) {
          final allProjects = box.values.toList();
          final filteredProjects = _filterProjects(allProjects);

          return SingleChildScrollView(
            child: Column(
              children: [
                MainAppBar(title: "Projects overview"),
                SizedBox(height: 20.h),
                SizedBox(
                  width: 365.w,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        height: 40.h,
                        padding: EdgeInsets.symmetric(horizontal: 20.w),
                        decoration: textFieldDecoration,
                        child: _buildDropdown(
                          filterMenu,
                          widthText: 16,
                          onChanged: () {
                            // При изменении фильтра перестраиваем UI
                            setState(() {});
                          },
                        ),
                      ),
                    ],
                  ),
                ),

                // Показываем информацию о фильтре
                if (filterMenu.selectedElem != "Filter by")
                  Padding(
                    padding: EdgeInsets.only(top: 10.h),
                    child: Text(
                      "Filtered by: ${filterMenu.selectedElem}",
                      style: GoogleFonts.commissioner(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w400,
                        color: Colors.grey,
                      ),
                    ),
                  ),

                // Display projects or empty state
                if (filteredProjects.isEmpty)
                  Padding(
                    padding: EdgeInsets.only(top: 50.h),
                    child: Column(
                      children: [
                        Text(
                          filterMenu.selectedElem == "Filter by"
                              ? "No projects yet"
                              : "No projects with status: ${filterMenu.selectedElem}",
                          style: GoogleFonts.commissioner(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                        if (filterMenu.selectedElem != "Filter by")
                          TextButton(
                            onPressed: () {
                              setState(() {
                                filterMenu.selectedElem = "Filter by";
                              });
                            },
                            child: Text(
                              "Clear filter",
                              style: GoogleFonts.commissioner(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w400,
                                color: Colors.blue,
                              ),
                            ),
                          ),
                      ],
                    ),
                  )
                else
                  ...filteredProjects
                      .map(
                        (project) => _buildProjectCard(
                          project,
                          allProjects.indexOf(
                            project,
                          ), // Используем оригинальный индекс
                        ),
                      )
                      .toList(),
              ],
            ),
          );
        },
      ),
    );
  }
}

class ProjectElementWidget extends StatelessWidget {
  const ProjectElementWidget({
    super.key,
    required this.title,
    required this.subTitle,
  });

  final String title;
  final String subTitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: GoogleFonts.commissioner(
            fontSize: 18.sp,
            fontWeight: FontWeight.w400,
          ),
        ),
        Flexible(
          child: Text(
            subTitle,
            style: GoogleFonts.commissioner(
              fontSize: 18.sp,
              fontWeight: FontWeight.w400,
            ),
            textAlign: TextAlign.right,
          ),
        ),
      ],
    );
  }
}
