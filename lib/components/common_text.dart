
import 'package:oncash_customer/utils/common_import.dart';
class CommonText extends StatelessWidget {
  const CommonText(
      this.data, {
        super.key,
        this.style,
        this.textAlign,
        this.textDirection,
        this.locale,
        this.softWrap,
        this.overflow,
        this.textScaleFactor,
        this.maxLines,
        this.semanticsLabel,
        this.textWidthBasis,
        this.textHeightBehavior,
        this.selectionColor,
        // Additional common customizations
        this.color,
        this.fontSize,
        this.fontWeight,
        this.fontStyle,
        this.letterSpacing,
        this.wordSpacing,
        this.height,
        this.decoration, // underline, overline, lineThrough
        this.decorationColor,
        this.decorationStyle,
        this.decorationThickness,
        this.shadows,
        this.backgroundColor,
        this.padding,
        this.margin,
        this.onTap,
        this.textSpan, // If provided, overrides 'data' for rich text
      });

  final String data;

  // Core Text properties
  final TextStyle? style;
  final TextAlign? textAlign;
  final TextDirection? textDirection;
  final Locale? locale;
  final bool? softWrap;
  final TextOverflow? overflow;
  final double? textScaleFactor;
  final int? maxLines;
  final String? semanticsLabel;
  final TextWidthBasis? textWidthBasis;
  final TextHeightBehavior? textHeightBehavior;
  final Color? selectionColor;

  // Quick-access style properties (convenient shortcuts)
  final Color? color;
  final double? fontSize;
  final FontWeight? fontWeight;
  final FontStyle? fontStyle;
  final double? letterSpacing;
  final double? wordSpacing;
  final double? height;
  final TextDecoration? decoration;
  final Color? decorationColor;
  final TextDecorationStyle? decorationStyle;
  final double? decorationThickness;
  final List<Shadow>? shadows;
  final Color? backgroundColor;

  // Layout & interaction
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final VoidCallback? onTap;

  // For RichText support
  final InlineSpan? textSpan;

  @override
  Widget build(BuildContext context) {
    // Merge quick-access properties into style if provided
    final TextStyle effectiveStyle = (style ?? const TextStyle()).copyWith(
      color: color,
      fontSize: fontSize,
      fontWeight: fontWeight,
      fontStyle: fontStyle,
      letterSpacing: letterSpacing,
      wordSpacing: wordSpacing,
      height: height,
      decoration: decoration,
      decorationColor: decorationColor,
      decorationStyle: decorationStyle,
      decorationThickness: decorationThickness,
      shadows: shadows,
      backgroundColor: backgroundColor,
    );

    final Widget textWidget = textSpan != null
        ? Text.rich(
      textSpan!,
      style: effectiveStyle,
      textAlign: textAlign,
      textDirection: textDirection,
      locale: locale,
      softWrap: softWrap,
      overflow: overflow ?? TextOverflow.clip,

      maxLines: maxLines,
      semanticsLabel: semanticsLabel,
      textWidthBasis: textWidthBasis ?? TextWidthBasis.parent,
      textHeightBehavior: textHeightBehavior,
      selectionColor: selectionColor,
    )
        : Text(
      data,
      style: effectiveStyle,
      textAlign: textAlign,
      textDirection: textDirection,
      locale: locale,
      softWrap: softWrap,
      overflow: overflow ?? TextOverflow.clip,
      maxLines: maxLines,
      semanticsLabel: semanticsLabel,
      textWidthBasis: textWidthBasis ?? TextWidthBasis.parent,
      textHeightBehavior: textHeightBehavior,
      selectionColor: selectionColor,
    );

    Widget child = textWidget;

    if (padding != null || margin != null || onTap != null) {
      child = GestureDetector(
        onTap: onTap,
        child: Container(
          padding: padding,
          margin: margin,
          child: textWidget,
        ),
      );
    }

    return child;
  }
}