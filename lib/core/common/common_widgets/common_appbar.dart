import 'package:flutter/material.dart';

class CommonAppbar extends StatelessWidget {
  final String title;
  final bool showBackButton;
  final VoidCallback? onBackTap;
  final List<Widget>? actions;

  const CommonAppbar({
    super.key,
    required this.title,
    this.showBackButton = false,
    this.onBackTap,
    this.actions,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // Back button (optional, inside container with shadow)
        if (showBackButton)
          Container(
            width: 48,
            height: 48,
            decoration: ShapeDecoration(
              color: const Color(0xFFFEFEFE),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(46),
              ),
              shadows: const [
                BoxShadow(
                  color: Color(0x19000000),
                  blurRadius: 19.4,
                  offset: Offset(5, 4),
                  spreadRadius: 0,
                ),
              ],
            ),
            child: IconButton(
              icon: const Icon(Icons.arrow_back, color: Color(0xFF0C4651)),
              onPressed: onBackTap ?? () => Navigator.of(context).maybePop(),
            ),
          )
        else
          const SizedBox(width: 48),

        // Title
        Expanded(
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w600,
              color: Colors.black,
            ),
          ),
        ),

        // Actions
        if (actions != null && actions!.isNotEmpty)
          Row(children: actions!)
        else
          const SizedBox(width: 48), // keeps symmetry
      ],
    );
  }
}
