import 'package:material_ui/material_ui.dart';

class AppDefaults {
  static const double radius = 10;
  static const double kDimension5 = 5;
  static const double kDimension8 = 8;
  static const double kDimension10 = 10;
  static const double kDimension15 = 15;
  static const double kDimension20 = 20;
  static const double kDimension25 = 25;
  static const double kDimension30 = 30;
  static const double kDimension40 = 40;
  static const double kDimension50 = 50;

  static const EdgeInsets paddingTop10 = EdgeInsets.only(top: kDimension10);
  static const EdgeInsets paddingTop15 = EdgeInsets.only(top: kDimension15);
  static const EdgeInsets paddingTop20 = EdgeInsets.only(top: kDimension20);
  static const EdgeInsets paddingBottom10 = EdgeInsets.only(
    bottom: kDimension10,
  );
  static const EdgeInsets paddingBottom15 = EdgeInsets.only(
    bottom: kDimension15,
  );
  static const EdgeInsets paddingBottom20 = EdgeInsets.only(
    bottom: kDimension20,
  );
  static const EdgeInsets paddingLeft10 = EdgeInsets.only(left: kDimension10);
  static const EdgeInsets paddingLeft15 = EdgeInsets.only(left: kDimension15);
  static const EdgeInsets paddingLeft20 = EdgeInsets.only(left: kDimension20);
  static const EdgeInsets paddingRight10 = EdgeInsets.only(right: kDimension10);
  static const EdgeInsets paddingRight15 = EdgeInsets.only(right: kDimension15);
  static const EdgeInsets paddingRight20 = EdgeInsets.only(right: kDimension20);
  static const EdgeInsets paddingH5 = EdgeInsets.symmetric(
    horizontal: kDimension5,
  );
  static const EdgeInsets paddingH10 = EdgeInsets.symmetric(
    horizontal: kDimension10,
  );
  static const EdgeInsets paddingH15 = EdgeInsets.symmetric(
    horizontal: kDimension15,
  );
  static const EdgeInsets paddingH20 = EdgeInsets.symmetric(
    horizontal: kDimension20,
  );
  static const EdgeInsets paddingV5 = EdgeInsets.symmetric(
    vertical: kDimension5,
  );
  static const EdgeInsets paddingV10 = EdgeInsets.symmetric(
    vertical: kDimension10,
  );
  static const EdgeInsets paddingV15 = EdgeInsets.symmetric(
    vertical: kDimension15,
  );
  static const EdgeInsets paddingV20 = EdgeInsets.symmetric(
    vertical: kDimension20,
  );
  static const EdgeInsets paddingAll5 = EdgeInsets.symmetric(
    horizontal: kDimension5,
    vertical: kDimension5,
  );
  static const EdgeInsets paddingAll10 = EdgeInsets.symmetric(
    horizontal: kDimension10,
    vertical: kDimension10,
  );
  static const EdgeInsets paddingAll8 = EdgeInsets.symmetric(
    horizontal: kDimension8,
    vertical: kDimension8,
  );
  static const EdgeInsets paddingAll15 = EdgeInsets.symmetric(
    horizontal: kDimension15,
    vertical: kDimension15,
  );
  static const EdgeInsets paddingAll20 = EdgeInsets.symmetric(
    horizontal: kDimension20,
    vertical: kDimension20,
  );
  static const SizedBox kSizedBoxHeight5 = SizedBox(height: 5);
  static const SizedBox kSizedBoxHeight10 = SizedBox(height: 10);
  static const SizedBox kSizedBoxHeight15 = SizedBox(height: 15);
  static const SizedBox kSizedBoxHeight20 = SizedBox(height: 20);
  static const SizedBox kSizedBoxHeight25 = SizedBox(height: 25);
  static const SizedBox kSizedBoxHeight30 = SizedBox(height: 30);
  static const SizedBox kSizedBoxHeight35 = SizedBox(height: 35);
  static const SizedBox kSizedBoxHeight100 = SizedBox(height: 100);
  static const SizedBox kSizedBoxHeight50 = SizedBox(height: 50);

  static const SizedBox kSizedBoxWidth10 = SizedBox(width: 10);
  static const SizedBox kSizedBoxWidth5 = SizedBox(width: 5);
  static const SizedBox kSizedBoxWidth15 = SizedBox(width: 15);
  static const SizedBox kSizedBoxWidth20 = SizedBox(width: 20);

  /// Used For Border Radius
  static BorderRadius kborderRadius10 = BorderRadius.circular(radius);
  static BorderRadius kborderRadius15 = BorderRadius.circular(15);
  static BorderRadius kborderRadius20 = BorderRadius.circular(20);

  /// Used For Bottom Sheet
  static BorderRadius bottomSheetRadius = const BorderRadius.only(
    topLeft: Radius.circular(radius),
    topRight: Radius.circular(radius),
  );

  /// Used For Top Sheet
  static BorderRadius topSheetRadius = const BorderRadius.only(
    bottomLeft: Radius.circular(radius),
    bottomRight: Radius.circular(radius),
  );

  /// Default Box Shadow used for containers
  static List<BoxShadow> boxShadow = <BoxShadow>[
    BoxShadow(
      blurRadius: 10,
      spreadRadius: 0,
      offset: const Offset(0, 2),
      color: Colors.black.withAlpha(10),
    ),
  ];

  static Duration duration = const Duration(milliseconds: 300);
}
