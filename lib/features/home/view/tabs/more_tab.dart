import 'package:animated_theme_switcher/animated_theme_switcher.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:masrofy/core/extensions/build_context.dart';
import 'package:masrofy/core/routes/app_routes.dart';
import 'package:masrofy/core/service/firebase_service.dart';
import 'package:masrofy/core/themes/app_theme.dart';
import 'package:masrofy/core/themes/theme_mode_provider.dart';
import 'package:masrofy/features/auth/providers/auth_provider.dart';

class MoreTab extends ConsumerStatefulWidget {
  const MoreTab({super.key});

  @override
  ConsumerState<MoreTab> createState() => _MoreTabState();
}

class _MoreTabState extends ConsumerState<MoreTab> {
  final GlobalKey _themeIconKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    final user = ref.watch(firebaseAuthProvider).currentUser;

    return Scaffold(
      appBar: AppBar(title: Text('more_title'.tr())),
      body: ListView(
        children: [
          if (user != null)
            ListTile(
              leading: CircleAvatar(
                backgroundImage: user.photoURL != null
                    ? NetworkImage(user.photoURL!)
                    : null,
                child: user.photoURL == null ? const Icon(Icons.person) : null,
              ),
              title: Text(user.displayName ?? 'userName'.tr()),
              subtitle: Text(user.email ?? 'userEmail'.tr()),
            ),
          const Divider(),
          ThemeSwitcher(
            clipper: const ThemeSwitcherCircleClipper(),
            builder: (switcherContext) {
              return ListTile(
                leading: SizedBox(
                  key: _themeIconKey,
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    transitionBuilder: (child, animation) => RotationTransition(
                      turns: animation,
                      child: FadeTransition(opacity: animation, child: child),
                    ),
                    child: Icon(
                      isDark
                          ? Icons.light_mode_rounded
                          : Icons.dark_mode_rounded,
                      key: ValueKey(isDark),
                    ),
                  ),
                ),
                title: Text('more_theme'.tr()),
                onTap: () {
                  final nextIsDark = !isDark;
                  final switcherRenderBox = switcherContext.findRenderObject();
                  final iconRenderBox = _themeIconKey.currentContext
                      ?.findRenderObject();
                  final offset =
                      switcherRenderBox is RenderBox &&
                          iconRenderBox is RenderBox
                      ? switcherRenderBox.globalToLocal(
                          iconRenderBox.localToGlobal(
                            iconRenderBox.size.center(Offset.zero),
                          ),
                        )
                      : null;
                  ThemeSwitcher.of(switcherContext).changeTheme(
                    theme: nextIsDark ? AppTheme.dark : AppTheme.light,
                    isReversed: !nextIsDark,
                    offset: offset,
                  );
                  ref
                      .read(themeModeProvider.notifier)
                      .setThemeMode(
                        nextIsDark ? ThemeMode.dark : ThemeMode.light,
                      );
                },
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.language),
            title: Text('changeLanguage'.tr()),
            trailing: Text(
              context.locale.languageCode == 'ar' ? 'العربية' : 'English',
            ),
            onTap: () {
              final isArabic = context.locale.languageCode == 'ar';
              context.setLocale(
                isArabic ? const Locale('en') : const Locale('ar'),
              );
            },
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: Text(
              'more_logout'.tr(),
              style: const TextStyle(color: Colors.red),
            ),
            onTap: () async {
              await ref.read(authControllerProvider.notifier).signOut();
              if (context.mounted) {
                context.go(AppRoutes.auth);
              }
            },
          ),
        ],
      ),
    );
  }
}
