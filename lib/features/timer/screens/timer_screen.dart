import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../common/theme/app_theme.dart';
import '../../../common/widgets/brand_logo.dart';
import '../../../providers.dart';
import '../viewmodels/timer_viewmodel.dart';
import '../widgets/circular_timer_input.dart';

class TimerScreen extends ConsumerWidget {
  const TimerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(timerViewModelProvider);
    final vm = ref.read(timerViewModelProvider.notifier);

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: Theme.of(context).brightness == Brightness.dark
              ? [AppColors.darkBackground, AppColors.darkSurface]
              : [
                  AppColors.cream,
                  Theme.of(context).primaryColor.withOpacity(0.3)
                ],
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
          child: Column(
            children: [
              // Top Section: Brand badge + Audio toggle
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const BrandLogo(size: 48),
                  const Spacer(),
                  Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () => vm.toggleMusic(!state.isMusicEnabled),
                      borderRadius: BorderRadius.circular(50),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: state.isMusicEnabled
                              ? Theme.of(context).primaryColor
                              : Theme.of(context).cardColor.withOpacity(0.5),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Icon(
                          state.isMusicEnabled
                              ? Icons.music_note
                              : Icons.music_off,
                          color: state.isMusicEnabled
                              ? Theme.of(context).colorScheme.onPrimary
                              : Theme.of(context).primaryColor,
                          size: 20,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              const Spacer(),

              // Center Section: Timer
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    state.mode == TimerMode.work
                        ? 'Work Session'
                        : 'Break Time',
                    style: GoogleFonts.outfit(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 1.2,
                      color: Theme.of(context)
                          .textTheme
                          .bodyLarge
                          ?.color
                          ?.withOpacity(0.6),
                    ),
                  ),
                  const SizedBox(height: 24),
                  CircularTimerInput(
                    totalSeconds: state.remaining.inSeconds,
                    maxMinutes: 60,
                    isRunning: state.isRunning,
                    onDurationChanged: (minutes) {
                      vm.setDuration(minutes);
                    },
                  ),
                ],
              ),

              const Spacer(),

              // Bottom Section: Controls
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Reset Button
                  _CircleButton(
                    icon: Icons.refresh,
                    onTap: () => vm.reset(),
                    size: 56,
                    color: Theme.of(context).brightness == Brightness.dark
                        ? Theme.of(context).colorScheme.surfaceContainerHighest
                        : Theme.of(context).cardColor,
                    iconColor: Theme.of(context).brightness == Brightness.dark
                        ? AppColors.darkText
                        : AppColors.textDark,
                  ),
                  const SizedBox(width: 24),

                  // Start/Pause Button
                  _CircleButton(
                    icon: state.isRunning ? Icons.pause : Icons.play_arrow,
                    onTap: state.isRunning ? vm.pause : vm.start,
                    size: 80,
                    color: Theme.of(context).primaryColor,
                    iconColor: Theme.of(context).colorScheme.onPrimary,
                  ),

                  const SizedBox(width: 24),

                  // Switch Mode Button
                  _CircleButton(
                    icon: Icons.swap_horiz,
                    onTap: () => vm.switchMode(),
                    size: 56,
                    color: Theme.of(context).brightness == Brightness.dark
                        ? Theme.of(context).colorScheme.surfaceContainerHighest
                        : Theme.of(context).cardColor,
                    iconColor: Theme.of(context).brightness == Brightness.dark
                        ? AppColors.darkText
                        : AppColors.textDark,
                  ),
                ],
              ),
              const SizedBox(height: 48),
            ],
          ),
        ),
      ),
    );
  }
}

class _CircleButton extends StatelessWidget {
  const _CircleButton({
    required this.icon,
    required this.onTap,
    required this.size,
    required this.color,
    required this.iconColor,
  });

  final IconData icon;
  final VoidCallback onTap;
  final double size;
  final Color color;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(size / 2),
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Icon(icon, color: iconColor, size: size * 0.4),
        ),
      ),
    );
  }
}
