import 'widget.dart';

// ignore: must_be_immutable
class MainAppBar extends StatelessWidget {
  MainAppBar({super.key, this.iconSize = 30, required this.title});
  String title;
  int iconSize;
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 130.h,
      alignment: Alignment.topCenter,
      decoration: BoxDecoration(
        color: Color(0xFF32733F),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(14.r),
          bottomRight: Radius.circular(14.r),
        ),
      ),
      child: Container(
        width: 380.w,
        height: 119.h,
        alignment: Alignment.topCenter,
        padding: EdgeInsets.symmetric(
          horizontal: 26.w,
          vertical: 0,
        ).copyWith(top: MediaQuery.paddingOf(context).top),

        decoration: BoxDecoration(
          borderRadius: BorderRadius.only(
            bottomLeft: Radius.circular(14.r),
            bottomRight: Radius.circular(14.r),
          ),
          border: Border(
            bottom: BorderSide(color: Colors.white, width: 2.w),
            left: BorderSide(color: Colors.white, width: 2.w),
            right: BorderSide(color: Colors.white, width: 2.w),
          ),
        ),
        child: Row(
          children: [
            GestureDetector(
              onTap: () {
                Navigator.pop(context);
              },
              child: Icon(Icons.arrow_back, color: Colors.white, size: 30.w),
            ),
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(right: 30.w),

                child: Text(
                  textAlign: TextAlign.center,
                  title,
                  style: textStyleAppBar,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
