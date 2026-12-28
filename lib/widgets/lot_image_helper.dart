import 'package:flutter/material.dart';
import '../theme/lelangku_theme.dart';

String? resolveLotAssetPath(String title) {
  final lower = title.toLowerCase();
  if (lower.contains('vario')) return 'assets/images/vario.jpg';
  if (lower.contains('kamera') || lower.contains('sony') || lower.contains('360')) {
    return 'assets/images/kamera.jpg';
  }
  if (lower.contains('macbook') || lower.contains('laptop')) {
    return 'assets/images/macbook.jpg';
  }
  if (lower.contains('brompton') || lower.contains('sepeda')) {
    return 'assets/images/brompton.jpg';
  }
  return null;
}

Widget buildLotThumbnail(
  String title, {
  double width = 76,
  double height = 95,
  double radius = 2,
}) {
  final assetPath = resolveLotAssetPath(title);

  return Container(
    width: width,
    height: height,
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      color: LelangKuTokens.surfaceLow,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: LelangKuTokens.hairline),
    ),
    child: assetPath == null
        ? const Icon(Icons.inventory_2_outlined, color: LelangKuTokens.inkMuted)
        : Image.asset(
            assetPath,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => const Icon(
              Icons.inventory_2_outlined,
              color: LelangKuTokens.inkMuted,
            ),
          ),
  );
}