import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../shared/widgets/app_button.dart';
import '../../services/auth_service.dart';

class GuestProfileScreen extends StatelessWidget {
  const GuestProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = AppTypography.textTheme;
    return Scaffold(
      backgroundColor: Colors.white,
      body: CustomScrollView(
        slivers: [
          const SliverAppBar(
            pinned: true,
            centerTitle: true,
            backgroundColor: Colors.white,
            surfaceTintColor: Colors.white,
            elevation: 0,
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Image.asset('assets/img/amelia_logo.png', width: 128, height: 128),
                  const SizedBox(height: 16),
                  Text('Амелия', style: t.titleMedium?.copyWith(fontSize: 28, fontWeight: FontWeight.w400)),
                  const SizedBox(height: 20),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text('Войдите или зарегистрируйтесь', style: t.titleLarge),
                  ),
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Чтобы заказать понравившийся букет прямо сейчас и отслеживать заказы.',
                      style: t.bodyMedium,
                    ),
                  ),
                  const SizedBox(height: 16),
                  AppButton(
                    text: 'Войти или зарегистрироваться',
                    onPressed: () async {
                      await AuthService.login();
                      if (context.mounted) Navigator.of(context).pop(); // вернёмся в оболочку, она подхватит состояние
                    },
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Container(
              margin: const EdgeInsets.only(top: 16),
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
              color: AppColors.divider,
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text('Язык приложения', style: AppTypography.textTheme.titleMedium),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: Row(
                children: [
                  _Chip('Русский', selected: true),
                  const SizedBox(width: 12),
                  _Chip('Английский'),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Container(
              margin: const EdgeInsets.only(top: 24),
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              color: AppColors.divider,
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text('Поддержка', style: AppTypography.textTheme.titleMedium),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 8),
                  _SupportLine(icon: Icons.phone_outlined, text: '923-500'),
                  const SizedBox(height: 12),
                  _SupportLine(icon: Icons.email_outlined, text: 'info@amelia53.ru'),
                  const SizedBox(height: 12),
                  _SupportLine(icon: Icons.public_outlined, text: 'vk.com/amelia53'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final bool selected;
  const _Chip(this.label, {this.selected = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: selected ? AppColors.accent.withOpacity(0.12) : Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: selected ? AppColors.accent : const Color(0xFFE5E7EB)),
      ),
      child: Text(
        label,
        style: AppTypography.textTheme.bodyMedium?.copyWith(
          color: selected ? AppColors.textPrimary : AppColors.textSecondary,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

class _SupportLine extends StatelessWidget {
  final IconData icon;
  final String text;
  const _SupportLine({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: AppColors.textSecondary, size: 20),
        const SizedBox(width: 10),
        Text(text, style: AppTypography.textTheme.bodyMedium),
      ],
    );
  }
}