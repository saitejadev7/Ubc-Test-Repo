import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class StatusPill extends StatelessWidget {
  final String status; // 'Todo' | 'Doing' | 'Done'
  final bool isLoading;
  final VoidCallback? onCycle;

  const StatusPill({
    super.key,
    required this.status,
    this.isLoading = false,
    this.onCycle,
  });

  Color _getStatusColor() {
    switch (status) {
      case 'Doing':
        return AppColors.statusDoing;
      case 'Done':
        return AppColors.statusDone;
      case 'Todo':
      default:
        return AppColors.statusTodo;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _getStatusColor();

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: isLoading ? null : onCycle,
        borderRadius: BorderRadius.circular(7),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          constraints: const BoxConstraints(minWidth: 66, minHeight: 28),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: color.withOpacity(0.08),
            borderRadius: BorderRadius.circular(7),
            border: Border.all(color: color.withOpacity(0.35), width: 1.5),
          ),
          child: Center(
            child: isLoading
                ? SizedBox(
                    width: 12,
                    height: 12,
                    child: CircularProgressIndicator(
                      strokeWidth: 1.8,
                      valueColor: AlwaysStoppedAnimation<Color>(color),
                    ),
                  )
                : Text(
                    status,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: color,
                      letterSpacing: 0.2,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}