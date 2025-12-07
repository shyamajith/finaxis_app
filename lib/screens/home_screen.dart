// lib/screens/home_screen.dart
import 'dart:math';
import 'package:flutter/material.dart';
import '../theme.dart';
import '../widgets/simple_line_chart.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  // Mock asset data (10 assets)
  final List<Map<String, dynamic>> _assets = [
    {'id': 'gold', 'name': 'Gold', 'price': 125557.00},
    {'id': 'silver', 'name': 'Silver', 'price': 158738.00},
    {'id': 'copper', 'name': 'Copper', 'price': 1006.20},
    {'id': 'crude', 'name': 'Crude Oil', 'price': 5181.00},
    {'id': 'carbon', 'name': 'Carbon Credits', 'price': 5245.00},
    {'id': 'aiinfra', 'name': 'AI & Data Infra', 'price': 8450.00},
    {'id': 'semi', 'name': 'Semiconductors', 'price': 6300.00},
    {'id': 'critical', 'name': 'Critical Minerals', 'price': 4100.00},
    {'id': 'renewables', 'name': 'Renewables', 'price': 3200.00},
    {'id': 'water', 'name': 'Water', 'price': 1500.00},
  ];

  // Chart timeframe selection
  String _timeframe = '24H';

  // Sample series data keyed by timeframe (mock)
  Map<String, List<double>> _chartData = {};

  // ---- Animation fields for cluster (fade-in + rotation) ----
  late final AnimationController _clusterController;
  late final Animation<double> _fadeAnim;
  late final Animation<double> _rotationAnim;

  @override
  void initState() {
    super.initState();

    // Build mock data as before (keeps your existing function usage)
    _buildMockChartData();

    // Animation controller: slow rotation around center (web & mobile friendly)
    // Animation controller: slower full rotation for better readability
    _clusterController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 60), // <-- increase to slow the rotation (make larger to slow even more)
    );

    // rotation value will be in radians (0 -> 2π)
    _rotationAnim = Tween<double>(begin: 0.0, end: 2 * pi).animate(
      CurvedAnimation(parent: _clusterController, curve: Curves.linear),
    );

    // short fade-in (first 12% of the animation)
    _fadeAnim = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _clusterController, curve: const Interval(0.0, 0.12, curve: Curves.easeOut)),
    );

    // repeat continuously
    _clusterController.repeat();

  }

  @override
  void dispose() {
    _clusterController.dispose();
    super.dispose();
  }


  void _buildMockChartData() {
    // create some mock series for each timeframe
    _chartData['24H'] = List.generate(24, (i) => 120000 + sin(i / 3) * 150 + i * 10 + Random(i).nextDouble() * 60);
    _chartData['1W'] = List.generate(14, (i) => 120000 + sin(i / 2) * 400 + i * 60 + Random(i).nextDouble() * 200);
    _chartData['1M'] = List.generate(30, (i) => 118000 + sin(i / 4) * 800 + i * 120 + Random(i).nextDouble() * 400);
    _chartData['1Y'] = List.generate(52, (i) => 100000 + sin(i / 5) * 2000 + i * 300 + Random(i).nextDouble() * 1200);
    _chartData['ALL'] = List.generate(90, (i) => 90000 + sin(i / 6) * 3000 + i * 400 + Random(i).nextDouble() * 1500);
  }

  double get _fntWeightedAverage {
    // simple weighted average: here equal weights (mock). Replace with real weighting if available.
    final prices = _assets.map<double>((a) => (a['price'] as num).toDouble()).toList();
    if (prices.isEmpty) return 0;
    return prices.reduce((a, b) => a + b) / prices.length;
  }

  String _formatMoney(double v) {
    if (v >= 100000) return '₹${v.toStringAsFixed(0)}';
    if (v >= 1000) return '₹${v.toStringAsFixed(0)}';
    return '₹${v.toStringAsFixed(2)}';
  }

  void _setTimeframe(String tf) {
    setState(() => _timeframe = tf);
  }

  @override
  Widget build(BuildContext context) {
    final fnt = _fntWeightedAverage;
    final chartValues = _chartData[_timeframe] ?? _chartData['24H']!;
    return Scaffold(
      backgroundColor: kBlack,
      body: SafeArea(
        child: Stack(
          children: [
            // Main scrolling content
            Positioned.fill(
              child: Column(
                children: [
                  // Title bar
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: Text('FINAXIS', style: Theme.of(context).textTheme.titleLarge?.copyWith(color: kGold, fontWeight: FontWeight.w900, fontSize: 20)),
                  ),

                  // Scrollable content
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // network / asset cluster
                          _assetCluster(context, fnt),

                          const SizedBox(height: 18),

                          // FNT chart card with timeframe toggles + buy/sell buttons area
                          _fntChartCard(chartValues),

                          const SizedBox(height: 18),

                          // Know more - videos placeholder
                          Text('Know More about Finaxis', style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Colors.white, fontWeight: FontWeight.w800)),
                          const SizedBox(height: 8),
                          SizedBox(
                            height: 120,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: 5,
                              separatorBuilder: (_, __) => const SizedBox(width: 12),
                              itemBuilder: (ctx, i) => _videoCard(i),
                            ),
                          ),

                          const SizedBox(height: 18),

                          // Ebooks (horizontal cards)
                          Text('Ebooks', style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Colors.white, fontWeight: FontWeight.w800)),
                          const SizedBox(height: 8),
                          SizedBox(
                            height: 150,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: _assets.length,
                              separatorBuilder: (_, __) => const SizedBox(width: 12),
                              itemBuilder: (ctx, i) => _ebookCard(_assets[i]['name'] as String),
                            ),
                          ),

                          const SizedBox(height: 18),

                          // Testimonials
                          Text('What our traders say', style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Colors.white, fontWeight: FontWeight.w800)),
                          const SizedBox(height: 8),
                          SizedBox(
                            height: 120,
                            child: PageView(
                              controller: PageController(viewportFraction: 0.92),
                              children: List.generate(4, (i) => _testimonialCard(i)),
                            ),
                          ),

                          const SizedBox(height: 18),

                          // Trusted stats row
                          _trustedStats(),

                          const SizedBox(height: 18),

                          // Business news horizontal scroller
                          Text('Business News', style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Colors.white, fontWeight: FontWeight.w800)),
                          const SizedBox(height: 8),
                          SizedBox(
                            height: 100,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: 6,
                              separatorBuilder: (_, __) => const SizedBox(width: 12),
                              itemBuilder: (ctx, i) => _newsCard(i),
                            ),
                          ),

                          const SizedBox(height: 120), // spacing at bottom so content not hidden by buy/sell row
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Bottom fixed buy/sell row (above bottom nav)
           // Put this inside a parent Stack (usually your Home page body).
