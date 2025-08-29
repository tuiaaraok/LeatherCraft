import 'widget.dart';

// ignore: must_be_immutable
class MainBtnWiget extends StatelessWidget {
  MainBtnWiget({super.key, required this.title, required this.onTap});
  String title;
  Function() onTap;
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(11.w),
        width: 316.w,
        height: 82.h,
        decoration: mainBtnDecoration,
        child: Container(
          decoration: BoxDecoration(
            border: Border.all(width: 2.w, color: containerBorderColor),
            borderRadius: BorderRadius.all(Radius.circular(14.r)),
          ),
          child: Center(child: Text(title, style: textStyleCreateBtn)),
        ),
      ),
    );
  }
}

// ignore: must_be_immutable
class CreateBtnWidget extends StatelessWidget {
  CreateBtnWidget({
    super.key,
    required this.isValid,
    this.title = "SAVE",
    required this.onTap,
  });
  String title;
  bool isValid;
  Function() onTap;
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 322.w,
      height: 60.h,
      decoration: createBtnDecoration(isValid),
      child: Center(child: Text(title, style: textStyleCreateBtn)),
    );
  }
}
