import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/auth_provider.dart';
import '../../providers/watchlist_provider.dart';
import '../../routes/app_router.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../widgets/custom_appbar.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final watchlist = ref.watch(watchlistNotifierProvider);

    return Scaffold(
      backgroundColor: AppColors.bgMain,
      appBar: CimaxAppBar(
        title: 'My Profile',
        actions: [
          IconButton(icon: const Icon(Icons.edit_outlined),
              onPressed: () => context.push(AppRoutes.editProfile)),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(children: [
          user.when(
            data: (u) => _ProfileHeader(name: u?.name ?? 'User', email: u?.email ?? '', photoUrl: u?.photoUrl),
            loading: () => const _ProfileHeaderShimmer(),
            error: (_, __) => const SizedBox.shrink(),
          ),
          const SizedBox(height: 16),
          _StatsRow(
            moviesCount: watchlist.where((k) => k.startsWith('movie_')).length,
            seriesCount: watchlist.where((k) => k.startsWith('series_')).length,
          ),
          const SizedBox(height: 24),
          _MenuItem(icon: Icons.bookmark_outline_rounded, label: 'My Watchlist',
              onTap: () => context.go(AppRoutes.watchlist)),
          _MenuItem(icon: Icons.notifications_outlined, label: 'Notifications', onTap: () {}),
          _MenuItem(icon: Icons.language_outlined, label: 'Language',
              trailing: Text('English', style: AppTextStyles.labelMedium), onTap: () {}),
          _MenuItem(icon: Icons.dark_mode_outlined, label: 'Appearance',
              trailing: Text('Dark', style: AppTextStyles.labelMedium), onTap: () {}),
          _MenuItem(icon: Icons.info_outline_rounded, label: 'About CIMAX', onTap: () {}),
          const Divider(color: AppColors.border, height: 32),
          _MenuItem(icon: Icons.logout_rounded, label: 'Sign Out',
              color: AppColors.error, onTap: () => _showLogoutDialog(context, ref)),
          const SizedBox(height: 32),
        ]),
      ),
    );
  }

  void _showLogoutDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.bgSurface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Sign Out', style: AppTextStyles.titleLarge),
        content: Text('Are you sure you want to sign out?', style: AppTextStyles.bodyMedium),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await ref.read(authNotifierProvider.notifier).signOut();
              if (context.mounted) context.go(AppRoutes.login);
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  final String name;
  final String email;
  final String? photoUrl;
  const _ProfileHeader({required this.name, required this.email, this.photoUrl});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(children: [
        CircleAvatar(
          radius: 44,
          backgroundColor: AppColors.bgSurface,
          backgroundImage: photoUrl != null ? NetworkImage(photoUrl!) : null,
          child: photoUrl == null
              ? Text(name.isNotEmpty ? name[0].toUpperCase() : 'C',
              style: AppTextStyles.displayMedium.copyWith(color: AppColors.primaryLight))
              : null,
        ),
        const SizedBox(height: 12),
        Text(name, style: AppTextStyles.headlineSmall),
        const SizedBox(height: 4),
        Text(email, style: AppTextStyles.bodySmall),
      ]),
    );
  }
}

class _ProfileHeaderShimmer extends StatelessWidget {
  const _ProfileHeaderShimmer();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(24),
      child: Column(children: [
        CircleAvatar(radius: 44, backgroundColor: AppColors.bgSurface),
        SizedBox(height: 12),
      ]),
    );
  }
}

class _StatsRow extends StatelessWidget {
  final int moviesCount;
  final int seriesCount;
  const _StatsRow({required this.moviesCount, required this.seriesCount});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(color: AppColors.bgSurface,
          borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border)),
      child: Row(children: [
        _StatItem(count: moviesCount, label: 'Movies'),
        Container(width: 1, height: 40, color: AppColors.border),
        _StatItem(count: seriesCount, label: 'Series'),
        Container(width: 1, height: 40, color: AppColors.border),
        _StatItem(count: moviesCount + seriesCount, label: 'Total'),
      ]),
    );
  }
}

class _StatItem extends StatelessWidget {
  final int count;
  final String label;
  const _StatItem({required this.count, required this.label});

  @override
  Widget build(BuildContext context) {
    return Expanded(child: Column(children: [
      Text('$count', style: AppTextStyles.headlineMedium.copyWith(color: AppColors.primaryLight)),
      const SizedBox(height: 4),
      Text(label, style: AppTextStyles.labelSmall),
    ]));
  }
}

class _MenuItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color? color;
  final Widget? trailing;
  final VoidCallback onTap;
  const _MenuItem({required this.icon, required this.label, this.color, this.trailing, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppColors.textPrimary;
    return ListTile(
      onTap: onTap,
      leading: Container(
        width: 38, height: 38,
        decoration: BoxDecoration(color: c.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)),
        child: Icon(icon, color: c, size: 20),
      ),
      title: Text(label, style: AppTextStyles.titleMedium.copyWith(color: c)),
      trailing: trailing ?? Icon(Icons.chevron_right_rounded, color: AppColors.textHint, size: 20),
    );
  }
}