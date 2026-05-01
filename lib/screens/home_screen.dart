import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wenge/screens/stage_select_screen.dart';
import 'package:wenge/data/progress_provider.dart';

/// Home screen with app title and play button.
class HomeScreen extends ConsumerWidget {
  final VoidCallback onToggleTheme;

  const HomeScreen({super.key, required this.onToggleTheme});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final progress = ref.watch(progressProvider);
    final isSpanish = progress.languageCode == 'es';

    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(flex: 3),
              Text(
                'CHUNGUN-GO',
                style: theme.textTheme.headlineLarge?.copyWith(
                  letterSpacing: 8,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Endless Word Puzzles',
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                ),
              ),
              const Spacer(flex: 2),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const StageSelectScreen(),
                      ),
                    );
                  },
                  child: const Text('PLAY'),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: onToggleTheme,
                  child: Text(
                    theme.brightness == Brightness.light ? 'DARK MODE' : 'LIGHT MODE',
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: TextButton(
                  onPressed: () {
                    ref.read(progressProvider.notifier).setLanguage(isSpanish ? 'en' : 'es');
                  },
                  child: Text(isSpanish ? 'IDIOMA: ESPAÑOL 🇪🇸' : 'LANGUAGE: ENGLISH 🇬🇧'),
                ),
              ),
              const Spacer(flex: 2),
              RichText(
                textAlign: TextAlign.center,
                text: const TextSpan(
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 14,
                  ),
                  children: [
                    TextSpan(
                      text: 'Made with ',
                      style: TextStyle(fontStyle: FontStyle.italic),
                    ),
                    TextSpan(
                      text: '❤️\n',
                      style: TextStyle(fontStyle: FontStyle.normal),
                    ),
                    TextSpan(
                      text: 'by a premium chungungo ',
                      style: TextStyle(fontStyle: FontStyle.italic),
                    ),
                    TextSpan(
                      text: '🦦 ❤️ 🦝',
                      style: TextStyle(fontStyle: FontStyle.normal),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
