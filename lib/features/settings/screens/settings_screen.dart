import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../common/theme/app_theme.dart';
import '../../../providers.dart';

class SettingsScreen extends ConsumerWidget {
  static const routeName = '/settings';
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          _SettingsCard(
            title: 'Timer Settings',
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Auto-start Timer',
                  style: GoogleFonts.outfit(
                    fontSize: 16,
                    color: Theme.of(context).textTheme.bodyLarge?.color,
                  ),
                ),
                Switch(
                  value: ref.watch(timerViewModelProvider).autoStartEnabled,
                  activeColor: Theme.of(context).primaryColor,
                  trackOutlineColor: MaterialStateProperty.resolveWith((states) {
                    if (Theme.of(context).brightness == Brightness.dark) {
                      return Colors.white;
                    }
                    return null;
                  }),
                  thumbColor: MaterialStateProperty.resolveWith((states) {
                    if (Theme.of(context).brightness == Brightness.dark) {
                      return Colors.white;
                    }
                    return null;
                  }),
                  onChanged: (value) {
                    ref.read(timerViewModelProvider.notifier).toggleAutoStart(value);
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Theme Mode
          _SettingsCard(
            title: 'Appearance',
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Dark Mode',
                      style: GoogleFonts.outfit(
                        fontSize: 16,
                        color: Theme.of(context).textTheme.bodyLarge?.color,
                      ),
                    ),
                    Switch(
                      value: themeMode == ThemeMode.dark,
                      activeColor: Theme.of(context).primaryColor,
                      trackOutlineColor: MaterialStateProperty.resolveWith((states) {
                        if (Theme.of(context).brightness == Brightness.dark) {
                          return Colors.white;
                        }
                        return null;
                      }),
                      thumbColor: MaterialStateProperty.resolveWith((states) {
                        if (Theme.of(context).brightness == Brightness.dark) {
                          return Colors.white;
                        }
                        return null;
                      }),
                      onChanged: (value) {
                        ref.read(themeModeProvider.notifier).state = 
                            value ? ThemeMode.dark : ThemeMode.light;
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Theme Color',
                      style: GoogleFonts.outfit(
                        fontSize: 16,
                        color: Theme.of(context).textTheme.bodyLarge?.color,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 50,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: AppColorTheme.values.length,
                    separatorBuilder: (context, index) => const SizedBox(width: 12),
                    itemBuilder: (context, index) {
                      final theme = AppColorTheme.values[index];
                      final isSelected = ref.watch(themeColorProvider) == theme;
                      
                      return GestureDetector(
                        onTap: () {
                          ref.read(themeColorProvider.notifier).state = theme;
                        },
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: theme.color,
                            shape: BoxShape.circle,
                            border: isSelected 
                                ? Border.all(
                                    color: Theme.of(context).textTheme.bodyLarge!.color!, 
                                    width: 2
                                  )
                                : null,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: isSelected 
                              ? const Icon(Icons.check, color: Colors.white, size: 20)
                              : null,
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Focus Music (Placeholder for now, as it's also on main screen)
          // We can keep it here as a global preference or remove it.
          // Let's keep it simple and just show version info or similar.
          
          Center(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Text(
                'ConcenCy v1.0.0',
                style: GoogleFonts.outfit(
                  color: Colors.grey,
                  fontSize: 14,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  const _SettingsCard({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.outfit(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Theme.of(context).textTheme.titleMedium?.color,
            ),
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }
}

