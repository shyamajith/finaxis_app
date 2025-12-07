// lib/screens/asset_detail_screen.dart
import 'dart:math';
import 'package:flutter/material.dart';
import '../theme.dart'; // keep if you have kBlack, kGold; else replace with colors
import '../widgets/simple_line_chart.dart';
import 'package:finaxis_app/screens/assets_screen.dart';

// If you already have AssetItem in assets_screen.dart, import that file instead of redefining.
// For convenience I include a minimal version here — remove if duplicated.


class AssetDetailScreen extends StatefulWidget {
  final AssetItem asset;
  const AssetDetailScreen({Key? key, required this.asset}) : super(key: key);

  @override
  _AssetDetailScreenState createState() => _AssetDetailScreenState();
}

enum ChartRange { oneDay, oneWeek, oneMonth, oneYear, all }

class _AssetDetailScreenState extends State<AssetDetailScreen> {
  ChartRange _activeRange = ChartRange.all;

  List<double> get _allValues => widget.asset.mockSeries;
  List<DateTime> get _allTimestamps {
    // generate simple timestamps spaced by 1 day backwards from now (same length as series)
    final n = _allValues.length;
    final now = DateTime.now();
    return List.generate(n, (i) => now.subtract(Duration(days: n - 1 - i)));
  }

  List<double> get _filteredValues {
    if (_activeRange == ChartRange.all) return _allValues;
    final n = _allValues.length;
    if (n <= 1) return _allValues;
    switch (_activeRange) {
      case ChartRange.oneDay:
        // last ~5 points as 1D (mock)
        return _allValues.sublist(max(0, n - 5));
      case ChartRange.oneWeek:
        return _allValues.sublist(max(0, n - 7));
      case ChartRange.oneMonth:
        return _allValues.sublist(max(0, n - 30));
      case ChartRange.oneYear:
        return _allValues.sublist(max(0, n - 365));
      case ChartRange.all:
      default:
        return _allValues;
    }
  }

  List<DateTime> get _filteredTimestamps {
    final all = _allTimestamps;
    final n = all.length;
    if (_activeRange == ChartRange.all) return all;
    switch (_activeRange) {
      case ChartRange.oneDay:
        return all.sublist(max(0, n - 5));
      case ChartRange.oneWeek:
        return all.sublist(max(0, n - 7));
      case ChartRange.oneMonth:
        return all.sublist(max(0, n - 30));
      case ChartRange.oneYear:
        return all.sublist(max(0, n - 365));
      case ChartRange.all:
      default:
        return all;
    }
  }

  String _fmtMoney(double v) {
    if (v >= 1000000) return '₹${(v / 1000000).toStringAsFixed(2)}M';
    if (v >= 1000) return '₹${v.toStringAsFixed(0)}';
    return '₹${v.toStringAsFixed(2)}';
  }

  Map<String, String> _computeMetrics(List<double> arr) {
    if (arr.isEmpty) return {
      'Market Cap': '—',
      'Volatility': '—',
      'Avg Volume': '—',
      '52w High': '—',
      '52w Low': '—',
      'Avg Price': '—',
    };
    final minV = arr.reduce(min);
    final maxV = arr.reduce(max);
    final avg = arr.reduce((a, b) => a + b) / arr.length;
    // simple volatility = stddev / avg
    final variance = arr.map((v) => (v - avg) * (v - avg)).reduce((a, b) => a + b) / arr.length;
    final std = sqrt(variance);
    final volPct = (std / (avg == 0 ? 1 : avg)) * 100;

    return {
      'Market Cap': '₹2800.00B', // placeholder; replace with real
      'Volatility': '${volPct.toStringAsFixed(2)}%',
      'Avg Volume': '1.2M', // placeholder
      '52w High': _fmtMoney(maxV),
      '52w Low': _fmtMoney(minV),
      'Avg Price': _fmtMoney(avg),
    };
  }

