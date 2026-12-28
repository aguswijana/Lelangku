import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../logic/auction_rules.dart';
import '../models/auction_item.dart';
import '../providers/auction_provider.dart';
import '../theme/lelangku_theme.dart';
import '../widgets/lot_image_helper.dart';
import 'auction_form_screen.dart';

class AuctionDetailScreen extends StatefulWidget {
  final String auctionId;

  const AuctionDetailScreen({super.key, required this.auctionId});

  @override
  State<AuctionDetailScreen> createState() => _AuctionDetailScreenState();
}

class _AuctionDetailScreenState extends State<AuctionDetailScreen> {
  static const Color _canvasBg = Color(0xFFF4F3EE);
  static const Color _outerBackdrop = Color(0xFFE7E5DE);
  static const Color _forestPrimary = Color(0xFF14534A);
  static const Color _extendedAmber = Color(0xFFB45309);
  static const Color _hairline = Color(0xFFDCDAD2);
  static const Color _fieldFill = Color(0xFFECEBE6);
  static const Color _ink = Color(0xFF1A1C1B);
  static const Color _inkMuted = Color(0xFF6B6E6B);

  final _formKey = GlobalKey<FormState>();
  final _bidderController = TextEditingController();
  final _amountController = TextEditingController();
  bool _isSubmitting = false;
  bool _bookmarked = false;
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
    _bidderController.dispose();
    _amountController.dispose();
    super.dispose();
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

