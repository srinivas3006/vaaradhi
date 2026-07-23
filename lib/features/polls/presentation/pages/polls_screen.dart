import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:varadhi/core/theme/app_theme.dart';
import 'package:varadhi/features/polls/presentation/bloc/polls_cubit.dart';
import 'package:varadhi/features/polls/presentation/bloc/polls_state.dart';
import 'package:varadhi/features/polls/models.dart';
import 'package:varadhi/core/utils/auth_guard.dart';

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
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppColors.cardDark : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.poll_rounded, color: AppColors.primary, size: 16),
              ),
              const SizedBox(width: 8),
              const Text(
                'Community Poll',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                  letterSpacing: 0.3,
                ),
              ),
              const Spacer(),
              if (poll.isExpired)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.red.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'Ended',
                    style: TextStyle(color: Colors.red, fontSize: 11, fontWeight: FontWeight.bold),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            poll.question,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: isDark ? AppColors.textDark : AppColors.textPrimary,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 20),
          ...poll.options.map((option) {
            final isSelected = poll.userVotedOptionId == option.id;
            final hasVoted = poll.userVotedOptionId != null;
            final percentage = (option.votes / totalVotes).clamp(0.0, 1.0);

            return Padding(
              padding: const EdgeInsets.only(bottom: 12.0),
              child: GestureDetector(
                onTap: () {
                  if (!hasVoted && !poll.isExpired && !isVoting) {
                    AuthGuard.guardAction(context, () {
                      context.read<PollsCubit>().vote(poll.id, option.id);
                    });
                  }
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected 
                          ? AppColors.primary 
                          : (isDark ? Colors.grey.shade800 : Colors.grey.shade300),
                      width: isSelected ? 2 : 1,
                    ),
                    color: isSelected 
                        ? AppColors.primary.withValues(alpha: 0.05) 
                        : Colors.transparent,
                  ),
                  child: Stack(
                    children: [
                      if (hasVoted)
                        ClipRRect(
                          borderRadius: BorderRadius.circular(11),
                          child: FractionallySizedBox(
                            alignment: Alignment.centerLeft,
                            widthFactor: percentage,
                            child: Container(
                              height: 54,
                              decoration: BoxDecoration(
                                color: AppColors.primary.withValues(alpha: isSelected ? 0.2 : 0.08),
                              ),
                            ),
                          ),
                        ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                        constraints: const BoxConstraints(minHeight: 54),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Row(
                                children: [
                                  if (!hasVoted)
                                    Padding(
                                      padding: const EdgeInsets.only(right: 12.0),
                                      child: Icon(
                                        Icons.radio_button_unchecked,
                                        size: 20,
                                        color: isDark ? Colors.grey.shade600 : Colors.grey.shade400,
                                      ),
                                    )
                                  else if (isSelected)
                                    const Padding(
                                      padding: EdgeInsets.only(right: 12.0),
                                      child: Icon(Icons.check_circle, size: 20, color: AppColors.primary),
                                    ),
                                  Expanded(
                                    child: Text(
                                      option.text,
                                      style: TextStyle(
                                        fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                                        color: isDark ? AppColors.textDark : AppColors.textPrimary,
                                        fontSize: 15,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (hasVoted)
                              Text(
                                '${(percentage * 100).toStringAsFixed(0)}%',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: isDark ? AppColors.textDark : AppColors.textPrimary,
                                  fontSize: 14,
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
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${poll.options.fold(0, (sum, item) => sum + item.votes)} votes',
                style: TextStyle(
                  fontSize: 13,
                  color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                  fontWeight: FontWeight.w500,
                ),
              ),
              if (isVoting)
                const SizedBox(
                  height: 16,
                  width: 16,
                  child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
