import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/auth_provider.dart';
import '../../routes/app_router.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';

class HomeHeader extends ConsumerWidget {
  const HomeHeader({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Row(
        children: [
          // ── Greeting ──────────────────────────
          Expanded(
            child: user.when(
              data: (u) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'مرحباً، ${u?.name?.split(' ').first ?? 'بك'} 👋',
                    style: AppTextStyles.bodyMedium
                        .copyWith(color: AppColors.textMuted),
                  ),
                  const SizedBox(height: 2),
                  RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                            text: 'CI', style: AppTextStyles.appBarTitle),
                        TextSpan(
                          text: 'MAX',
                          style: AppTextStyles.appBarTitle
                              .copyWith(color: AppColors.primaryLight),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              loading: () => const SizedBox.shrink(),
              error: (_, __) => const SizedBox.shrink(),
            ),
          ),

          // ── Actions ───────────────────────────
          IconButton(
            icon: const Icon(Icons.search_rounded,
                color: AppColors.textPrimary),
            onPressed: () => context.go(AppRoutes.search),
          ),
          IconButton(
            icon: const Icon(Icons.notifications_outlined,
                color: AppColors.textPrimary),
            onPressed: () {},
          ),

          // ── Avatar ────────────────────────────
          user.when(
            data: (u) => GestureDetector(
              onTap: () => context.go(AppRoutes.profile),
              child: CircleAvatar(
                radius: 18,
                backgroundColor: AppColors.bgSurface,
                backgroundImage: u?.photoUrl != null
                    ? NetworkImage(u!.photoUrl!)
                    : null,
                child: u?.photoUrl == null
                    ? Text(
                  (u?.name?.isNotEmpty == true)
                      ? u!.name![0].toUpperCase()
                      : 'C',
                  style: AppTextStyles.labelLarge.copyWith(
                    color: AppColors.primaryLight,
                  ),
                )
                    : null,
              ),
            ),
            loading: () => const CircleAvatar(
              radius: 18,
              backgroundColor: AppColors.bgSurface,
            ),
            error: (_, __) => const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}