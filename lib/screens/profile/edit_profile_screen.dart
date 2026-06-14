import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/auth_provider.dart';
import '../../services/user_service.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';
import '../../utils/validators.dart';
import '../../utils/helpers.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    final user = await ref.read(currentUserProvider.future);
    if (user != null && mounted) _nameCtrl.text = user.name ?? '';
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    try {
      await UserService().updateName(_nameCtrl.text.trim());
      ref.invalidate(currentUserProvider);
      if (mounted) {
        AppHelpers.showSnackBar(context, 'Profile updated successfully ✅');
        context.pop();
      }
    } catch (e) {
      if (mounted) AppHelpers.showSnackBar(context, 'An error occurred, please try again', isError: true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() { _nameCtrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgMain,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios_rounded), onPressed: () => context.pop()),
        title: const Text('Edit Profile'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Center(
                child: Stack(children: [
                  ref.watch(currentUserProvider).when(
                    data: (u) => CircleAvatar(
                      radius: 48, backgroundColor: AppColors.bgSurface,
                      backgroundImage: u?.photoUrl != null ? NetworkImage(u!.photoUrl!) : null,
                      child: u?.photoUrl == null
                          ? Text(u?.name?.isNotEmpty == true ? u!.name![0].toUpperCase() : 'C',
                          style: AppTextStyles.displayMedium.copyWith(color: AppColors.primaryLight))
                          : null,
                    ),
                    loading: () => const CircleAvatar(radius: 48, backgroundColor: AppColors.bgSurface),
                    error: (_, __) => const CircleAvatar(radius: 48, backgroundColor: AppColors.bgSurface),
                  ),
                  Positioned(bottom: 0, right: 0,
                      child: Container(width: 30, height: 30,
                          decoration: BoxDecoration(color: AppColors.primary, shape: BoxShape.circle,
                              border: Border.all(color: AppColors.bgMain, width: 2)),
                          child: const Icon(Icons.camera_alt_rounded, color: Colors.white, size: 14))),
                ]),
              ),
              const SizedBox(height: 32),
              Text('Name', style: AppTextStyles.labelMedium),
              const SizedBox(height: 8),
              TextFormField(
                controller: _nameCtrl,
                style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textPrimary),
                decoration: const InputDecoration(hintText: 'Your full name',
                    prefixIcon: Icon(Icons.person_outline, color: AppColors.primaryLight, size: 20)),
                validator: AppValidators.name,
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _save,
                  child: _isLoading
                      ? const SizedBox(width: 20, height: 20,
                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : const Text('Save Changes'),
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}