import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';

/// Interactive Monthly Namaz Calendar:
/// - Bright Green (#16A34A / #7CFC00) = All 5 prayers completed
/// - Amber = 1..4 prayers completed
/// - Red/Rose = Missed prayers logged
/// - Tap any date to inspect or update that date's 5 prayers!
class NamazCalendarCard extends StatefulWidget {
  const NamazCalendarCard({super.key});

  @override
  State<NamazCalendarCard> createState() => _NamazCalendarCardState();
}

class _NamazCalendarCardState extends State<NamazCalendarCard> {
  DateTime _visibleMonth = DateTime(DateTime.now().year, DateTime.now().month, 1);

  static const _prayerNames = <String, String>{
    'Fajr': 'فجر',
    'Dhuhr': 'ظہر',
    'Asr': 'عصر',
    'Maghrib': 'مغرب',
    'Isha': 'عشاء',
  };

  void _openDayEditor(BuildContext context, DateTime date) {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Consumer<AppState>(
          builder: (_, appState, __) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(18, 4, 18, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'نماز ریکارڈ — ${DateFormat('EEE, d MMM yyyy').format(date)}',
                    style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                  ),
                  const SizedBox(height: 12),
                  ..._prayerNames.entries.map((e) {
                    final status = appState.getPrayerStatus(date, e.key);
                    return ListTile(
                      dense: true,
                      title: Text(e.value, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ChoiceChip(
                            label: const Text('پڑھ لی ✅'),
                            selected: status == true,
                            selectedColor: const Color(0xFF22C55E),
                            onSelected: (_) => appState.setPrayerStatus(date, e.key, true),
                          ),
                          const SizedBox(width: 6),
                          ChoiceChip(
                            label: const Text('نہیں ❌'),
                            selected: status == false,
                            selectedColor: Colors.redAccent.withValues(alpha: 0.35),
                            onSelected: (_) => appState.setPrayerStatus(date, e.key, false),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final cs = Theme.of(context).colorScheme;
    final today = DateTime.now();

    final daysInMonth = DateTime(_visibleMonth.year, _visibleMonth.month + 1, 0).day;
    final firstWeekdayOffset = _visibleMonth.weekday % 7; // Sunday = 0

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            // Header: Month Switcher
            Row(
              children: [
                const Icon(Icons.calendar_month_rounded, color: AppColors.emeraldDeep, size: 20),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'نماز کیلنڈر — ${DateFormat('MMMM yyyy').format(_visibleMonth)}',
                    style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(Icons.chevron_right_rounded),
                  onPressed: () => setState(() {
                    _visibleMonth = DateTime(_visibleMonth.year, _visibleMonth.month - 1, 1);
                  }),
                ),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(Icons.chevron_left_rounded),
                  onPressed: () => setState(() {
                    _visibleMonth = DateTime(_visibleMonth.year, _visibleMonth.month + 1, 1);
                  }),
                ),
              ],
            ),
            const SizedBox(height: 6),

            // Legend
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _LegendDot(color: Color(0xFF16A34A), label: '۵ مکمل (گرین)'),
                _LegendDot(color: Color(0xFFF59E0B), label: 'کچھ نمازیں'),
                _LegendDot(color: Color(0xFFEF4444), label: 'قضا'),
              ],
            ),
            const SizedBox(height: 10),

            // Weekday Headers
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: const ['اتوار', 'پیر', 'منگل', 'بدھ', 'جمعرات', 'جمعہ', 'ہفتہ']
                  .map((d) => Expanded(
                        child: Text(
                          d,
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w700, color: Colors.grey),
                        ),
                      ))
                  .toList(),
            ),
            const SizedBox(height: 6),

            // Calendar Days Grid
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: firstWeekdayOffset + daysInMonth,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                crossAxisSpacing: 5,
                mainAxisSpacing: 5,
              ),
              itemBuilder: (ctx, idx) {
                if (idx < firstWeekdayOffset) return const SizedBox.shrink();
                final dayNum = idx - firstWeekdayOffset + 1;
                final date = DateTime(_visibleMonth.year, _visibleMonth.month, dayNum);
                final isToday = date.year == today.year &&
                    date.month == today.month &&
                    date.day == today.day;

                int prayedCount = 0;
                int missedCount = 0;
                for (final k in _prayerNames.keys) {
                  final st = appState.getPrayerStatus(date, k);
                  if (st == true) prayedCount++;
                  if (st == false) missedCount++;
                }

                Color bg;
                Color fg;
                if (prayedCount == 5) {
                  bg = const Color(0xFF16A34A); // Full Green!
                  fg = Colors.white;
                } else if (prayedCount > 0) {
                  bg = const Color(0xFFF59E0B).withValues(alpha: 0.28);
                  fg = const Color(0xFF92400E);
                } else if (missedCount > 0) {
                  bg = const Color(0xFFEF4444).withValues(alpha: 0.22);
                  fg = const Color(0xFFB91C1C);
                } else {
                  bg = cs.outline.withValues(alpha: 0.22);
                  fg = cs.onSurface;
                }

                return InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: () => _openDayEditor(context, date),
                  child: Container(
                    decoration: BoxDecoration(
                      color: bg,
                      borderRadius: BorderRadius.circular(10),
                      border: isToday
                          ? Border.all(color: AppColors.limeShine, width: 2.2)
                          : null,
                    ),
                    alignment: Alignment.center,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '$dayNum',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                            color: fg,
                          ),
                        ),
                        if (prayedCount > 0)
                          Text(
                            '$prayedCount/5',
                            style: TextStyle(
                              fontSize: 7.5,
                              fontWeight: FontWeight.w800,
                              color: fg.withValues(alpha: 0.9),
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;
  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        CircleAvatar(radius: 4.5, backgroundColor: color),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700)),
      ],
    );
  }
}
