import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:varadhi/core/theme/app_theme.dart';
import 'package:varadhi/features/polls/presentation/bloc/polls_cubit.dart';
import 'package:varadhi/features/polls/presentation/bloc/polls_state.dart';
import 'package:varadhi/features/polls/data/models/poll_model.dart';

class PollsScreen extends StatelessWidget {
  const PollsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      appBar: AppBar(
        title: const Text('Polls'),
        elevation: 0,
        backgroundColor: isDark ? AppColors.backgroundDark : AppColors.backgroundLight,
      ),
      body: BlocBuilder<PollsCubit, PollsState>(
        builder: (context, state) {
          if (state is PollsInitial || state is PollsLoading) {
            return const Center(child: CircularProgressIndicator(color: AppColors.primary));
          }

          if (state is PollsError) {
            return Center(child: Text('Error: ${state.message}'));
          }

          if (state is PollsLoaded) {
            if (state.polls.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.poll_outlined, size: 80, color: AppColors.textSecondary.withValues(alpha: 0.5)),
                    const SizedBox(height: 16),
                    Text(
                      'No Polls Available',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: isDark ? AppColors.textDark : AppColors.textPrimary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              );
            }

            return ListView.separated(
              padding: const EdgeInsets.all(16.0),
              itemCount: state.polls.length,
              separatorBuilder: (context, index) => const SizedBox(height: 16),
              itemBuilder: (context, index) {
                return _PollCard(poll: state.polls[index], isVoting: state.votingPollIds.contains(state.polls[index].id));
              },
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }
}

class _PollCard extends StatelessWidget {
  final Poll poll;
  final bool isVoting;

  const _PollCard({required this.poll, required this.isVoting});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    int totalVotes = poll.options.fold(0, (sum, item) => sum + item.votes);
    if (totalVotes == 0) totalVotes = 1; // Prevent division by zero visually

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardDark : Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            poll.question,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: isDark ? AppColors.textDark : AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          ...poll.options.map((option) {
            final isSelected = poll.userVotedOptionId == option.id;
            final hasVoted = poll.userVotedOptionId != null;
            final percentage = (option.votes / totalVotes).clamp(0.0, 1.0);

            return Padding(
              padding: const EdgeInsets.only(bottom: 12.0),
              child: GestureDetector(
                onTap: () {
                  if (!hasVoted && !poll.isExpired && !isVoting) {
                    context.read<PollsCubit>().vote(poll.id, option.id);
                  }
                },
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isSelected ? AppColors.primary : Colors.grey.shade300,
                      width: isSelected ? 2 : 1,
                    ),
                  ),
                  child: Stack(
                    children: [
                      if (hasVoted)
                        ClipRRect(
                          borderRadius: BorderRadius.circular(7),
                          child: LinearProgressIndicator(
                            value: percentage,
                            minHeight: 48,
                            backgroundColor: Colors.transparent,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              AppColors.primary.withValues(alpha: isSelected ? 0.2 : 0.1),
                            ),
                          ),
                        ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        constraints: const BoxConstraints(minHeight: 48),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                option.text,
                                style: TextStyle(
                                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                  color: isDark ? AppColors.textDark : AppColors.textPrimary,
                                ),
                              ),
                            ),
                            if (hasVoted)
                              Text(
                                '${(percentage * 100).toStringAsFixed(1)}%',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: isDark ? AppColors.textDark : AppColors.textPrimary,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
          if (poll.isExpired)
            Padding(
              padding: const EdgeInsets.only(top: 8.0),
              child: Text(
                'Poll ended',
                style: TextStyle(color: Colors.red, fontSize: 12, fontWeight: FontWeight.bold),
              ),
            ),
          if (isVoting)
            const Padding(
              padding: EdgeInsets.only(top: 8.0),
              child: LinearProgressIndicator(color: AppColors.primary),
            ),
        ],
      ),
    );
  }
}
