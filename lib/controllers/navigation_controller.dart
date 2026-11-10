import 'package:flutter/material.dart';

import '../config/app_config.dart';

class NavigationController {
  static void openProducts(BuildContext context) {
    Navigator.pushNamed(context, AppConfig.productsRoute);
  }

  static void goBack(BuildContext context) {
    Navigator.pop(context);
  }
}
