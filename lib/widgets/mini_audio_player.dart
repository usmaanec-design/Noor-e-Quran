import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/quran_metadata.dart';
import '../services/app_state.dart';
import '../services/audio_player_service.dart';
import '../theme/app_theme.dart';

class DraggableMiniAudioPlayer extends StatefulWidget {
  const DraggableMiniAudioPlayer({super.key});

  @override
  State<DraggableMiniAudioPlayer> createState() => _DraggableMiniAudioPlayerState();
}

class _DraggableMiniAudioPlayerState extends State<DraggableMiniAudioPlayer> {
  bool _isExpanded = false;
  Offset? _pillOffset;

  String _fmtMs(int ms) {
    final totalSecs = (ms / 1000).floor().clamp(0, 35999);
    final m = (totalSecs ~/ 60).toString().padLeft(2, '0');
    final s = (totalSecs % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final audio = context.watch<AudioPlayerService>();
    final appState = context.watch<AppState>();

    if (!audio.isVisible) return const SizedBox.shrink();

    final size = MediaQuery.of(context).size;
    final padding = MediaQuery.of(context).padding;
    const pillWidth = 118.0;
    const pillHeight = 40.0;

    final minX = 10.0;
    final maxX = (size.width - pillWidth - 10.0).clamp(minX, size.width);
    final minY = padding.top + 64.0;
    final maxY = (size.height - pillHeight - 84.0).clamp(minY, size.height);

    final pos = _pillOffset ?? Offset(maxX - 4, maxY - 12);
    final clampedPos = Offset(
      pos.dx.clamp(minX, maxX),
      pos.dy.clamp(minY, maxY),
    );

    final surah = getSurahMeta(audio.surahNumber);
    final reciter = getReciterById(audio.reciterId);

    // 1. COLLAPSED: Calm, muted ("dull") draggable Play/Pause pill + small dropdown arrow
    if (!_isExpanded) {
      return Positioned(
        left: clampedPos.dx,
        top: clampedPos.dy,
        child: GestureDetector(
          onPanUpdate: (details) {
            setState(() {
              _pillOffset = Offset(
                (clampedPos.dx + details.delta.dx).clamp(minX, maxX),
                (clampedPos.dy + details.delta.dy).clamp(minY, maxY),
              );
            });
          },
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Material(
              color: const Color(0xFF1E293B).withValues(alpha: 0.78),
              elevation: 6,
              borderRadius: BorderRadius.circular(22),
              child: Container(
                width: pillWidth,
                height: pillHeight,
                padding: const EdgeInsets.symmetric(horizontal: 6),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Play / Pause
                    InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: () => audio.togglePlay(),
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.12),
                          shape: BoxShape.circle,
                        ),
                        child: audio.isLoading
                            ? const Padding(
                                padding: EdgeInsets.all(8),
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white70,
                                ),
                              )
                            : Icon(
                                audio.isPlaying
                                    ? Icons.pause_rounded
                                    : Icons.play_arrow_rounded,
                                color: Colors.white.withValues(alpha: 0.92),
                                size: 20,
                              ),
                      ),
                    ),
                    Container(
                      width: 1,
                      height: 18,
                      color: Colors.white.withValues(alpha: 0.16),
                    ),
                    // Small Dropdown Arrow -> Expands Settings Box
                    InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: () => setState(() => _isExpanded = true),
                      child: SizedBox(
                        width: 30,
                        height: 30,
                        child: Icon(
                          Icons.keyboard_arrow_down_rounded,
                          color: Colors.white.withValues(alpha: 0.85),
                          size: 20,
                        ),
                      ),
                    ),
                    Container(
                      width: 1,
                      height: 18,
                      color: Colors.white.withValues(alpha: 0.16),
                    ),
                    // Small Cross (×) Button -> Immediately Stops & Closes Audio
                    InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: () => audio.closePlayer(),
                      child: SizedBox(
                        width: 28,
                        height: 28,
                        child: Icon(
                          Icons.close_rounded,
                          color: Colors.white.withValues(alpha: 0.8),
                          size: 16,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    // 2. EXPANDED: Sleek Rectangular Settings Box strictly inside screen
    return Positioned(
      left: 12,
      right: 12,
      bottom: 76,
      child: Material(
        color: const Color(0xFF04241B).withValues(alpha: 0.96),
        elevation: 16,
        borderRadius: BorderRadius.circular(22),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: AppColors.gold.withValues(alpha: 0.5)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () {
                        appState.openSurahAyah(audio.surahNumber, ayahNumber: audio.ayahNumber);
                        setState(() => _isExpanded = false);
                      },
                      child: Text(
                        'سورۃ ${surah.nameAr} — آیت ${audio.ayahNumber}',
                        style: const TextStyle(
                          color: AppColors.gold,
                          fontWeight: FontWeight.w800,
                          fontSize: 13.5,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    icon: const Icon(Icons.keyboard_arrow_up_rounded, color: Colors.white70),
                    onPressed: () => setState(() => _isExpanded = false),
                  ),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    icon: const Icon(Icons.close_rounded, color: Colors.redAccent, size: 20),
                    onPressed: () {
                      setState(() => _isExpanded = false);
                      audio.closePlayer();
                    },
                  ),
                ],
              ),

              if (audio.errorMessage != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Text(
                    audio.errorMessage!,
                    style: const TextStyle(color: Colors.redAccent, fontSize: 11.5),
                  ),
                ),

              // Seekbar
              Directionality(
                textDirection: TextDirection.ltr,
                child: Column(
                  children: [
                    SliderTheme(
                      data: SliderTheme.of(context).copyWith(
                        trackHeight: 3,
                        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                        overlayShape: const RoundSliderOverlayShape(overlayRadius: 12),
                      ),
                      child: Slider(
                        value: audio.progress,
                        activeColor: AppColors.gold,
                        inactiveColor: Colors.white24,
                        onChanged: (v) => audio.seek(v),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(_fmtMs(audio.positionMs),
                              style: const TextStyle(color: Colors.white70, fontSize: 10.5)),
                          Text(_fmtMs(audio.durationMs),
                              style: const TextStyle(color: Colors.white54, fontSize: 10.5)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 6),

              // Transport Row
              Directionality(
                textDirection: TextDirection.ltr,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Repeat
                    TextButton.icon(
                      style: TextButton.styleFrom(
                        foregroundColor: audio.repeatMode != RepeatMode.none
                            ? AppColors.gold
                            : Colors.white60,
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                      ),
                      onPressed: () => audio.cycleRepeatMode(),
                      icon: const Icon(Icons.repeat_rounded, size: 16),
                      label: Text(
                        audio.repeatMode == RepeatMode.verse
                            ? 'آیت'
                            : audio.repeatMode == RepeatMode.surah
                                ? 'سورت'
                                : 'تکرار',
                        style: const TextStyle(fontSize: 11),
                      ),
                    ),
                    Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.skip_previous_rounded, color: Colors.white),
                          onPressed: () => audio.prevAyah(),
                        ),
                        CircleAvatar(
                          radius: 22,
                          backgroundColor: AppColors.gold,
                          child: IconButton(
                            icon: audio.isLoading
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: AppColors.emeraldDeep,
                                    ),
                                  )
                                : Icon(
                                    audio.isPlaying
                                        ? Icons.pause_rounded
                                        : Icons.play_arrow_rounded,
                                    color: AppColors.emeraldDeep,
                                  ),
                            onPressed: () => audio.togglePlay(),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.skip_next_rounded, color: Colors.white),
                          onPressed: () => audio.nextAyah(),
                        ),
                      ],
                    ),
                    // Continuous
                    TextButton.icon(
                      style: TextButton.styleFrom(
                        foregroundColor:
                            audio.autoPlayNext ? AppColors.emeraldLight : Colors.white54,
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                      ),
                      onPressed: () => audio.toggleAutoPlayNext(),
                      icon: const Icon(Icons.queue_music_rounded, size: 16),
                      label: const Text('مسلسل', style: TextStyle(fontSize: 11)),
                    ),
                  ],
                ),
              ),

