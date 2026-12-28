import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/auction_item.dart';
import '../providers/auction_provider.dart';
import '../theme/lelangku_theme.dart';
import '../widgets/lot_image_helper.dart';
import '../widgets/state_views.dart';
import 'auction_detail_screen.dart';
import 'auction_form_screen.dart';
import 'history_escrow_screen.dart';

enum _CatalogFilter { all, open, extended, urgent }

class AuctionListScreen extends StatefulWidget {
  const AuctionListScreen({super.key});

  @override
  State<AuctionListScreen> createState() => _AuctionListScreenState();
}

class _AuctionListScreenState extends State<AuctionListScreen> {
  static const Color _canvasBg = LelangKuTokens.canvas;
  static const Color _outerBackdrop = LelangKuTokens.backdrop;
  static const Color _forestPrimary = LelangKuTokens.primary;
  static const Color _extendedAmber = LelangKuTokens.extended;
  static const Color _hairline = LelangKuTokens.hairline;
  static const Color _ink = LelangKuTokens.ink;
  static const Color _inkMuted = LelangKuTokens.inkMuted;

  _CatalogFilter _filter = _CatalogFilter.all;
  bool _showSearch = false;
  String _query = '';
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  String _formatRemaining(Duration d) {
    if (d.isNegative) return '00:00';
    final totalSec = d.inSeconds;
    final mins = (totalSec ~/ 60).toString().padLeft(2, '0');
    final secs = (totalSec % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  String _formatRupiah(double value) {
    final digits = value.toStringAsFixed(0);
    final buf = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) buf.write('.');
      buf.write(digits[i]);
    }
    return 'Rp $buf';
  }

