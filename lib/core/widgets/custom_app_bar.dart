
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:masrofy/core/extensions/build_context.dart';
import 'package:masrofy/core/themes/app_sizes.dart';

class CustomAppBar extends StatelessWidget {
  const CustomAppBar({
    super.key,
    required this.title,
    this.onAddPressed,
    this.showBackButton = true,
  });

  final String title;
  final VoidCallback? onAddPressed;
  final bool showBackButton;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (showBackButton)
          IconButton(
            onPressed: () => context.pop(),
            icon: Icon(
              Icons.arrow_back_rounded,
              color: context.colorScheme.onSurface,
              size: AppSizes.iconM,
            ),
          )
        else
          const SizedBox(width: 48),
        Expanded(
          child: Text(
            title,
            style: context.textTheme.titleLarge,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (onAddPressed != null)
          IconButton(
            onPressed: onAddPressed,
            icon: Icon(
              Icons.add_rounded,
              color: context.colorScheme.onSurface,
              size: AppSizes.iconM,
            ),
          )
        else
          const SizedBox(width: 48),
      ],
    );
  }
}
