import 'package:leather_craft/page/aanalytics_page.dart';
import 'package:leather_craft/page/history_of_works_page.dart';
import 'package:leather_craft/page/projects_overview_page.dart';
import 'package:leather_craft/page/setting_page.dart';
import 'package:leather_craft/page/stocks_page.dart';
import 'package:leather_craft/widgets/btn_widget.dart';
import 'package:leather_craft/widgets/widget.dart';

class MenuPage extends StatefulWidget {
  const MenuPage({super.key});

  @override
  State<MenuPage> createState() => _MenuPageState();
}

class _MenuPageState extends State<MenuPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          // AddMainAppBar(title: "Projects overview"),
          Image.asset("assets/menu.png", width: double.infinity, height: 241.h),
          SizedBox(height: 64.h),
          SizedBox(
            height: 470.h,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                MainBtnWiget(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder:
                            (BuildContext context) =>
                                const ProjectsOverviewPage(),
                      ),
                    );
                  },
                  title: "Projects overview",
                ),
                MainBtnWiget(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (BuildContext context) => const StocksPage(),
                      ),
                    );
                  },
                  title: "Stocks",
                ),
                MainBtnWiget(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder:
                            (BuildContext context) =>
                                const HistoryOfWorksPage(),
                      ),
                    );
                  },
                  title: "History of works",
                ),
                MainBtnWiget(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder:
                            (BuildContext context) => const AnalyticsPage(),
                      ),
                    );
                  },
                  title: "Analytics",
                ),
                MainBtnWiget(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (BuildContext context) => const SettingPage(),
                      ),
                    );
                  },
                  title: "Settings",
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
