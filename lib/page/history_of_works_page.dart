import 'package:flutter_svg/flutter_svg.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:leather_craft/hive/hive_boxes.dart';
import 'package:leather_craft/hive/model/job_model.dart';
import 'package:leather_craft/page/add_new_job_page.dart';

import '../widgets/widget.dart';

class HistoryOfWorksPage extends StatefulWidget {
  const HistoryOfWorksPage({super.key});

  @override
  State<HistoryOfWorksPage> createState() => _HistoryOfWorksPageState();
}

class _HistoryOfWorksPageState extends State<HistoryOfWorksPage> {
  FormFieldConfig serach = FormFieldConfig(
    width: 365,
    title: "",
    hint: "Serach",
    controller: TextEditingController(),
    icon: SvgPicture.asset("assets/icons/search.svg"),
  );
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    serach.controller.addListener(() => setState(() {}));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: GestureDetector(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute<void>(
              builder: (BuildContext context) => const AddNewJobPage(),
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
      body: ValueListenableBuilder<Box<JobModel>>(
        valueListenable: Hive.box<JobModel>(HiveBoxes.jobModel).listenable(),
        builder: (context, box, _) {
          final totalList = box.values.where(
            (e) => e.project.projectName.toLowerCase().contains(
              serach.controller.text.toLowerCase(),
            ),
          );
          return SingleChildScrollView(
            child: Column(
              children: [
                MainAppBar(title: "History of works"),
                FormWidget.textFieldIcon(serach),
                ...totalList.map(
                  (e) => Container(
                    width: 365.w,
                    margin: EdgeInsets.only(top: 20.h),
                    padding: EdgeInsets.symmetric(
                      horizontal: 12.w,
                      vertical: 15.h,
                    ),
                    decoration: cardConainerDecoration,
                    child: Column(
                      children: [
                        HistoryElementWidget(
                          title: "Project:",
                          subTitle: e.project.projectName,
                        ),

                        SizedBox(height: 3.h),
                        HistoryElementWidget(
                          title: "Date:",
                          subTitle: e.dateTime,
                        ),
                        SizedBox(height: 3.h),
                        HistoryElementWidget(
                          title: "Stage:",
                          subTitle: e.stage,
                        ),
                        SizedBox(height: 3.h),
                        HistoryElementWidget(
                          title: "Price:",
                          subTitle: '${e.costOfWork}\$',
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class HistoryElementWidget extends StatelessWidget {
  const HistoryElementWidget({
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
          ),
        ),
      ],
    );
  }
}
