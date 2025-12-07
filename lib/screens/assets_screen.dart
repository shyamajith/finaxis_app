// lib/screens/assets_screen.dart
import 'dart:math';
import 'package:flutter/material.dart';
import '../theme.dart';
import '../widgets/simple_line_chart.dart';
import 'asset_detail_screen.dart';


// Simple data model for assets
class AssetItem {
  final String id;
  final String name;
  final String iconPath;
  final double price;
  final double changePct;
  final List<double> mockSeries;

  AssetItem({
    required this.id,
    required this.name,
    required this.iconPath,
    required this.price,
    required this.changePct,
    required this.mockSeries,
  });
}

class AssetsScreen extends StatelessWidget {
  const AssetsScreen({Key? key}) : super(key: key);

  static final List<AssetItem> _assets = [
    AssetItem(id: 'gold', name: 'Gold', iconPath: 'assets/icons/gold.png', price: 125557, changePct: 0.26, mockSeries: List.generate(30, (i) => 122000 + i * 150 + Random(i).nextDouble() * 800)),
    AssetItem(id: 'silver', name: 'Silver', iconPath: 'assets/icons/silver.png', price: 158738, changePct: 1.55, mockSeries: List.generate(30, (i) => 150000 + i * 200 + Random(i).nextDouble() * 1000)),
    AssetItem(id: 'copper', name: 'Copper', iconPath: 'assets/icons/copper.png', price: 1006.20, changePct: 0.44, mockSeries: List.generate(30, (i) => 900 + i * 3 + Random(i).nextDouble() * 40)),
    AssetItem(id: 'crude', name: 'Crude Oil', iconPath: 'assets/icons/crude_oil.png', price: 5181, changePct: -0.86, mockSeries: List.generate(30, (i) => 4800 + i * 6 + sin(i / 3) * 80 + Random(i).nextDouble()*60)),
    AssetItem(id: 'carbon', name: 'Carbon Credits', iconPath: 'assets/icons/carbon_credits.png', price: 5245, changePct: 0.15, mockSeries: List.generate(30, (i) => 5000 + i * 5 + Random(i).nextDouble() * 150)),
    AssetItem(id: 'aiinfra', name: 'AI & Data Infra', iconPath: 'assets/icons/ai_infra.png', price: 8450, changePct: 2.1, mockSeries: List.generate(30, (i) => 7000 + i * 20 + Random(i).nextDouble() * 300)),
    AssetItem(id: 'semi', name: 'Semiconductors', iconPath: 'assets/icons/semiconductors.png', price: 6300, changePct: -0.5, mockSeries: List.generate(30, (i) => 6000 + sin(i/4)*120 + Random(i).nextDouble()*200)),
    AssetItem(id: 'critical', name: 'Critical Minerals', iconPath: 'assets/icons/critical_minerals.png', price: 4100, changePct: 1.2, mockSeries: List.generate(30, (i) => 3800 + i*5 + Random(i).nextDouble()*200)),
    AssetItem(id: 'renewables', name: 'Renewables', iconPath: 'assets/icons/renewables.png', price: 3200, changePct: 0.9, mockSeries: List.generate(30, (i) => 3000 + i*4 + Random(i).nextDouble()*90)),
    AssetItem(id: 'water', name: 'Water', iconPath: 'assets/icons/water.png', price: 1500, changePct: 0.3, mockSeries: List.generate(30, (i) => 1400 + i*3 + Random(i).nextDouble()*50)),
  ];

  String _formatMoney(double v) {
    if (v >= 100000) return '₹${v.toStringAsFixed(0)}';
    if (v >= 1000) return '₹${v.toStringAsFixed(0)}';
    return '₹${v.toStringAsFixed(2)}';
  }

  Color _pctColor(double v) => v >= 0 ? Colors.greenAccent : Colors.redAccent;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBlack,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Watchlist', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800, fontSize: 28)),
              const SizedBox(height: 12),
              Expanded(
                child: ListView.separated(
                  itemCount: _assets.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (ctx, i) {
                    final asset = _assets[i];
                    return _assetRow(context, asset);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _assetRow(BuildContext ctx, AssetItem asset) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF0F0F0F),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: kGold.withOpacity(0.9), width: 1.1),
      ),
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(color: Colors.white10, borderRadius: BorderRadius.circular(10)),
            child: Padding(padding: const EdgeInsets.all(8.0), child: Image.asset(asset.iconPath, fit: BoxFit.contain)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(asset.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              Text(_formatMoney(asset.price), style: const TextStyle(color: Colors.white54, fontSize: 12)),
            ]),
          ),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Row(mainAxisSize: MainAxisSize.min, children: [
              Text(
                '${asset.changePct >= 0 ? '+' : ''}${asset.changePct.toStringAsFixed(2)}%',
                style: TextStyle(color: _pctColor(asset.changePct), fontWeight: FontWeight.w800),
              ),
              const SizedBox(width: 10),
              InkWell(
                onTap: () {
                  Navigator.of(ctx).push(MaterialPageRoute(builder: (_) => AssetDetailScreen(asset: asset)));
                },
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(color: Colors.white10, borderRadius: BorderRadius.circular(8)),
                  child: const Icon(Icons.remove_red_eye_outlined, size: 18, color: Colors.white70),
                ),
              ),
            ]),
            const SizedBox(height: 6),
            Text('View', style: TextStyle(color: Colors.white30, fontSize: 11)),
          ]),
        ],
      ),
    );
  }
}

// ----------------- Asset Detail Screen (separate widget in same file) -----------------
