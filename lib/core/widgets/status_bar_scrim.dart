import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Keeps scrolling content out from under the status bar. The strip matches
/// the top of the header gradient at rest and fades to the page background
/// once the user scrolls, so it never looks like a separate bar.
///
/// Children should not add `MediaQuery.paddingOf(context).top` themselves.
class StatusBarScrim extends StatefulWidget {
  const StatusBarScrim({super.key, required this.child});

  final Widget child;

  @override
  State<StatusBarScrim> createState() => _StatusBarScrimState();
}

class _StatusBarScrimState extends State<StatusBarScrim> {
  bool _scrolled = false;

  bool _onScroll(ScrollNotification n) {
    if (n.metrics.axis != Axis.vertical || n.depth != 0) return false;
    final scrolled = n.metrics.pixels > 24;
    if (scrolled != _scrolled) setState(() => _scrolled = scrolled);
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return Column(
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: top,
          decoration: BoxDecoration(
            color: _scrolled ? AppColors.background : AppColors.headerTop,
            boxShadow: _scrolled
                ? const [
                    BoxShadow(
                      color: Color(0x0F101828),
                      blurRadius: 6,
                      offset: Offset(0, 1),
                    ),
                  ]
                : null,
          ),
        ),
        Expanded(
          child: MediaQuery.removePadding(
            context: context,
            removeTop: true,
            child: NotificationListener<ScrollNotification>(
              onNotification: _onScroll,
              child: widget.child,
            ),
          ),
        ),
      ],
    );
  }
}