  Widget _metricCard(String title, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF121212),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(color: Colors.white70, fontSize: 12)),
        const SizedBox(height: 8),
        Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredValues;
    final filteredTs = _filteredTimestamps;
    final metrics = _computeMetrics(_allValues); // metrics based on all history (or use filtered)
    final changeColor = widget.asset.changePct >= 0 ? Colors.greenAccent : Colors.redAccent;

    return Scaffold(
      backgroundColor: kBlack, // if you don't have kBlack define Colors.black
      appBar: AppBar(
        backgroundColor: kBlack,
        elevation: 0,
        title: Row(children: [
          Image.asset(
  widget.asset.iconPath,
  width: 34,
  height: 34,
  errorBuilder: (_, __, ___) => const Icon(Icons.image_not_supported, color: Colors.white24),
),
          const SizedBox(width: 8),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(widget.asset.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
            Text('Price: ${widget.asset.price.toStringAsFixed(2)}', style: const TextStyle(color: Colors.white54, fontSize: 12)),
          ])
        ]),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Current', style: TextStyle(color: Colors.white70)),
                const SizedBox(height: 6),
                Text('₹${widget.asset.price.toStringAsFixed(2)}', style: const TextStyle(color: kGold, fontWeight: FontWeight.w900, fontSize: 20)),
              ]),
              Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Text('Change', style: TextStyle(color: Colors.white70)),
                const SizedBox(height: 6),
                Text('${widget.asset.changePct >= 0 ? '+' : ''}${widget.asset.changePct.toStringAsFixed(2)}%', style: TextStyle(color: changeColor, fontWeight: FontWeight.w800)),
              ])
            ]),
            const SizedBox(height: 16),

            // Chart card (fixed height but safe because screen scrolls)
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: kGold.withOpacity(0.9), width: 1.0),
                color: const Color(0xFF0B0B0B),
              ),
              padding: const EdgeInsets.all(10),
              child: Column(children: [
                // range selector row (1D,1W,1M,1Y,All)
                Row(children: [
                  _rangeButton('1D', ChartRange.oneDay),
                  const SizedBox(width: 8),
                  _rangeButton('1W', ChartRange.oneWeek),
                  const SizedBox(width: 8),
                  _rangeButton('1M', ChartRange.oneMonth),
                  const SizedBox(width: 8),
                  _rangeButton('1Y', ChartRange.oneYear),
                  const SizedBox(width: 8),
                  _rangeButton('All', ChartRange.all),
                  const Spacer(),
                  // small legend
                  Row(children: [Container(width: 10, height: 6, color: kGold), const SizedBox(width: 6), const Text('Price', style: TextStyle(color: Colors.white70, fontSize: 12))])
                ]),
                const SizedBox(height: 10),
                SizedBox(
                  height: 260,
                  child: SimpleLineChart(
                    values: filtered,
                    timestamps: filteredTs,
                    lineColor: kGold,
                    fillColor: kGold.withOpacity(0.12),
                    showGrid: true,
                  ),
                ),
              ]),
            ),

            const SizedBox(height: 16),

            // metrics grid as Wrap of two columns
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                SizedBox(width: (MediaQuery.of(context).size.width - 40) / 2, child: _metricCard('Market Cap', metrics['Market Cap']!)),
                SizedBox(width: (MediaQuery.of(context).size.width - 40) / 2, child: _metricCard('Volatility', metrics['Volatility']!)),
                SizedBox(width: (MediaQuery.of(context).size.width - 40) / 2, child: _metricCard('Avg Volume', metrics['Avg Volume']!)),
                SizedBox(width: (MediaQuery.of(context).size.width - 40) / 2, child: _metricCard('52w High', metrics['52w High']!)),
                SizedBox(width: (MediaQuery.of(context).size.width - 40) / 2, child: _metricCard('52w Low', metrics['52w Low']!)),
                SizedBox(width: (MediaQuery.of(context).size.width - 40) / 2, child: _metricCard('Avg Price', metrics['Avg Price']!)),
              ],
            ),

            const SizedBox(height: 18),

            // expanded explanation / description
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: const Color(0xFF0B0B0B), borderRadius: BorderRadius.circular(10)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('About ${widget.asset.name}', style: TextStyle(color: kGold, fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                Text(
                  _assetDescription(widget.asset),
                  style: const TextStyle(color: Colors.white70),
                ),
              ]),
            ),
            const SizedBox(height: 30),
          ]),
        ),
      ),
    );
  }

