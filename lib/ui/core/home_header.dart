import 'package:aiphotokit/ui/core/credit_balance_button.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class HomeHeader extends StatelessWidget implements PreferredSizeWidget {
  const HomeHeader({super.key, required this.showResults});

  final bool showResults;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurface;
    return AppBar(
      automaticallyImplyLeading: false,
      centerTitle: false,
      titleSpacing: 16,
      title: GestureDetector(
        onTap: () => context.go('/'),
        child: Image.asset('assets/launch-icon.png', height: 40),
      ),
      actions: [
        TextButton.icon(
          style: TextButton.styleFrom(
            foregroundColor: color,
            padding: const EdgeInsets.symmetric(horizontal: 6),
          ),
          onPressed: () => context.go(showResults ? '/gallery' : '/'),
          icon: Icon(
            showResults
                ? CupertinoIcons.photo_on_rectangle
                : CupertinoIcons.house,
          ),
          label: Text(showResults ? 'Results' : 'Home'),
        ),
        const CreditBalanceButton(),
        IconButton(
          tooltip: 'Settings',
          color: color,
          icon: const Icon(CupertinoIcons.gear),
          onPressed: () => context.go('/settings'),
        ),
      ],
    );
  }
}
