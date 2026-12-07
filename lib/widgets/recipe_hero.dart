import 'package:flutter/material.dart';

class RecipeHero extends StatelessWidget {
  const RecipeHero({super.key, required this.recipeId, required this.child});

  final int recipeId;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Hero(tag: 'recipe-image-$recipeId', child: child);
  }
}
