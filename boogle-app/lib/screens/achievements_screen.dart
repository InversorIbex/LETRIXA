import 'package:flutter/material.dart';
import '../models/achievement.dart';
import '../services/achievement_service.dart';
import '../utils/constants.dart';

class AchievementsScreen extends StatefulWidget {
  const AchievementsScreen({super.key});

  @override
  State<AchievementsScreen> createState() => _AchievementsScreenState();
}

class _AchievementsScreenState extends State<AchievementsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<Achievement> _achievements = [];
  int _totalPoints = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: AchievementCategory.values.length, vsync: this);
    _loadAchievements();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadAchievements() async {
    setState(() => _isLoading = true);
    
    await AchievementService.checkAchievements();
    final achievements = await AchievementService.loadAchievements();
    final points = await AchievementService.getTotalPoints();
    
    setState(() {
      _achievements = achievements;
      _totalPoints = points;
      _isLoading = false;
    });
  }

  String _getCategoryName(AchievementCategory category) {
    switch (category) {
      case AchievementCategory.words:
        return 'Palabras';
      case AchievementCategory.games:
        return 'Partidas';
      case AchievementCategory.streak:
        return 'Rachas';
      case AchievementCategory.dailyChallenge:
        return 'Reto Diario';
      case AchievementCategory.social:
        return 'Social';
    }
  }

  @override
 @override
Widget build(BuildContext context) {
  final unlockedCount = _achievements.where((a) => a.isUnlocked).length;
  final totalCount = _achievements.length;
  final completionPercentage = totalCount > 0 ? (unlockedCount / totalCount * 100) : 0.0;

  return Scaffold(
    extendBodyBehindAppBar: true,
    appBar: AppBar(
      title: const Text(
        'Logros',
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
      backgroundColor: Colors.transparent,
      elevation: 0,
    ),
    body: Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF667eea),
            Color(0xFF764ba2),
            Color(0xFFf093fb),
          ],
        ),
      ),
      child: SafeArea(
        child: _isLoading
            ? const Center(
                child: CircularProgressIndicator(color: Colors.white),
              )
            : Column(
                children: [
                  // Header con stats
                  _buildHeader(unlockedCount, totalCount, completionPercentage),
                  
                  const SizedBox(height: 16),  // Espacio antes del TabBar
                  
                  // Tabs
                  _buildTabs(),
                  
                  const SizedBox(height: 16),  // 🆕 ESPACIO DESPUÉS DEL TABBAR
                  
                  // Content
                  Expanded(
                    child: TabBarView(
                      controller: _tabController,
                      children: AchievementCategory.values.map((category) {
                        final categoryAchievements = _achievements
                            .where((a) => a.category == category)
                            .toList();
                        
                        return _buildAchievementsList(categoryAchievements);
                      }).toList(),
                    ),
                  ),
                ],
              ),
      ),
    ),
  );
}

  Widget _buildHeader(int unlocked, int total, double percentage) {
    return Container(
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.white.withValues(alpha: 0.98),
            Colors.white.withValues(alpha: 0.92),
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.15),
            blurRadius: 25,
            offset: const Offset(0, 12),
            spreadRadius: -5,
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatCircle(
                icon: Icons.emoji_events,
                value: '$unlocked/$total',
                label: 'Desbloqueados',
                color: Colors.amber.shade600,
              ),
              Container(
                width: 2,
                height: 60,
                color: Colors.grey.shade300,
              ),
              _buildStatCircle(
                icon: Icons.stars,
                value: '$_totalPoints',
                label: 'Puntos',
                color: AppColors.primary,
              ),
            ],
          ),
          const SizedBox(height: 20),
          
          // Barra de progreso
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Progreso Total',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF2D3748),
                    ),
                  ),
                  Text(
                    '${percentage.toStringAsFixed(1)}%',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: percentage / 100,
                  minHeight: 12,
                  backgroundColor: Colors.grey.shade200,
                  valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatCircle({
    required IconData icon,
    required String value,
    required String label,
    required Color color,
  }) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color, size: 32),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Color(0xFF2D3748),
          ),
        ),
      ],
    );
  }

  Widget _buildTabs() {
  return Container(
    margin: const EdgeInsets.symmetric(horizontal: 20),
    padding: const EdgeInsets.all(4),  // Padding interno
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: 0.9),
      borderRadius: BorderRadius.circular(16),
    ),
    child: TabBar(
      controller: _tabController,
      isScrollable: true,
      tabAlignment: TabAlignment.start,
      indicator: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary, AppColors.accent],
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      indicatorPadding: const EdgeInsets.symmetric(horizontal: -16),  // Más ancho
      labelColor: Colors.white,
      unselectedLabelColor: const Color(0xFF2D3748),
      labelStyle: const TextStyle(
        fontWeight: FontWeight.bold,
        fontSize: 13,
      ),
      labelPadding: const EdgeInsets.symmetric(horizontal: 20),  // Más padding
      dividerColor: Colors.transparent,
      tabs: AchievementCategory.values.map((category) {
        return Tab(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(_getCategoryName(category)),
          ),
        );
      }).toList(),
    ),
  );
}

  Widget _buildAchievementsList(List<Achievement> achievements) {
    if (achievements.isEmpty) {
      return Center(
        child: Text(
          'No hay logros en esta categoría',
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.8),
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: achievements.length,
      itemBuilder: (context, index) {
        return _buildAchievementCard(achievements[index]);
      },
    );
  }

  Widget _buildAchievementCard(Achievement achievement) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        gradient: achievement.isUnlocked
            ? LinearGradient(
                colors: [
                  Colors.amber.shade400,
                  Colors.orange.shade500,
                ],
              )
            : null,
        color: achievement.isUnlocked ? null : Colors.white.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: achievement.isUnlocked ? 0.2 : 0.1),
            blurRadius: achievement.isUnlocked ? 15 : 10,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            // Icono
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: achievement.isUnlocked
                    ? Colors.white.withValues(alpha: 0.3)
                    : AppColors.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Center(
                child: Text(
                  achievement.icon,
                  style: const TextStyle(fontSize: 32),
                ),
              ),
            ),
            const SizedBox(width: 16),
            
            // Contenido
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          achievement.title,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: achievement.isUnlocked
                                ? Colors.white
                                : const Color(0xFF2D3748),
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: achievement.isUnlocked
                              ? Colors.white.withValues(alpha: 0.3)
                              : AppColors.accent.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '+${achievement.points}',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: achievement.isUnlocked
                                ? Colors.white
                                : AppColors.accent,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    achievement.description,
                    style: TextStyle(
                      fontSize: 13,
                      color: achievement.isUnlocked
                          ? Colors.white.withValues(alpha: 0.9)
                          : Colors.grey.shade600,
                    ),
                  ),
                  const SizedBox(height: 12),
                  
                  // Barra de progreso
                  if (!achievement.isUnlocked) ...[
                    Row(
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: LinearProgressIndicator(
                              value: achievement.progress,
                              minHeight: 8,
                              backgroundColor: Colors.grey.shade200,
                              valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${achievement.currentValue}/${achievement.targetValue}',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ],
                  
                  // Fecha de desbloqueo
                  if (achievement.isUnlocked && achievement.unlockedAt != null) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(
                          Icons.check_circle,
                          color: Colors.white.withValues(alpha: 0.8),
                          size: 14,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Desbloqueado el ${achievement.unlockedAt!.day}/${achievement.unlockedAt!.month}/${achievement.unlockedAt!.year}',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.white.withValues(alpha: 0.8),
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}