import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/auction_provider.dart';
import 'screens/auction_list_screen.dart';
import 'services/local_auction_storage.dart';
import 'theme/lelangku_theme.dart';

void main() {
  runApp(const LelangKuApp());
}

class LelangKuApp extends StatelessWidget {
  const LelangKuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AuctionProvider(LocalAuctionStorage())
        ..loadAuctions(seedIfEmpty: true),
      child: MaterialApp(
        title: 'LelangKu',
        debugShowCheckedModeBanner: false,
        theme: buildLelangKuTheme(),
        home: const AuctionListScreen(),
      ),
    );
  }
}