              const Divider(color: Colors.white12, height: 18),

              // Qari & Speed Row
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: reciter.id,
                      dropdownColor: const Color(0xFF062E22),
                      style: const TextStyle(color: Colors.white, fontSize: 12),
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: 'قاری',
                        labelStyle: const TextStyle(color: AppColors.gold, fontSize: 11),
                        isDense: true,
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: Colors.white24),
                        ),
                      ),
                      items: kReciters
                          .map((r) => DropdownMenuItem(
                                value: r.id,
                                child: Text(r.arabicName, overflow: TextOverflow.ellipsis),
                              ))
                          .toList(),
                      onChanged: (val) {
                        if (val == null) return;
                        audio.setReciter(val);
                        appState.updateSettings(appState.settings.copyWith(reciterId: val));
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  PopupMenuButton<double>(
                    color: const Color(0xFF062E22),
                    onSelected: (v) => audio.setSpeed(v),
                    itemBuilder: (_) => [0.75, 1.0, 1.25, 1.5, 2.0]
                        .map((sp) => PopupMenuItem(
                              value: sp,
                              child: Text('${sp}x',
                                  style: const TextStyle(color: Colors.white)),
                            ))
                        .toList(),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.white24),
                      ),
                      child: Text(
                        '${audio.speed}x',
                        style: const TextStyle(
                          color: AppColors.gold,
                          fontWeight: FontWeight.w800,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 6),

              // Real Native Volume Slider
              Directionality(
                textDirection: TextDirection.ltr,
                child: Row(
                  children: [
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      icon: Icon(
                        audio.volume == 0
                            ? Icons.volume_off_rounded
                            : Icons.volume_up_rounded,
                        color: AppColors.gold,
                        size: 18,
                      ),
                      onPressed: () => audio.setVolume(audio.volume > 0 ? 0.0 : 1.0),
                    ),
                    Expanded(
                      child: Slider(
                        value: audio.volume,
                        activeColor: AppColors.gold,
                        inactiveColor: Colors.white24,
                        onChanged: (v) => audio.setVolume(v),
                      ),
                    ),
                    SizedBox(
                      width: 34,
                      child: Text(
                        '${(audio.volume * 100).round()}%',
                        style: const TextStyle(color: Colors.white70, fontSize: 10.5),
                      ),
                    ),
                  ],
                ),
              ),

              // Continue in Background Toggle Chip
              InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => audio.toggleContinueInBackground(),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                  decoration: BoxDecoration(
                    color: audio.continueInBackground
                        ? AppColors.emeraldLight.withValues(alpha: 0.2)
                        : Colors.white.withValues(alpha: 0.06),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: audio.continueInBackground
                          ? AppColors.gold
                          : Colors.white12,
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.headphones_rounded,
                        size: 15,
                        color: audio.continueInBackground ? AppColors.gold : Colors.white60,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        audio.continueInBackground
                            ? 'بیک گراؤنڈ تلاوت آن ہے (ایپ بند ہونے پر بھی چلے گی)'
                            : 'بیک گراؤنڈ میں جاری رکھیں (Continue in Background)',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: audio.continueInBackground ? AppColors.gold : Colors.white70,
                        ),
                      ),
                    ],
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
