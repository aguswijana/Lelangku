import 'package:flutter_test/flutter_test.dart';
import 'package:lelangku_flutter/logic/auction_rules.dart';
import 'package:lelangku_flutter/models/auction_item.dart';

void main() {
  final baseEnd = DateTime(2026, 12, 28, 16, 0, 0);

  AuctionItem sampleItem() => AuctionItem(
        id: 'lot-1',
        title: 'Honda Vario 2018',
        startingPrice: 10000000,
        currentPrice: 10000000,
        minIncrement: 250000,
        endTime: baseEnd,
      );

  test('1. Bid pertama sesuai harga awal diterima', () {
    final result = AuctionRules.evaluateBid(
      item: sampleItem(),
      bidder: 'Putu',
      amount: 10000000,
      now: DateTime(2026, 12, 28, 15, 0, 0),
    );
    expect(result.isAccepted, isTrue);
    expect(result.updatedItem.currentPrice, 10000000);
    expect(result.antiSnipingTriggered, isFalse);
  });

  test('2. Bid di bawah minimum increment ditolak', () {
    final item = sampleItem().copyWith(
      currentPrice: 10000000,
      bids: [
        BidEntry(
          bidder: 'A',
          amount: 10000000,
          timestamp: DateTime(2026, 12, 28, 15, 0, 0),
        ),
      ],
    );
    final result = AuctionRules.evaluateBid(
      item: item,
      bidder: 'B',
      amount: 10100000,
      now: DateTime(2026, 12, 28, 15, 10, 0),
    );
    expect(result.isAccepted, isFalse);
    expect(result.errorMessage, isNotNull);
  });

  test('3. Bid setelah endTime ditolak', () {
    final result = AuctionRules.evaluateBid(
      item: sampleItem(),
      bidder: 'Putu',
      amount: 12000000,
      now: baseEnd,
    );
    expect(result.isAccepted, isFalse);
  });

  test('4. Anti-sniping memperpanjang endTime 5 menit di jendela akhir', () {
    final result = AuctionRules.evaluateBid(
      item: sampleItem(),
      bidder: 'Putu',
      amount: 10500000,
      now: baseEnd.subtract(const Duration(minutes: 2)),
    );
    expect(result.isAccepted, isTrue);
    expect(result.antiSnipingTriggered, isTrue);
    expect(
      result.updatedItem.endTime,
      baseEnd.add(const Duration(minutes: 5)),
    );
    expect(result.updatedItem.status, 'extended');
  });

  test('5. Round-trip fromJson/toJson mempertahankan data dan bids', () {
    final item = sampleItem().copyWith(
      bids: [
        BidEntry(
          bidder: 'Putu',
          amount: 10000000,
          timestamp: DateTime(2026, 12, 28, 15, 0, 0),
        ),
      ],
    );
    final restored = AuctionItem.fromJson(item.toJson());
    expect(restored.id, item.id);
    expect(restored.bids.length, 1);
    expect(restored.bids.first.bidder, 'Putu');
  });
}