  String _formatBidderShort(String rawName) {
    final parts = rawName
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '';
    if (parts.length == 1) return parts.first;
    return '${parts.first} ${parts.last[0].toUpperCase()}.';
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: _outerBackdrop,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 430),
          child: Scaffold(
            backgroundColor: _canvasBg,
            appBar: AppBar(
              backgroundColor: _canvasBg,
              surfaceTintColor: Colors.transparent,
              elevation: 0,
              titleSpacing: 16,
              title: const Text(
                'LelangKu',
                style: TextStyle(
                  fontFamily: 'Georgia',
                  fontSize: 25,
                  fontWeight: FontWeight.w500,
                  color: _ink,
                  letterSpacing: -0.3,
                ),
              ),
              actions: [
                IconButton(
                  tooltip: 'Cari lot',
                  icon: Icon(
                    _showSearch ? Icons.close : Icons.tune,
                    color: _ink,
                    size: 20,
                  ),
                  onPressed: () => setState(() {
                    _showSearch = !_showSearch;
                    if (!_showSearch) _query = '';
                  }),
                ),
                IconButton(
                  tooltip: 'Riwayat & Escrow',
                  icon: const Icon(
                    Icons.receipt_long_outlined,
                    color: _ink,
                    size: 20,
                  ),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => const HistoryEscrowScreen(),
                    ),
                  ),
                ),
                const SizedBox(width: 4),
              ],
            ),
            floatingActionButton: FloatingActionButton.extended(
              backgroundColor: _forestPrimary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(4),
              ),
              elevation: 0,
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => const AuctionFormScreen(),
                ),
              ),
              icon: const Icon(Icons.add, size: 17),
              label: const Text(
                'Lot',
                style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
              ),
            ),
            body: Consumer<AuctionProvider>(
              builder: (context, provider, _) {
                if (provider.isLoading) return const LoadingStateView();
                if (provider.errorMessage != null) {
                  return ErrorStateView(
                    message: provider.errorMessage!,
                    onRetry: () => provider.loadAuctions(seedIfEmpty: true),
                  );
                }

                final now = DateTime.now();
                final filtered = provider.items.where((item) {
                  final remaining = item.endTime.difference(now);
                  final isUrgent =
                      remaining.inMinutes < 5 && !remaining.isNegative;
                  final matchesFilter = switch (_filter) {
                    _CatalogFilter.all => true,
                    _CatalogFilter.open => item.status == 'open',
                    _CatalogFilter.extended => item.status == 'extended',
                    _CatalogFilter.urgent =>
                      isUrgent || item.status == 'extended',
                  };
                  final matchesSearch = _query.trim().isEmpty ||
                      item.title
                          .toLowerCase()
                          .contains(_query.trim().toLowerCase());
                  return matchesFilter && matchesSearch;
                }).toList();

                return Column(
                  children: [
                    if (_showSearch)
                      Container(
                        color: _canvasBg,
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
                        child: TextField(
                          autofocus: true,
                          decoration: InputDecoration(
                            hintText: 'Cari judul lot...',
                            hintStyle: const TextStyle(
                              color: _inkMuted,
                              fontSize: 13,
                            ),
                            prefixIcon: const Icon(
                              Icons.search,
                              size: 19,
                              color: _inkMuted,
                            ),
                            filled: true,
                            fillColor: LelangKuTokens.surfaceLow,
                            isDense: true,
                            contentPadding:
                                const EdgeInsets.symmetric(vertical: 10),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(4),
                              borderSide: const BorderSide(color: _hairline),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(4),
                              borderSide: const BorderSide(color: _hairline),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(4),
                              borderSide: const BorderSide(color: _forestPrimary),
                            ),
                          ),
                          onChanged: (v) => setState(() => _query = v),
                        ),
                      ),
                    Container(
                      decoration: const BoxDecoration(
                        border: Border(bottom: BorderSide(color: _hairline)),
                      ),
                      child: Row(
                        children: [
                          _EditorialTab(
                            label: 'Semua',
                            selected: _filter == _CatalogFilter.all,
                            onTap: () =>
                                setState(() => _filter = _CatalogFilter.all),
                          ),
                          _EditorialTab(
                            label: 'Aktif',
                            selected: _filter == _CatalogFilter.open,
                            onTap: () =>
                                setState(() => _filter = _CatalogFilter.open),
                          ),
                          _EditorialTab(
                            label: 'Extended',
                            selected: _filter == _CatalogFilter.extended,
                            onTap: () => setState(
                              () => _filter = _CatalogFilter.extended,
                            ),
                          ),
                          _EditorialTab(
                            label: 'Segera',
                            selected: _filter == _CatalogFilter.urgent,
                            onTap: () =>
                                setState(() => _filter = _CatalogFilter.urgent),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'KATALOG LOT',
                            style: TextStyle(
                              fontSize: 10,
                              letterSpacing: 1.1,
                              color: _inkMuted,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            '${filtered.length} Lot',
                            style: LelangKuTokens.tabularMono.copyWith(
                              fontSize: 11.5,
                              color: _inkMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1, thickness: 1, color: _hairline),
                    Expanded(
                      child: filtered.isEmpty
                          ? EmptyStateView(
                              title: 'Lot tidak ditemukan',
                              subtitle:
                                  'Pilih tab Semua atau ubah kata kunci pencarian.',
                              onAction: () => setState(() {
                                _filter = _CatalogFilter.all;
                                _query = '';
                              }),
                              actionLabel: 'Reset Filter',
                            )
                          : RefreshIndicator(
                              color: _forestPrimary,
                              onRefresh: () => provider.loadAuctions(),
                              child: ListView.separated(
                                padding: const EdgeInsets.only(bottom: 120),
                                itemCount: filtered.length,
                                separatorBuilder: (_, _) => const Divider(
                                  height: 1,
                                  thickness: 1,
                                  color: _hairline,
                                ),
                                itemBuilder: (context, index) {
                                  final AuctionItem item = filtered[index];
                                  final isExtended = item.status == 'extended';
                                  final remaining = item.endTime.difference(now);
                                  final isExpired =
                                      remaining.isNegative ||
                                      item.status == 'closed';
                                  final isUrgent =
                                      remaining.inMinutes < 5 && !isExpired;

                                  final bidderShort = item.bids.isNotEmpty
                                      ? _formatBidderShort(
                                          item.bids.last.bidderName,
                                        )
                                      : '';
                                  final bidMeta = bidderShort.isEmpty
                                      ? '${item.bids.length} Bid'
                                      : '${item.bids.length} Bid • $bidderShort';

                                  final statusLabel = isExpired
                                      ? 'Selesai'
                                      : (isExtended ? 'Extended +5m' : 'Aktif');
                                  final statusColor = isExpired
                                      ? _inkMuted
                                      : (isExtended
                                          ? _extendedAmber
                                          : _forestPrimary);

                                  return InkWell(
                                    onTap: () => Navigator.push(
                                      context,
                                      MaterialPageRoute<void>(
                                        builder: (_) => AuctionDetailScreen(
                                          auctionId: item.id,
                                        ),
                                      ),
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.fromLTRB(
                                        16,
                                        12,
                                        16,
                                        12,
                                      ),
                                      child: Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          ClipRRect(
                                            borderRadius:
                                                BorderRadius.circular(2),
                                            child: SizedBox(
                                              width: 72,
                                              height: 72,
                                              child: buildLotThumbnail(
                                                item.title,
                                                width: 72,
                                                height: 72,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment
                                                          .spaceBetween,
                                                  children: [
                                                    Text(
                                                      statusLabel,
                                                      style: TextStyle(
                                                        fontSize: 11,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        color: statusColor,
                                                      ),
                                                    ),
                                                    Text(
                                                      _formatRemaining(remaining),
                                                      style: LelangKuTokens
                                                          .tabularMono
                                                          .copyWith(
                                                        fontSize: 11,
                                                        color: isExpired
                                                            ? _inkMuted
                                                            : ((isExtended ||
                                                                    isUrgent)
                                                                ? _extendedAmber
                                                                : _inkMuted),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                const SizedBox(height: 2),
                                                Text(
                                                  item.title,
                                                  maxLines: 1,
                                                  overflow: TextOverflow.ellipsis,
                                                  style: const TextStyle(
                                                    fontFamily: 'Georgia',
                                                    fontSize: 15,
                                                    fontWeight: FontWeight.w600,
                                                    color: _ink,
                                                  ),
                                                ),
                                                const SizedBox(height: 2),
                                                Text(
                                                  bidMeta,
                                                  maxLines: 1,
                                                  overflow: TextOverflow.ellipsis,
                                                  style: const TextStyle(
                                                    fontSize: 11,
                                                    color: _inkMuted,
                                                  ),
                                                ),
                                                const SizedBox(height: 10),
                                                Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment
                                                          .spaceBetween,
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment
                                                          .baseline,
                                                  textBaseline:
                                                      TextBaseline.alphabetic,
                                                  children: [
                                                    const Text(
                                                      'Penawaran',
                                                      style: TextStyle(
                                                        fontSize: 11,
                                                        color: _inkMuted,
                                                      ),
                                                    ),
                                                    Text(
                                                      _formatRupiah(
                                                        item.currentPrice,
                                                      ),
                                                      style: LelangKuTokens
                                                          .tabularMono
                                                          .copyWith(
                                                        fontSize: 14,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        color: isExtended
                                                            ? _extendedAmber
                                                            : _ink,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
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
    );
  }
}

class _EditorialTab extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _EditorialTab({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 11),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: selected
                    ? LelangKuTokens.primary
                    : Colors.transparent,
                width: 2,
              ),
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              color: selected
                  ? LelangKuTokens.ink
                  : LelangKuTokens.inkMuted,
            ),
          ),
        ),
      ),
    );
  }
}