// If your scaffold body is currently a Column, convert the outer container to a Stack
// and keep the existing content as the first child.

Positioned(
  left: 12,
  right: 12,
  bottom: 8 + MediaQuery.of(context).padding.bottom, // sits directly above nav + safe area
  child: Row(
    children: [
      Expanded(
        child: ElevatedButton(
          onPressed: () { /* buy action */ },
          style: ElevatedButton.styleFrom(backgroundColor: Colors.green, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
          child: const Padding(padding: EdgeInsets.symmetric(vertical: 14), child: Text('BUY', style: TextStyle(fontWeight: FontWeight.w800))),
        ),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: ElevatedButton(
          onPressed: () { /* sell action */ },
          style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
          child: const Padding(padding: EdgeInsets.symmetric(vertical: 14), child: Text('SELL', style: TextStyle(fontWeight: FontWeight.w800))),
        ),
      ),
    ],
  ),
),

          ],
        ),
      ),
    );
  }

Widget _assetCluster(BuildContext context, double fnt) {
  return LayoutBuilder(builder: (ctx, constraints) {
    final width = constraints.maxWidth;
    // make the whole cluster slightly smaller for better fit
    final size = min(width, 320.0); // smaller overall cluster
    final center = size / 2;
    final bigRadius = size * 0.10; // center circle radius
    final nodeRadius = 30.0; // radius of each small node (so diameter = 60)
    final ringRadius = size * 0.32; // distance from center to nodes
    final centerYOffset = size * 0.44; // vertical offset for center

    return Center(
      child: SizedBox(
        width: size,
        child: Column(
          children: [
            SizedBox(
              width: size,
              height: size * 0.9,
              child: FadeTransition(
                opacity: _fadeAnim,
                child: AnimatedBuilder(
                  animation: _rotationAnim,
                  builder: (_, __) {
                    final rot = _rotationAnim.value; // already in radians (0 -> 2π)
                    return Stack(
                      alignment: Alignment.center,
                      children: [
                        // background faint ring
                        Positioned.fill(
                          child: CustomPaint(
                            size: Size(size, size * 0.9),
                            painter: _ClusterPainter(
                              itemCount: _assets.length,
                              ringRadius: ringRadius,
                              centerOffset: Offset(size / 2, centerYOffset),
                              nodeRadius: nodeRadius,
                              rotation: rot,
                            ),
                          ),
                        ),

                        // nodes (small circles) placed on the ring and rotated
                        ...List.generate(_assets.length, (i) {
                          final baseAngle = (2 * pi / _assets.length) * i - pi / 2;
                          final angle = baseAngle + rot;
                          final dx = center + ringRadius * cos(angle);
                          final dy = centerYOffset + ringRadius * sin(angle);
                          final a = _assets[i];
                          return Positioned(
                            left: dx - nodeRadius,
                            top: dy - nodeRadius,
                            child: _miniNode(
                              a['name'] as String,
                              (a['price'] as num).toDouble(),
                              onTap: () {
                                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${a['name']} tapped (placeholder)')));
                              },
                              diameter: nodeRadius * 2,
                            ),
                          );
                        }),

                        // center FNT circle (smaller than before)
                        Positioned(
                          left: center - bigRadius,
                          top: centerYOffset - bigRadius,
                          child: Container(
                            width: bigRadius * 2,
                            height: bigRadius * 2,
                            decoration: BoxDecoration(
                              color: kOffBlack,
                              shape: BoxShape.circle,
                              border: Border.all(color: kGold.withOpacity(0.98), width: 2.2),
                              boxShadow: [
                                // soft gold glow
                                BoxShadow(color: kGold.withOpacity(0.16), blurRadius: 18, spreadRadius: 4),
                                BoxShadow(color: Colors.black.withOpacity(0.5), blurRadius: 6, offset: const Offset(0, 4)),
                              ],
                            ),
                            child: Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text('FNT', style: TextStyle(color: kGold, fontWeight: FontWeight.w900, fontSize: 14)),
                                  const SizedBox(height: 6),
                                  Text(_formatMoney(fnt), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
                                  const SizedBox(height: 6),
                                  Text('weighted avg', style: TextStyle(color: Colors.white54, fontSize: 10)),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  });
}

Widget _miniNode(String name, double price, {VoidCallback? onTap, double diameter = 60}) {
  final displayPrice = price >= 1000 ? '₹${price.toStringAsFixed(0)}' : '₹${price.toStringAsFixed(2)}';
  return InkWell(
    onTap: onTap,
    child: Container(
      width: diameter,
      height: diameter,
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: kOffBlack,
        shape: BoxShape.circle,
        border: Border.all(color: kGold.withOpacity(0.95), width: 1.2),
        boxShadow: [
          // golden glow + subtle drop shadow
          BoxShadow(color: kGold.withOpacity(0.14), blurRadius: 12, spreadRadius: 2),
          BoxShadow(color: Colors.black.withOpacity(0.5), blurRadius: 6, offset: const Offset(0, 4)),
        ],
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Name (wrapped to 2 lines if necessary)
            Text(
              name,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            Text(displayPrice, style: const TextStyle(color: Colors.white70, fontSize: 11), textAlign: TextAlign.center),
          ],
        ),
      ),
    ),
  );
}
  Widget _fntChartCard(List<double> values) {
  return Container(
    width: double.infinity,
    decoration: BoxDecoration(
      color: kOffBlack,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: kGold.withOpacity(0.9)),
    ),
    padding: const EdgeInsets.all(12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // header row
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('FNT', style: TextStyle(color: Colors.white70)),
            Row(
              children: ['24H', '1W', '1M', '1Y', 'ALL'].map((tf) {
                final selected = tf == _timeframe;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6.0),
                  child: GestureDetector(
                    onTap: () => _setTimeframe(tf),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 10),
                      decoration: BoxDecoration(
                        color: selected ? kGold : Colors.white10,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        tf,
                        style: TextStyle(
                          color: selected ? Colors.black : Colors.white70,
                          fontWeight: FontWeight.w800,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),

        const SizedBox(height: 12),

        // chart area
        Container(
          height: 200,
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.black12.withOpacity(0.02),
            borderRadius: BorderRadius.circular(10),
          ),
          child: SimpleLineChart(
            values: values,
            lineColor: kGold,
            fillColor: kGold.withOpacity(0.12),
            showGrid: true,        // <-- NO HEIGHT HERE
          ),
        ),

        const SizedBox(height: 12),

        // small metrics
        Row(
          children: [
            Expanded(child: _smallMetric('Market Cap', '₹2800.00B')),
            const SizedBox(width: 10),
            Expanded(child: _smallMetric('Volatility', '1.12%')),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(child: _smallMetric('Avg Volume', '1.2M')),
            const SizedBox(width: 10),
            Expanded(child: _smallMetric('52w High', '₹126997')),
          ],
        ),
      ],
    ),
  );
}


  Widget _smallMetric(String title, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
      decoration: BoxDecoration(color: Colors.white10, borderRadius: BorderRadius.circular(12)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(color: Colors.white70, fontSize: 12)),
        const SizedBox(height: 8),
        Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
      ]),
    );
  }

  Widget _videoCard(int idx) {
    return Container(
      width: 260,
      decoration: BoxDecoration(color: kOffBlack, borderRadius: BorderRadius.circular(12), border: Border.all(color: kGold.withOpacity(0.9))),
      padding: const EdgeInsets.all(12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(height: 60, color: Colors.white12, child: const Center(child: Icon(Icons.play_circle_outline, color: Colors.white70, size: 36))),
        const SizedBox(height: 8),
        Text('Finaxis Overview ${idx + 1}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
        const SizedBox(height: 4),
        Text('Quick intro to the FNT token', style: const TextStyle(color: Colors.white54, fontSize: 12)),
      ]),
    );
  }

  Widget _ebookCard(String title) {
    return Container(
      width: 120,
      decoration: BoxDecoration(color: kOffBlack, borderRadius: BorderRadius.circular(12), border: Border.all(color: kGold.withOpacity(0.95))),
      padding: const EdgeInsets.all(8),
      child: Column(crossAxisAlignment: CrossAxisAlignment.center, children: [
        Expanded(child: Container(width: double.infinity, decoration: BoxDecoration(color: Colors.white12, borderRadius: BorderRadius.circular(8)), child: const Icon(Icons.menu_book, color: Colors.white70))),
        const SizedBox(height: 8),
        Text(title, style: const TextStyle(color: Colors.white, fontSize: 12), textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis),
      ]),
    );
  }

  Widget _testimonialCard(int idx) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 6),
        decoration: BoxDecoration(color: kOffBlack, borderRadius: BorderRadius.circular(12), border: Border.all(color: kGold.withOpacity(0.9))),
        padding: const EdgeInsets.all(12),
        child: Row(children: [
          CircleAvatar(radius: 28, backgroundColor: Colors.white12, child: const Icon(Icons.person, color: Colors.white70)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('John', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
              const SizedBox(height: 6),
              Text('FNT helped me diversify my investments across commodities. Solid returns and easy platform.', style: const TextStyle(color: Colors.white70, fontSize: 12), maxLines: 3, overflow: TextOverflow.ellipsis),
            ]),
          ),
        ]),
      ),
    );
  }

  Widget _trustedStats() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(color: kOffBlack, borderRadius: BorderRadius.circular(12), border: Border.all(color: kGold.withOpacity(0.9))),
      padding: const EdgeInsets.all(12),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        _statItem('₹5,50,00,000+', 'Amount Invested'),
        _statItem('3C+', 'Trusted Investors'),
        _statItem('4.4/5', 'Rating'),
      ]),
    );
  }

  Widget _statItem(String big, String label) {
    return Column(children: [
      Text(big, style: const TextStyle(color: kGold, fontWeight: FontWeight.w900)),
      const SizedBox(height: 6),
      Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
    ]);
  }

  Widget _newsCard(int idx) {
    return Container(
      width: 260,
      decoration: BoxDecoration(color: kOffBlack, borderRadius: BorderRadius.circular(12), border: Border.all(color: kGold.withOpacity(0.9))),
      padding: const EdgeInsets.all(12),
      child: Row(children: [
        Container(width: 64, height: 64, color: Colors.white12, child: const Icon(Icons.business, color: Colors.white70)),
        const SizedBox(width: 12),
        Expanded(child: Text('Business headline ${idx + 1} — quick summary of the news item', style: const TextStyle(color: Colors.white70, fontSize: 13))),
      ]),
    );
  }
}