String _assetDescription(AssetItem a) {
  switch (a.name.toLowerCase()) {
    case "gold":
      return "Gold is a globally trusted store of value, known for stability during economic uncertainty. It has limited supply, high liquidity, and strong historical performance. Widely used in jewelry, central bank reserves, and electronics, gold acts as a dependable hedge against inflation, currency fluctuations, and long-term market volatility.";

    case "silver":
      return "Silver is both a precious metal and an industrial powerhouse. Its demand comes from electronics, solar panels, medical devices, and investment markets. Historically undervalued compared to gold, silver offers strong growth potential driven by renewable energy expansion, technological innovation, and increasing industrial consumption worldwide.";

    case "copper":
      return "Copper is essential to global infrastructure, electrical systems, electric vehicles, machinery, and renewable energy technology. With rising demand from urbanization and decarbonization efforts, copper remains a core industrial metal with long-term stability and strong utility value, making it a foundational asset for sustainable economic growth.";

    case "crude oil":
      return "Crude oil drives global transportation, petrochemical production, manufacturing, and energy markets. Despite renewable energy growth, oil remains critical to economic activity and industrial output. Price movements reflect geopolitical events, supply-demand cycles, and global consumption trends, giving it significant influence in commodity markets.";

    case "carbon credits":
      return "Carbon credits represent verified reductions of greenhouse gas emissions. Companies buy credits to offset pollution and meet environmental regulations. As climate policies tighten globally, carbon markets are expanding rapidly. Carbon credits support sustainability, reward low-carbon projects, and create financial incentives for cleaner industrial growth.";

    case "ai & data infra":    // ✔ Corrected to match your asset name
      return "AI and data infrastructure includes computing hardware, cloud systems, data centers, and training platforms powering modern artificial intelligence. With explosive demand for automation, machine learning, and analytics, this sector is experiencing rapid investment growth, making it a high-potential asset for the future digital economy.";

    case "semiconductors":
      return "Semiconductors power nearly every modern device—smartphones, vehicles, computers, medical equipment, and industrial machines. The industry is crucial to global technology growth and innovation. Limited manufacturing capacity and rising chip demand make semiconductors strategically important, economically resilient, and essential for future technological expansion.";

    case "critical minerals":
      return "Critical minerals such as lithium, cobalt, rare earths, and graphite are essential for batteries, EVs, electronics, renewable energy, aerospace, and defense. With limited global supply and high strategic importance, these materials experience strong demand growth, making them valuable long-term industrial assets.";

    case "renewables":
      return "Renewables include solar, wind, hydro, and green energy technologies. As countries commit to net-zero emissions, renewable energy capacity is expanding rapidly. This sector offers stable long-term potential driven by government policies, energy transition goals, and rising global demand for clean, affordable power solutions.";

    case "water":
      return "Water is one of the world’s most essential yet increasingly scarce resources. Investments in water purification, distribution infrastructure, desalination, and management systems support global health and economic stability. Growing demand, climate stress, and limited supply make the water sector a critical long-term asset.";

    default:
      return "${a.name} is an important component of the diversified assets backing the FNT token.";
  }
}



  Widget _rangeButton(String label, ChartRange range) {
    final active = _activeRange == range;
    return InkWell(
      onTap: () => setState(() => _activeRange = range),
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: active ? Colors.white12 : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(label, style: TextStyle(color: active ? Colors.white : Colors.white54, fontWeight: FontWeight.w700)),
      ),
    );
  }
}
