import 'package:shared_preferences/shared_preferences.dart';

import 'models.dart';

class StorageService {
  static const _kHighScore = 'balatha_high_score';
  static const _kCoins = 'balatha_coins';
  static const _kTheme = 'balatha_theme';
  static const _kUnlockedThemes = 'balatha_unlocked_themes';
  static const _kSound = 'balatha_sound';
  static const _kHaptics = 'balatha_haptics';
  static const _kGamesPlayed = 'balatha_games_played';
  static const _kTotalLines = 'balatha_total_lines';
  static const _kMaxCombo = 'balatha_max_combo';
  static const _kTotalBlocks = 'balatha_total_blocks';
  static const _kMissionDate = 'balatha_mission_date';
  static const _kTutorialSeen = 'balatha_tutorial_seen';

  SharedPreferences? _prefs;

  int highScore = 0;
  int coins = 60; // Friendly starter gift so players can try power-ups!
  String selectedThemeId = 'nile_night';
  Set<String> unlockedThemes = {'nile_night'};
  bool soundEnabled = true;
  bool hapticsEnabled = true;
  int gamesPlayed = 0;
  int totalLines = 0;
  int maxCombo = 0;
  int totalBlocks = 0;
  bool tutorialSeen = false;
  List<DailyMission> missions = [];

