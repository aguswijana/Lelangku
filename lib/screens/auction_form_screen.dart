import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/auction_item.dart';
import '../providers/auction_provider.dart';
import '../theme/lelangku_theme.dart';

class AuctionFormScreen extends StatefulWidget {
  final AuctionItem? existingItem;

  const AuctionFormScreen({super.key, this.existingItem});

  @override
  State<AuctionFormScreen> createState() => _AuctionFormScreenState();
}

class _AuctionFormScreenState extends State<AuctionFormScreen> {
  static const Color _canvasBg = LelangKuTokens.canvas;
  static const Color _outerBackdrop = LelangKuTokens.backdrop;
  static const Color _forestPrimary = LelangKuTokens.primary;
  static const Color _fieldFill = LelangKuTokens.surfaceLow;
  static const Color _hairline = LelangKuTokens.hairline;
  static const Color _ink = LelangKuTokens.ink;
  static const Color _inkMuted = LelangKuTokens.inkMuted;

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _startPriceController;
  late final TextEditingController _incrementController;
  late final TextEditingController _durationController;
  int _selectedDurationMinutes = 30;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingItem;
    _titleController = TextEditingController(text: existing?.title ?? '');
    _startPriceController = TextEditingController(
      text: existing != null ? existing.startingPrice.toStringAsFixed(0) : '',
    );
    _incrementController = TextEditingController(
      text: existing != null ? existing.minIncrement.toStringAsFixed(0) : '',
    );

    final initialMinutes = existing != null
        ? existing.endTime.difference(DateTime.now()).inMinutes.clamp(1, 1440)
        : 30;
    _selectedDurationMinutes =
        [15, 30, 60].contains(initialMinutes) ? initialMinutes : 30;
    _durationController = TextEditingController(text: '$initialMinutes');
  }

  @override
  void dispose() {
    _titleController.dispose();
    _startPriceController.dispose();
    _incrementController.dispose();
    _durationController.dispose();
    super.dispose();
  }

  void _pickPresetDuration(int minutes) {
    setState(() {
      _selectedDurationMinutes = minutes;
      _durationController.text = '$minutes';
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    final title = _titleController.text.trim();
    final startPrice = double.parse(_startPriceController.text.trim());
    final increment = double.parse(_incrementController.text.trim());
    final durationMinutes = int.parse(_durationController.text.trim());
    final endTime = DateTime.now().add(Duration(minutes: durationMinutes));

    final provider = context.read<AuctionProvider>();
    if (widget.existingItem == null) {
      final newItem = AuctionItem(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: title,
        startingPrice: startPrice,
        currentPrice: startPrice,
        minIncrement: increment,
        endTime: endTime,
        highestBidder: '',
        status: 'open',
        bids: const [],
      );
      await provider.addAuction(newItem);
    } else {
      await provider.updateAuction(
        widget.existingItem!.copyWith(
          title: title,
          startingPrice: startPrice,
          minIncrement: increment,
          endTime: endTime,
        ),
      );
    }

    if (!mounted) return;
    setState(() => _isSaving = false);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existingItem != null;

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
              title: Text(
                isEdit ? 'Edit Lot Lelang' : 'Tambah Lot Lelang',
                style: const TextStyle(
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
            body: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 28),
                children: [
                  const _FieldLabel('Judul Lot'),
                  TextFormField(
                    controller: _titleController,
                    decoration: _inputDecoration('Contoh: Honda Vario 110 Tahun 2019'),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Judul lot wajib diisi.' : null,
                  ),
                  const SizedBox(height: 18),

                  const _FieldLabel('Harga Awal (Rp)'),
                  TextFormField(
                    controller: _startPriceController,
                    keyboardType: TextInputType.number,
                    style: LelangKuTokens.tabularMono.copyWith(fontSize: 13.5),
                    decoration: _inputDecoration('6500000'),
                    validator: (v) {
                      final n = double.tryParse((v ?? '').trim());
                      if (n == null || n <= 0) return 'Masukkan harga awal yang valid.';
                      return null;
                    },
                  ),
                  const SizedBox(height: 18),

                  const _FieldLabel('Kelipatan Bid Minimal (Rp)'),
                  TextFormField(
                    controller: _incrementController,
                    keyboardType: TextInputType.number,
                    style: LelangKuTokens.tabularMono.copyWith(fontSize: 13.5),
                    decoration: _inputDecoration('250000'),
                    validator: (v) {
                      final n = double.tryParse((v ?? '').trim());
                      if (n == null || n <= 0) return 'Masukkan kelipatan minimal.';
                      return null;
                    },
                  ),
                  const SizedBox(height: 18),

                  const _FieldLabel('Durasi Lelang (menit)'),
                  TextFormField(
                    controller: _durationController,
                    keyboardType: TextInputType.number,
                    style: LelangKuTokens.tabularMono.copyWith(fontSize: 13.5),
                    decoration: _inputDecoration('30'),
                    onChanged: (v) {
                      final parsed = int.tryParse(v.trim());
                      setState(() {
                        _selectedDurationMinutes =
                            [15, 30, 60].contains(parsed) ? parsed! : -1;
                      });
                    },
                    validator: (v) {
                      final n = int.tryParse((v ?? '').trim());
                      if (n == null || n <= 0) return 'Masukkan durasi > 0 menit.';
                      return null;
                    },
                  ),
                  const SizedBox(height: 10),

                  Row(
                    children: [15, 30, 60].map((mins) {
                      final active = _selectedDurationMinutes == mins;
                      return Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(right: mins == 60 ? 0 : 8),
                          child: InkWell(
                            onTap: () => _pickPresetDuration(mins),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 9),
                              decoration: BoxDecoration(
                                color: active ? _forestPrimary : _fieldFill,
                                borderRadius: BorderRadius.circular(2),
                                border: Border.all(
                                  color: active ? _forestPrimary : _hairline,
                                ),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                '${mins}m',
                                style: LelangKuTokens.tabularMono.copyWith(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: active ? Colors.white : _inkMuted,
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Penawaran di 5 menit terakhir memperpanjang lelang otomatis +5 menit.',
                    style: TextStyle(
                      fontSize: 11.5,
                      color: _inkMuted,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 44),

                  SizedBox(
                    height: 44,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _forestPrimary,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      onPressed: _isSaving ? null : _submit,
                      child: Text(
                        _isSaving
                            ? 'Menyimpan...'
                            : (isEdit ? 'Perbarui Lot' : 'Simpan Lot'),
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
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(fontSize: 12.5, color: _inkMuted),
      filled: true,
      fillColor: _fieldFill,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(2),
        borderSide: const BorderSide(color: _hairline),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(2),
        borderSide: const BorderSide(color: _hairline),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(2),
        borderSide: const BorderSide(color: _forestPrimary),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String text;

  const _FieldLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 11.5,
          color: LelangKuTokens.inkMuted,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}