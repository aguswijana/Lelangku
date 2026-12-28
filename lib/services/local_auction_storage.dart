import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/auction_item.dart';

class LocalAuctionStorage {
  static const String _storageKey = 'lelangku_auctions_v1';

  Future<List<AuctionItem>> loadAuctions() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw == null || raw.isEmpty) {
      return [];
    }

    final decoded = jsonDecode(raw);
    if (decoded is! List<dynamic>) {
      throw const FormatException('Format data lelang lokal tidak valid.');
    }

    final items = <AuctionItem>[];
    for (final entry in decoded) {
      if (entry is Map<String, dynamic>) {
        items.add(AuctionItem.fromMap(entry));
      }
    }
    return items;
  }

  Future<void> saveAuctions(List<AuctionItem> items) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(items.map((item) => item.toMap()).toList());
    await prefs.setString(_storageKey, encoded);
  }
}