import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/auction_item.dart';
import '../providers/auction_provider.dart';
import '../theme/lelangku_theme.dart';
import 'auction_detail_screen.dart';

class HistoryEscrowScreen extends StatelessWidget {
  const HistoryEscrowScreen({super.key});

  static const Color _canvasBg = LelangKuTokens.canvas;
  static const Color _outerBackdrop = LelangKuTokens.backdrop;
  static const Color _forestPrimary = LelangKuTokens.primary;
  static const Color _extendedAmber = LelangKuTokens.extended;
  static const Color _hairline = LelangKuTokens.hairline;
  static const Color _ink = LelangKuTokens.ink;
  static const Color _inkMuted = LelangKuTokens.inkMuted;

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
    if (parts.isEmpty) return '-';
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
              leading: IconButton(
                icon: const Icon(Icons.arrow_back, color: _ink, size: 20),
                onPressed: () => Navigator.pop(context),
              ),
              title: const Text(
                'Riwayat & Escrow',
                style: TextStyle(
                  fontFamily: 'Georgia',
                  fontSize: 19,
                  fontWeight: FontWeight.w500,
                  color: _ink,
                ),
              ),
              bottom: const PreferredSize(
                preferredSize: Size.fromHeight(1),
                child: Divider(height: 1, thickness: 1, color: _hairline),
              ),
            ),
            body: Consumer<AuctionProvider>(
              builder: (context, provider, _) {
                final items = provider.items;
                final totalEscrow = items.fold<double>(
                  0,
                  (sum, item) => sum + (item.currentPrice * 0.10),
                );

                return ListView(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Lot Menang / Aktif',
                                    style: TextStyle(fontSize: 11.5, color: _inkMuted),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${items.length} Lot',
                                    style: const TextStyle(
                                      fontFamily: 'Georgia',
                                      fontSize: 22,
                                      fontWeight: FontWeight.w500,
                                      color: _ink,
                                    ),
                                  ),
                                ],
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  const Text(
                                    'Estimasi Escrow 10%',
                                    style: TextStyle(fontSize: 11.5, color: _inkMuted),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    _formatRupiah(totalEscrow),
                                    style: LelangKuTokens.tabularMono.copyWith(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      color: _forestPrimary,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            'Dana jaminan 10% ditahan sementara hingga serah terima barang terverifikasi.',
                            style: TextStyle(
                              fontSize: 11.5,
                              color: _inkMuted,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1, thickness: 1, color: _hairline),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: const [
                          Text(
                            'RINCIAN LOT',
                            style: TextStyle(
                              fontSize: 10.5,
                              letterSpacing: 1.0,
                              color: _inkMuted,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            'ESCROW (10%)',
                            style: TextStyle(
                              fontSize: 10.5,
                              letterSpacing: 1.0,
                              color: _inkMuted,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1, thickness: 1, color: _hairline),
                    if (items.isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(24),
                        child: Text(
                          'Belum ada lot untuk dihitung.',
                          style: TextStyle(color: _inkMuted, fontSize: 13),
                        ),
                      )
                    else
                      ...items.map((AuctionItem item) {
                        final isExtended = item.status == 'extended';
                        final escrow = item.currentPrice * 0.10;
                        final bidder = item.highestBidder.isEmpty
                            ? 'Belum ada bid'
                            : _formatBidderShort(item.highestBidder);

                        return InkWell(
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute<void>(
                              builder: (_) => AuctionDetailScreen(auctionId: item.id),
                            ),
                          ),
                          child: Container(
                            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                            decoration: const BoxDecoration(
                              border: Border(bottom: BorderSide(color: _hairline)),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        isExtended ? 'Extended' : 'Aktif',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: isExtended
                                              ? _extendedAmber
                                              : _forestPrimary,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        item.title,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontFamily: 'Georgia',
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          color: _ink,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '$bidder • ${_formatRupiah(item.currentPrice)}',
                                        style: const TextStyle(
                                          fontSize: 11,
                                          color: _inkMuted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  _formatRupiah(escrow),
                                  style: LelangKuTokens.tabularMono.copyWith(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: _forestPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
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