// custom painter to draw connecting lines between center and nodes
class _ClusterPainter extends CustomPainter {
  final int itemCount;
  final double ringRadius;
  final Offset centerOffset;
  final double nodeRadius;
  final double rotation; // radians

  _ClusterPainter({
    required this.itemCount,
    required this.ringRadius,
    required this.centerOffset,
    required this.nodeRadius,
    this.rotation = 0.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cx = centerOffset.dx;
    final cy = centerOffset.dy;

    // faint connecting lines
    final Paint linePaint = Paint()
      ..color = Colors.white10
      ..strokeWidth = 0.9
      ..style = PaintingStyle.stroke
      ..isAntiAlias = true;

    for (int i = 0; i < itemCount; i++) {
      final angle = (2 * pi / itemCount) * i - pi / 2 + rotation;
      final x = cx + ringRadius * cos(angle);
      final y = cy + ringRadius * sin(angle);
      canvas.drawLine(Offset(cx, cy), Offset(x, y), linePaint);
    }

    // subtle radial gradient ring behind nodes (helps depth)
    final Rect ringRect = Rect.fromCircle(center: centerOffset, radius: ringRadius + nodeRadius * 0.08);
    final Gradient ringGrad = RadialGradient(
      colors: [Colors.white10, Colors.transparent],
      stops: [0.96, 1.0],
    );
    final Paint ringPaint = Paint()..shader = ringGrad.createShader(ringRect);
    canvas.drawCircle(centerOffset, ringRadius + nodeRadius * 0.08, ringPaint);

    // small outer ring stroke
    final ringStroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.6
      ..color = Colors.white12;
    canvas.drawCircle(centerOffset, ringRadius + nodeRadius * 0.08, ringStroke);
  }

  @override
  bool shouldRepaint(covariant _ClusterPainter old) {
    return old.itemCount != itemCount ||
        old.ringRadius != ringRadius ||
        old.centerOffset != centerOffset ||
        old.nodeRadius != nodeRadius ||
        old.rotation != rotation;
  }
}