  String _formatRemaining(Duration d) {
    if (d.isNegative) return '00:00';
    final totalSec = d.inSeconds;
    final mins = (totalSec ~/ 60).toString().padLeft(2, '0');
    final secs = (totalSec % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  String _formatTimeWib(DateTime dt) {
    final local = dt.toLocal();
    final hh = local.hour.toString().padLeft(2, '0');
    final mm = local.minute.toString().padLeft(2, '0');
    return '$hh:$mm WIB';
  }

  String _lotCode(String id) {
    final clean = id.replaceAll(RegExp(r'[^A-Za-z0-9]'), '').toUpperCase();
    final tail = clean.length >= 3 ? clean.substring(clean.length - 3) : clean.padLeft(3, '0');
    return 'LOT #LK-$tail';
  }

  String _handleFromBidder(String bidder) {
    final slug = bidder
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '.')
        .replaceAll(RegExp(r'^\.+|\.+$'), '');
    return slug.isEmpty ? '@peserta' : '@$slug';
  }

  void _setQuickBid(double amount) {
    _amountController.text = amount.toStringAsFixed(0);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: _outerBackdrop,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 430),
          child: Consumer<AuctionProvider>(
            builder: (context, provider, _) {
              final matches = provider.items.where((i) => i.id == widget.auctionId);
              if (matches.isEmpty) {
                return Scaffold(
                  backgroundColor: _canvasBg,
                  appBar: AppBar(
                    backgroundColor: _canvasBg,
                    elevation: 0,
                    title: const Text('Detail Lelang'),
                  ),
                  body: const Center(
                    child: Text('Lot lelang sudah dihapus atau tidak ditemukan.'),
                  ),
                );
              }

              final AuctionItem item = matches.first;
              final minBid = AuctionRules.minimumValidBid(item);
              final remaining = item.endTime.difference(DateTime.now());
              final isExtended = item.status == 'extended';
              final isUrgent = remaining.inMinutes < 5 && !remaining.isNegative;
              final timerColor = (isExtended || isUrgent) ? _extendedAmber : _ink;

              return Scaffold(
                backgroundColor: _canvasBg,
                body: ListView(
                  padding: const EdgeInsets.only(bottom: 36),
                  children: [
                    // Hero Image + Overlay Controls
                    Stack(
                      children: [
                        SizedBox(
                          width: double.infinity,
                          height: 290,
                          child: buildLotThumbnail(
                            item.title,
                            width: double.infinity,
                            height: 290,
                            radius: 0,
                          ),
                        ),
                        Positioned(
                          top: 12,
                          left: 12,
                          child: _OverlayIconButton(
                            icon: Icons.arrow_back,
                            tooltip: 'Kembali',
                            onTap: () => Navigator.pop(context),
                          ),
                        ),
                        Positioned(
                          top: 12,
                          right: 12,
                          child: Row(
                            children: [
                              _OverlayIconButton(
                                icon: Icons.edit_outlined,
                                tooltip: 'Edit Lot',
                                onTap: () => Navigator.push(
                                  context,
                                  MaterialPageRoute<void>(
                                    builder: (_) => AuctionFormScreen(existingItem: item),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              _OverlayIconButton(
                                icon: _bookmarked
                                    ? Icons.bookmark
                                    : Icons.bookmark_border,
                                tooltip: 'Simpan Lot',
                                onTap: () =>
                                    setState(() => _bookmarked = !_bookmarked),
                              ),
                              const SizedBox(width: 8),
                              _OverlayIconButton(
                                icon: Icons.delete_outline,
                                tooltip: 'Hapus Lot',
                                onTap: () async {
                                  await provider.deleteAuction(item.id);
                                  if (context.mounted) Navigator.pop(context);
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    // Lot Code & Serif Title
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 18, 16, 14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _lotCode(item.id),
                            style: LelangKuTokens.tabularMono.copyWith(
                              fontSize: 10.5,
                              letterSpacing: 1.0,
                              color: _inkMuted,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            item.title,
                            style: const TextStyle(
                              fontFamily: 'Georgia',
                              fontSize: 22,
                              fontWeight: FontWeight.w500,
                              color: _ink,
                              height: 1.2,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1, thickness: 1, color: _hairline),

                    // Sisa Waktu & Bid Tertinggi
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Sisa Waktu',
                                style: TextStyle(fontSize: 11.5, color: _inkMuted),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _formatRemaining(remaining),
                                style: LelangKuTokens.tabularMono.copyWith(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w600,
                                  color: timerColor,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                isExtended
                                    ? 'Diperpanjang +5m'
                                    : 'Status: ${item.status}',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: isExtended ? _extendedAmber : _inkMuted,
                                  fontWeight:
                                      isExtended ? FontWeight.w600 : FontWeight.w400,
                                ),
                              ),
                            ],
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              const Text(
                                'Bid Tertinggi',
                                style: TextStyle(fontSize: 11.5, color: _inkMuted),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _formatRupiah(item.currentPrice),
                                style: LelangKuTokens.tabularMono.copyWith(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w700,
                                  color: isExtended ? _extendedAmber : _forestPrimary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                item.highestBidder.isEmpty
                                    ? '-'
                                    : _handleFromBidder(item.highestBidder),
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: _inkMuted,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1, thickness: 1, color: _hairline),

                    // Spesifikasi Harga
                    _SpecRow(
                      label: 'Harga Awal',
                      value: _formatRupiah(item.startingPrice),
                    ),
                    _SpecRow(
                      label: 'Kelipatan Minimal',
                      value: _formatRupiah(item.minIncrement),
                    ),
                    _SpecRow(
                      label: 'Minimal Berikutnya',
                      value: _formatRupiah(minBid),
                      isLast: true,
                    ),
                    const Divider(height: 1, thickness: 1, color: _hairline),

                    // Quick Bid Chips + Form Bid
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 18),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                _QuickBidChip(
                                  label: 'Min',
                                  onTap: () => _setQuickBid(minBid),
                                ),
                                const SizedBox(width: 8),
                                _QuickBidChip(
                                  label: '+500rb',
                                  onTap: () => _setQuickBid(minBid + 500000),
                                ),
                                const SizedBox(width: 8),
                                _QuickBidChip(
                                  label: '+1jt',
                                  onTap: () => _setQuickBid(minBid + 1000000),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'Nama',
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: _inkMuted,
                                        ),
                                      ),
                                      const SizedBox(height: 5),
                                      TextFormField(
                                        controller: _bidderController,
                                        decoration: _editorialInput('Nama Penawar'),
                                        validator: (value) {
                                          if (value == null || value.trim().isEmpty) {
                                            return 'Wajib diisi';
                                          }
                                          return null;
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'Nominal (Rp)',
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: _inkMuted,
                                        ),
                                      ),
                                      const SizedBox(height: 5),
                                      TextFormField(
                                        controller: _amountController,
                                        keyboardType: TextInputType.number,
                                        decoration: _editorialInput(
                                          minBid.toStringAsFixed(0),
                                        ),
                                        validator: (value) {
                                          final parsed =
                                              double.tryParse((value ?? '').trim());
                                          if (parsed == null || parsed <= 0) {
                                            return 'Tidak valid';
                                          }
                                          if (parsed < minBid) {
                                            return 'Min ${minBid.toStringAsFixed(0)}';
                                          }
                                          return null;
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            SizedBox(
                              height: 44,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: _forestPrimary,
                                  foregroundColor: Colors.white,
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(3),
                                  ),
                                ),
                                onPressed: _isSubmitting
                                    ? null
                                    : () async {
                                        if (!_formKey.currentState!.validate()) return;
                                        setState(() => _isSubmitting = true);
                                        final result = await provider.placeBid(
                                          auctionId: item.id,
                                          bidder: _bidderController.text.trim(),
                                          amount: double.parse(
                                            _amountController.text.trim(),
                                          ),
                                        );
                                        if (!context.mounted) return;
                                        setState(() => _isSubmitting = false);

                                        final msg = result.isAccepted
                                            ? (result.antiSnipingTriggered
                                                ? 'Bid diterima! Anti-sniping aktif: waktu diperpanjang 5 menit.'
                                                : 'Bid berhasil disimpan.')
                                            : (result.errorMessage ?? 'Bid ditolak.');

                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(content: Text(msg)),
                                        );
                                        if (result.isAccepted) {
                                          _amountController.clear();
                                        }
                                      },
                                child: Text(
                                  _isSubmitting ? 'Mengirim...' : 'Pasang Bid',
                                  style: const TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const Divider(height: 1, thickness: 1, color: _hairline),

                    // Riwayat Bid
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Riwayat Bid',
                            style: TextStyle(fontSize: 12, color: _inkMuted),
                          ),
                          Text(
                            '${item.bids.length} Bid',
                            style: LelangKuTokens.tabularMono.copyWith(
                              fontSize: 12,
                              color: _inkMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (item.bids.isEmpty)
                      const Padding(
                        padding: EdgeInsets.fromLTRB(16, 6, 16, 12),
                        child: Text(
                          'Belum ada penawaran pada lot ini.',
                          style: TextStyle(fontSize: 12.5, color: _inkMuted),
                        ),
                      )
                    else
                      ...item.bids.reversed.map(
                        (bid) => Container(
                          padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
                          decoration: const BoxDecoration(
                            border: Border(bottom: BorderSide(color: _hairline)),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    bid.bidder,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: _ink,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    _formatTimeWib(bid.timestamp),
                                    style: LelangKuTokens.tabularMono.copyWith(
                                      fontSize: 10.5,
                                      color: _inkMuted,
                                    ),
                                  ),
                                ],
                              ),
                              Text(
                                _formatRupiah(bid.amount),
                                style: LelangKuTokens.tabularMono.copyWith(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: _ink,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  InputDecoration _editorialInput(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(fontSize: 12.5, color: _inkMuted),
      filled: true,
      fillColor: _fieldFill,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 11, vertical: 11),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(2),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(2),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(2),
        borderSide: const BorderSide(color: _forestPrimary),
      ),
    );
  }
}

class _SpecRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isLast;

  const _SpecRow({
    required this.label,
    required this.value,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        border: isLast
            ? null
            : const Border(bottom: BorderSide(color: Color(0xFFECEAE2))),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 12, color: Color(0xFF6B6E6B)),
          ),
          Text(
            value,
            style: LelangKuTokens.tabularMono.copyWith(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF1A1C1B),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickBidChip extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _QuickBidChip({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: const Color(0xFFECEBE6),
            borderRadius: BorderRadius.circular(2),
            border: Border.all(color: const Color(0xFFDCDAD2)),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: LelangKuTokens.tabularMono.copyWith(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF1A1C1B),
            ),
          ),
        ),
      ),
    );
  }
}

class _OverlayIconButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  const _OverlayIconButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: const Color(0xFFF4F3EE).withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(4),
        child: InkWell(
          borderRadius: BorderRadius.circular(4),
          onTap: onTap,
          child: SizedBox(
            width: 34,
            height: 34,
            child: Icon(icon, size: 18, color: const Color(0xFF1A1C1B)),
          ),
        ),
      ),
    );
  }
}