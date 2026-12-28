import 'dart:convert';

class BidEntry {
  final String bidder;
  final double amount;
  final DateTime timestamp;

  const BidEntry({
    required this.bidder,
    required this.amount,
    required this.timestamp,
  });

  String get bidderName => bidder;

  Map<String, dynamic> toMap() => {
        'bidder': bidder,
        'amount': amount,
        'timestamp': timestamp.toIso8601String(),
      };

  factory BidEntry.fromMap(Map<String, dynamic> map) => BidEntry(
        bidder: map['bidder'] as String? ?? 'Anonim',
        amount: (map['amount'] as num?)?.toDouble() ?? 0,
        timestamp: DateTime.tryParse(map['timestamp'] as String? ?? '') ??
            DateTime.now(),
      );

  String toJson() => jsonEncode(toMap());

  factory BidEntry.fromJson(String source) =>
      BidEntry.fromMap(jsonDecode(source) as Map<String, dynamic>);
}

class AuctionItem {
  final String id;
  final String title;
  final double startingPrice;
  final double currentPrice;
  final double minIncrement;
  final DateTime endTime;
  final String status;
  final String highestBidder;
  final List<BidEntry> bids;

  const AuctionItem({
    required this.id,
    required this.title,
    required this.startingPrice,
    required this.currentPrice,
    required this.minIncrement,
    required this.endTime,
    this.status = 'open',
    this.highestBidder = '',
    this.bids = const [],
  });

  double get startPrice => startingPrice;

  AuctionItem copyWith({
    String? id,
    String? title,
    double? startingPrice,
    double? currentPrice,
    double? minIncrement,
    DateTime? endTime,
    String? status,
    String? highestBidder,
    List<BidEntry>? bids,
  }) {
    return AuctionItem(
      id: id ?? this.id,
      title: title ?? this.title,
      startingPrice: startingPrice ?? this.startingPrice,
      currentPrice: currentPrice ?? this.currentPrice,
      minIncrement: minIncrement ?? this.minIncrement,
      endTime: endTime ?? this.endTime,
      status: status ?? this.status,
      highestBidder: highestBidder ?? this.highestBidder,
      bids: bids ?? this.bids,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'startingPrice': startingPrice,
        'currentPrice': currentPrice,
        'minIncrement': minIncrement,
        'endTime': endTime.toIso8601String(),
        'status': status,
        'highestBidder': highestBidder,
        'bids': bids.map((b) => b.toMap()).toList(),
      };

  factory AuctionItem.fromMap(Map<String, dynamic> map) {
    final rawBids = map['bids'] as List<dynamic>? ?? const [];
    final start = (map['startingPrice'] ?? map['startPrice']) as num?;
    final parsedBids = <BidEntry>[];
    for (final entry in rawBids) {
      if (entry is Map<String, dynamic>) {
        parsedBids.add(BidEntry.fromMap(entry));
      } else if (entry is Map) {
        parsedBids.add(BidEntry.fromMap(Map<String, dynamic>.from(entry)));
      }
    }

    return AuctionItem(
      id: map['id'] as String? ?? '',
      title: map['title'] as String? ?? '',
      startingPrice: start?.toDouble() ?? 0,
      currentPrice: (map['currentPrice'] as num?)?.toDouble() ?? 0,
      minIncrement: (map['minIncrement'] as num?)?.toDouble() ?? 0,
      endTime: DateTime.tryParse(map['endTime'] as String? ?? '') ??
          DateTime.now().add(const Duration(minutes: 30)),
      status: map['status'] as String? ?? 'open',
      highestBidder: map['highestBidder'] as String? ?? '',
      bids: parsedBids,
    );
  }

  String toJson() => jsonEncode(toMap());

  factory AuctionItem.fromJson(String source) =>
      AuctionItem.fromMap(jsonDecode(source) as Map<String, dynamic>);
}