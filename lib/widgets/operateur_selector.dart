import 'package:flutter/material.dart';

const List<String> operateurs = ['Yas', 'Orange', 'Airtel'];

class OperateurSelector extends StatelessWidget {
  final String selected;
  final ValueChanged<String> onChanged;

  const OperateurSelector({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return Row(
      children: operateurs.map((op) {
        final isSelected = op == selected;
        return Expanded(
          child: GestureDetector(
            onTap: () => onChanged(op),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.symmetric(horizontal: 4),
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: isSelected ? Colors.teal : Colors.transparent,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isSelected ? color : Colors.teal,
                ),
              ),
              child: Text(
                op,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                  color: isSelected ? Colors.white : Colors.grey.shade600,
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
