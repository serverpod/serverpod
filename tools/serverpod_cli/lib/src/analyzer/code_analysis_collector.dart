import 'package:serverpod_shared/serverpod_shared.dart';
import 'package:source_span/source_span.dart';

abstract class CodeAnalysisCollector {
  List<SourceSpanException> get errors;

  static bool containsSevereErrors(List<SourceSpanException> errors) {
    return errors.where(
      (error) {
        return error is! SourceSpanSeverityException || error.isFatal;
      },
    ).isNotEmpty;
  }

  bool get hasSevereErrors => containsSevereErrors(errors);

  void addError(SourceSpanException error);

  void addErrors(List<SourceSpanException> errors);

  void printErrors();

  void clearErrors();
}

enum SourceSpanSeverity {
  error,
  warning,
  info,
  hint,
}

enum SourceSpanTag {
  unnecessary,
  deprecated,
}

class SourceSpanSeverityException extends SourceSpanException {
  final SourceSpanSeverity severity;
  final List<SourceSpanTag>? tags;

  /// Whether this diagnostic prevents analysis or generation from succeeding.
  ///
  /// Errors and warnings are fatal by default. A warning can explicitly be
  /// marked non-fatal when it should be surfaced without suppressing the
  /// affected definition or failing generation.
  final bool isFatal;

  SourceSpanSeverityException(
    super.message,
    super.span, {
    this.severity = SourceSpanSeverity.error,
    this.tags,
    bool? isFatal,
  }) : isFatal =
           isFatal ??
           (severity == SourceSpanSeverity.error ||
               severity == SourceSpanSeverity.warning);

  @override
  String toString({Object? color}) {
    if (span == null) return message;
    var severity = this.severity.name.capitalize();

    return '$severity on ${span!.message(message, color: color)}';
  }
}
