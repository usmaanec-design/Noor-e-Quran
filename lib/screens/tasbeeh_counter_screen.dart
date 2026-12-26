import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../data/islamic_content_data.dart';
import '../services/app_state.dart';
import '../services/audio_player_service.dart';
import '../theme/app_theme.dart';
import '../widgets/khushoo_focus_button.dart';
import '../widgets/luxury_ui.dart';

enum _TasbeehCounterMode {
  dilKiTasbeeh,
  classicBeads,
  classicDigital,
}

class _ZikrItem {
  final String? customId;
  final String title;
  final String subtitle;
  final int defaultTarget;

  const _ZikrItem({
    this.customId,
    required this.title,
    required this.subtitle,
    required this.defaultTarget,
  });

  bool get isCustom => customId != null;
}

class TasbeehCounterScreen extends StatefulWidget {
  const TasbeehCounterScreen({super.key});

  @override
  State<TasbeehCounterScreen> createState() => _TasbeehCounterScreenState();
}

class _TasbeehCounterScreenState extends State<TasbeehCounterScreen>
    with TickerProviderStateMixin {
  // Default: Dil Ki Tasbeeh (Water Faucet + Heart Fill)
  _TasbeehCounterMode _mode = _TasbeehCounterMode.dilKiTasbeeh;
  double _beadShift = 0.0;
  bool _faucetPressed = false;

  // Animations for Dil Ki Tasbeeh
  late AnimationController _dropController;
  late Animation<double> _dropAnimation;
  late AnimationController _heartPulseController;
  late Animation<double> _heartPulseAnimation;
  late AnimationController _splashController;

  @override
  void initState() {
    super.initState();

    _dropController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 360),
    );
    _dropAnimation = Tween<double>(begin: 0, end: 92).animate(
      CurvedAnimation(parent: _dropController, curve: Curves.easeInQuad),
    );

    _heartPulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 170),
    );
    _heartPulseAnimation = Tween<double>(begin: 1.0, end: 1.055).animate(
      CurvedAnimation(parent: _heartPulseController, curve: Curves.easeOut),
    );

    _splashController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 340),
    );
  }

  @override
  void dispose() {
    _dropController.dispose();
    _heartPulseController.dispose();
    _splashController.dispose();
    super.dispose();
  }

  List<_ZikrItem> _allZikrs(AppState appState) {
    final list = <_ZikrItem>[
      for (final d in kDhikrPresets)
        _ZikrItem(
          title: d.arabic,
          subtitle: '${d.urdu} • ${d.virtue}',
          defaultTarget: d.defaultTarget,
        ),
      for (final c in appState.customTasbeehs)
        _ZikrItem(
          customId: c['id']?.toString(),
          title: c['title']?.toString() ?? 'Custom Zikr',
          subtitle: (c['subtitle']?.toString().isNotEmpty ?? false)
              ? c['subtitle'].toString()
              : 'کسٹم تسبیح',
          defaultTarget: (c['target'] as num?)?.toInt() ?? 33,
        ),
    ];
    return list;
  }

  _ZikrItem _currentZikr(AppState appState) {
    final all = _allZikrs(appState);
    if (all.isEmpty) {
      return const _ZikrItem(
        title: 'سُبْحَانَ اللَّهِ',
        subtitle: 'اللہ پاک ہے',
        defaultTarget: 33,
      );
    }
    final safeIdx = appState.tasbeehDhikrIndex.clamp(0, all.length - 1);
    return all[safeIdx];
  }

  Future<void> _onTapDilKiTasbeeh(AppState appState) async {
    if (appState.tasbeehCount >= appState.tasbeehTarget) {
      _showCompletionDialog(appState, _currentZikr(appState));
      return;
    }

    HapticFeedback.lightImpact();

    setState(() => _faucetPressed = true);
    Future.delayed(const Duration(milliseconds: 120), () {
      if (mounted) setState(() => _faucetPressed = false);
    });

    if (appState.tasbeehSoundEnabled) {
      context.read<AudioPlayerService>().playWaterDrop();
    }

    final reachedTarget = await appState.incrementTasbeeh(stopAtTarget: true);

    _dropController.forward(from: 0).then((_) {
      if (!mounted) return;
      _dropController.reset();
      _splashController.forward(from: 0);
      _heartPulseController.forward(from: 0).then((_) {
        if (mounted) _heartPulseController.reverse();
      });
    });

    if (reachedTarget) {
      HapticFeedback.heavyImpact();
      final zikr = _currentZikr(appState);
      await appState.addTasbeehHistory(
        zikr: zikr.title,
        count: appState.tasbeehTarget,
        target: appState.tasbeehTarget,
        completed: true,
      );
      Future.delayed(const Duration(milliseconds: 460), () {
        if (!mounted) return;
        _showCompletionDialog(appState, zikr);
      });
    }
  }

  Future<void> _onTapClassic(AppState appState) async {
    HapticFeedback.lightImpact();
    if (appState.tasbeehSoundEnabled) {
      context.read<AudioPlayerService>().playTasbeehClick();
    }
    final reachedTarget = await appState.incrementTasbeeh(stopAtTarget: false);
    setState(() => _beadShift = _beadShift == 0.0 ? 1.0 : 0.0);

    if (reachedTarget) {
      HapticFeedback.heavyImpact();
      final zikr = _currentZikr(appState);
      await appState.addTasbeehHistory(
        zikr: zikr.title,
        count: appState.tasbeehTarget,
        target: appState.tasbeehTarget,
        completed: true,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'ماشاءاللہ! ${appState.tasbeehTarget} ${zikr.title} مکمل — ہسٹری میں محفوظ ہو گئی',
            ),
            backgroundColor: const Color(0xFF0F766E),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Future<void> _resetCounter(AppState appState) async {
    HapticFeedback.mediumImpact();
    await appState.resetTasbeeh();
  }

  Future<void> _saveCurrentSessionToHistory(AppState appState) async {
    if (appState.tasbeehCount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('محفوظ کرنے کے لیے کم از کم 1 مرتبہ تسبیح پڑھیں'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    final zikr = _currentZikr(appState);
    final isDone = appState.tasbeehCount >= appState.tasbeehTarget;
    await appState.addTasbeehHistory(
      zikr: zikr.title,
      count: appState.tasbeehCount,
      target: appState.tasbeehTarget,
      completed: isDone,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'ہسٹری میں محفوظ ہو گیا: ${zikr.title} (${appState.tasbeehCount}/${appState.tasbeehTarget})',
        ),
        backgroundColor: const Color(0xFF0F766E),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showCompletionDialog(AppState appState, _ZikrItem zikr) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Column(
          children: [
            Icon(Icons.favorite_rounded, color: Color(0xFFE53935), size: 54),
            SizedBox(height: 10),
            Text(
              'MashaAllah! ماشاءاللہ',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 21),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              zikr.title,
              textAlign: TextAlign.center,
              style: AppTheme.arabicStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF0F766E),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Aap ki ${appState.tasbeehTarget} tasbeeh mukammal ho gayi hai aur history mein save kar di gayi hai. Allah qabool farmaye!',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 14),
            ),
          ],
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              _resetCounter(appState);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0F766E),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
            ),
            child: const Text('Dobara Shuru Karein'),
          ),
        ],
      ),
    );
  }

  Future<void> _showCustomTargetDialog(AppState appState) async {
    final controller = TextEditingController(text: '${appState.tasbeehTarget}');
    final result = await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: const Text(
          'Custom Target Set Karein',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Apni marzi ka tasbeeh target likhein (maslan 11, 41, 100, 313, 500, 1000):',
              style: TextStyle(fontSize: 13),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              autofocus: true,
              decoration: InputDecoration(
                labelText: 'Target Number',
                hintText: 'e.g. 500',
                prefixIcon: const Icon(Icons.flag_rounded),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final parsed = int.tryParse(controller.text.trim());
              if (parsed != null && parsed > 0) {
                Navigator.pop(ctx, parsed);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0F766E),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Set Target'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (result != null && result > 0) {
      await appState.setTasbeehTarget(result);
    }
  }

  Future<void> _showAddCustomTasbeehDialog(AppState appState) async {
    final titleCtrl = TextEditingController();
    final subCtrl = TextEditingController();
    final targetCtrl = TextEditingController(text: '33');

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: const Row(
          children: [
            Icon(Icons.edit_note_rounded, color: Color(0xFF0F766E)),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'Custom Tasbeeh Likhein',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleCtrl,
                autofocus: true,
                decoration: InputDecoration(
                  labelText: 'Tasbeeh / Zikr *',
                  hintText: 'e.g. یَا حَیُّ یَا قَیُّوْمُ / Ya Hayyu Ya Qayyum',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: subCtrl,
                decoration: InputDecoration(
                  labelText: 'Tarjuma / Note (Optional)',
                  hintText: 'e.g. Aey Zinda aur Qaim rehne walay',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: targetCtrl,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: InputDecoration(
                  labelText: 'Default Target',
                  hintText: '33',
                  prefixIcon: const Icon(Icons.flag_outlined),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton.icon(
            onPressed: () async {
              final title = titleCtrl.text.trim();
              if (title.isEmpty) return;
              final target = int.tryParse(targetCtrl.text.trim()) ?? 33;
              await appState.addCustomTasbeeh(
                title: title,
                subtitle: subCtrl.text.trim(),
                target: target > 0 ? target : 33,
              );
              final newIndex = kDhikrPresets.length + appState.customTasbeehs.length - 1;
              await appState.setTasbeehDhikr(
                newIndex,
                targetOverride: target > 0 ? target : 33,
              );
              if (ctx.mounted) Navigator.pop(ctx, true);
            },
            icon: const Icon(Icons.save_rounded, size: 18),
            label: const Text('Save & Parhein'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0F766E),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
    );

    titleCtrl.dispose();
    subCtrl.dispose();
    targetCtrl.dispose();

    if (saved == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Custom Tasbeeh save ho gayi! Ab aap isay parh sakte hain.'),
          backgroundColor: Color(0xFF0F766E),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _showZikrPickerSheet(AppState appState) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Consumer<AppState>(
          builder: (context, state, _) {
            final all = _allZikrs(state);
            final currentIdx = state.tasbeehDhikrIndex.clamp(0, all.length - 1);
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 14, 18, 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 42,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey.withValues(alpha: 0.35),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Zikr / Tasbeeh Chunein',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        FilledButton.icon(
                          onPressed: () {
                            Navigator.pop(ctx);
                            _showAddCustomTasbeehDialog(state);
                          },
                          icon: const Icon(Icons.add_rounded, size: 18),
                          label: const Text('Custom Likhein'),
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xFF0F766E),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        maxHeight: MediaQuery.of(context).size.height * 0.55,
                      ),
                      child: ListView.separated(
                        shrinkWrap: true,
                        itemCount: all.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 6),
                        itemBuilder: (_, idx) {
                          final item = all[idx];
                          final selected = idx == currentIdx;
                          return ListTile(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                              side: BorderSide(
                                color: selected
                                    ? const Color(0xFF0F766E)
                                    : Colors.grey.withValues(alpha: 0.2),
                                width: selected ? 1.5 : 1,
                              ),
                            ),
                            tileColor: selected
                                ? const Color(0xFF0F766E).withValues(alpha: 0.08)
                                : null,
                            title: Text(
                              item.title,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 16,
                              ),
                            ),
                            subtitle: Text(
                              '${item.subtitle} • ہدف: ${item.defaultTarget}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 12),
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (item.isCustom)
                                  IconButton(
                                    icon: const Icon(
                                      Icons.delete_outline_rounded,
                                      color: Colors.redAccent,
                                      size: 20,
                                    ),
                                    tooltip: 'Delete custom tasbeeh',
                                    onPressed: () async {
                                      await state.deleteCustomTasbeeh(item.customId!);
                                      if (state.tasbeehDhikrIndex >=
                                          _allZikrs(state).length) {
                                        await state.setTasbeehDhikr(0);
                                      }
                                    },
                                  ),
                                if (selected)
                                  const Icon(
                                    Icons.check_circle_rounded,
                                    color: Color(0xFF0F766E),
                                  ),
                              ],
                            ),
                            onTap: () {
                              state.setTasbeehDhikr(
                                idx,
                                targetOverride: item.defaultTarget,
                              );
                              Navigator.pop(ctx);
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showHistorySheet(AppState appState) {
    final df = DateFormat('dd MMM yyyy • hh:mm a');
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Consumer<AppState>(
          builder: (context, state, _) {
            final history = state.tasbeehHistory;
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 14, 18, 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 42,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey.withValues(alpha: 0.35),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        const Icon(Icons.history_rounded, color: Color(0xFF0F766E)),
                        const SizedBox(width: 8),
                        const Expanded(
                          child: Text(
                            'Tasbeeh History (تسبیح ہسٹری)',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        if (history.isNotEmpty)
                          TextButton.icon(
                            onPressed: () => state.clearTasbeehHistory(),
                            icon: const Icon(Icons.delete_sweep_rounded, size: 18),
                            label: const Text('Clear'),
                            style: TextButton.styleFrom(
                              foregroundColor: Colors.redAccent,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: _HistoryStatTile(
                            label: 'کل تسبیحات (Lifetime)',
                            value: '${state.tasbeehLifetime}',
                            icon: Icons.favorite_rounded,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _HistoryStatTile(
                            label: 'محفوظ سیشنز (Sessions)',
                            value: '${history.length}',
                            icon: Icons.check_circle_rounded,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    if (history.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 34),
                        child: Column(
                          children: [
                            Icon(Icons.history_toggle_off_rounded,
                                size: 46, color: Colors.grey),
                            SizedBox(height: 8),
                            Text(
                              'Abhi koi tasbeeh history save nahi hui.',
                              style: TextStyle(color: Colors.grey),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Jab tasbeeh mukammal hogi ya aap Save dabayenge, yahan dikhegi.',
                              textAlign: TextAlign.center,
                              style: TextStyle(fontSize: 12, color: Colors.grey),
                            ),
                          ],
                        ),
                      )
                    else
                      ConstrainedBox(
                        constraints: BoxConstraints(
                          maxHeight: MediaQuery.of(context).size.height * 0.5,
                        ),
                        child: ListView.separated(
                          shrinkWrap: true,
                          itemCount: history.length,
                          separatorBuilder: (_, __) => const SizedBox(height: 8),
                          itemBuilder: (_, idx) {
                            final h = history[idx];
                            final zikr = h['zikr']?.toString() ?? '';
                            final count = (h['count'] as num?)?.toInt() ?? 0;
                            final target = (h['target'] as num?)?.toInt() ?? 33;
                            final completed = h['completed'] == true;
                            final ts = (h['timestamp'] as num?)?.toInt() ?? 0;
                            final dateStr = ts > 0
                                ? df.format(DateTime.fromMillisecondsSinceEpoch(ts))
                                : '';
                            return Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: const Color(0xFF0F766E).withValues(alpha: 0.2),
                                ),
                              ),
                              child: Row(
                                children: [
                                  CircleAvatar(
                                    radius: 18,
                                    backgroundColor: completed
                                        ? const Color(0xFF0F766E).withValues(alpha: 0.14)
                                        : AppColors.gold.withValues(alpha: 0.18),
                                    child: Icon(
                                      completed
                                          ? Icons.favorite_rounded
                                          : Icons.bookmark_rounded,
                                      size: 18,
                                      color: completed
                                          ? const Color(0xFFE53935)
                                          : const Color(0xFFB4831D),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          zikr,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 15,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          '$count / $target  •  ${completed ? 'Mukammal' : 'Saved'}  •  $dateStr',
                                          style: TextStyle(
                                            fontSize: 11.5,
                                            color: Colors.grey.shade600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(
                                      Icons.close_rounded,
                                      size: 18,
                                      color: Colors.grey,
                                    ),
                                    onPressed: () {
                                      final id = h['id']?.toString();
                                      if (id != null) {
                                        state.deleteTasbeehHistory(id);
                                      }
                                    },
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                  ],
                ),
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final zikr = _currentZikr(appState);
    final count = appState.tasbeehCount;
    final target = appState.tasbeehTarget;
    final progress = (count / target).clamp(0.0, 1.0);
    final bgColor = isDark ? const Color(0xFF071B17) : const Color(0xFFF3F8F6);

    final isFocus = appState.isFocusMode;

    return Scaffold(
      backgroundColor: bgColor,
      body: Stack(
        children: [
          SafeArea(
            child: Column(
              children: [
                // Top Bar (slides up smoothly in Khushoo / Focus Mode)
                AnimatedSlide(
                  duration: const Duration(milliseconds: 240),
                  curve: Curves.easeInOutCubic,
                  offset: isFocus ? const Offset(0, -1) : Offset.zero,
                  child: AnimatedOpacity(
                    duration: const Duration(milliseconds: 200),
                    opacity: isFocus ? 0.0 : 1.0,
                    child: isFocus
                        ? const SizedBox.shrink()
                        : Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 6),
              child: Row(
                children: [
                  _SoftIconButton(
                    icon: Icons.arrow_back_ios_new_rounded,
                    tooltip: 'Back',
                    isDark: isDark,
                    onTap: () => Navigator.of(context).maybePop(),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      children: [
                        Text(
                          _mode == _TasbeehCounterMode.dilKiTasbeeh
                              ? 'Dil Ki Tasbeeh'
                              : 'تسبیح کاؤنٹر',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: isDark ? Colors.white : const Color(0xFF0B3B38),
                            letterSpacing: 0.2,
                          ),
                        ),
                        Text(
                          _mode == _TasbeehCounterMode.dilKiTasbeeh
                              ? 'نورِ قرآن • روحانی تسبیح کاؤنٹر'
                              : 'کلاسک تسبیح موڈ',
                          style: TextStyle(
                            fontSize: 11.5,
                            color: isDark
                                ? Colors.teal.shade200
                                : const Color(0xFF537370),
                          ),
                        ),
                      ],
                    ),
                  ),
                  _SoftIconButton(
                    icon: appState.tasbeehSoundEnabled
                        ? Icons.volume_up_rounded
                        : Icons.volume_off_rounded,
                    tooltip: appState.tasbeehSoundEnabled
                        ? 'Pani ki awaz ON'
                        : 'Awaz OFF',
                    isDark: isDark,
                    active: appState.tasbeehSoundEnabled,
                    onTap: () => appState
                        .setTasbeehSoundEnabled(!appState.tasbeehSoundEnabled),
                  ),
                  const SizedBox(width: 6),
                  _SoftIconButton(
                    icon: Icons.history_rounded,
                    tooltip: 'Tasbeeh History',
                    isDark: isDark,
                    badgeCount: appState.tasbeehHistory.length,
                    onTap: () => _showHistorySheet(appState),
                  ),
                  const SizedBox(width: 6),
                  _SoftIconButton(
                    icon: Icons.refresh_rounded,
                    tooltip: 'Reset Counter',
                    isDark: isDark,
                    onTap: () => _resetCounter(appState),
                  ),
                ],
              ),
            ),
                  ),
                ),

            // Counter Style Switcher (hidden in Focus Mode for distraction-free Tasbeeh)
            if (!isFocus)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF0E2B25) : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isDark
                        ? Colors.teal.withValues(alpha: 0.25)
                        : const Color(0xFFDDEAE6),
                  ),
                ),
                child: Row(
                  children: [
                    _ModeTab(
                      label: 'دل کی تسبیح',
                      icon: Icons.water_drop_rounded,
                      selected: _mode == _TasbeehCounterMode.dilKiTasbeeh,
                      isDark: isDark,
                      onTap: () => setState(
                          () => _mode = _TasbeehCounterMode.dilKiTasbeeh),
                    ),
                    _ModeTab(
                      label: 'دانوں والی',
                      icon: Icons.grain_rounded,
                      selected: _mode == _TasbeehCounterMode.classicBeads,
                      isDark: isDark,
                      onTap: () => setState(
                          () => _mode = _TasbeehCounterMode.classicBeads),
                    ),
                    _ModeTab(
                      label: 'ڈیجیٹل',
                      icon: Icons.donut_large_rounded,
                      selected: _mode == _TasbeehCounterMode.classicDigital,
                      isDark: isDark,
                      onTap: () => setState(
                          () => _mode = _TasbeehCounterMode.classicDigital),
                    ),
                  ],
                ),
              ),
            ),

            // Unified Zikr Selector + Target Pills Bar (matches mockup!)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 4),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF0E2B25) : Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.045),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                  border: Border.all(
                    color: isDark
                        ? Colors.teal.withValues(alpha: 0.22)
                        : const Color(0xFFE3EEEB),
                  ),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: () => _showZikrPickerSheet(appState),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 4,
                              ),
                              child: Row(
                                children: [
                                  Text(
                                    'Zikr: ',
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: isDark
                                          ? Colors.teal.shade200
                                          : const Color(0xFF5A7774),
                                    ),
                                  ),
                                  Expanded(
                                    child: Text(
                                      zikr.title,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 15.5,
                                        fontWeight: FontWeight.w700,
                                        color: isDark
                                            ? Colors.white
                                            : const Color(0xFF0D3B38),
                                      ),
                                    ),
                                  ),
                                  const Icon(
                                    Icons.keyboard_arrow_down_rounded,
                                    color: Color(0xFF0F766E),
                                    size: 20,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        Container(
                          width: 1,
                          height: 24,
                          color: Colors.grey.withValues(alpha: 0.25),
                          margin: const EdgeInsets.symmetric(horizontal: 6),
                        ),
                        // Quick "+ Custom Zikr" button
                        InkWell(
                          borderRadius: BorderRadius.circular(10),
                          onTap: () => _showAddCustomTasbeehDialog(appState),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF0F766E).withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.add_rounded,
                                    size: 15, color: Color(0xFF0F766E)),
                                SizedBox(width: 2),
                                Text(
                                  'Custom',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF0F766E),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    // Target Pills: 33, 99, 100 + Custom Target
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        ...[33, 99, 100].map((val) {
                          final selected = target == val;
                          return Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: _TargetPill(
                              label: '$val',
                              selected: selected,
                              isDark: isDark,
                              onTap: () => appState.setTasbeehTarget(val),
                            ),
                          );
                        }),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: _TargetPill(
                            label: ![33, 99, 100].contains(target)
                                ? 'Target: $target'
                                : '+ Target',
                            selected: ![33, 99, 100].contains(target),
                            isDark: isDark,
                            onTap: () => _showCustomTargetDialog(appState),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // Body Content based on Selected Mode
            Expanded(
              child: _mode == _TasbeehCounterMode.dilKiTasbeeh
                  ? _buildDilKiTasbeehBody(appState, zikr, count, target, progress, isDark)
                  : _buildClassicBody(appState, zikr, count, target, progress, isDark),
            ),
          ],
        ),
      ),
          const KhushooFocusButton(),
        ],
      ),
    );
  }

  Widget _buildDilKiTasbeehBody(
    AppState appState,
    _ZikrItem zikr,
    int count,
    int target,
    double progress,
    bool isDark,
  ) {
    final pct = (progress * 100).round();

    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 6, 18, 16),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight - 22),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Interactive Faucet + Falling Water Droplet + Heart Stage
                SizedBox(
                  height: 360,
                  width: double.infinity,
                  child: Stack(
                    alignment: Alignment.topCenter,
                    clipBehavior: Clip.none,
                    children: [
                      // Falling Glossy Water Droplet
                      AnimatedBuilder(
                        animation: _dropAnimation,
                        builder: (context, _) {
                          final active = _dropController.isAnimating;
                          return Positioned(
                            top: 96 + _dropAnimation.value,
                            child: Opacity(
                              opacity: active ? 1.0 : 0.0,
                              child: CustomPaint(
                                size: const Size(24, 34),
                                painter: _GlossyDropletPainter(),
                              ),
                            ),
                          );
                        },
                      ),

                      // Subtle Impact Splash Ring on top of Heart
                      AnimatedBuilder(
                        animation: _splashController,
                        builder: (context, _) {
                          final v = _splashController.value;
                          if (!_splashController.isAnimating || v <= 0) {
                            return const SizedBox.shrink();
                          }
                          return Positioned(
                            top: 185,
                            child: Opacity(
                              opacity: (1.0 - v).clamp(0.0, 1.0),
                              child: Container(
                                width: 32 + v * 68,
                                height: 14 + v * 20,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(40),
                                  border: Border.all(
                                    color: const Color(0xFF38BDF8),
                                    width: 2.2 * (1 - v),
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),

                      // Anatomical Heart Image (Grayscale Base -> Bottom-to-Top Color Fill)
                      Positioned(
                        bottom: 4,
                        child: GestureDetector(
                          onTap: () => _onTapDilKiTasbeeh(appState),
                          child: ScaleTransition(
                            scale: _heartPulseAnimation,
                            child: Container(
                              width: 210,
                              height: 215,
                              decoration: isDark
                                  ? BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: Colors.white.withValues(alpha: 0.94),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.redAccent.withValues(
                                            alpha: 0.12 + progress * 0.25,
                                          ),
                                          blurRadius: 28,
                                          spreadRadius: 2,
                                        ),
                                      ],
                                    )
                                  : null,
                              padding: isDark
                                  ? const EdgeInsets.all(14)
                                  : EdgeInsets.zero,
                              child: TweenAnimationBuilder<double>(
                                tween: Tween<double>(end: progress),
                                duration: const Duration(milliseconds: 300),
                                curve: Curves.easeOutCubic,
                                builder: (context, animProgress, _) {
                                  return Stack(
                                    alignment: Alignment.center,
                                    children: [
                                      // Base Grayscale Heart
                                      ColorFiltered(
                                        colorFilter: const ColorFilter.matrix(<double>[
                                          0.2126, 0.7152, 0.0722, 0, 0,
                                          0.2126, 0.7152, 0.0722, 0, 0,
                                          0.2126, 0.7152, 0.0722, 0, 0,
                                          0, 0, 0, 1, 0,
                                        ]),
                                        child: Opacity(
                                          opacity: 0.72,
                                          child: Image.asset(
                                            'assets/icons/heart.png',
                                            fit: BoxFit.contain,
                                            color: isDark ? null : const Color(0xFFF3F8F6),
                                            colorBlendMode:
                                                isDark ? null : BlendMode.multiply,
                                          ),
                                        ),
                                      ),

                                      // Full-color Heart clipped Bottom-to-Top
                                      ClipRect(
                                        clipper: _BottomUpClipper(
                                          progress: animProgress,
                                        ),
                                        child: Image.asset(
                                          'assets/icons/heart.png',
                                          fit: BoxFit.contain,
                                          color: isDark ? null : const Color(0xFFF3F8F6),
                                          colorBlendMode:
                                              isDark ? null : BlendMode.multiply,
                                        ),
                                      ),

                                      // Subtle rising water shimmer line
                                      if (animProgress > 0.02 && animProgress < 0.99)
                                        Positioned(
                                          bottom: (isDark ? 187 : 215) * animProgress - 2,
                                          left: 34,
                                          right: 34,
                                          child: Container(
                                            height: 3,
                                            decoration: BoxDecoration(
                                              borderRadius: BorderRadius.circular(8),
                                              gradient: LinearGradient(
                                                colors: [
                                                  Colors.transparent,
                                                  const Color(0xFF7DD3FC)
                                                      .withValues(alpha: 0.85),
                                                  Colors.white.withValues(alpha: 0.9),
                                                  const Color(0xFF7DD3FC)
                                                      .withValues(alpha: 0.85),
                                                  Colors.transparent,
                                                ],
                                              ),
                                            ),
                                          ),
                                        ),
                                    ],
                                  );
                                },
                              ),
                            ),
                          ),
                        ),
                      ),

                      // Metallic Water Faucet (Toti) Circular Button + TAP Pill Badge
                      Positioned(
                        top: 2,
                        child: Stack(
                          clipBehavior: Clip.none,
                          alignment: Alignment.center,
                          children: [
                            GestureDetector(
                              onTap: () => _onTapDilKiTasbeeh(appState),
                              child: AnimatedScale(
                                scale: _faucetPressed ? 0.93 : 1.0,
                                duration: const Duration(milliseconds: 110),
                                child: SizedBox(
                                  width: 122,
                                  height: 122,
                                  child: Stack(
                                    alignment: Alignment.center,
                                    children: [
                                      // Circular glass/gold ring + teal progress arc
                                      CustomPaint(
                                        size: const Size(122, 122),
                                        painter: _FaucetRingPainter(
                                          progress: progress,
                                          isDark: isDark,
                                        ),
                                      ),
                                      // Custom-painted Metallic Faucet (Toti)
                                      CustomPaint(
                                        size: const Size(68, 68),
                                        painter: _MetallicFaucetPainter(),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            // Floating TAP 12 / 33 Badge (just like the mockup!)
                            Positioned(
                              right: -74,
                              child: GestureDetector(
                                onTap: () => _onTapDilKiTasbeeh(appState),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 11,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isDark
                                        ? const Color(0xFF0E2B25)
                                        : Colors.white,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: isDark
                                          ? Colors.teal.withValues(alpha: 0.3)
                                          : const Color(0xFFE0ECE8),
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withValues(alpha: 0.08),
                                        blurRadius: 10,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        'TAP',
                                        style: TextStyle(
                                          fontSize: 9.5,
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: 0.8,
                                          color: isDark
                                              ? Colors.teal.shade200
                                              : const Color(0xFF5D7B78),
                                        ),
                                      ),
                                      Text(
                                        '$count / $target',
                                        style: TextStyle(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w900,
                                          color: isDark
                                              ? Colors.white
                                              : const Color(0xFF0B3B38),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 8),

                // Bottom Counter Display Card (matches mockup!)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF0E2B25) : Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isDark
                          ? Colors.teal.withValues(alpha: 0.25)
                          : const Color(0xFFE3EEEB),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.05),
                        blurRadius: 14,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Text(
                        '$count / $target',
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.w900,
                          color: isDark ? Colors.white : const Color(0xFF0B3B38),
                          height: 1.05,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '$count Baar Parha — $pct% Dil Zinda Hua',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: isDark
                              ? Colors.teal.shade200
                              : const Color(0xFF4D6B68),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: LinearProgressIndicator(
                                value: progress,
                                minHeight: 9,
                                backgroundColor: isDark
                                    ? Colors.white12
                                    : const Color(0xFFE4EEEC),
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  progress >= 1.0
                                      ? const Color(0xFFE53935)
                                      : const Color(0xFF0F766E),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            '$pct%',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: isDark
                                  ? Colors.white
                                  : const Color(0xFF0B3B38),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 10),

                // Golden-bordered Islamic Tap Banner (also tappable!)
                GestureDetector(
                  onTap: () => _onTapDilKiTasbeeh(appState),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: isDark
                              ? [const Color(0xFF1A3A32), const Color(0xFF122C26)]
                              : [const Color(0xFFFDF8EB), const Color(0xFFF7EBD0)],
                        ),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: AppColors.gold.withValues(alpha: 0.7),
                          width: 1.4,
                        ),
                      ),
                      child: CustomPaint(
                        painter: IslamicPatternPainter(
                          color: AppColors.gold.withValues(alpha: 0.14),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          child: Text(
                            'Toti Par Tap Karein Aur Tasbeeh Parhein',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: isDark
                                  ? AppColors.goldSoft
                                  : const Color(0xFF5D4618),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 8),

                // Bottom Utility Row: Lifetime count + Save to History
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'کل تسبیحات: ${appState.tasbeehLifetime}',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: isDark
                            ? Colors.teal.shade200
                            : const Color(0xFF3E5E5B),
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () => _saveCurrentSessionToHistory(appState),
                      icon: const Icon(Icons.bookmark_add_outlined, size: 17),
                      label: const Text(
                        'History mein Save Karein',
                        style: TextStyle(fontSize: 12.5),
                      ),
                      style: TextButton.styleFrom(
                        foregroundColor: const Color(0xFF0F766E),
                        visualDensity: VisualDensity.compact,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildClassicBody(
    AppState appState,
    _ZikrItem zikr,
    int count,
    int target,
    double progress,
    bool isDark,
  ) {
    final isBeads = _mode == _TasbeehCounterMode.classicBeads;

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
      children: [
        Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Text(
                  zikr.title,
                  textAlign: TextAlign.center,
                  style: AppTheme.arabicStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  zikr.subtitle,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 12),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 22),

        if (isBeads)
          GestureDetector(
            onTap: () => _onTapClassic(appState),
            onHorizontalDragEnd: (_) => _onTapClassic(appState),
            child: Container(
              height: 215,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF04241B), AppColors.emeraldDeep, Color(0xFF04241B)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(26),
                border: Border.all(
                  color: AppColors.gold.withValues(alpha: 0.65),
                  width: 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.emeraldDeep.withValues(alpha: 0.35),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    height: 4,
                    width: double.infinity,
                    margin: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Colors.transparent, AppColors.gold, Colors.transparent],
                      ),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  AnimatedPadding(
                    duration: const Duration(milliseconds: 180),
                    curve: Curves.easeOutBack,
                    padding: EdgeInsets.only(
                      left: _beadShift == 1.0 ? 22 : 0,
                      right: _beadShift == 0.0 ? 22 : 0,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: List.generate(7, (idx) {
                        final isCenter = idx == 3;
                        final size = isCenter
                            ? 58.0
                            : (idx == 2 || idx == 4)
                                ? 44.0
                                : 34.0;
                        return Container(
                          width: size,
                          height: size,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(
                              center: const Alignment(-0.35, -0.35),
                              colors: isCenter
                                  ? [
                                      const Color(0xFFFFF3C4),
                                      AppColors.gold,
                                      const Color(0xFF926C15)
                                    ]
                                  : [
                                      const Color(0xFF34D399),
                                      const Color(0xFF059669),
                                      const Color(0xFF022C22)
                                    ],
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.45),
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          alignment: Alignment.center,
                          child: isCenter
                              ? Text(
                                  '$count',
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w900,
                                    color: AppColors.emeraldDeep,
                                  ),
                                )
                              : null,
                        );
                      }),
                    ),
                  ),
                  Positioned(
                    bottom: 14,
                    child: Text(
                      'دانے گھمانے کے لیے ٹیپ یا سوائپ کریں • $count / $target',
                      style: const TextStyle(
                        color: AppColors.goldSoft,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          )
        else
          Center(
            child: GestureDetector(
              onTap: () => _onTapClassic(appState),
              child: Container(
                width: 215,
                height: 215,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    colors: [AppColors.emeraldDeep, Color(0xFF0F766E)],
                  ),
                  border: Border.all(color: AppColors.gold, width: 4),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.emeraldDeep.withValues(alpha: 0.35),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 192,
                      height: 192,
                      child: CircularProgressIndicator(
                        value: progress,
                        strokeWidth: 7,
                        color: AppColors.gold,
                        backgroundColor: Colors.white12,
                      ),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '$count',
                          style: const TextStyle(
                            fontSize: 52,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          'ہدف: $target',
                          style: const TextStyle(
                            color: AppColors.gold,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),

        const SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'کل تسبیحات: ${appState.tasbeehLifetime}',
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
            Row(
              children: [
                TextButton.icon(
                  onPressed: () => _saveCurrentSessionToHistory(appState),
                  icon: const Icon(Icons.bookmark_add_outlined, size: 18),
                  label: const Text('Save'),
                ),
                TextButton.icon(
                  onPressed: () => _resetCounter(appState),
                  icon: const Icon(Icons.refresh_rounded, size: 18),
                  label: const Text('ری سیٹ'),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

class _SoftIconButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final bool isDark;
  final bool active;
  final int badgeCount;
  final VoidCallback onTap;

  const _SoftIconButton({
    required this.icon,
    required this.tooltip,
    required this.isDark,
    required this.onTap,
    this.active = false,
    this.badgeCount = 0,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: active
                    ? const Color(0xFF0F766E).withValues(alpha: 0.14)
                    : (isDark ? const Color(0xFF0E2B25) : Colors.white),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: active
                      ? const Color(0xFF0F766E).withValues(alpha: 0.45)
                      : (isDark
                          ? Colors.teal.withValues(alpha: 0.25)
                          : const Color(0xFFDCEAE6)),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Icon(
                icon,
                size: 19,
                color: active
                    ? const Color(0xFF0F766E)
                    : (isDark ? Colors.white : const Color(0xFF0F4C4C)),
              ),
            ),
            if (badgeCount > 0)
              Positioned(
                top: -4,
                right: -4,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0F766E),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    badgeCount > 99 ? '99+' : '$badgeCount',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 9.5,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ModeTab extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final bool isDark;
  final VoidCallback onTap;

  const _ModeTab({
    required this.label,
    required this.icon,
    required this.selected,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 6),
          decoration: BoxDecoration(
            color: selected ? const Color(0xFF0F766E) : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 15,
                color: selected
                    ? Colors.white
                    : (isDark ? Colors.teal.shade200 : const Color(0xFF3E5E5B)),
              ),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: selected
                        ? Colors.white
                        : (isDark ? Colors.teal.shade100 : const Color(0xFF284A47)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TargetPill extends StatelessWidget {
  final String label;
  final bool selected;
  final bool isDark;
  final VoidCallback onTap;

  const _TargetPill({
    required this.label,
    required this.selected,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        decoration: BoxDecoration(
          color: selected
              ? const Color(0xFF0D5C56)
              : (isDark ? const Color(0xFF13362F) : const Color(0xFFF3F8F6)),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected
                ? AppColors.gold.withValues(alpha: 0.85)
                : (isDark
                    ? Colors.teal.withValues(alpha: 0.25)
                    : const Color(0xFFD5E4E0)),
            width: selected ? 1.4 : 1,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: selected
                ? Colors.white
                : (isDark ? Colors.teal.shade100 : const Color(0xFF174A46)),
          ),
        ),
      ),
    );
  }
}

class _HistoryStatTile extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _HistoryStatTile({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF0F766E).withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF0F766E), size: 22),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 10.5, color: Colors.grey),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Bottom-to-Top Clipper for the Heart Progress Fill
class _BottomUpClipper extends CustomClipper<Rect> {
  final double progress;

  _BottomUpClipper({required this.progress});

  @override
  Rect getClip(Size size) {
    final double revealHeight = size.height * progress.clamp(0.0, 1.0);
    return Rect.fromLTWH(
      0,
      size.height - revealHeight,
      size.width,
      revealHeight,
    );
  }

  @override
  bool shouldReclip(covariant _BottomUpClipper oldClipper) {
    return oldClipper.progress != progress;
  }
}

/// Circular glass/gold ring with progress arc around the Faucet
class _FaucetRingPainter extends CustomPainter {
  final double progress;
  final bool isDark;

  _FaucetRingPainter({required this.progress, required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 6;

    // Soft glass background circle
    final bgPaint = Paint()
      ..shader = RadialGradient(
        colors: isDark
            ? [const Color(0xFF1A3D35), const Color(0xFF0C231E)]
            : [Colors.white, const Color(0xFFEFF6F4)],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawCircle(center, radius, bgPaint);

    // Subtle gold outer rim
    final rimPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..color = AppColors.gold.withValues(alpha: 0.65);
    canvas.drawCircle(center, radius + 2, rimPaint);

    // Track ring
    final trackPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5.5
      ..color = isDark
          ? Colors.white.withValues(alpha: 0.1)
          : const Color(0xFFDCEAE6);
    canvas.drawCircle(center, radius - 4, trackPaint);

    // Progress arc
    if (progress > 0) {
      final arcPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5.5
        ..strokeCap = StrokeCap.round
        ..shader = const SweepGradient(
          startAngle: -math.pi / 2,
          endAngle: 3 * math.pi / 2,
          colors: [Color(0xFF14B8A6), Color(0xFF0F766E), Color(0xFF2DD4BF)],
        ).createShader(Rect.fromCircle(center: center, radius: radius - 4));
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius - 4),
        -math.pi / 2,
        2 * math.pi * progress.clamp(0.0, 1.0),
        false,
        arcPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _FaucetRingPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.isDark != isDark;
}

/// Custom-painted sleek metallic Water Faucet (Toti) icon
class _MetallicFaucetPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final metalShader = const LinearGradient(
      colors: [Color(0xFFE2ECF0), Color(0xFF94AEB9), Color(0xFF567380)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ).createShader(Rect.fromLTWH(0, 0, w, h));

    final metalFill = Paint()..shader = metalShader;
    final metalStroke = Paint()
      ..color = const Color(0xFF3E5863)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeJoin = StrokeJoin.round;

    // Wall mount flange (left)
    final flange = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.08, h * 0.34, w * 0.12, h * 0.34),
      const Radius.circular(4),
    );
    canvas.drawRRect(flange, metalFill);
    canvas.drawRRect(flange, metalStroke);

    // Main horizontal pipe + curved downward spout
    final bodyPath = Path()
      ..moveTo(w * 0.20, h * 0.42)
      ..lineTo(w * 0.62, h * 0.42)
      ..quadraticBezierTo(w * 0.80, h * 0.42, w * 0.80, h * 0.60)
      ..lineTo(w * 0.80, h * 0.72)
      ..lineTo(w * 0.65, h * 0.72)
      ..lineTo(w * 0.65, h * 0.60)
      ..quadraticBezierTo(w * 0.65, h * 0.56, w * 0.58, h * 0.56)
      ..lineTo(w * 0.20, h * 0.56)
      ..close();
    canvas.drawPath(bodyPath, metalFill);
    canvas.drawPath(bodyPath, metalStroke);

    // Spout nozzle lip
    final nozzle = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.62, h * 0.70, w * 0.21, h * 0.08),
      const Radius.circular(3),
    );
    canvas.drawRRect(nozzle, metalFill);
    canvas.drawRRect(nozzle, metalStroke);

    // Center valve neck
    final neck = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.40, h * 0.28, w * 0.14, h * 0.15),
      const Radius.circular(3),
    );
    canvas.drawRRect(neck, metalFill);
    canvas.drawRRect(neck, metalStroke);

    // Top cross handle bar
    final handle = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.27, h * 0.20, w * 0.40, h * 0.09),
      const Radius.circular(5),
    );
    canvas.drawRRect(handle, metalFill);
    canvas.drawRRect(handle, metalStroke);

    // Handle center cap
    final cap = Offset(w * 0.47, h * 0.245);
    canvas.drawCircle(cap, w * 0.06, metalFill);
    canvas.drawCircle(cap, w * 0.06, metalStroke);

    // Subtle specular highlight along pipe
    final shine = Paint()
      ..color = Colors.white.withValues(alpha: 0.65)
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(w * 0.24, h * 0.46),
      Offset(w * 0.60, h * 0.46),
      shine,
    );

    // Tiny ready water bead at spout tip
    final tipDrop = Paint()..color = const Color(0xFF38BDF8);
    canvas.drawCircle(Offset(w * 0.725, h * 0.83), 3.4, tipDrop);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Glossy Water Droplet Painter
class _GlossyDropletPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final path = Path()
      ..moveTo(w / 2, 0)
      ..cubicTo(w * 0.88, h * 0.45, w, h * 0.68, w / 2, h)
      ..cubicTo(0, h * 0.68, w * 0.12, h * 0.45, w / 2, 0)
      ..close();

    final paint = Paint()
      ..shader = const RadialGradient(
        center: Alignment(-0.3, -0.2),
        colors: [Color(0xFFE0F7FA), Color(0xFF38BDF8), Color(0xFF0284C7)],
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawPath(path, paint);

    // Specular highlight inside drop
    final highlight = Paint()..color = Colors.white.withValues(alpha: 0.8);
    canvas.drawOval(
      Rect.fromLTWH(w * 0.28, h * 0.48, w * 0.18, h * 0.24),
      highlight,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
