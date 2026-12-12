import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/quran_metadata.dart';
import '../models/quran_models.dart';
import '../services/app_state.dart';
import '../theme/app_theme.dart';

class QuranIndexScreen extends StatefulWidget {
  const QuranIndexScreen({super.key});

  @override
  State<QuranIndexScreen> createState() => _QuranIndexScreenState();
}

class _QuranIndexScreenState extends State<QuranIndexScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchCtrl = TextEditingController();
  String _query = '';

  static const _markerColors = <String, ({String label, Color color})>{
    'gold': (label: 'سنہری', color: Color(0xFFD4AF37)),
    'emerald': (label: 'سبز', color: Color(0xFF10B981)),
    'rose': (label: 'سرخ', color: Color(0xFFE11D48)),
    'sky': (label: 'نیلا', color: Color(0xFF0284C7)),
  };

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  void _showAddMarkerSheet(BuildContext context, JuzMeta juz, {SiparaMarker? existing}) {
    final appState = context.read<AppState>();
    int selectedJuzNum = juz.juzNumber;
    List<SurahMeta> surahsInJuz = getSurahsInJuz(selectedJuzNum);
    int selectedSurahNum = existing?.surahNumber ?? juz.startSurahNumber;
    final ayahCtrl = TextEditingController(
      text: (existing?.ayahNumber ?? juz.startAyahNumber).toString(),
    );
    final labelCtrl = TextEditingController(
      text: existing?.label ?? 'روزانہ تلاوت',
    );
    String selectedColor = existing?.color ?? 'gold';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            final surahMeta = getSurahMeta(selectedSurahNum);
            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                4,
                20,
                MediaQuery.of(ctx).viewInsets.bottom + 24,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'پارہ $selectedJuzNum کی نشانی محفوظ کریں',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<int>(
                      value: selectedJuzNum,
                      decoration: const InputDecoration(
                        labelText: 'پارہ منتخب کریں',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      items: kJuzList
                          .map((j) => DropdownMenuItem(
                                value: j.juzNumber,
                                child: Text('پارہ ${j.juzNumber} — ${j.arabicName}'),
                              ))
                          .toList(),
                      onChanged: (val) {
                        if (val == null) return;
                        final nextJuz = kJuzList.firstWhere((j) => j.juzNumber == val);
                        setSheetState(() {
                          selectedJuzNum = val;
                          surahsInJuz = getSurahsInJuz(val);
                          selectedSurahNum = nextJuz.startSurahNumber;
                          ayahCtrl.text = nextJuz.startAyahNumber.toString();
                        });
                      },
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<int>(
                      value: surahsInJuz.any((s) => s.number == selectedSurahNum)
                          ? selectedSurahNum
                          : surahsInJuz.first.number,
                      decoration: const InputDecoration(
                        labelText: 'اس پارے کی سورت',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                      items: surahsInJuz
                          .map((s) => DropdownMenuItem(
                                value: s.number,
                                child: Text('${s.number}. ${s.nameAr} (${s.englishName})'),
                              ))
                          .toList(),
                      onChanged: (val) {
                        if (val == null) return;
                        setSheetState(() {
                          selectedSurahNum = val;
                          ayahCtrl.text = '1';
                        });
                      },
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: ayahCtrl,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: 'آیت نمبر (کل آیات: ${surahMeta.numberOfAyahs})',
                        border: const OutlineInputBorder(),
                        isDense: true,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: labelCtrl,
                      decoration: const InputDecoration(
                        labelText: 'نشانی کا نام (مثلاً: روزانہ تلاوت، حفظ)',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      children: _markerColors.entries.map((entry) {
                        final selected = selectedColor == entry.key;
                        return ChoiceChip(
                          label: Text(entry.value.label),
                          avatar: CircleAvatar(backgroundColor: entry.value.color, radius: 6),
                          selected: selected,
                          onSelected: (_) => setSheetState(() => selectedColor = entry.key),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 18),
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.emeraldDeep,
                        foregroundColor: AppColors.gold,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      onPressed: () {
                        final ayahNum = (int.tryParse(ayahCtrl.text) ?? 1)
                            .clamp(1, surahMeta.numberOfAyahs);
                        appState.saveSiparaMarker(
                          id: existing?.id,
                          juzNumber: selectedJuzNum,
                          surahNumber: surahMeta.number,
                          surahName: surahMeta.nameAr,
                          ayahNumber: ayahNum,
                          label: labelCtrl.text,
                          color: selectedColor,
                        );
                        Navigator.pop(ctx);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('پارہ $selectedJuzNum کی نشانی محفوظ ہو گئی'),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      },
                      icon: const Icon(Icons.bookmark_added_rounded),
                      label: const Text('نشانی محفوظ کریں', style: TextStyle(fontWeight: FontWeight.w800)),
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
    final cs = Theme.of(context).colorScheme;
    final q = _query.trim().toLowerCase();

    final filteredJuz = q.isEmpty
        ? kJuzList
        : kJuzList.where((j) {
            return j.juzNumber.toString() == q ||
                j.arabicName.contains(_query.trim()) ||
                j.startSurahName.contains(_query.trim()) ||
                j.endSurahName.contains(_query.trim()) ||
                getSurahsInJuz(j.juzNumber).any(
                  (s) =>
                      s.englishName.toLowerCase().contains(q) ||
                      s.nameAr.contains(_query.trim()),
                );
          }).toList();

    final filteredSurahs = q.isEmpty
        ? kSurahs
        : kSurahs.where((s) {
            return s.number.toString() == q ||
                s.englishName.toLowerCase().contains(q) ||
                s.englishTranslation.toLowerCase().contains(q) ||
                s.nameAr.contains(_query.trim());
          }).toList();

    final favTotal = appState.favoriteSurahs.length +
        appState.favoriteSiparas.length +
        appState.favoriteAyahs.length;

    return Column(
      children: [
        // Search Bar
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: TextField(
            controller: _searchCtrl,
            onChanged: (val) => setState(() => _query = val),
            decoration: InputDecoration(
              hintText: 'پارہ نمبر یا سورت کا نام تلاش کریں...',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: _query.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () {
                        _searchCtrl.clear();
                        setState(() => _query = '');
                      },
                    )
                  : null,
              filled: true,
              fillColor: cs.surface,
              contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: cs.outline),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: cs.outline),
              ),
            ),
          ),
        ),

        // Crisp 4-Tab Bar
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: cs.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: cs.outline),
          ),
          child: TabBar(
            controller: _tabController,
            indicator: BoxDecoration(
              color: AppColors.emeraldDeep,
              borderRadius: BorderRadius.circular(12),
            ),
            indicatorSize: TabBarIndicatorSize.tab,
            dividerColor: Colors.transparent,
            labelColor: AppColors.gold,
            unselectedLabelColor: cs.onSurfaceVariant,
            labelStyle: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800),
            tabs: [
              const Tab(text: 'پارے (30)'),
              const Tab(text: 'سورتیں'),
              Tab(text: 'نشانیاں (${appState.siparaMarkers.length})'),
              Tab(text: 'پسندیدہ ($favTotal)'),
            ],
          ),
        ),

        const SizedBox(height: 8),

        // Tab Views
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              // 1. 30 Siparas
              ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 100),
                physics: const BouncingScrollPhysics(),
                itemCount: filteredJuz.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (ctx, i) => _buildSiparaCard(ctx, appState, filteredJuz[i]),
              ),

              // 2. 114 Surahs
              ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 100),
                physics: const BouncingScrollPhysics(),
                itemCount: filteredSurahs.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (ctx, i) => _buildSurahCard(ctx, appState, filteredSurahs[i]),
              ),

              // 3. Per-Sipara Markers
              _buildMarkersTab(context, appState),

              // 4. Favorites
              _buildFavoritesTab(context, appState),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSiparaCard(BuildContext context, AppState appState, JuzMeta juz) {
    final cs = Theme.of(context).colorScheme;
    final markers = appState.markersForJuz(juz.juzNumber);
    final isFav = appState.isFavoriteSipara(juz.juzNumber);

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => appState.openSurahAyah(
          juz.startSurahNumber,
          ayahNumber: juz.startAyahNumber,
        ),
        child: Padding(
          padding: const EdgeInsets.all(13),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppColors.emeraldDeep, AppColors.emeraldMid],
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '${juz.juzNumber}',
                      style: const TextStyle(
                        color: AppColors.gold,
                        fontWeight: FontWeight.w900,
                        fontSize: 15,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              'پارہ ${juz.juzNumber}',
                              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5),
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                juz.arabicName,
                                style: AppTheme.arabicStyle(
                                  fontSize: 16,
                                  color: cs.primary,
                                  fontWeight: FontWeight.w700,
                                  height: 1.2,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${juz.startSurahName} (${juz.startAyahNumber}) تا ${juz.endSurahName} (${juz.endAyahNumber})',
                          style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: Icon(
                      isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                      color: isFav ? Colors.redAccent : cs.onSurfaceVariant,
                      size: 20,
                    ),
                    onPressed: () => appState.toggleFavoriteSipara(juz.juzNumber),
                  ),
                  FilledButton.tonalIcon(
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    onPressed: () => _showAddMarkerSheet(context, juz),
                    icon: const Icon(Icons.bookmark_add_outlined, size: 15),
                    label: const Text('نشانی', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
                  ),
                ],
              ),
              if (markers.isNotEmpty) ...[
                const SizedBox(height: 10),
                const Divider(),
                const SizedBox(height: 8),
                ...markers.map((m) {
                  final dotColor = _markerColors[m.color]?.color ?? AppColors.gold;
                  return InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => appState.openSurahAyah(m.surahNumber, ayahNumber: m.ayahNumber),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 6),
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                      decoration: BoxDecoration(
                        color: dotColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: dotColor.withValues(alpha: 0.38)),
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(radius: 4.5, backgroundColor: dotColor),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              '${m.label} • سورۃ ${m.surahName} : آیت ${m.ayahNumber}',
                              style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          InkWell(
                            onTap: () => _showAddMarkerSheet(context, juz, existing: m),
                            child: const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              child: Icon(Icons.edit_outlined, size: 15),
                            ),
                          ),
                          InkWell(
                            onTap: () => appState.deleteSiparaMarker(m.id),
                            child: const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                              child: Icon(Icons.delete_outline_rounded, size: 16, color: Colors.redAccent),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSurahCard(BuildContext context, AppState appState, SurahMeta surah) {
    final cs = Theme.of(context).colorScheme;
    final isFav = appState.isFavoriteSurah(surah.number);

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => appState.openSurahAyah(surah.number, ayahNumber: 1),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: cs.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: Text(
                  '${surah.number}',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                    color: cs.primary,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      surah.englishName,
                      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${surah.isMeccan ? 'مکی' : 'مدنی'} • ${surah.numberOfAyahs} آیات • پارہ ${surah.juzStart}',
                      style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              Text(
                surah.nameAr,
                style: AppTheme.arabicStyle(
                  fontSize: 20,
                  color: cs.primary,
                  fontWeight: FontWeight.w700,
                  height: 1.2,
                ),
              ),
              const SizedBox(width: 4),
              IconButton(
                icon: Icon(
                  isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                  color: isFav ? Colors.redAccent : cs.onSurfaceVariant,
                  size: 20,
                ),
                onPressed: () => appState.toggleFavoriteSurah(surah.number),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMarkersTab(BuildContext context, AppState appState) {
    final juzWithMarkers = kJuzList
        .where((j) => appState.markersForJuz(j.juzNumber).isNotEmpty)
        .toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 100),
      physics: const BouncingScrollPhysics(),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('ہر پارے کی الگ الگ نشانیاں', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5)),
                      SizedBox(height: 2),
                      Text('جہاں تک تلاوت یا حفظ کیا ہو وہاں نشانی محفوظ کریں', style: TextStyle(fontSize: 11)),
                    ],
                  ),
                ),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.emeraldDeep,
                    foregroundColor: AppColors.gold,
                  ),
                  onPressed: () => _showAddMarkerSheet(context, kJuzList.first),
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('نئی نشانی'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        if (juzWithMarkers.isEmpty)
          const Padding(
            padding: EdgeInsets.only(top: 48),
            child: Column(
              children: [
                Icon(Icons.bookmark_border_rounded, size: 48, color: AppColors.gold),
                SizedBox(height: 8),
                Text('ابھی کوئی نشانی محفوظ نہیں کی گئی', style: TextStyle(fontWeight: FontWeight.w700)),
              ],
            ),
          )
        else
          ...juzWithMarkers.map((j) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _buildSiparaCard(context, appState, j),
              )),
      ],
    );
  }

  Widget _buildFavoritesTab(BuildContext context, AppState appState) {
    final hasAny = appState.favoriteSurahs.isNotEmpty ||
        appState.favoriteSiparas.isNotEmpty ||
        appState.favoriteAyahs.isNotEmpty;

    if (!hasAny) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.favorite_border_rounded, size: 48, color: Colors.redAccent),
            SizedBox(height: 8),
            Text('پسندیدہ فہرست خالی ہے', style: TextStyle(fontWeight: FontWeight.w700)),
            SizedBox(height: 4),
            Text('کسی بھی پارے، سورت یا آیت کا دل ❤️ دبائیں', style: TextStyle(fontSize: 12)),
          ],
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 100),
      physics: const BouncingScrollPhysics(),
      children: [
        if (appState.favoriteSurahs.isNotEmpty) ...[
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 6),
            child: Text('❤️ پسندیدہ سورتیں', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
          ),
          ...appState.favoriteSurahs.map((surahNum) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _buildSurahCard(context, appState, getSurahMeta(surahNum)),
              )),
        ],
        if (appState.favoriteSiparas.isNotEmpty) ...[
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 6),
            child: Text('❤️ پسندیدہ پارے', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
          ),
          ...appState.favoriteSiparas.map((jNum) {
            final juz = kJuzList.firstWhere((j) => j.juzNumber == jNum);
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _buildSiparaCard(context, appState, juz),
            );
          }),
        ],
        if (appState.favoriteAyahs.isNotEmpty) ...[
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 6),
            child: Text('❤️ پسندیدہ آیات', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
          ),
          ...appState.favoriteAyahs.map((fav) => Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  onTap: () => appState.openSurahAyah(fav.surahNumber, ayahNumber: fav.ayahNumber),
                  leading: const Icon(Icons.favorite_rounded, color: Colors.redAccent),
                  title: Text('سورۃ ${fav.surahName} • آیت ${fav.ayahNumber}',
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                  subtitle: Text(fav.snippet, maxLines: 1, overflow: TextOverflow.ellipsis),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline_rounded, size: 19),
                    onPressed: () => appState.toggleFavoriteAyah(fav),
                  ),
                ),
              )),
        ],
      ],
    );
  }
}


