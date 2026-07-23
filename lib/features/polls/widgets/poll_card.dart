import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../controller/poll_controller.dart';
import 'poll_option_tile.dart';
import '../../../../core/theme/app_theme.dart';

class PollCard extends ConsumerWidget {
  const PollCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(pollControllerProvider);
    final controller = ref.read(pollControllerProvider.notifier);

    if (state.isLoading && state.poll == null) {
      return const _PollCardShimmer();
    }

    if (state.poll == null) {
      return const SizedBox.shrink();
    }

    final poll = state.poll!;
    final bool showResults = state.voted || poll.hasVoted || poll.isExpired;

    double maxPercentage = -1;
    if (showResults && poll.options.isNotEmpty) {
      for (var option in poll.options) {
        if (option.percentage > maxPercentage) {
          maxPercentage = option.percentage;
        }
      }
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark ? AppColors.cardDark : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.poll, color: AppColors.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  poll.isExpired ? 'Poll Closed' : 'Today\'s Poll',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                ),
              ),
              if (showResults && poll.totalVotes > 0)
                Text(
                  '${poll.totalVotes} votes',
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            poll.question,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          ...poll.options.map((option) {
            return PollOptionTile(
              option: option,
              isSelected: state.selectedOptionId == option.id,
              showResults: showResults,
              isWinner: showResults && option.percentage == maxPercentage && maxPercentage > 0,
              onSelect: () => controller.selectOption(option.id),
            );
          }),
          if (!showResults) ...[
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: (state.selectedOptionId == null || state.isLoading)
                    ? null
                    : () => controller.submitVote(),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: state.isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Submit Vote'),
              ),
            ),
          ],
          if (state.error != null) ...[
            const SizedBox(height: 8),
            Text(
              state.error!,
              style: const TextStyle(color: Colors.red, fontSize: 12),
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }
}

class _PollCardShimmer extends StatelessWidget {
  const _PollCardShimmer();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark ? AppColors.cardDark : Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(width: 24, height: 24, decoration: BoxDecoration(color: Colors.grey.withValues(alpha: 0.2), shape: BoxShape.circle)),
              const SizedBox(width: 8),
              Container(width: 100, height: 20, color: Colors.grey.withValues(alpha: 0.2)),
            ],
          ),
          const SizedBox(height: 12),
          Container(width: double.infinity, height: 40, color: Colors.grey.withValues(alpha: 0.2)),
          const SizedBox(height: 16),
          Container(width: double.infinity, height: 30, color: Colors.grey.withValues(alpha: 0.2)),
          const SizedBox(height: 8),
          Container(width: double.infinity, height: 30, color: Colors.grey.withValues(alpha: 0.2)),
          const SizedBox(height: 16),
          Container(width: double.infinity, height: 40, color: Colors.grey.withValues(alpha: 0.2)),
        ],
      ),
    );
  }
}
