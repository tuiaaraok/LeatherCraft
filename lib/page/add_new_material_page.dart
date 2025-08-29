import 'package:hive_flutter/hive_flutter.dart';
import 'package:leather_craft/hive/hive_boxes.dart';
import 'package:leather_craft/hive/model/material_model.dart';

import '../widgets/widget.dart';

class AddNewMaterialPage extends StatefulWidget {
  const AddNewMaterialPage({super.key});

  @override
  State<AddNewMaterialPage> createState() => _AddNewMaterialPageState();
}

class _AddNewMaterialPageState extends State<AddNewMaterialPage>
    with WidgetsBindingObserver {
  double bottomInset = 0;
  FormFieldConfig quantity = FormFieldConfig(
    controller: TextEditingController(),
    title: "Quantity",
    keyboardType: TextInputType.datetime,
    icon: Text("m2", style: textStyleFieldHint),
  );
  FormFieldConfig pricePer = FormFieldConfig(
    controller: TextEditingController(),
    title: "Price per m2",
    keyboardType: TextInputType.datetime,
    icon: Text("\$", style: textStyleFieldHint),
  );
  TextEditingController skinName = TextEditingController();
  MenuElem menuElem = MenuElem(listElements: []);
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    menuElem.listElements =
        Hive.box<MaterialModel>(
          HiveBoxes.materialModel,
        ).values.map((toElement) => toElement.skinName).toList();
  }

  bool get isValid {
    return quantity.controller.text.isNotEmpty &&
        pricePer.controller.text.isNotEmpty &&
        skinName.text.isNotEmpty;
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
                      MainAppBar(title: "Add new material"),
                      SizedBox(height: 40.h),
                      DropMenuWidget(
                        controller: skinName,
                        title: "Skin name",
                        menu: menuElem,
                        hint: "Choose",
                      ),

                      SizedBox(height: 15.h),
                      FormWidget.textFieldIcon(quantity),
                      SizedBox(height: 15.h),
                      FormWidget.textFieldIcon(pricePer),
                      SizedBox(height: 25.h),

                      Spacer(),
                      GestureDetector(
                        onTap: () {
                          if (isValid) {
                            Hive.box<MaterialModel>(
                              HiveBoxes.materialModel,
                            ).add(
                              MaterialModel(
                                skinName: skinName.text,
                                quantity:
                                    int.tryParse(quantity.controller.text) ?? 0,
                                pricePer:
                                    double.tryParse(quantity.controller.text) ??
                                    0,
                              ),
                            );
                            Navigator.pop(
                              context,
                              MaterialModel(
                                skinName: skinName.text,
                                quantity:
                                    int.tryParse(quantity.controller.text) ?? 0,
                                pricePer:
                                    double.tryParse(pricePer.controller.text) ??
                                    0,
                              ),
                            );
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
