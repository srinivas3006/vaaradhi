import 'package:flutter/material.dart';
import '../model/poll_option.dart';
import 'poll_result_bar.dart';

class PollOptionTile extends StatelessWidget {
  final PollOption option;
  final bool isSelected;
  final bool showResults;
  final bool isWinner;
  final VoidCallback onSelect;

  const PollOptionTile({
    super.key,
    required this.option,
    required this.isSelected,
    required this.showResults,
    required this.isWinner,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    if (showResults) {
      return PollResultBar(
        text: option.text,
        percentage: option.percentage,
        isWinner: isWinner,
      );
    }

    return InkWell(
      onTap: onSelect,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4.0),
        child: Row(
          children: [
            // ignore: deprecated_member_use
            Radio<String>(
              value: option.id,
              // ignore: deprecated_member_use
              groupValue: isSelected ? option.id : null,
              // ignore: deprecated_member_use
              onChanged: (_) => onSelect(),
              activeColor: Theme.of(context).primaryColor,
            ),
            Expanded(
              child: Text(
                option.text,
                style: const TextStyle(fontSize: 14),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
