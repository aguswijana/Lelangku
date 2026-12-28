import 'package:flutter/foundation.dart';
import '../logic/auction_rules.dart';
import '../models/auction_item.dart';
import '../services/local_auction_storage.dart';

class AuctionProvider extends ChangeNotifier {
  final LocalAuctionStorage _storage;

  AuctionProvider(this._storage);

  List<AuctionItem> _items = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<AuctionItem> get items => List.unmodifiable(_items);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadAuctions({bool seedIfEmpty = false}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final loaded = await _storage.loadAuctions();
      if (loaded.isEmpty && seedIfEmpty) {
        _items = _initialSeedItems();
        await _storage.saveAuctions(_items);
      } else {
        _items = loaded;
      }
    } catch (e) {
      _errorMessage = 'Gagal memuat data lelang: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> resetDemoSeed() async {
    _errorMessage = null;
    _items = _initialSeedItems();
    await _persist();
  }

  Future<void> addAuction(AuctionItem item) async {
    _errorMessage = null;
    _items = [item, ..._items];
    await _persist();
  }

  Future<void> updateAuction(AuctionItem updated) async {
    _errorMessage = null;
    _items = _items
        .map((item) => item.id == updated.id ? updated : item)
        .toList();
    await _persist();
  }

  Future<void> deleteAuction(String id) async {
    _errorMessage = null;
    _items = _items.where((item) => item.id != id).toList();
    await _persist();
  }

  Future<BidEvaluation> placeBid({
    required String auctionId,
    required String bidder,
    required double amount,
  }) async {
    final index = _items.indexWhere((item) => item.id == auctionId);
    if (index == -1) {
      return BidEvaluation(
        isAccepted: false,
        errorMessage: 'Lot lelang tidak ditemukan.',
        updatedItem: AuctionItem(
          id: auctionId,
          title: '',
          startingPrice: 0,
          currentPrice: 0,
          minIncrement: 0,
          endTime: DateTime.now(),
        ),
      );
    }

    final current = _items[index];
    final result = AuctionRules.evaluateBid(
      item: current,
      bidder: bidder,
      amount: amount,
      now: DateTime.now(),
    );

    if (result.isAccepted) {
      _items = List<AuctionItem>.from(_items)..[index] = result.updatedItem;
      await _persist();
    }

    return result;
  }

  Future<void> _persist() async {
    try {
      await _storage.saveAuctions(_items);
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Gagal menyimpan perubahan ke perangkat: $e';
      notifyListeners();
    }
  }

  List<AuctionItem> _initialSeedItems() {
    final now = DateTime.now();
    return [
      AuctionItem(
        id: 'lot-brompton',
        title: 'Sepeda Lipat Brompton',
        startingPrice: 19750000,
        currentPrice: 19750000,
        minIncrement: 500000,
        endTime: now.add(const Duration(minutes: 25)),
        status: 'open',
      ),
      AuctionItem(
        id: 'lot-macbook',
        title: 'MacBook Pro M2',
        startingPrice: 16500000,
        currentPrice: 16500000,
        minIncrement: 500000,
        endTime: now.add(const Duration(minutes: 4)),
        status: 'open',
      ),
      AuctionItem(
        id: 'lot-vario',
        title: 'Honda Vario 110 (Lot Demo)',
        startingPrice: 8500000,
        currentPrice: 8500000,
        minIncrement: 250000,
        endTime: now.add(const Duration(minutes: 15)),
        status: 'open',
      ),
      AuctionItem(
        id: 'lot-cam',
        title: 'Kamera Sony Alpha A6400',
        startingPrice: 4200000,
        currentPrice: 4500000,
        minIncrement: 150000,
        endTime: now.add(const Duration(hours: 1, minutes: 30)),
        status: 'open',
        highestBidder: 'DemoBidder',
        bids: [
          BidEntry(
            bidder: 'DemoBidder',
            amount: 4500000,
            timestamp: now,
          ),
        ],
      ),
    ];
  }
}