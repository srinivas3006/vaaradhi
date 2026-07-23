import 'package:shared_preferences/shared_preferences.dart';

class PollLocalStorage {
  static const String _votedPollsKey = 'voted_polls';

  Future<List<String>> getVotedPolls() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_votedPollsKey) ?? [];
  }

  Future<void> saveVotedPoll(String pollId) async {
    final prefs = await SharedPreferences.getInstance();
    final voted = prefs.getStringList(_votedPollsKey) ?? [];
    if (!voted.contains(pollId)) {
      voted.add(pollId);
      await prefs.setStringList(_votedPollsKey, voted);
    }
  }

  Future<bool> hasVoted(String pollId) async {
    final voted = await getVotedPolls();
    return voted.contains(pollId);
  }
}
