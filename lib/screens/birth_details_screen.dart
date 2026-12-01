import 'package:flutter/material.dart';

import '../navigation/app_routes.dart';
import '../services/astraveda_api.dart';
import '../services/session_store.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../widgets/bottom_nav_dock.dart';
import '../widgets/icon_circle_button.dart';
import '../widgets/primary_button.dart';

class BirthDetailsScreen extends StatefulWidget {
  const BirthDetailsScreen({super.key, this.showBack = true});

  final bool showBack;

  @override
  State<BirthDetailsScreen> createState() => _BirthDetailsScreenState();
}

class _BirthDetailsScreenState extends State<BirthDetailsScreen> {
  final nameController = TextEditingController(text: 'Alex Rivera');
  final dateController = TextEditingController(text: 'May 14, 1994');
  final timeController = TextEditingController(text: '06:42 AM');
  final placeController = TextEditingController(text: 'San Francisco, CA');
  bool unknownTime = false;
  bool generating = false;
  String? generateError;
  final api = AstraVedaApi();

  @override
  void dispose() {
    nameController.dispose();
    dateController.dispose();
    timeController.dispose();
    placeController.dispose();
    super.dispose();
  }

  void _toggleUnknownTime(bool value) {
    setState(() {
      unknownTime = value;
      if (value) {
        timeController.text = '12:00 PM (Solar Noon)';
      } else {
        timeController.text = '06:42 AM';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.pageMargin,
            16,
            AppSpacing.pageMargin,
            widget.showBack ? 24 : kBottomNavContentInset,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (widget.showBack)
                    IconCircleButton(
                      icon: Icons.arrow_back,
                      tooltip: 'Back to tradition selection',
                      onPressed: () => Navigator.of(context).maybePop(),
                    )
                  else
                    const SizedBox(width: 40),
                  if (widget.showBack) const _StepDots() else const SizedBox.shrink(),
                ],
              ),
              const SizedBox(height: 24),
              Text(
                'Personal & Birth Details',
                style: AppTypography.displayLgMobile,
              ),
              const SizedBox(height: 8),
              Text(
                'Precision coordinates align your natal chart, lunar houses, and daily transits.',
                style: AppTypography.bodyMd.copyWith(
                  color: AppColors.onSurfaceMuted,
                ),
              ),
              const SizedBox(height: 24),
              Expanded(
                child: ListView(
                  children: [
                    _LabeledField(
                      label: 'Full Name',
                      child: TextField(
                        controller: nameController,
                        style: AppTypography.bodyLg,
                        decoration: const InputDecoration(
                          hintText: 'Enter your full name',
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    _LabeledField(
                      label: 'Date of Birth',
                      child: TextField(
                        controller: dateController,
                        style: AppTypography.bodyLg,
                        decoration: InputDecoration(
                          hintText: 'MM / DD / YYYY',
                          suffixIcon: Icon(
                            Icons.calendar_today_outlined,
                            color: AppColors.onSurfaceMuted,
                            size: 20,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    _LabeledField(
                      label: 'Exact Birth Time',
                      child: TextField(
                        controller: timeController,
                        enabled: !unknownTime,
                        style: AppTypography.bodyLg.copyWith(
                          fontFamily: 'Red Hat Mono',
                          color: unknownTime
                              ? AppColors.onSurface.withValues(alpha: 0.5)
                              : AppColors.onSurface,
                        ),
                        decoration: InputDecoration(
                          hintText: 'HH : MM AM/PM',
                          suffixIcon: Icon(
                            Icons.schedule,
                            color: AppColors.onSurfaceMuted,
                            size: 20,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    _UnknownTimeToggle(
                      value: unknownTime,
                      onChanged: _toggleUnknownTime,
                    ),
                    const SizedBox(height: 16),
                    _LabeledField(
                      label: 'Place of Birth',
                      child: TextField(
                        controller: placeController,
                        style: AppTypography.bodyLg,
                        decoration: const InputDecoration(
                          hintText: 'City, Country',
                          prefixIcon: Icon(
                            Icons.location_on,
                            color: AppColors.secondary,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (generateError != null) ...[
                Text(
                  generateError!,
                  style: AppTypography.labelMd.copyWith(color: AppColors.secondary),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
              ],
              PrimaryButton(
                label: generating ? 'Generating…' : 'Generate My Profile',
                onPressed: generating
                    ? null
                    : () async {
                        setState(() {
                          generating = true;
                          generateError = null;
                        });
                        try {
                          final result = await api.createProfile(
                            fullName: nameController.text.trim(),
                            dateOfBirth: dateController.text.trim(),
                            birthTime: timeController.text.trim(),
                            unknownBirthTime: unknownTime,
                            placeOfBirth: placeController.text.trim(),
                            tradition: session.tradition,
                          );
                          await session.completeOnboarding(
                            name: nameController.text.trim(),
                            dateOfBirth: dateController.text.trim(),
                            placeOfBirth: placeController.text.trim(),
                            birthTime: timeController.text.trim(),
                            unknownBirthTime: unknownTime,
                            newProfileId: result['id'] as String?,
                          );
                          final nested = result['profile'];
                          if (nested is Map<String, dynamic>) {
                            session.profilePayload = nested;
                          }
                          if (!mounted) return;
                          Navigator.of(context).pushNamedAndRemoveUntil(
                            AppRoutes.home,
                            (route) => false,
                          );
                        } catch (e) {
                          // Still continue offline if API is down
                          await session.completeOnboarding(
                            name: nameController.text.trim(),
                            dateOfBirth: dateController.text.trim(),
                            placeOfBirth: placeController.text.trim(),
                            birthTime: timeController.text.trim(),
                            unknownBirthTime: unknownTime,
                          );
                          if (!mounted) return;
                          setState(() {
                            generateError =
                                'Backend unreachable — opening demo home. Start backend & set GEMINI_API_KEY for live data.';
                          });
                          await Future<void>.delayed(const Duration(seconds: 1));
                          if (!mounted) return;
                          Navigator.of(context).pushNamedAndRemoveUntil(
                            AppRoutes.home,
                            (route) => false,
                          );
                        } finally {
                          if (mounted) setState(() => generating = false);
                        }
                      },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StepDots extends StatelessWidget {
  const _StepDots();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 6,
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.3),
            borderRadius: BorderRadius.circular(999),
          ),
        ),
        const SizedBox(width: 6),
        Container(
          width: 24,
          height: 6,
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(999),
          ),
        ),
      ],
    );
  }
}

class _LabeledField extends StatelessWidget {
  const _LabeledField({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTypography.labelMd),
        const SizedBox(height: 6),
        child,
      ],
    );
  }
}

class _UnknownTimeToggle extends StatelessWidget {
  const _UnknownTimeToggle({
    required this.value,
    required this.onChanged,
  });

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(AppRadii.lg),
        border: Border.all(color: AppColors.outline),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              "I don't know my exact birth time",
              style: AppTypography.bodyMd,
            ),
          ),
          GestureDetector(
            onTap: () => onChanged(!value),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              width: 48,
              height: 28,
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                color: value ? AppColors.primary : AppColors.outlineStrong,
                borderRadius: BorderRadius.circular(999),
              ),
              child: AnimatedAlign(
                duration: const Duration(milliseconds: 150),
                alignment: value ? Alignment.centerRight : Alignment.centerLeft,
                child: Container(
                  width: 24,
                  height: 24,
                  decoration: const BoxDecoration(
                    color: AppColors.surfaceCard,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
