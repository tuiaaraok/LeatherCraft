import 'package:hive_flutter/hive_flutter.dart';
import 'package:leather_craft/hive/hive_boxes.dart';
import 'package:leather_craft/hive/model/job_model.dart';
import 'package:leather_craft/hive/model/project_model.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';

import '../widgets/widget.dart';

class AddNewJobPage extends StatefulWidget {
  const AddNewJobPage({super.key});

  @override
  State<AddNewJobPage> createState() => _AddNewJobPageState();
}

class _AddNewJobPageState extends State<AddNewJobPage>
    with WidgetsBindingObserver {
  double bottomInset = 0;
  FormFieldConfig stage = FormFieldConfig(
    controller: TextEditingController(),
    title: "Stage",
    hint: "Enter stage",
  );
  FormFieldConfig date = FormFieldConfig(
    controller: TextEditingController(),
    title: "Date",
    keyboardType: TextInputType.datetime,
    inputFormat: [MaskTextInputFormatter(mask: "##/##/####")],
  );
  FormFieldConfig costOfWork = FormFieldConfig(
    controller: TextEditingController(),
    title: "Cost of work",
    keyboardType: TextInputType.datetime,
    icon: Text("\$", style: textStyleFieldHint),
  );
  MenuElem<ProjectModel> project = MenuElem(listElements: []);
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    costOfWork.controller.addListener(() => setState(() {}));
    date.controller.addListener(() => setState(() {}));
    stage.controller.addListener(() => setState(() {}));
    project.listElements =
        Hive.box<ProjectModel>(HiveBoxes.projectModel).values.toList();
  }

  bool get isValid {
    return date.controller.text.isNotEmpty &&
        stage.controller.text.isNotEmpty &&
        costOfWork.controller.text.isNotEmpty &&
        project.selectedElem != null;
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
                      MainAppBar(title: "Add new job"),
                      SizedBox(height: 40.h),
                      DropMenuWidget(
                        title: "Project",
                        menu: project,
                        hint: "Choose",
                        itemToString: (p0) => p0.projectName,
                      ),
                      SizedBox(height: 15.h),
                      FormWidget.textFieldForm(date),
                      SizedBox(height: 15.h),
                      FormWidget.textFieldForm(stage),

                      SizedBox(height: 15.h),
                      FormWidget.textFieldIcon(costOfWork),
                      SizedBox(height: 25.h),

                      Spacer(),
                      GestureDetector(
                        onTap: () {
                          if (isValid) {
                            Hive.box<JobModel>(HiveBoxes.jobModel).add(
                              JobModel(
                                costOfWork:
                                    double.tryParse(
                                      costOfWork.controller.text,
                                    ) ??
                                    0.0,
                                dateTime: date.controller.text,
                                project: project.selectedElem!,
                                stage: stage.controller.text,
                              ),
                            );
                            Navigator.pop(context);
                          }
                        },
                        child: Container(
                          margin: EdgeInsets.only(top: bottomInset),
                          width: 322.w,
                          height: 60.h,
                          decoration: mainBtnDecoration,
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
