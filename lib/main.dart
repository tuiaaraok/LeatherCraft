import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:leather_craft/hive/hive_boxes.dart';
import 'package:leather_craft/hive/model/job_model.dart';
import 'package:leather_craft/hive/model/material_model.dart';
import 'package:leather_craft/hive/model/project_model.dart';

import 'package:leather_craft/page/menu_page.dart';

import 'package:leather_craft/widgets/widget.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized;
  await Hive.initFlutter();
  Hive.registerAdapter(JobModelAdapter());
  Hive.registerAdapter(MaterialModelAdapter());
  Hive.registerAdapter(ProjectModelAdapter());
  await Hive.openBox<JobModel>(HiveBoxes.jobModel);
  await Hive.openBox<MaterialModel>(HiveBoxes.materialModel);
  await Hive.openBox<ProjectModel>(HiveBoxes.projectModel);

  await Hive.initFlutter();
  runApp(const MyApp(link: ''));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, required this.link});
  final String link;

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(402, 874),
      minTextAdapt: true,
      splitScreenMode: true,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          scaffoldBackgroundColor: backgroundColor,
          appBarTheme: const AppBarTheme(
            backgroundColor: Colors.transparent,
            systemOverlayStyle: SystemUiOverlayStyle.dark,
          ),
          colorScheme: Theme.of(
            context,
          ).colorScheme.copyWith(outline: Colors.transparent),
        ),
        home: MenuPage(),
      ),
    );
  }
}
