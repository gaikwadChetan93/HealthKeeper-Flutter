import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_shadows.dart';

class AnimatedFab extends StatefulWidget {
  final VoidCallback onPressed;
  final IconData icon;
  final String? label;
  final String? tooltip;

  const AnimatedFab({
    super.key,
    required this.onPressed,
    this.icon = Icons.add_rounded,
    this.label,
    this.tooltip,
  });

  @override
  State<AnimatedFab> createState() => _AnimatedFabState();
}

class _AnimatedFabState extends State<AnimatedFab>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 260),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 0.75, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutBack),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1.0;
    } else if (_controller.status == AnimationStatus.dismissed) {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final fab = Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        boxShadow: AppShadows.primaryGlow,
      ),
      child: widget.label != null
          ? FloatingActionButton.extended(
              tooltip: widget.tooltip ?? widget.label,
              elevation: 0,
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.onPrimary,
              onPressed: widget.onPressed,
              icon: Icon(widget.icon),
              label: Text(widget.label!),
            )
          : FloatingActionButton(
              tooltip: widget.tooltip ?? 'Add',
              elevation: 0,
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.onPrimary,
              onPressed: widget.onPressed,
              child: Icon(widget.icon),
            ),
    );

    if (reduceMotion) return fab;
    return ScaleTransition(scale: _scaleAnimation, child: fab);
  }
}
