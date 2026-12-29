import 'package:material_ui/material_ui.dart';

import 'material_localizations_scope.dart';

/// Builds the text selection menu for the sign-in text fields, matching the
/// default of [TextField].
///
/// The menu is shown in the app's [Overlay], above any localizations added
/// around the sign-in widgets, so it needs its own
/// [MaterialLocalizationsScope].
Widget buildTextContextMenu(
  BuildContext context,
  EditableTextState editableTextState,
) {
  if (SystemContextMenu.isSupportedByField(editableTextState)) {
    return SystemContextMenu.editableText(editableTextState: editableTextState);
  }
  return MaterialLocalizationsScope(
    child: AdaptiveTextSelectionToolbar.editableText(
      editableTextState: editableTextState,
    ),
  );
}
