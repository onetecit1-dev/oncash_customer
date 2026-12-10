import 'package:oncash_customer/utils/common_import.dart';

class CommonTextField extends StatelessWidget {
  const CommonTextField({
    super.key,
    this.controller,
    this.hintText,
    this.labelText,
    this.prefixIcon,
    this.suffixIcon,
    this.obscureText = false,
    this.keyboardType,
    this.textInputAction,
    this.onChanged,
    this.onSubmitted,
    this.validator,
    this.enabled = true,
    this.readOnly = false,
    this.maxLines = 1,
    this.minLines,
    this.maxLength,
    this.autofocus = false,
    this.focusNode,
    this.textStyle,
    this.contentPadding,
    this.borderRadius = 12.0,
    this.fillColor = Colors.white,
    this.elevation =
        0.0, // 0 means no shadow, >0 adds optional bottom-dominant shadow
    this.shadowColor,
    this.errorText,
    this.helperText,
    this.inputFormatters,
    this.isshowEnabledBorder = false,

    this.prefix,
    this.isPrefixRow = false,
  });

  final TextEditingController? controller;
  final String? hintText;
  final String? labelText;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final bool obscureText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final FormFieldValidator<String>? validator;
  final bool enabled;
  final bool readOnly;
  final int maxLines;
  final int? minLines;
  final int? maxLength;
  final bool autofocus;
  final FocusNode? focusNode;
  final TextStyle? textStyle;
  final EdgeInsetsGeometry? contentPadding;
  final double borderRadius;
  final Color fillColor;
  final double elevation; // Controls the optional shadow
  final Color? shadowColor;
  final String? errorText;
  final String? helperText;
  final Widget? prefix;
  final bool isPrefixRow;
  final bool? isshowEnabledBorder;
  final List<TextInputFormatter>? inputFormatters;

  @override
  Widget build(BuildContext context) {
    final InputDecoration decoration = InputDecoration(
      prefix: prefix,
      hintText: hintText,
      labelText: labelText,
      prefixIcon: prefixIcon,
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: fillColor,
      errorText: errorText,
      helperText: helperText,
      contentPadding:
          contentPadding ??
          const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      hintStyle: textStyle ?? const TextStyle(fontSize: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(borderRadius),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(borderRadius),
        borderSide: isshowEnabledBorder!
            ? BorderSide(color: AppColors.primaryColor, width: 1.0)
            : BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(borderRadius),
        borderSide: BorderSide(color: AppColors.primaryColor, width: 1.0),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(borderRadius),
        borderSide: const BorderSide(color: Colors.red),
      ),
    );

    final Widget textField = TextFormField(
      // Use TextFormField for validator support; switch to TextField if not needed
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      onChanged: onChanged,
      onFieldSubmitted: onSubmitted,
      validator: validator,
      enabled: enabled,
      readOnly: readOnly,
      maxLines: maxLines,
      minLines: minLines,
      maxLength: maxLength,
      autofocus: autofocus,
      focusNode: focusNode,
      inputFormatters: inputFormatters,
      style: textStyle ?? const TextStyle(fontSize: 16),
      decoration: decoration,
    );

    // Wrap in Material to add optional elevation/shadow
    return Material(
      color: Colors.transparent,
      elevation: elevation,
      shadowColor: shadowColor ?? Colors.black.withValues(alpha: 0.2),
      borderRadius: BorderRadius.circular(borderRadius),
      child: textField,
    );
  }
}
