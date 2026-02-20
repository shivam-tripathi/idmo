import 'package:flutter/material.dart';

class PasswordRequirement {
  final String label;
  final bool isMet;

  const PasswordRequirement({
    required this.label,
    required this.isMet,
  });
}

class PasswordRequirementsWidget extends StatelessWidget {
  final List<PasswordRequirement> requirements;

  const PasswordRequirementsWidget({
    super.key,
    required this.requirements,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: requirements.map((req) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: Row(
            children: [
              Icon(
                req.isMet ? Icons.check_circle : Icons.circle_outlined,
                size: 14,
                color: req.isMet ? Colors.greenAccent : Colors.white60,
              ),
              const SizedBox(width: 8),
              Text(
                req.label,
                style: TextStyle(
                  fontSize: 12,
                  color: req.isMet ? Colors.greenAccent : Colors.white60,
                  fontWeight: req.isMet ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}
