import 'them.dart'; // или напрямую my_color.dart, если нужны цвета

TextStyle get textStyleField => GoogleFonts.commissioner(
  fontSize: 20.sp,
  fontWeight: FontWeight.w400,
  color: textFieldColor,
);
TextStyle get textStyleFieldHint => GoogleFonts.commissioner(
  fontSize: 20.sp,
  fontWeight: FontWeight.w400,
  color: hintColor,
);

TextStyle get textStyleFieldTitle => GoogleFonts.commissioner(
  fontSize: 20.sp,
  fontWeight: FontWeight.w400,
  color: textFieldColor,
);
TextStyle get textStyleInformationTitle => TextStyle(
  fontSize: 18.sp,
  fontWeight: FontWeight.w700,
  color: textInformationColor,
);
TextStyle get textStyleAppBar => GoogleFonts.commissioner(
  color: Colors.white,
  fontSize: 22.sp,
  fontWeight: FontWeight.w600,
);
TextStyle get textStyleInformationSubTitle => TextStyle(
  fontSize: 16.sp,
  fontWeight: FontWeight.w500,
  color: textInformationColor,
);

TextStyle get textStyleCreateBtn => GoogleFonts.commissioner(
  color: Colors.white,
  fontSize: 22.sp,
  fontWeight: FontWeight.w600,
);
