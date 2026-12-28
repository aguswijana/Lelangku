import '../models/auction_item.dart';

class BidEvaluation {
  final bool isAccepted;
  final String? errorMessage;
  final bool antiSnipingTriggered;
  final AuctionItem updatedItem;

  const BidEvaluation({
    required this.isAccepted,
    required this.updatedItem,
    this.errorMessage,
    this.antiSnipingTriggered = false,
  });
}

class AuctionRules {
  static const Duration antiSnipingWindow = Duration(minutes: 5);
  static const Duration antiSnipingExtension = Duration(minutes: 5);

  static double minimumValidBid(AuctionItem item) {
    if (item.bids.isEmpty && item.currentPrice <= item.startingPrice) {
      return item.startingPrice;
    }
    return item.currentPrice + item.minIncrement;
  }

  static BidEvaluation evaluateBid({
    required AuctionItem item,
    required String bidder,
    required double amount,
    required DateTime now,
  }) {
    if (item.status == 'closed' || !now.isBefore(item.endTime)) {
      return BidEvaluation(
        isAccepted: false,
        errorMessage: 'Lelang sudah ditutup atau waktu telah berakhir.',
        updatedItem: item,
      );
    }

    if (bidder.trim().isEmpty) {
      return BidEvaluation(
        isAccepted: false,
        errorMessage: 'Nama penawar wajib diisi.',
        updatedItem: item,
      );
    }

    final minRequired = minimumValidBid(item);
    if (amount < minRequired) {
      return BidEvaluation(
        isAccepted: false,
        errorMessage:
            'Bid minimal Rp ${minRequired.toStringAsFixed(0)}.',
        updatedItem: item,
      );
    }

    final remaining = item.endTime.difference(now);
    final triggerAntiSniping =
        remaining <= antiSnipingWindow && remaining > Duration.zero;
    final nextEndTime = triggerAntiSniping
        ? item.endTime.add(antiSnipingExtension)
        : item.endTime;

    final nextBids = [
      ...item.bids,
      BidEntry(bidder: bidder.trim(), amount: amount, timestamp: now),
    ];

    final updated = item.copyWith(
      currentPrice: amount,
      highestBidder: bidder.trim(),
      endTime: nextEndTime,
      status: triggerAntiSniping ? 'extended' : item.status,
      bids: nextBids,
    );

    return BidEvaluation(
      isAccepted: true,
      antiSnipingTriggered: triggerAntiSniping,
      updatedItem: updated,
    );
  }
}