  String get _todayKey {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  Future<void> load() async {
    _prefs = await SharedPreferences.getInstance();
    highScore = _prefs?.getInt(_kHighScore) ?? 0;
    coins = _prefs?.getInt(_kCoins) ?? 60;
    selectedThemeId = _prefs?.getString(_kTheme) ?? 'nile_night';
    unlockedThemes = (_prefs?.getStringList(_kUnlockedThemes) ?? ['nile_night']).toSet();
    unlockedThemes.add('nile_night');
    soundEnabled = _prefs?.getBool(_kSound) ?? true;
    hapticsEnabled = _prefs?.getBool(_kHaptics) ?? true;
    gamesPlayed = _prefs?.getInt(_kGamesPlayed) ?? 0;
    totalLines = _prefs?.getInt(_kTotalLines) ?? 0;
    maxCombo = _prefs?.getInt(_kMaxCombo) ?? 0;
    totalBlocks = _prefs?.getInt(_kTotalBlocks) ?? 0;
    tutorialSeen = _prefs?.getBool(_kTutorialSeen) ?? false;

    _loadMissions();
  }

  void _loadMissions() {
    final savedDate = _prefs?.getString(_kMissionDate);
    final fresh = _buildDailyMissions();
    if (savedDate != _todayKey) {
      missions = fresh;
      _prefs?.setString(_kMissionDate, _todayKey);
      for (final m in missions) {
        _prefs?.setInt('m_prog_${m.id}', 0);
        _prefs?.setBool('m_claim_${m.id}', false);
      }
      return;
    }
    for (final m in fresh) {
      m.progress = _prefs?.getInt('m_prog_${m.id}') ?? 0;
      m.claimed = _prefs?.getBool('m_claim_${m.id}') ?? false;
    }
    missions = fresh;
  }

  List<DailyMission> _buildDailyMissions() => [
        DailyMission(
          id: 'lines_8',
          title: 'فجّر 8 صفوف أو أعمدة',
          kind: MissionKind.clearLines,
          target: 8,
          reward: 35,
        ),
        DailyMission(
          id: 'combo_3',
          title: 'اوصل لكومبو ×3',
          kind: MissionKind.reachCombo,
          target: 3,
          reward: 45,
        ),
        DailyMission(
          id: 'score_600',
          title: 'هات 600 نقطة في جولة',
          kind: MissionKind.scorePoints,
          target: 600,
          reward: 50,
        ),
        DailyMission(
          id: 'games_2',
          title: 'العب جولتين كاملتين',
          kind: MissionKind.playGames,
          target: 2,
          reward: 30,
        ),
      ];

  Future<void> addCoins(int amount) async {
    coins += amount;
    if (coins < 0) coins = 0;
    await _prefs?.setInt(_kCoins, coins);
  }

  Future<bool> spendCoins(int amount) async {
    if (coins < amount) return false;
    coins -= amount;
    await _prefs?.setInt(_kCoins, coins);
    return true;
  }

  Future<void> setHighScore(int value) async {
    if (value > highScore) {
      highScore = value;
      await _prefs?.setInt(_kHighScore, highScore);
    }
  }

  Future<void> recordRunStats({
    required int score,
    required int lines,
    required int runMaxCombo,
    required int blocks,
  }) async {
    gamesPlayed += 1;
    totalLines += lines;
    totalBlocks += blocks;
    if (runMaxCombo > maxCombo) maxCombo = runMaxCombo;
    if (score > highScore) highScore = score;

    await _prefs?.setInt(_kGamesPlayed, gamesPlayed);
    await _prefs?.setInt(_kTotalLines, totalLines);
    await _prefs?.setInt(_kMaxCombo, maxCombo);
    await _prefs?.setInt(_kTotalBlocks, totalBlocks);
    await _prefs?.setInt(_kHighScore, highScore);

    await updateMissionProgress(
      linesAdded: 0,
      bestCombo: runMaxCombo,
      runScore: score,
      gameFinished: true,
    );
  }

  Future<void> updateMissionProgress({
    int linesAdded = 0,
    int bestCombo = 0,
    int runScore = 0,
    bool gameFinished = false,
  }) async {
    for (final m in missions) {
      if (m.claimed) continue;
      bool changed = false;
      switch (m.kind) {
        case MissionKind.clearLines:
          if (linesAdded > 0) {
            m.progress = (m.progress + linesAdded).clamp(0, m.target);
            changed = true;
          }
          break;
        case MissionKind.reachCombo:
          if (bestCombo > m.progress) {
            m.progress = bestCombo.clamp(0, m.target);
            changed = true;
          }
          break;
        case MissionKind.scorePoints:
          if (runScore > m.progress) {
            m.progress = runScore.clamp(0, m.target);
            changed = true;
          }
          break;
        case MissionKind.playGames:
          if (gameFinished) {
            m.progress = (m.progress + 1).clamp(0, m.target);
            changed = true;
          }
          break;
      }
      if (changed) {
        await _prefs?.setInt('m_prog_${m.id}', m.progress);
      }
    }
  }

  Future<bool> claimMission(DailyMission mission) async {
    if (!mission.isCompleted || mission.claimed) return false;
    mission.claimed = true;
    await _prefs?.setBool('m_claim_${mission.id}', true);
    await addCoins(mission.reward);
    return true;
  }

  int get unclaimedMissionsCount =>
      missions.where((m) => m.isCompleted && !m.claimed).length;

  Future<void> unlockTheme(String id) async {
    unlockedThemes.add(id);
    await _prefs?.setStringList(_kUnlockedThemes, unlockedThemes.toList());
  }

  Future<void> selectTheme(String id) async {
    selectedThemeId = id;
    await _prefs?.setString(_kTheme, id);
  }

  Future<void> setSound(bool value) async {
    soundEnabled = value;
    await _prefs?.setBool(_kSound, value);
  }

  Future<void> setHaptics(bool value) async {
    hapticsEnabled = value;
    await _prefs?.setBool(_kHaptics, value);
  }

  Future<void> setTutorialSeen() async {
    tutorialSeen = true;
    await _prefs?.setBool(_kTutorialSeen, true);
  }

  Future<void> resetAllProgress() async {
    await _prefs?.clear();
    highScore = 0;
    coins = 60;
    selectedThemeId = 'nile_night';
    unlockedThemes = {'nile_night'};
    gamesPlayed = 0;
    totalLines = 0;
    maxCombo = 0;
    totalBlocks = 0;
    soundEnabled = true;
    hapticsEnabled = true;
    tutorialSeen = false;
    _loadMissions();
  }
}
