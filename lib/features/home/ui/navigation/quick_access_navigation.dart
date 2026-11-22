import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../data/model/quick_access_model.dart';

class QuickAccessNavigation {
  QuickAccessNavigation._();

  static void navigate(
      BuildContext context,
      QuickAccessModel service,
      ) {
    final routeName = service.routeName;

    if (routeName == null) return;
    if(service.isTabRoute){
    context.goNamed(routeName);
  }else{
      context.pushNamed(routeName);
    }
    }
}