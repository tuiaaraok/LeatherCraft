import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:leather_craft/hive/hive_boxes.dart';
import 'package:leather_craft/hive/model/material_model.dart';
import 'package:leather_craft/hive/model/project_model.dart';
import 'package:leather_craft/page/add_new_material_page.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';

import '../widgets/widget.dart';

class AddProjectPage extends StatefulWidget {
  const AddProjectPage({super.key});

  @override
  State<AddProjectPage> createState() => _AddProjectPageState();
}

class _AddProjectPageState extends State<AddProjectPage>
    with WidgetsBindingObserver {
  double bottomInset = 0;
  MenuElem status = MenuElem(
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
  List<FormFieldConfig> quantityConfig = [
    FormFieldConfig(
      controller: TextEditingController(),
      title: "Quantity",
      keyboardType: TextInputType.number,
      icon: Text("m2", style: textStyleFieldHint),
    ),
  ];
  FormFieldConfig projectName = FormFieldConfig(
    controller: TextEditingController(),
    title: "Project name",
  );
  FormFieldConfig startDate = FormFieldConfig(
    controller: TextEditingController(),
    title: "Start date",
    keyboardType: TextInputType.datetime,
    inputFormat: [MaskTextInputFormatter(mask: "##/##/####")],
  );

  List<MenuElem<MaterialModel>> skin = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    // Инициализируем первый элемент кожи
    skin.add(
      MenuElem<MaterialModel>(
        listElements:
            Hive.box<MaterialModel>(HiveBoxes.materialModel).values.toList(),
      ),
    );

    projectName.controller.addListener(() => setState(() {}));
    startDate.controller.addListener(() => setState(() {}));
    for (final config in quantityConfig) {
      config.controller.addListener(() => setState(() {}));
    }
  }

  @override
  void didChangeMetrics() {
    setState(() {
      bottomInset = MediaQuery.of(context).viewInsets.bottom;
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  bool get isValid {
    // Check main fields
    final basicFieldsValid =
        startDate.controller.text.isNotEmpty &&
        projectName.controller.text.isNotEmpty;

    // Check all quantity fields
    final quantitiesValid = quantityConfig.every(
      (config) =>
          config.controller.text.isNotEmpty &&
          int.tryParse(config.controller.text) != null,
    );

    // Check all skins are selected
    final skinsValid = skin.every((s) => s.selectedElem != null);

    // Check status is selected
    final statusValid = status.selectedElem != null;

    return basicFieldsValid && quantitiesValid && skinsValid && statusValid;
  }

  void _saveProject() {
    if (!isValid) return;

    // Создаем список материалов с обновленными quantity
    final List<MaterialModel> materials = [];
    for (int i = 0; i < skin.length; i++) {
      final selectedMaterial = skin[i].selectedElem!;
      final quantity = int.tryParse(quantityConfig[i].controller.text) ?? 0;

      materials.add(
        MaterialModel(
          skinName: selectedMaterial.skinName,
          quantity: quantity,
          pricePer: selectedMaterial.pricePer,
        ),
      );
    }

    final project = ProjectModel(
      leather: materials,
      projectName: projectName.controller.text,
      startDate: startDate.controller.text,
      status: status.selectedElem!,
    );

    Hive.box<ProjectModel>(HiveBoxes.projectModel).add(project);
    Navigator.pop(context);
  }

  void _addNewSkin() {
    setState(() {
      skin.add(
        MenuElem<MaterialModel>(
          listElements:
              Hive.box<MaterialModel>(HiveBoxes.materialModel).values.toList(),
        ),
      );

      FormFieldConfig quantityConfigNew = FormFieldConfig(
        controller: TextEditingController(),
        title: "Quantity",
        keyboardType: TextInputType.number,
        icon: Text("m2", style: textStyleFieldHint),
      );

      quantityConfigNew.controller.addListener(() => setState(() {}));
      quantityConfig.add(quantityConfigNew);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: IntrinsicHeight(
                  child: Column(
                    children: [
                      MainAppBar(title: "Add a project"),
                      SizedBox(height: 40.h),
                      FormWidget.textFieldForm(projectName),
                      SizedBox(height: 15.h),
                      FormWidget.textFieldForm(startDate),
                      SizedBox(height: 15.h),
                      DropMenuWidget(
                        title: "Status",
                        menu: status,
                        hint: "Choose",
                      ),

                      for (int i = 0; i < skin.length; i++) ...[
                        SizedBox(height: 15.h),
                        DropMenuWidget(
                          title: "Skin",
                          hint: "Choose",
                          menu: skin[i],
                          onAddNew: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute<MaterialModel>(
                                builder:
                                    (BuildContext context) =>
                                        AddNewMaterialPage(),
                              ),
                            ).then((newMaterial) {
                              if (newMaterial != null) {
                                setState(() {
                                  // Обновляем все списки с новым материалом
                                  for (var skinElem in skin) {
                                    skinElem.listElements.add(newMaterial);
                                  }
                                });
                              }
                            });
                          },
                          itemToString: (material) => material.skinName,
                          onChanged: (value) {
                            if (value != null) {
                              quantityConfig[i].controller.text =
                                  value.quantity.toString();
                              setState(() {});
                            }
                          },
                        ),
                        SizedBox(height: 15.h),
                        FormWidget.textFieldIcon(quantityConfig[i]),
                      ],

                      SizedBox(height: 25.h),
                      GestureDetector(
                        onTap: _addNewSkin,
                        child: Container(
                          width: 124.w,
                          height: 42.h,
                          decoration: mainBtnDecoration,
                          child: Center(
                            child: Text(
                              "+ Add skin",
                              style: GoogleFonts.commissioner(
                                color: Colors.white,
                                fontSize: 18.sp,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Spacer(),
                      GestureDetector(
                        onTap: _saveProject,
                        child: Container(
                          margin: EdgeInsets.only(top: bottomInset),
                          width: 322.w,
                          height: 60.h,
                          decoration:
                              isValid
                                  ? mainBtnDecoration
                                  : mainBtnDecoration.copyWith(
                                    color: Colors.grey,
                                  ),
                          child: Center(
                            child: Text(
                              "Save",
                              style: GoogleFonts.commissioner(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                                fontSize: 22.sp,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
