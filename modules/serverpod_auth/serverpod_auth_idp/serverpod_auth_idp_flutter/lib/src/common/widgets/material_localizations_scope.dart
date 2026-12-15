import 'package:material_ui/material_ui.dart';

/// Adds the Material and Cupertino localizations that the sign-in widgets need
/// when the surrounding app does not provide them.
///
/// Localizations are looked up by exact type, so only a `MaterialApp` from
/// `package:material_ui` provides them. Any other root, including the
/// `MaterialApp` from `package:flutter/material.dart`, does not.
class MaterialLocalizationsScope extends StatelessWidget {
  /// The widget below this widget in the tree.
  final Widget child;

  /// Creates a [MaterialLocalizationsScope].
  const MaterialLocalizationsScope({required this.child, super.key});

  @override
  Widget build(BuildContext context) {
    final localizations = Localizations.of<MaterialLocalizations>(
      context,
      MaterialLocalizations,
    );
    if (localizations != null) return child;

    return Localizations.override(
      context: context,
      delegates: [
        for (final delegate in GlobalMaterialLocalizations.delegates)
          if (delegate.type != WidgetsLocalizations) delegate,
      ],
      // [Localizations] sets the text direction of the locale, which would
      // replace a direction set by the app.
      child: Directionality(
        textDirection: Directionality.of(context),
        child: child,
      ),
    );
  }
}
