import 'package:flutter/material.dart';

import '../../app/app_colors.dart';
import '../utils/category_style.dart';

class ProductArtwork extends StatelessWidget {
  const ProductArtwork({super.key, required this.category, this.width = 96});

  final String category;
  final double width;

  @override
  Widget build(BuildContext context) {
    final CategoryStyle style = styleForCategory(category);
    final double height = width * 1.24;
    final double radius = width * 0.16;

    return FittedBox(
      fit: BoxFit.contain,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(color: AppColors.outline),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: <Widget>[
            Container(
              height: height * 0.34,
              decoration: BoxDecoration(
                color: style.color.withValues(alpha: 0.16),
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(radius - 1),
                ),
              ),
              child: Center(
                child: Icon(style.icon, color: style.color, size: width * 0.3),
              ),
            ),
            Expanded(
              child: Padding(
                padding: EdgeInsets.all(width * 0.12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    _Line(width: width * 0.7, height: height * 0.045),
                    SizedBox(height: height * 0.05),
                    _Line(width: width * 0.5, height: height * 0.045),
                    const Spacer(),
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: Container(
                        height: width * 0.24,
                        width: width * 0.24,
                        decoration: BoxDecoration(
                          color: style.color,
                          borderRadius: BorderRadius.circular(width * 0.06),
                        ),
                        child: Icon(
                          Icons.add,
                          color: Colors.white,
                          size: width * 0.16,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({required this.width, required this.height});

  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppColors.outline,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
    );
  }
}
