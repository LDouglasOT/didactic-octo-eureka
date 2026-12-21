import 'package:material_ui/material_ui.dart';

import 'package:exnes/utils/app_colors.dart';

Color mutedText(BuildContext context) {
  return Theme.of(context).brightness == Brightness.dark
      ? secondaryText
      : const Color(0xFF666666);
}
