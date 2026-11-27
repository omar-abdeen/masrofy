import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:masrofy/core/extensions/build_context.dart';
import 'package:masrofy/core/extensions/widget_extension.dart';
import 'package:masrofy/core/themes/app_colors.dart';
import 'package:masrofy/core/themes/app_sizes.dart';
import 'package:masrofy/core/widgets/custom_app_scaffold.dart';
import 'package:masrofy/features/auth/view/widgets/app_logo.dart';
import 'package:masrofy/features/auth/view/widgets/auth_btn.dart';

class AuthPage extends StatelessWidget {
  const AuthPage({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    return AppScaffold(
      isDark: isDark,
      child: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: AppSizes.screenPadding,
              vertical: AppSizes.m,
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: (constraints.maxHeight - AppSizes.m * 2).clamp(
                  0.0,
                  double.infinity,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AppLogo(),
                  AppSizes.l.verticalSpace,
                  Text(
                    'appTitle'.tr(),
                    style: context.textTheme.displayLarge!.copyWith(
                      color: isDark ? AppColors.white : AppColors.primary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  AppSizes.m.verticalSpace,
                  Text(
                    'auth_welcome'.tr(),
                    style: context.textTheme.titleSmall!.copyWith(
                      color: isDark ? AppColors.white : AppColors.primary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  AppSizes.s.verticalSpace,
                  Text(
                    'auth_subtitle'.tr(),
                    style: context.textTheme.titleSmall!.copyWith(
                      color: isDark ? AppColors.grey100 : AppColors.primary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  AppSizes.xl.verticalSpace,
                  AuthBtn().paddingHorizontal(AppSizes.s),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}


