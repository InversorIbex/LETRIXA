import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

/// Gráfico de barras para palabras por longitud
class WordsLengthChart extends StatelessWidget {
  final Map<int, double> wordsPercentage;

  const WordsLengthChart({
    super.key,
    required this.wordsPercentage,
  });

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1.5,
      child: Padding(
        padding: const EdgeInsets.only(top: 16),
        child: BarChart(
          BarChartData(
            alignment: BarChartAlignment.spaceAround,
            maxY: 100,
            barTouchData: BarTouchData(
              enabled: true,
              touchTooltipData: BarTouchTooltipData(
                getTooltipColor: (group) => Colors.black87,
                tooltipPadding: const EdgeInsets.all(8),
                tooltipMargin: 8,
                getTooltipItem: (group, groupIndex, rod, rodIndex) {
                  return BarTooltipItem(
                    '${rod.toY.toStringAsFixed(1)}%',
                    const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  );
                },
              ),
            ),
            titlesData: FlTitlesData(
              show: true,
              rightTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              topTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  getTitlesWidget: (value, meta) {
                    final labels = ['3', '4', '5', '6+'];
                    if (value.toInt() >= 0 && value.toInt() < labels.length) {
                      return Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          labels[value.toInt()],
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      );
                    }
                    return const Text('');
                  },
                  reservedSize: 32,
                ),
              ),
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 40,
                  interval: 25,
                  getTitlesWidget: (value, meta) {
                    return Text(
                      '${value.toInt()}%',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    );
                  },
                ),
              ),
            ),
            borderData: FlBorderData(show: false),
            gridData: FlGridData(
              show: true,
              drawVerticalLine: false,
              getDrawingHorizontalLine: (value) {
                return FlLine(
                  color: Colors.white.withValues(alpha: 0.1),
                  strokeWidth: 1,
                );
              },
            ),
            barGroups: [
              _makeGroupData(0, wordsPercentage[3] ?? 0, Colors.yellow.shade300),
              _makeGroupData(1, wordsPercentage[4] ?? 0, Colors.green.shade300),
              _makeGroupData(2, wordsPercentage[5] ?? 0, Colors.blue.shade300),
              _makeGroupData(3, wordsPercentage[6] ?? 0, Colors.purple.shade300),
            ],
          ),
        ),
      ),
    );
  }

  BarChartGroupData _makeGroupData(int x, double y, Color color) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: y,
          color: color,
          width: 24,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(6),
            topRight: Radius.circular(6),
          ),
          backDrawRodData: BackgroundBarChartRodData(
            show: true,
            toY: 100,
            color: Colors.white.withValues(alpha: 0.1),
          ),
        ),
      ],
    );
  }
}

/// Gráfico de barras horizontales para distribución de intentos
class AttemptsDistributionChart extends StatelessWidget {
  final List<int> attempts;
  final int total;

