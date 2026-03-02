import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../models/order.dart';

class OrderStatusStepper extends StatelessWidget {
  final String currentStatus;
  final int currentIndex;

  const OrderStatusStepper({
    super.key,
    required this.currentStatus,
    required this.currentIndex,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: List.generate(Order.statuses.length, (i) {
        final isCompleted = i < currentIndex;
        final isCurrent = i == currentIndex;
        final status = Order.statuses[i];

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isCompleted
                        ? AppColors.successGreen
                        : isCurrent
                            ? AppColors.statusColor(status)
                            : Colors.grey.shade300,
                  ),
                  child: Icon(
                    isCompleted ? Icons.check : Icons.circle,
                    size: 14,
                    color: Colors.white,
                  ),
                ),
                if (i < Order.statuses.length - 1)
                  Container(
                    width: 2,
                    height: 32,
                    color: isCompleted
                        ? AppColors.successGreen
                        : Colors.grey.shade300,
                  ),
              ],
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 4.0),
                child: Text(
                  status,
                  style: TextStyle(
                    fontWeight:
                        isCurrent ? FontWeight.bold : FontWeight.normal,
                    fontSize: 14,
                    color: isCurrent
                        ? AppColors.statusColor(status)
                        : isCompleted
                            ? AppColors.successGreen
                            : Colors.grey,
                  ),
                ),
              ),
            ),
          ],
        );
      }),
    );
  }
}
