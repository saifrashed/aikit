import 'package:aiphotokit/data/theme_model.dart';
import 'package:aiphotokit/themes/theme_provider.dart';
import 'package:aiphotokit/ui/core/home_header.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class ThemeHomeScreen extends StatelessWidget {
  const ThemeHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ThemeProvider>();
    final current = provider.seasonalThemes;
    final evergreen = provider.evergreenThemes;
    final remaining =
        provider.themes
            .where(
              (theme) => !current.contains(theme) && !evergreen.contains(theme),
            )
            .toList()
          ..sort((a, b) => a.priority.compareTo(b.priority));

    return Scaffold(
      appBar: const HomeHeader(showResults: true),
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            if (current.isNotEmpty) ..._section(context, 'In season', current),
            if (evergreen.isNotEmpty)
              ..._section(context, 'Anytime', evergreen),
            if (remaining.isNotEmpty)
              ..._section(context, 'More themes', remaining),
          ],
        ),
      ),
    );
  }

  List<Widget> _section(
    BuildContext context,
    String heading,
    List<ThemeModel> themes,
  ) {
    final cards = [
      for (final theme in themes)
        for (final style in theme.styles) (theme: theme, style: style),
    ];
    return [
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
        sliver: SliverToBoxAdapter(
          child: Text(heading, style: Theme.of(context).textTheme.titleLarge),
        ),
      ),
      SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        sliver: SliverGrid.builder(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 0.85,
          ),
          itemCount: cards.length,
          itemBuilder: (context, index) {
            final item = cards[index];
            final title = item.style.title;
            return TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration:
                  MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 250),
              builder:
                  (context, value, child) => Opacity(
                    opacity: value,
                    child: Transform.scale(
                      scale: 0.97 + 0.03 * value,
                      child: child,
                    ),
                  ),
              child: Semantics(
                button: true,
                label: '${item.theme.name}: $title',
                child: InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: () {
                    context.go(
                      '/style-preview',
                      extra: {
                        'style': item.style,
                        'themeId': item.theme.id,
                      },
                    );
                  },
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.asset(
                          item.style.imageUrl,
                          fit: BoxFit.cover,
                          cacheWidth:
                              (MediaQuery.sizeOf(context).width *
                                      MediaQuery.devicePixelRatioOf(context) /
                                      2)
                                  .round(),
                          errorBuilder:
                              (context, error, stackTrace) => ColoredBox(
                                color:
                                    Theme.of(
                                      context,
                                    ).extension<AppColors>()!.card,
                                child: const Icon(
                                  CupertinoIcons.photo,
                                  size: 48,
                                ),
                              ),
                        ),
                        Align(
                          alignment: Alignment.bottomLeft,
                          child: Container(
                            width: double.infinity,
                            color: Theme.of(
                              context,
                            ).colorScheme.surface.withValues(alpha: 0.8),
                            padding: const EdgeInsets.all(12),
                            child: Text(
                              title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    ];
  }
}
