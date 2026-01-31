import 'package:flutter/material.dart';

/// Indicator shown while streaming response
class StreamingIndicator extends StatelessWidget {
  final double? energyLevel;

  const StreamingIndicator({
    Key? key,
    this.energyLevel,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(
                Theme.of(context).primaryColor,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            'IDMO is thinking...',
            style: TextStyle(
              color: Colors.grey[600],
              fontStyle: FontStyle.italic,
            ),
          ),
          if (energyLevel != null) ...[
            const Spacer(),
            const Icon(Icons.battery_charging_full, size: 16, color: Colors.green),
            const SizedBox(width: 4),
            Text(
              '${(energyLevel! * 10).toInt()}/10',
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 12,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
