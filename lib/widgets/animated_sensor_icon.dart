import 'package:flutter/material.dart';

class AnimatedSensorIcon extends StatefulWidget {
  final bool isActive;
  final double size;
  final Color? activeColor;
  final Color? inactiveColor;

  const AnimatedSensorIcon({
    super.key,
    required this.isActive,
    this.size = 40.0,
    this.activeColor,
    this.inactiveColor,
  });

  @override
  State<AnimatedSensorIcon> createState() => _AnimatedSensorIconState();
}

class _AnimatedSensorIconState extends State<AnimatedSensorIcon>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _opacityAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 1.2,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    ));

    _opacityAnimation = Tween<double>(
      begin: 0.7,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    ));

    if (widget.isActive) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(AnimatedSensorIcon oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive && !oldWidget.isActive) {
      _controller.repeat(reverse: true);
    } else if (!widget.isActive && oldWidget.isActive) {
      _controller.stop();
      _controller.reset();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final activeColor = widget.activeColor ?? theme.colorScheme.secondary;
    final inactiveColor =
        widget.inactiveColor ?? theme.colorScheme.onSurface.withOpacity(0.6);

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Transform.scale(
          scale: widget.isActive ? _scaleAnimation.value : 1.0,
          child: Opacity(
            opacity: widget.isActive ? _opacityAnimation.value : 1.0,
            child: Icon(
              widget.isActive ? Icons.sensors : Icons.sensors_off,
              size: widget.size,
              color: widget.isActive ? activeColor : inactiveColor,
            ),
          ),
        );
      },
    );
  }
}