  const AttemptsDistributionChart({
    super.key,
    required this.attempts,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: List.generate(6, (index) {
        final count = index < attempts.length ? attempts[index] : 0;
        final percentage = total > 0 ? (count / total * 100) : 0.0;
        final label = index < 5 ? 'Intento ${index + 1}' : 'Fallido';
        final color = index < 5 ? Colors.green.shade300 : Colors.red.shade300;
        
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Row(
            children: [
              SizedBox(
                width: 80,
                child: Text(
                  label,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final fullWidth = constraints.maxWidth;
                    final fillWidth =
                        fullWidth * (percentage / 100).clamp(0.0, 1.0);
                    final label = '${percentage.toStringAsFixed(0)}%';
                    // Ancho mínimo para que "100%" quepa dentro de la barra.
                    // Si la zona coloreada es más estrecha, el % se pinta fuera
                    // (a la derecha de la barra) para que sea legible.
                    final fitsInside = fillWidth >= 34;

                    return SizedBox(
                      height: 28,
                      width: fullWidth,
                      child: Stack(
                        children: [
                          // Pista de fondo (ocupa todo el ancho)
                          Positioned.fill(
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                          ),
                          // Zona coloreada (con % dentro si cabe)
                          Positioned(
                            left: 0,
                            top: 0,
                            bottom: 0,
                            width: fillWidth,
                            child: Container(
                              decoration: BoxDecoration(
                                color: color,
                                borderRadius: BorderRadius.circular(14),
                                boxShadow: [
                                  BoxShadow(
                                    color: color.withValues(alpha: 0.5),
                                    blurRadius: 8,
                                    spreadRadius: 1,
                                  ),
                                ],
                              ),
                              child: fitsInside
                                  ? Center(
                                      child: Text(
                                        label,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12,
                                        ),
                                      ),
                                    )
                                  : null,
                            ),
                          ),
                          // % fuera de la barra cuando no cabe dentro
                          if (!fitsInside && percentage > 0)
                            Positioned(
                              left: fillWidth + 6,
                              top: 0,
                              bottom: 0,
                              child: Center(
                                child: Text(
                                  label,
                                  style: TextStyle(
                                    color: color,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 35,
                child: Text(
                  '$count',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.right,
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}

/// Gráfico circular para win rate
class WinRatePieChart extends StatelessWidget {
  final double winPercentage;

  const WinRatePieChart({
    super.key,
    required this.winPercentage,
  });

  @override
  Widget build(BuildContext context) {
    final losePercentage = 100 - winPercentage;
    
    return AspectRatio(
      aspectRatio: 1.3,
      child: Stack(
        alignment: Alignment.center,
        children: [
          PieChart(
            PieChartData(
              sectionsSpace: 4,
              centerSpaceRadius: 60,
              sections: [
                PieChartSectionData(
                  color: Colors.green.shade400,
                  value: winPercentage,
                  title: '',
                  radius: 35,
                  badgeWidget: null,
                ),
                PieChartSectionData(
                  color: Colors.red.shade400,
                  value: losePercentage,
                  title: '',
                  radius: 35,
                  badgeWidget: null,
                ),
              ],
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${winPercentage.toStringAsFixed(1)}%',
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const Text(
                'Victorias',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Calendario de rachas estilo GitHub
class StreakCalendar extends StatelessWidget {
  final int currentStreak;
  final int maxStreak;

  /// Estado de los últimos 28 días: 'won' (verde), 'lost' (rojo) o
  /// 'none' (gris). El primer elemento es el día más antiguo, el último hoy.
  /// Si está vacío, el mini-calendario cae al comportamiento por racha.
  final List<String> dailyResults;

  const StreakCalendar({
    super.key,
    required this.currentStreak,
    required this.maxStreak,
    this.dailyResults = const [],
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStreakStat(
                icon: Icons.local_fire_department,
                label: 'Racha actual',
                value: '$currentStreak',
                color: Colors.orange.shade400,
              ),
              Container(
                width: 2,
                height: 50,
                color: Colors.white.withValues(alpha: 0.2),
              ),
              _buildStreakStat(
                icon: Icons.emoji_events,
                label: 'Mejor racha',
                value: '$maxStreak',
                color: Colors.amber.shade400,
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildMiniCalendar(),
          const SizedBox(height: 12),
          _buildLegend(),
        ],
      ),
    );
  }

  Widget _buildLegend() {
    Widget item(Color color, String text) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(3),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.2),
                  width: 1,
                ),
              ),
            ),
            const SizedBox(width: 5),
            Text(
              text,
              style: TextStyle(
                fontSize: 10,
                color: Colors.white.withValues(alpha: 0.8),
              ),
            ),
          ],
        );

    return Wrap(
      spacing: 14,
      runSpacing: 6,
      alignment: WrapAlignment.center,
      children: [
        item(Colors.green.shade400, 'Resuelto'),
        item(Colors.red.shade400, 'Fallado'),
        item(Colors.white.withValues(alpha: 0.15), 'Sin jugar'),
      ],
    );
  }

  Widget _buildStreakStat({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Column(
      children: [
        Icon(icon, color: color, size: 32),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.white.withValues(alpha: 0.8),
          ),
        ),
      ],
    );
  }

  Widget _buildMiniCalendar() {
    final today = DateTime.now();

    return Wrap(
      spacing: 4,
      runSpacing: 4,
      children: List.generate(28, (index) {
        // index 0 = hace 27 días … index 27 = hoy (mismo orden que dailyResults)
        Color color;
        if (dailyResults.length == 28) {
          switch (dailyResults[index]) {
            case 'won':
              color = Colors.green.shade400;
              break;
            case 'lost':
              color = Colors.red.shade400;
              break;
            default:
              color = Colors.white.withValues(alpha: 0.15);
          }
        } else {
          // Fallback: colorear por racha actual si no hay historial detallado.
          final daysAgo = 27 - index;
          color = daysAgo < currentStreak
              ? Colors.green.shade400
              : Colors.white.withValues(alpha: 0.15);
        }

        return Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.2),
              width: 1,
            ),
          ),
        );
      }),
    );
  }
}

/// Indicador de progreso circular con porcentaje
class ProgressCircle extends StatelessWidget {
  final double percentage;
  final String label;
  final Color color;
  final IconData? icon;

  const ProgressCircle({
    super.key,
    required this.percentage,
    required this.label,
    required this.color,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          width: 100,
          height: 100,
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: percentage / 100),
            duration: const Duration(milliseconds: 1500),
            curve: Curves.easeOutCubic,
            builder: (context, value, child) {
              return CustomPaint(
                painter: _CircularProgressPainter(
                  value: value,
                  color: color,
                ),
                child: child,
              );
            },
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null)
                  Icon(icon, color: color, size: 28),
                const SizedBox(height: 4),
                Text(
                  '${percentage.toStringAsFixed(0)}%',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

/// Painter personalizado para el círculo de progreso
class _CircularProgressPainter extends CustomPainter {
  final double value;
  final Color color;

  _CircularProgressPainter({
    required this.value,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 4;

    // Fondo
    final backgroundPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.2)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, backgroundPaint);

    // Progreso
    final progressPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round;

    final arcAngle = 2 * 3.14159 * value;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -3.14159 / 2,
      arcAngle,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(_CircularProgressPainter oldDelegate) {
    return oldDelegate.value != value || oldDelegate.color != color;
  }
}