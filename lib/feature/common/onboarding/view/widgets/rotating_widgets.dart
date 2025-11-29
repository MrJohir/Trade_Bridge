import 'dart:math';
import 'package:flutter/material.dart';
import 'package:hamdann71/core/utils/image_path.dart';

class RotatingCircle extends StatefulWidget {
  final double radius;
  final List<Widget> items; // list of widgets instead of just images
  final Widget center;

  const RotatingCircle({
    super.key,
    required this.radius,
    required this.items,
    required this.center,
  });

  @override
  State<RotatingCircle> createState() => _RotatingCircleState();
}

class _RotatingCircleState extends State<RotatingCircle>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: widget.radius * 4,
        height: widget.radius * 4,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          image: DecorationImage(
            image: AssetImage(ImagePath.circleOnbarding),
            fit: BoxFit.cover,
          ),
        ),

        child: AnimatedBuilder(
          animation: _controller,
          builder: (_, __) {
            return SizedBox(
              width: widget.radius * 4,
              height: widget.radius * 4,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  ...List.generate(widget.items.length, (index) {
                    final angle =
                        (2 * pi / widget.items.length) * index +
                        (_controller.value * 2 * pi);

                    final dx = cos(angle) * widget.radius;
                    final dy = sin(angle) * widget.radius;

                    return Transform.translate(
                      offset: Offset(dy, dx),
                      child: widget.items[index], // custom widget
                    );
                  }),
                  widget.center, // static center
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
