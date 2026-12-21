import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class MealSkeletonList extends StatelessWidget {
  const MealSkeletonList({super.key});

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Shimmer.fromColors(
      baseColor: dark ? Colors.grey.shade800 : Colors.grey.shade300,
      highlightColor: dark ? Colors.grey.shade700 : Colors.grey.shade100,
      child: ListView.builder(
        itemCount: 8,
        itemBuilder: (_, _) => const ListTile(
          leading: CircleAvatar(),
          title: _Bar(width: 160),
          subtitle: _Bar(width: 90),
        ),
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.width});

  final double width;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        width: width,
        height: 12,
        margin: const EdgeInsets.symmetric(vertical: 4),
        color: Colors.white,
      ),
    );
  }
}
