import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class CustomTextInput extends StatelessWidget {
  final String? label;
  final String? placeholder;
  final String value;
  final ValueChanged<String> onChanged;
  final int maxLines;
  final bool isNumeric;
  final Widget? prefix;
  final bool autoFocus;

  const CustomTextInput({
    super.key,
    this.label,
    this.placeholder,
    required this.value,
    required this.onChanged,
    this.maxLines = 1,
    this.isNumeric = false,
    this.prefix,
    this.autoFocus = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (label != null) ...[
          Text(
            label!,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 5),
        ],
        Container(
          decoration: BoxDecoration(
            color: AppColors.cardFill,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.border, width: 1.5),
          ),
          child: Row(
            children: [
              if (prefix != null) ...[
                Padding(
                  padding: const EdgeInsets.only(left: 10),
                  child: prefix!,
                ),
              ],
              Expanded(
                child: TextFormField(
                  initialValue: value,
                  autofocus: autoFocus,
                  onChanged: onChanged,
                  maxLines: maxLines,
                  keyboardType: isNumeric ? TextInputType.number : TextInputType.text,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textWhite,
                  ),
                  decoration: InputDecoration(
                    hintText: placeholder,
                    hintStyle: const TextStyle(color: AppColors.textSubtle, fontSize: 13),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
                    border: InputBorder.none,
                    isDense: true,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}