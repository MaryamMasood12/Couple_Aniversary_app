import 'package:flutter/material.dart';
import 'package:couple_anniversary_app/screens/templates/view/anniversary_templates_screen.dart';

/// CardsViewAllScreen points to the premium AnniversaryTemplatesScreen
class CardsViewAllScreen extends StatelessWidget {
  final int initialTabIndex;

  const CardsViewAllScreen({
    super.key,
    this.initialTabIndex = 0,
  });

  @override
  Widget build(BuildContext context) {
    return AnniversaryTemplatesScreen(
      initialTabIndex: initialTabIndex,
    );
  }
}
