import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import '../theme/app_radius.dart';
import '../theme/app_typography.dart';

/// Input teks BIKELY: label di atas field, permukaan gelap, radius 12.
///
/// Mendukung [prefixText] (mis. `Rp`), field angka ([numeric]), dan field
/// kata sandi dengan tombol lihat/sembunyikan ([isPassword]).
class AppTextField extends StatefulWidget {
  final String label;
  final TextEditingController? controller;
  final String? hint;
  final String? helperText;
  final String? prefixText;
  final String? suffixText;
  final IconData? prefixIcon;
  final TextInputType? keyboardType;
  final bool numeric;
  final bool isPassword;
  final String? Function(String?)? validator;
  final void Function(String)? onChanged;
  final int maxLines;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onFieldSubmitted;
  final bool enabled;
  final bool autofocus;
  final Iterable<String>? autofillHints;
  final TextCapitalization textCapitalization;
  final FocusNode? focusNode;
  final TextStyle? style;

  const AppTextField({
    super.key,
    required this.label,
    this.controller,
    this.hint,
    this.helperText,
    this.prefixText,
    this.suffixText,
    this.prefixIcon,
    this.keyboardType,
    this.numeric = false,
    this.isPassword = false,
    this.validator,
    this.onChanged,
    this.maxLines = 1,
    this.textInputAction,
    this.onFieldSubmitted,
    this.enabled = true,
    this.autofocus = false,
    this.autofillHints,
    this.textCapitalization = TextCapitalization.none,
    this.focusNode,
    this.style,
  });

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  late bool _obscure = widget.isPassword;

  @override
  void didUpdateWidget(covariant AppTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isPassword != widget.isPassword) {
      _obscure = widget.isPassword;
    }
  }

  @override
  Widget build(BuildContext context) {
    final labelStyle = Theme.of(context)
        .textTheme
        .labelMedium
        ?.copyWith(color: AppColors.textSecondary, fontWeight: FontWeight.w600);

    final Widget? prefixWidget;
    if (widget.prefixText != null) {
      prefixWidget = Padding(
        padding: const EdgeInsets.only(left: 16, right: 6),
        child: Text(
          widget.prefixText!,
          style: const TextStyle(
            fontFamily: AppTypography.body,
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary,
          ),
        ),
      );
    } else if (widget.prefixIcon != null) {
      // Ikon diberi inset 14dp dari tepi kiri field (cermin posisi ikon mata
      // di sisi kanan) dan jarak 8dp sebelum teks, agar ikon tidak menempel
      // pada garis tepi field.
      prefixWidget = Padding(
        padding: const EdgeInsets.only(left: 14, right: 8),
        child: Icon(widget.prefixIcon, size: 20, color: AppColors.textSecondary),
      );
    } else {
      prefixWidget = null;
    }

    final field = TextFormField(
      controller: widget.controller,
      keyboardType: widget.numeric ? TextInputType.number : widget.keyboardType,
      obscureText: widget.isPassword ? _obscure : false,
      enabled: widget.enabled,
      autofocus: widget.autofocus,
      maxLines: widget.isPassword ? 1 : widget.maxLines,
      textInputAction: widget.textInputAction,
      onFieldSubmitted: widget.onFieldSubmitted,
      onChanged: widget.onChanged,
      validator: widget.validator,
      autofillHints: widget.autofillHints,
      textCapitalization: widget.textCapitalization,
      focusNode: widget.focusNode,
      inputFormatters: widget.numeric ? [FilteringTextInputFormatter.digitsOnly] : null,
      style: widget.style ??
          const TextStyle(
            fontFamily: AppTypography.body,
            fontSize: 15,
            fontWeight: FontWeight.w500,
            color: AppColors.textPrimary,
          ),
      cursorColor: AppColors.primary,
      decoration: InputDecoration(
        hintText: widget.hint,
        helperText: widget.helperText,
        suffixText: widget.suffixText,
        prefixIcon: prefixWidget,
        prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
        suffixIcon: widget.isPassword
            ? IconButton(
                tooltip: _obscure ? 'Tampilkan kata sandi' : 'Sembunyikan kata sandi',
                icon: Icon(
                  _obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                  size: 20,
                  color: AppColors.textMuted,
                ),
                onPressed: () => setState(() => _obscure = !_obscure),
              )
            : null,
      ),
    );

    if (widget.label.isEmpty) return field;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 2, bottom: 6),
          child: Text(widget.label, style: labelStyle),
        ),
        field,
      ],
    );
  }
}

/// Dropdown BIKELY dengan label di atas field.
///
/// Memakai [initialValue] + key berbasis nilai agar perubahan nilai dari luar
/// (mis. reset setelah simpan) langsung tercermin di tampilan.
class AppDropdownField<T> extends StatelessWidget {
  final String label;
  final T? value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?> onChanged;
  final String? hint;
  final String? helperText;
  final String? Function(T?)? validator;
  final bool enabled;

  const AppDropdownField({
    super.key,
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
    this.hint,
    this.helperText,
    this.validator,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    final labelStyle = Theme.of(context)
        .textTheme
        .labelMedium
        ?.copyWith(color: AppColors.textSecondary, fontWeight: FontWeight.w600);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 2, bottom: 6),
          child: Text(label, style: labelStyle),
        ),
        DropdownButtonFormField<T>(
          key: ValueKey('$label::$value'),
          initialValue: value,
          isExpanded: true,
          items: items,
          onChanged: enabled ? onChanged : null,
          validator: validator,
          dropdownColor: AppColors.surfaceHigh,
          borderRadius: AppRadius.mdAll,
          icon: const Icon(Icons.expand_more, color: AppColors.textSecondary),
          style: const TextStyle(
            fontFamily: AppTypography.body,
            fontSize: 15,
            fontWeight: FontWeight.w500,
            color: AppColors.textPrimary,
          ),
          decoration: InputDecoration(
            hintText: hint,
            helperText: helperText,
            enabled: enabled,
          ),
        ),
      ],
    );
  }
}
