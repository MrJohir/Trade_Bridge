import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:hamdann71/core/bindings/controller_binder.dart';
import 'package:hamdann71/core/theme/theme.dart';
import 'package:hamdann71/routes/app_routes.dart';
import 'package:hamdann71/routes/initial_route.dart';

class TradeBridge extends StatelessWidget {
  const TradeBridge({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(402, 874),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (_, child) {
        return GetMaterialApp(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          initialRoute: InitialRoute.getRoute(),
          // home: ChoosePlanScreen(),
          initialBinding: ControllerBinder(),
          getPages: AppRoute.routes,
          themeMode: ThemeMode.light,

          builder: (context, widget) {
            double baseScale = 1.0;
            double width = MediaQuery.of(context).size.width;

            if (width < 360) {
              baseScale = 0.9;
            } else if (width > 500) {
              baseScale = 1.1;
            }

            final media = MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: TextScaler.linear(baseScale)),
              child: widget!,
            );

            // Initialize EasyLoading overlay around the app's widget tree.
            // This ensures calls to EasyLoading.show()/dismiss() display the overlay.
            return EasyLoading.init()(context, media);
          },
        );
      },
    );
  }
}
