import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:masrofy/core/extensions/build_context.dart';
import 'package:masrofy/core/routes/app_routes.dart';
import 'package:masrofy/core/themes/app_sizes.dart';
import 'package:masrofy/core/widgets/custom_buttons.dart';
import 'package:masrofy/features/auth/providers/auth_provider.dart';

class AuthBtn extends ConsumerWidget {
  const AuthBtn({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authController = ref.watch(authControllerProvider);
    return CustomButton(
      isLoading: authController.isLoading,
      text: 'auth_google_btn'.tr(),
      variant: ButtonVariant.outlined,
      onPressed: () async {
        bool success = await ref
            .read(authControllerProvider.notifier)
            .signInWithGoogle();
        if (!context.mounted) return;
        if (success) {
          context.go(AppRoutes.home);
        } else if (ref.read(authControllerProvider).hasError) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('auth_google_error'.tr())));
        }
      },
      icon: FaIcon(FontAwesomeIcons.google, size: AppSizes.iconM),
      textStyle: context.textTheme.titleMedium,
    );
  }
}
