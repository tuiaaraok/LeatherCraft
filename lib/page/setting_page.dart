import 'package:leather_craft/widgets/btn_widget.dart';
import 'package:leather_craft/widgets/widget.dart';

class SettingPage extends StatefulWidget {
  const SettingPage({super.key});

  @override
  State<SettingPage> createState() => _SettingPageState();
}

class _SettingPageState extends State<SettingPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF3E7D1),
      body: Column(
        children: [
          MainAppBar(title: "Settings"),

          SizedBox(height: 31.h),
          SizedBox(
            height: 276.h,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                MainBtnWiget(onTap: () {}, title: "Contact us"),
                MainBtnWiget(onTap: () {}, title: "Privacy policy"),
                MainBtnWiget(onTap: () {}, title: "Rate us"),
              ],
            ),
          ),
          SizedBox(height: 48.h),
          SizedBox(
            width: 316.w,
            child: Text(
              textAlign: TextAlign.center,
              "LeatherCraft Pro is your indispensable assistant in the world of leather crafting. Manage blanks, materials, sketches and orders, revealing your creative potential and increasing your income!",
              style: GoogleFonts.commissioner(
                fontSize: 16.sp,
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
          Spacer(),

          Image.asset("assets/menu.png", width: double.infinity, height: 241.h),
        ],
      ),
    );
  }
}
