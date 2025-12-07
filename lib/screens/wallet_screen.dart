// lib/screens/wallet_screen.dart
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/physics.dart';
import '../theme.dart';
import 'package:flutter/gestures.dart';


class WalletScreen extends StatefulWidget {
  const WalletScreen({Key? key}) : super(key: key);

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  // Staggered animation intervals
  late final Animation<double> _titleAnim;
  late final Animation<double> _balanceAnim;
  late final Animation<double> _actionsAnim;
  late final Animation<double> _holdingsAnim;
  late final Animation<Offset> _slideTitle;
  late final Animation<Offset> _slideBalance;
  late final Animation<Offset> _slideActions;
  late final Animation<Offset> _slideHoldings;

  final double _balanceValue = 45200.00;
  final double _tradingCash = 12500.00;
  final double _holdingsValue = 32700.00;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );

    // Ease curves for each segment
    _titleAnim = CurvedAnimation(parent: _controller, curve: const Interval(0.0, 0.18, curve: Curves.easeOut));
    _balanceAnim = CurvedAnimation(parent: _controller, curve: const Interval(0.18, 0.5, curve: Curves.easeOut));
    _actionsAnim = CurvedAnimation(parent: _controller, curve: const Interval(0.45, 0.75, curve: Curves.easeOut));
    _holdingsAnim = CurvedAnimation(parent: _controller, curve: const Interval(0.7, 1.0, curve: Curves.easeOut));

    _slideTitle = Tween<Offset>(begin: const Offset(0, -0.12), end: Offset.zero).animate(_titleAnim);
    _slideBalance = Tween<Offset>(begin: const Offset(0, 0.08), end: Offset.zero).animate(_balanceAnim);
    _slideActions = Tween<Offset>(begin: const Offset(0, 0.12), end: Offset.zero).animate(_actionsAnim);
    _slideHoldings = Tween<Offset>(begin: const Offset(0, 0.14), end: Offset.zero).animate(_holdingsAnim);

    // start the entrance animation
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // goldCard utility - a little nicer shadow & rounded corners
  Widget goldCard({required Widget child, double radius = 16}) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF0F0F0F),
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: kGold.withOpacity(0.95), width: 1.6),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.6), blurRadius: 8, offset: const Offset(0, 6)),
        ],
      ),
      child: child,
    );
  }

  // helper to format currency with commas (simple)
  String _formatCurrency(double v) {
    final s = v.toStringAsFixed(2);
    final parts = s.split('.');
    final intPart = parts[0];
    final buffer = StringBuffer();
    final rev = intPart.split('').reversed.toList();
    for (var i = 0; i < rev.length; i++) {
      buffer.write(rev[i]);
      if ((i + 1) % 3 == 0 && i != rev.length - 1) buffer.write(',');
    }
    final formattedInt = buffer.toString().split('').reversed.join('');
    return '₹$formattedInt.${parts[1]}';
  }

  @override
  Widget build(BuildContext context) {
    const double outerPadding = 18.0;
    const double spacing = 16.0;

    return Scaffold(
      backgroundColor: kBlack,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(outerPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title (slide + fade)
              SlideTransition(
                position: _slideTitle,
                child: FadeTransition(
                  opacity: _titleAnim,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'My Wallet',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 28, fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: spacing),

              // Balance card (animated)
              SlideTransition(
                position: _slideBalance,
                child: FadeTransition(
                  opacity: _balanceAnim,
                  child: goldCard(
                    child: Padding(
                      padding: const EdgeInsets.all(18.0),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        const Text('Total Wallet Balance:', style: TextStyle(color: Colors.white70)),
                        const SizedBox(height: 12),
                        // animated counter
                        TweenAnimationBuilder<double>(
                          tween: Tween<double>(begin: 0, end: _balanceValue),
                          duration: const Duration(milliseconds: 900),
                          curve: Curves.easeOut,
                          builder: (context, value, child) {
                            return Text(
                              _formatCurrency(value),
                              style: const TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w800),
                            );
                          },
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 10),
                              decoration: BoxDecoration(
                                color: Colors.white12,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(children: const [
                                Icon(Icons.show_chart, size: 16, color: kGold),
                                SizedBox(width: 6),
                                Text('+2.8% (1M)', style: TextStyle(color: Colors.white70)),
                              ]),
                            ),
                            const SizedBox(width: 10),
                            const Text(' • ', style: TextStyle(color: Colors.white24)),
                            const SizedBox(width: 6),
                            const Text('Updated just now', style: TextStyle(color: Colors.white30, fontSize: 12)),
                          ],
                        ),
                      ]),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: spacing),

              // Trading cash + actions (slide + fade)
              SlideTransition(
                position: _slideActions,
                child: FadeTransition(
                  opacity: _actionsAnim,
                  child: goldCard(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        const Text('Trading Account Cash:', style: TextStyle(color: Colors.white70)),
                        const SizedBox(height: 8),
                        Text(_formatCurrency(_tradingCash),
                            style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 14),
                        Row(children: [
                          Expanded(
                            flex: 2,
                            child: InkWell(
                              onTap: () {
                                if (!kIsWeb) HapticFeedback.lightImpact();
                                ScaffoldMessenger.of(context)
                                    .showSnackBar(const SnackBar(content: Text('Deposit pressed (placeholder)')));
                              },
                              borderRadius: BorderRadius.circular(12),
                              child: Container(
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                decoration: BoxDecoration(
                                  gradient: kGoldGradient,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Center(
                                  child: Text('Deposit', style: TextStyle(color: Colors.black, fontWeight: FontWeight.w700)),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            flex: 3,
                            child: GestureDetector(
                              onTap: () {
                                if (!kIsWeb) HapticFeedback.lightImpact();
                                ScaffoldMessenger.of(context)
                                    .showSnackBar(const SnackBar(content: Text('Withdraw pressed (placeholder)')));
                              },
                              child: Container(
                                alignment: Alignment.center,
                                padding: const EdgeInsets.symmetric(vertical: 12),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: kGold.withOpacity(0.95)),
                                  color: Colors.transparent,
                                ),
                                child: const Text('Withdraw', style: TextStyle(color: kGold, fontWeight: FontWeight.w600)),
                              ),
                            ),
                          ),
                        ]),
                      ]),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: spacing),

              // Holdings card (slide + fade)
              SlideTransition(
                position: _slideHoldings,
                child: FadeTransition(
                  opacity: _holdingsAnim,
                  child: goldCard(
                    child: Padding(
                      padding: const EdgeInsets.all(14.0),
                      child: Row(children: [
                        // pulsating token
                        const _PulsingToken(),
                        const SizedBox(width: 14),
                        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          const Text('FNT Holdings: 3,270 FNT', style: TextStyle(color: Colors.white70)),
                          const SizedBox(height: 6),
                          Text(_formatCurrency(_holdingsValue),
                              style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                        ]),
                        const Spacer(),
                        // quick mini actions icons
                        Column(mainAxisSize: MainAxisSize.min, children: [
                          IconButton(
                            onPressed: () {},
                            icon: const Icon(Icons.send_outlined, color: Colors.white70),
                            tooltip: 'Send',
                          ),
                          IconButton(
                            onPressed: () {},
                            icon: const Icon(Icons.swap_horiz, color: Colors.white70),
                            tooltip: 'Swap',
                          ),
                        ])
                      ]),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 18),

              // --- Portfolio Health & Insights inserted here ---
            const FinancialConditionWidget(),
            const SizedBox(height: 12),
            const ActivityLedgerWidget(),
            const SizedBox(height: 18),


              // Footer quick metrics (now inside Wallet page)
              Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                      decoration: BoxDecoration(
                        color: Colors.white10,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(children: const [
                        Text('Trust', style: TextStyle(color: Colors.white70, fontSize: 12)),
                        SizedBox(height: 6),
                        Text('4.8', style: TextStyle(color: kGold, fontWeight: FontWeight.w800)),
                      ]),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
                      decoration: BoxDecoration(
                        color: Colors.white10,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(children: const [
                        Text('Users', style: TextStyle(color: Colors.white70, fontSize: 12)),
                        SizedBox(height: 6),
                        Text('12.5k', style: TextStyle(color: kGold, fontWeight: FontWeight.w800)),
                      ]),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}

class _PulsingToken extends StatefulWidget {
  const _PulsingToken({Key? key}) : super(key: key);
  @override
  State<_PulsingToken> createState() => _PulsingTokenState();
}

class _PulsingTokenState extends State<_PulsingToken> with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;
  late final Animation<double> _pulseAnim;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200));
    _pulseAnim = Tween<double>(begin: 0.98, end: 1.08).animate(CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut));
    _pulseController.addStatusListener((status) {
      if (status == AnimationStatus.completed) _pulseController.reverse();
      else if (status == AnimationStatus.dismissed) _pulseController.forward();
    });
    _pulseController.forward();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _pulseAnim,
      child: Container(
        width: 62,
        height: 62,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: kGoldGradient,
          boxShadow: [
            BoxShadow(color: kGold.withOpacity(0.14), blurRadius: 18, spreadRadius: 2, offset: const Offset(0, 6)),
          ],
        ),
        child: const Center(child: Text('FNT', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold))),
      ),
    );
  }
}

// ---------------------- FinancialConditionWidget (hover + wheel zoom + fling + snap) ----------------------
class FinancialConditionWidget extends StatefulWidget {
  const FinancialConditionWidget({Key? key}) : super(key: key);
  @override
  State<FinancialConditionWidget> createState() => _FinancialConditionWidgetState();
}

enum Range { oneMonth, threeMonth, oneYear, all }

class TradeMarker {
  final int index;
  final bool isGood;
  TradeMarker(this.index, this.isGood);
}
class _FinancialConditionWidgetState extends State<FinancialConditionWidget>
    with TickerProviderStateMixin {

  Range _selected = Range.oneMonth;
  late final AnimationController _anim;

  // data (mock)
  late final Map<Range, List<double>> _series;
  late final Map<Range, List<DateTime>> _dates;

  // interaction state
  double _scale = 1.0;
  Offset _pan = Offset.zero; // horizontal pan in pixels
  int? _hoverIndex;
  Offset? _hoverLocal; // local pos within chart
  Size _lastChartSize = Size.zero;

  // controllers for fling + snap
  late final AnimationController _flingController; // unbounded
  AnimationController? _snapController;

  // track gesture start
  double _startScale = 1.0;
  Offset _startPan = Offset.zero;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(vsync: this, duration: const Duration(milliseconds: 420));
    _flingController = AnimationController.unbounded(vsync: this);

    // sample data
    _series = {
      Range.oneMonth: List.generate(30, (i) => 43000 + 700 * sin(i / 3) + i * 40 + Random(i).nextDouble() * 200),
      Range.threeMonth: List.generate(90, (i) => 38000 + 900 * sin(i / 7) + i * 25 + Random(i * 2).nextDouble() * 300),
      Range.oneYear: List.generate(365, (i) => 30000 + 1500 * sin(i / 30) + i * 10 + Random(i * 3).nextDouble() * 600),
      Range.all: List.generate(720, (i) => 25000 + 2000 * sin(i / 45) + i * 8 + Random(i * 5).nextDouble() * 800),
    };

    _dates = {};
    _series.forEach((range, list) {
      final n = list.length;
      final now = DateTime.now();
      _dates[range] = List.generate(n, (i) => DateTime(now.year, now.month, now.day).subtract(Duration(days: n - 1 - i)));
    });

    // ensure pan reset for new ranges
    _pan = Offset.zero;
  }

  @override
  void dispose() {
    _anim.dispose();
    _flingController.dispose();
    _snapController?.dispose();
    super.dispose();
  }

  void changeRange(Range r) {
    if (_selected == r) return;
    setState(() {
      _selected = r;
      _scale = 1.0;
      _pan = Offset.zero;
      _hoverIndex = null;
      _hoverLocal = null;
    });
    _anim.forward(from: 0);
  }

  String _formatCurrency(double v) {
    final s = v.toStringAsFixed(2);
    final parts = s.split('.');
    final intPart = parts[0];
    final buffer = StringBuffer();
    final rev = intPart.split('').reversed.toList();
    for (var i = 0; i < rev.length; i++) {
      buffer.write(rev[i]);
      if ((i + 1) % 3 == 0 && i != rev.length - 1) buffer.write(',');
    }
    final formattedInt = buffer.toString().split('').reversed.join('');
    return '₹$formattedInt.${parts[1]}';
  }

  List<TradeMarker> _computeMarkers(Range r) {
    final data = _series[r]!;
    if (data.length < 2) return [];
    final List<Map<String, dynamic>> daily = [];
    for (var i = 1; i < data.length; i++) {
      final pct = (data[i] - data[i - 1]) / data[i - 1] * 100;
      daily.add({'idx': i, 'pct': pct});
    }
    daily.sort((a, b) => (b['pct'] as double).compareTo(a['pct'] as double));
    final topGains = daily.take(3).map((d) => TradeMarker(d['idx'] as int, true)).toList();
    final topLosses = daily.reversed.take(3).map((d) => TradeMarker(d['idx'] as int, false)).toList();
    final markers = <TradeMarker>[];
    markers.addAll(topGains);
    markers.addAll(topLosses);
    final seen = <int>{};
    final unique = <TradeMarker>[];
    for (var m in markers) {
      if (!seen.contains(m.index)) {
        seen.add(m.index);
        unique.add(m);
      }
    }
    return unique;
  }

  Map<String, dynamic> _analyze(Range r) {
    final data = _series[r]!;
    if (data.isEmpty) return {};
    final start = data.first;
    final end = data.last;
    final totalReturnPct = ((end - start) / start) * 100;
    double bestGain = double.negativeInfinity;
    int bestIdx = -1;
    double worstLoss = double.infinity;
    int worstIdx = -1;
    List<double> daily = [];
    for (var i = 1; i < data.length; i++) {
      final ret = (data[i] - data[i - 1]) / data[i - 1] * 100;
      daily.add(ret);
      if (ret > bestGain) {
        bestGain = ret;
        bestIdx = i;
      }
      if (ret < worstLoss) {
        worstLoss = ret;
        worstIdx = i;
      }
    }
    final mean = daily.isEmpty ? 0.0 : daily.reduce((a, b) => a + b) / daily.length;
    final variance = daily.isEmpty ? 0.0 : daily.map((d) => pow(d - mean, 2)).reduce((a, b) => a + b) / daily.length;
    final vol = sqrt(variance);
    final riskScore = (vol / 2).clamp(0, 10);

    return {
      'start': start,
      'end': end,
      'returnPct': totalReturnPct,
      'bestGain': bestGain,
      'bestIdx': bestIdx,
      'worstLoss': worstLoss,
      'worstIdx': worstIdx,
      'volatility': vol,
      'riskScore': double.parse(riskScore.toStringAsFixed(1)),
    };
  }

  String _buildDescription(Map<String, dynamic> a, Range r) {
    if (a.isEmpty) return '';
    final ret = a['returnPct'] as double;
    final bestG = a['bestGain'] as double;
    final worstL = a['worstLoss'] as double;
    final vol = a['volatility'] as double;
    final score = a['riskScore'] as double;
    final rangeLabel = _labelForRange(r);

    final performance = ret >= 5 ? 'strong' : (ret > 0 ? 'moderate' : 'weak');
    final lead = 'Over the $rangeLabel period your portfolio shows a $performance performance (${ret.toStringAsFixed(2)}% total).';
    final bestSentence = bestG.isFinite ? 'Largest single positive movement was ${bestG.toStringAsFixed(2)}% (around day ${a['bestIdx']}).' : '';
    final worstSentence = worstL.isFinite ? 'Largest negative movement was ${worstL.toStringAsFixed(2)}% (around day ${a['worstIdx']}).' : '';

    String riskSentence;
    if (score <= 2.5) {
      riskSentence = 'Volatility is low; allocation appears stable for this period.';
    } else if (score <= 5.0) {
      riskSentence = 'Volatility is moderate; consider minor rebalancing or hedging.';
    } else {
      riskSentence = 'Volatility is elevated; review large drawdowns and trim high-risk positions if needed.';
    }

    final actions = [
      if (ret < 0) 'Consider shifting a small portion to safer assets or hedges.',
      if (ret >= 0 && ret < 5) 'Monitor holdings and consider averaging into high-conviction positions.',
      if (ret >= 5) 'Performance is good; evaluate lock-in points for profits and rebalance to target allocation.'
    ];

    return '$lead $bestSentence $worstSentence $riskSentence ${actions.join(' ')}';
  }

  static String _labelForRange(Range r) {
    switch (r) {
      case Range.oneMonth:
        return '1 month';
      case Range.threeMonth:
        return '3 months';
      case Range.oneYear:
        return '1 year';
      case Range.all:
        return 'all time';
    }
  }

  // date format
  String _formatDate(DateTime d, Range range) {
    final months = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
    if (range == Range.oneMonth || range == Range.threeMonth) {
      return '${d.day} ${months[d.month - 1]}';
    } else {
      return '${d.day}/${d.month}/${d.year % 100}';
    }
  }

  // convert local position to index (taking scale & pan into account)
  int _localPosToIndex(Offset localPosition, Size size, int dataLength) {
    const double paddingLeft = _SimpleLineChartPainter.paddingLeft;
    const double paddingRight = _SimpleLineChartPainter.paddingRight;
    final baseStepX = max(1.0, (size.width - paddingLeft - paddingRight) / max(1, dataLength - 1));
    final effectiveStep = baseStepX * _scale;
    final adjustedX = localPosition.dx - paddingLeft - _pan.dx;
    double rawIndex = adjustedX / effectiveStep;
    int idx = rawIndex.round();
    if (idx < 0) idx = 0;
    if (idx >= dataLength) idx = dataLength - 1;
    return idx;
  }

  // -> Pan bounds given viewport and data length
  Offset _clampPan(Offset pan, Size size, int dataLength, double scale) {
    const double paddingLeft = _SimpleLineChartPainter.paddingLeft;
    const double paddingRight = _SimpleLineChartPainter.paddingRight;
    final baseStepX = max(1.0, (size.width - paddingLeft - paddingRight) / max(1, dataLength - 1));
    final totalDataWidth = baseStepX * (dataLength - 1) * scale;
    final viewport = size.width - paddingLeft - paddingRight;
    final minPan = min(8.0, viewport - totalDataWidth - 8.0); // negative or small
    final maxPan = 8.0;
    double x = pan.dx.clamp(minPan, maxPan);
    return Offset(x, 0);
  }

  // pointer hover (web)
  void _onHover(Offset local, Size size, List<double> data) {
    final idx = _localPosToIndex(local, size, data.length);
    setState(() {
      _hoverLocal = local;
      _hoverIndex = idx;
    });
  }

  void _onExitHover() {
    setState(() {
      _hoverLocal = null;
      _hoverIndex = null;
    });
  }

  // gesture start
  void _onScaleStart(ScaleStartDetails details) {
    _startScale = _scale;
    _startPan = _pan;
    // cancel fling & snap if running
    _flingController.stop();
    _snapController?.stop();
  }

  // gesture update (pinch or pan)
  void _onScaleUpdate(ScaleUpdateDetails details, Size size, int dataLength) {
    // update scale centered at focal point
    final focalLocal = details.localFocalPoint;
    final baseStepX = max(1.0, (size.width - _SimpleLineChartPainter.paddingLeft - _SimpleLineChartPainter.paddingRight) / max(1, dataLength - 1));

    // compute index under focal before scaling
    final oldIndex = _localPosToIndex(focalLocal, size, dataLength);

    final newScale = (_startScale * details.scale).clamp(1.0, 5.0);
    // compute new pan so the oldIndex stays under the focal point
    final newPanX = focalLocal.dx - _SimpleLineChartPainter.paddingLeft - (oldIndex * baseStepX * newScale);
    final clampedPan = _clampPan(Offset(newPanX, 0), size, dataLength, newScale);

    setState(() {
      _scale = newScale;
      _pan = clampedPan;
    });
  }

  // ------------------ REPLACE THESE METHODS ------------------

  // on scale end -> maybe fling or simple snap
  void _onScaleEnd(ScaleEndDetails details, Size size, int dataLength) {
    final vx = details.velocity.pixelsPerSecond.dx;
    // if there is significant velocity, start a fling using a FrictionSimulation
    if (vx.abs() > 50) {
      // stop any previous fling
      _flingController.stop();

      // Simulation expects (double drag, double position, double velocity)
      final sim = FrictionSimulation(0.135, _pan.dx, vx);

      // start the fling animation from current pan position
      _flingController.animateWith(sim);

      // attach a listener to update pan using the simulation output (controller's value)
      void flingListener() {
        final newPan = _clampPan(Offset(_flingController.value, 0), size, dataLength, _scale);
        setState(() {
          _pan = newPan;
        });
      }

      _flingController.addListener(flingListener);

      // when it stops, remove listener and snap to nearest index
      void flingStatus(AnimationStatus s) {
        if (s == AnimationStatus.completed || s == AnimationStatus.dismissed) {
          _flingController.removeListener(flingListener);
          _flingController.removeStatusListener(flingStatus);
          _snapToNearest(size, dataLength);
        }
      }

      _flingController.addStatusListener(flingStatus);
    } else {
      // no fling, just snap to nearest immediately
      _snapToNearest(size, dataLength);
    }
  }

  // animate pan to center nearest data point
 // animate pan to center nearest data point (replacement)
void _snapToNearest(Size size, int dataLength) {
  final centerX = size.width / 2;
  const double padLeft = _SimpleLineChartPainter.paddingLeft;
  final baseStepX = max(1.0, (size.width - padLeft - _SimpleLineChartPainter.paddingRight) / max(1, dataLength - 1));
  final raw = (centerX - padLeft - _pan.dx) / (baseStepX * _scale);
  int idx = raw.round().clamp(0, dataLength - 1);

  final targetPanX = centerX - padLeft - idx * baseStepX * _scale;
  final from = _pan.dx;
  final to = _clampPan(Offset(targetPanX, 0), size, dataLength, _scale).dx;

  _snapController?.dispose();
  _snapController = AnimationController(vsync: this, duration: const Duration(milliseconds: 350));

  // Use controller.value (0..1) + an eased curve to compute current pan
  _snapController!.addListener(() {
    final t = Curves.easeOut.transform(_snapController!.value);
    final current = from + (to - from) * t;
    setState(() {
      _pan = Offset(current, 0);
    });
  });

  _snapController!.forward().whenComplete(() {
    _snapController?.dispose();
    _snapController = null;
  });
}


  // pointer signal (mouse wheel) -> zoom around cursor
  void _onPointerSignal(PointerSignalEvent event, BuildContext ctx, int dataLength) {
    if (event is PointerScrollEvent) {
      final box = ctx.findRenderObject() as RenderBox?;
      if (box == null) return;
      final local = box.globalToLocal(event.position);
      final size = _lastChartSize;
      if (size == Size.zero) return;
      // wheel delta to scale factor
      const sensitivity = 0.0018; // tune this for faster/slower zoom
      final delta = -event.scrollDelta.dy; // positive means zoom in
      final factor = (1 + delta * sensitivity);
      final newScale = (_scale * factor).clamp(1.0, 6.0);

      // compute index under pointer before change
      final baseStepX = max(1.0, (size.width - _SimpleLineChartPainter.paddingLeft - _SimpleLineChartPainter.paddingRight) / max(1, dataLength - 1));
      final idx = _localPosToIndex(local, size, dataLength);

      // new pan to keep idx under cursor
      final newPanX = local.dx - _SimpleLineChartPainter.paddingLeft - idx * baseStepX * newScale;
      final clampedPan = _clampPan(Offset(newPanX, 0), size, dataLength, newScale);

      setState(() {
        _scale = newScale;
        _pan = clampedPan;
        _hoverLocal = local;
        _hoverIndex = idx;
      });

      // after wheel ends, snap a little (delayed)
      Future.delayed(const Duration(milliseconds: 350), () {
        _snapToNearest(size, dataLength);
      });
    }
  }

  // ------------------ END REPLACEMENTS ------------------

  // chart tap -> open bottom sheet
  void _handleChartTap(Offset localPosition, Size size, List<double> data, List<DateTime> dates) {
    final idx = _localPosToIndex(localPosition, size, data.length);
    final value = data[idx];
    final date = dates[idx];

    double dailyReturn = 0.0;
    if (idx > 0) dailyReturn = (data[idx] - data[idx - 1]) / data[idx - 1] * 100;

    final suggestion = dailyReturn >= 0
        ? 'This day had a positive move. Consider holding if aligned with your strategy.'
        : 'This day had a negative move. Review the asset — consider averaging only if conviction is high.';

    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF0B0B0B),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 18.0, horizontal: 20),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text(_formatDate(date, _selected), style: const TextStyle(color: Colors.white70)),
              Text(_formatCurrency(value), style: const TextStyle(color: kGold, fontWeight: FontWeight.w800)),
            ]),
            const SizedBox(height: 8),
            Text('Daily change: ${dailyReturn.isFinite ? dailyReturn.toStringAsFixed(2) : '--'}%', style: const TextStyle(color: Colors.white70)),
            const SizedBox(height: 12),
            Text('Quick Advice', style: TextStyle(color: kGold, fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            Text(suggestion, style: const TextStyle(color: Colors.white70)),
            const SizedBox(height: 18),
            Row(children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Drill-down: Open trade details (placeholder)')));
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: kGold),
                  child: const Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Text('Open Details', style: TextStyle(color: Colors.black))),
                ),
              ),
            ]),
            const SizedBox(height: 12),
          ]),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final analysis = _analyze(_selected);
    final description = _buildDescription(analysis, _selected);
    final data = _series[_selected]!;
    final dates = _dates[_selected]!;
    final markers = _computeMarkers(_selected);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Portfolio Health & Insights', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontSize: 16, fontWeight: FontWeight.w700)),
            Row(children: [
              _rangeButton('1M', Range.oneMonth),
              const SizedBox(width: 8),
              _rangeButton('3M', Range.threeMonth),
              const SizedBox(width: 8),
              _rangeButton('1Y', Range.oneYear),
              const SizedBox(width: 8),
              _rangeButton('ALL', Range.all),
            ])
          ],
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFF0F0F0F),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: kGold.withOpacity(0.9), width: 1.2),
          ),
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              SizedBox(
                height: 260,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 420),
                  child: LayoutBuilder(builder: (context, constraints) {
                    final chartSize = Size(constraints.maxWidth, 220);
                    _lastChartSize = chartSize;
                    return Listener(
                      onPointerSignal: (ev) => _onPointerSignal(ev, context, data.length),
                      child: GestureDetector(
                        key: ValueKey(_selected),
                        behavior: HitTestBehavior.opaque,
                        onScaleStart: _onScaleStart,
                        onScaleUpdate: (details) => _onScaleUpdate(details, chartSize, data.length),
                        onScaleEnd: (details) => _onScaleEnd(details, chartSize, data.length),
                        onTapDown: (details) {
                          final local = details.localPosition;
                          _handleChartTap(local, chartSize, data, dates);
                        },
                        child: MouseRegion(
                          onHover: (ev) {
                            final box = context.findRenderObject() as RenderBox?;
                            if (box != null) {
                              final local = box.globalToLocal(ev.position);
                              _onHover(local, chartSize, data);
                            } else {
                              _onHover(ev.localPosition, chartSize, data);
                            }
                          },
                          onExit: (_) => _onExitHover(),
                          child: Stack(children: [
                            CustomPaint(
                              painter: _SimpleLineChartPainter(
                                data: data,
                                lineColor: kGold,
                                markers: markers,
                                dates: dates,
                                range: _selected,
                                scale: _scale,
                                pan: _pan,
                                hoverIndex: _hoverIndex,
                              ),
                              size: chartSize,
                            ),
                            if (_hoverIndex != null && _hoverLocal != null)
                              Builder(builder: (ctx) {
                                final idx = _hoverIndex!;
                                final value = data[idx];
                                final date = dates[idx];
                                final local = _hoverLocal!;
                                double left = (local.dx + 12).clamp(10.0, constraints.maxWidth - 150);
                                double top = (local.dy - 60).clamp(6.0, 200.0);
                                double dailyReturn = 0.0;
                                if (idx > 0) dailyReturn = (data[idx] - data[idx - 1]) / data[idx - 1] * 100;
                                return Positioned(
                                  left: left,
                                  top: top,
                                  child: Material(
                                    color: Colors.transparent,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10),
                                      decoration: BoxDecoration(color: const Color(0xFF121212).withOpacity(0.95), borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.white12)),
                                      width: 140,
                                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                        Text(_formatDate(date, _selected), style: const TextStyle(color: Colors.white70, fontSize: 12)),
                                        const SizedBox(height: 6),
                                        Text(_formatCurrency(value), style: TextStyle(color: kGold, fontWeight: FontWeight.w800)),
                                        const SizedBox(height: 6),
                                        Text('Daily: ${dailyReturn.toStringAsFixed(2)}%', style: const TextStyle(color: Colors.white70, fontSize: 12)),
                                      ]),
                                    ),
                                  ),
                                );
                              }),
                          ]),
                        ),
                      ),
                    );
                  }),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Total Return', style: TextStyle(color: Colors.white70, fontSize: 12)),
                    const SizedBox(height: 6),
                    Text(
                      '${analysis['returnPct'] != null ? (analysis['returnPct'] as double).toStringAsFixed(2) : '--'}%',
                      style: TextStyle(
                        color: (analysis['returnPct'] ?? 0) >= 0 ? kGold : Colors.redAccent,
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                      ),
                    ),
                  ]),
                  Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                    Text('Volatility', style: TextStyle(color: Colors.white70, fontSize: 12)),
                    const SizedBox(height: 6),
                    Text('${analysis['volatility'] != null ? (analysis['volatility'] as double).toStringAsFixed(2) : '--'}',
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                  ])
                ],
              ),
              const SizedBox(height: 10),
              Align(alignment: Alignment.centerLeft, child: Text('Insight', style: TextStyle(color: kGold, fontWeight: FontWeight.w700, fontSize: 13))),
              const SizedBox(height: 6),
              Text(description, style: const TextStyle(color: Colors.white70, fontSize: 13)),
            ],
          ),
        ),
        const SizedBox(height: 12),
      ],
    );
  }

  Widget _rangeButton(String label, Range r) {
    final bool active = _selected == r;
    return GestureDetector(
      onTap: () => changeRange(r),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 10),
        decoration: BoxDecoration(
          color: active ? kGold : Colors.white10,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(label, style: TextStyle(color: active ? Colors.black : Colors.white70, fontWeight: FontWeight.w700)),
      ),
    );
  }
}

// ---------------------- Painter (draws guideline if hoverIndex set) ----------------------
class _SimpleLineChartPainter extends CustomPainter {
  final List<double> data;
  final Color lineColor;
  final List<TradeMarker> markers;
  final List<DateTime> dates;
  final Range range;
  final double scale;
  final Offset pan;
  final int? hoverIndex;

  const _SimpleLineChartPainter({
    required this.data,
    required this.lineColor,
    required this.markers,
    required this.dates,
    required this.range,
    this.scale = 1.0,
    this.pan = Offset.zero,
    this.hoverIndex,
  });

  static const double paddingLeft = 8;
  static const double paddingRight = 8;
  static const double paddingTop = 12;
  static const double paddingBottom = 28;

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty) return;

    final paintLine = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true
      ..color = lineColor;

    final paintArea = Paint()
      ..style = PaintingStyle.fill
      ..shader = LinearGradient(colors: [lineColor.withOpacity(0.18), Colors.transparent], begin: Alignment.topCenter, end: Alignment.bottomCenter)
          .createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    final gridPaint = Paint()..color = Colors.white12..strokeWidth = 1;

    final minY = data.reduce(min);
    final maxY = data.reduce(max);
    final yRange = (maxY - minY) == 0 ? 1 : (maxY - minY);

    final baseStepX = max(1.0, (size.width - paddingLeft - paddingRight) / max(1, data.length - 1));
    final stepX = baseStepX * scale;
    final originX = paddingLeft + pan.dx;

    Path linePath = Path();
    Path areaPath = Path();

    for (int i = 0; i < data.length; i++) {
      final x = originX + i * stepX;
      final y = paddingTop + (size.height - paddingTop - paddingBottom) * (1 - (data[i] - minY) / yRange);
      if (i == 0) {
        linePath.moveTo(x, y);
        areaPath.moveTo(x, size.height - paddingBottom);
        areaPath.lineTo(x, y);
      } else {
        linePath.lineTo(x, y);
        areaPath.lineTo(x, y);
      }
    }
    final lastX = originX + (data.length - 1) * stepX;
    areaPath.lineTo(lastX, size.height - paddingBottom);
    areaPath.close();

    for (int i = 0; i <= 4; i++) {
      final gy = paddingTop + (size.height - paddingTop - paddingBottom) * (i / 4);
      canvas.drawLine(Offset(paddingLeft, gy), Offset(size.width - paddingRight, gy), gridPaint);
    }

    canvas.drawPath(areaPath, paintArea);
    canvas.drawPath(linePath, paintLine);

    final markerPaint = Paint()..style = PaintingStyle.fill;
    for (var m in markers) {
      if (m.index < 0 || m.index >= data.length) continue;
      final mx = originX + m.index * stepX;
      final my = paddingTop + (size.height - paddingTop - paddingBottom) * (1 - (data[m.index] - minY) / yRange);
      if (mx < -20 || mx > size.width + 20) continue;
      markerPaint.color = m.isGood ? Colors.greenAccent : Colors.redAccent;
      canvas.drawCircle(Offset(mx, my), 6, markerPaint);
      canvas.drawCircle(Offset(mx, my), 3, Paint()..color = Colors.black);
    }

    // x-axis labels
    final TextStyle labelStyle = const TextStyle(color: Colors.white54, fontSize: 10);
    final int ticks = 5;
    for (int t = 0; t < ticks; t++) {
      final double pct = t / (ticks - 1);
      final firstVisibleRaw = ((-(pan.dx) - paddingLeft) / (baseStepX * scale)).ceil();
      final lastVisibleRaw = (((size.width - paddingRight) - paddingLeft - pan.dx) / (baseStepX * scale)).floor();
      final firstVisible = firstVisibleRaw.clamp(0, data.length - 1);
      final lastVisible = lastVisibleRaw.clamp(0, data.length - 1);
      final idx = (firstVisible + pct * (lastVisible - firstVisible)).round().clamp(0, data.length - 1);
      final date = dates[idx];
      final label = _formatDateLabel(date, range);
      final tp = TextPainter(text: TextSpan(text: label, style: labelStyle), textDirection: TextDirection.ltr);
      tp.layout();
      final lx = originX + idx * stepX - tp.width / 2;
      final ly = size.height - paddingBottom + 6;
      final drawX = lx.clamp(paddingLeft - tp.width / 2, size.width - tp.width - paddingRight);
      tp.paint(canvas, Offset(drawX, ly));
    }

    // vertical guideline at hoverIndex
    if (hoverIndex != null && hoverIndex! >= 0 && hoverIndex! < data.length) {
      final gx = originX + hoverIndex! * stepX;
      final guidePaint = Paint()..color = Colors.white12..strokeWidth = 1;
      canvas.drawLine(Offset(gx, paddingTop - 6), Offset(gx, size.height - paddingBottom + 6), guidePaint);
      // marker dot highlight
      final gy = paddingTop + (size.height - paddingTop - paddingBottom) * (1 - (data[hoverIndex!] - minY) / yRange);
      canvas.drawCircle(Offset(gx, gy), 4.5, Paint()..color = kGold);
      canvas.drawCircle(Offset(gx, gy), 2.2, Paint()..color = Colors.black);
    }
  }

  String _formatDateLabel(DateTime d, Range range) {
    final months = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
    if (range == Range.oneMonth || range == Range.threeMonth) {
      return '${d.day} ${months[d.month - 1]}';
    } else {
      return '${d.day}/${d.month}/${d.year % 100}';
    }
  }

  @override
  bool shouldRepaint(covariant _SimpleLineChartPainter oldDelegate) {
    return oldDelegate.data != data ||
        oldDelegate.lineColor != lineColor ||
        oldDelegate.markers != markers ||
        oldDelegate.scale != scale ||
        oldDelegate.pan != pan ||
        oldDelegate.hoverIndex != hoverIndex;
  }
}

// ---------------- Activity Ledger / Trading History ----------------
enum TransactionType { buy, sell, deposit, withdraw }

class TransactionRecord {
  final DateTime date;
  final TransactionType type;
  final String symbol; // e.g. FNT or "CASH"
  final double amount;
  final String note; // optional

  TransactionRecord({
    required this.date,
    required this.type,
    required this.symbol,
    required this.amount,
    this.note = '',
  });
}

class ActivityLedgerWidget extends StatefulWidget {
  const ActivityLedgerWidget({Key? key}) : super(key: key);

  @override
  State<ActivityLedgerWidget> createState() => _ActivityLedgerWidgetState();
}

class _ActivityLedgerWidgetState extends State<ActivityLedgerWidget> {
  // mock data (replace with your real feed)
  final List<TransactionRecord> _allTransactions = [
    TransactionRecord(date: DateTime.now().subtract(const Duration(days: 1)), type: TransactionType.buy, symbol: 'FNT', amount: 1200),
    TransactionRecord(date: DateTime.now().subtract(const Duration(days: 3)), type: TransactionType.sell, symbol: 'FNT', amount: 500),
    TransactionRecord(date: DateTime.now().subtract(const Duration(days: 7)), type: TransactionType.deposit, symbol: 'CASH', amount: 5000),
    TransactionRecord(date: DateTime.now().subtract(const Duration(days: 10)), type: TransactionType.buy, symbol: 'FNT', amount: 1200),
    TransactionRecord(date: DateTime.now().subtract(const Duration(days: 12)), type: TransactionType.sell, symbol: 'FNT', amount: 500),
    TransactionRecord(date: DateTime.now().subtract(const Duration(days: 20)), type: TransactionType.deposit, symbol: 'CASH', amount: 5000),
    // second page
    TransactionRecord(date: DateTime.now().subtract(const Duration(days: 27)), type: TransactionType.withdraw, symbol: 'CASH', amount: 2000),
    TransactionRecord(date: DateTime.now().subtract(const Duration(days: 29)), type: TransactionType.buy, symbol: 'FNT', amount: 800),
    TransactionRecord(date: DateTime.now().subtract(const Duration(days: 33)), type: TransactionType.sell, symbol: 'FNT', amount: 450),
    TransactionRecord(date: DateTime.now().subtract(const Duration(days: 37)), type: TransactionType.deposit, symbol: 'CASH', amount: 2500),
    TransactionRecord(date: DateTime.now().subtract(const Duration(days: 42)), type: TransactionType.buy, symbol: 'FNT', amount: 1400),
    TransactionRecord(date: DateTime.now().subtract(const Duration(days: 47)), type: TransactionType.sell, symbol: 'FNT', amount: 600),
    // add more if you want...
  ];

  int _visibleCount = 6;

  String _formatDate(DateTime d) {
    final months = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
    return '${d.day.toString().padLeft(2, '0')} ${months[d.month - 1]}, ${d.year}';
  }

  String _formatCurrency(double v) {
    final s = v.toStringAsFixed(2);
    final parts = s.split('.');
    final intPart = parts[0];
    final buffer = StringBuffer();
    final rev = intPart.split('').reversed.toList();
    for (var i = 0; i < rev.length; i++) {
      buffer.write(rev[i]);
      if ((i + 1) % 3 == 0 && i != rev.length - 1) buffer.write(',');
    }
    final formattedInt = buffer.toString().split('').reversed.join('');
    return '₹$formattedInt.${parts[1]}';
  }

  Color _typeColor(TransactionType t) {
    switch (t) {
      case TransactionType.buy:
        return Colors.greenAccent;
      case TransactionType.sell:
        return Colors.redAccent;
      case TransactionType.deposit:
        return kGold;
      case TransactionType.withdraw:
        return Colors.orangeAccent;
    }
  }

  String _typeLabel(TransactionType t) {
    switch (t) {
      case TransactionType.buy:
        return 'BUY';
      case TransactionType.sell:
        return 'SELL';
      case TransactionType.deposit:
        return 'DEPOSIT';
      case TransactionType.withdraw:
        return 'WITHDRAW';
    }
  }

  IconData _typeIcon(TransactionType t) {
    switch (t) {
      case TransactionType.buy:
        return Icons.arrow_upward;
      case TransactionType.sell:
        return Icons.arrow_downward;
      case TransactionType.deposit:
        return Icons.download_rounded;
      case TransactionType.withdraw:
        return Icons.upload_rounded;
    }
  }

  void _showMore() {
    setState(() {
      _visibleCount = (_visibleCount + 6).clamp(0, _allTransactions.length);
    });
  }

  @override
  Widget build(BuildContext context) {
    final visible = _allTransactions.take(_visibleCount).toList();
    final canShowMore = _visibleCount < _allTransactions.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Account Activity', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontSize: 16, fontWeight: FontWeight.w700)),
            Text('Recent transactions', style: TextStyle(color: Colors.white54, fontSize: 12)),
          ],
        ),
        const SizedBox(height: 10),

        // list card
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFF0F0F0F),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: kGold.withOpacity(0.9), width: 1.2),
          ),
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
          child: Column(
            children: [
              // constrained list so the page scroll remains the same
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: visible.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (ctx, i) {
                  final tx = visible[i];
                  return InkWell(
                    onTap: () {
                      // optional: show transaction details
                      showModalBottomSheet(
                        context: context,
                        backgroundColor: const Color(0xFF0B0B0B),
                        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
                        builder: (c) {
                          return Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                                Text(_formatDate(tx.date), style: const TextStyle(color: Colors.white70)),
                                Text(_formatCurrency(tx.amount), style: const TextStyle(color: kGold, fontWeight: FontWeight.w800)),
                              ]),
                              const SizedBox(height: 10),
                              Row(children: [
                                Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: BoxDecoration(color: _typeColor(tx.type).withOpacity(0.18), borderRadius: BorderRadius.circular(8)),
                                  child: Icon(_typeIcon(tx.type), color: _typeColor(tx.type)),
                                ),
                                const SizedBox(width: 12),
                                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                  Text(_typeLabel(tx.type), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
                                  const SizedBox(height: 4),
                                  Text(tx.symbol, style: const TextStyle(color: Colors.white70)),
                                ]),
                              ]),
                              if (tx.note.isNotEmpty) ...[
                                const SizedBox(height: 12),
                                Text('Note', style: TextStyle(color: kGold, fontWeight: FontWeight.w700)),
                                const SizedBox(height: 6),
                                Text(tx.note, style: const TextStyle(color: Colors.white70)),
                              ],
                              const SizedBox(height: 16),
                            ]),
                          );
                        },
                      );
                    },
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
                      decoration: BoxDecoration(
                        color: Colors.white10,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: [
                          // left: date
                          SizedBox(
                            width: 110,
                            child: Text(
                              _formatDate(tx.date),
                              style: const TextStyle(color: Colors.white60, fontSize: 12),
                            ),
                          ),

                          // center: type + symbol
                          Expanded(
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: _typeColor(tx.type).withOpacity(0.12),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Icon(_typeIcon(tx.type), size: 18, color: _typeColor(tx.type)),
                                ),
                                const SizedBox(width: 12),
                                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                  Text(
                                    _typeLabel(tx.type),
                                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(tx.symbol, style: const TextStyle(color: Colors.white54, fontSize: 12)),
                                ]),
                              ],
                            ),
                          ),

                          // right: amount
                          Text(
                            _formatCurrency(tx.amount),
                            style: TextStyle(color: _typeColor(tx.type), fontWeight: FontWeight.w900),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),

              const SizedBox(height: 12),

              // show more arrow
              if (canShowMore)
                Center(
                  child: InkWell(
                    onTap: _showMore,
                    borderRadius: BorderRadius.circular(40),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                      decoration: BoxDecoration(
                        color: Colors.white10,
                        borderRadius: BorderRadius.circular(40),
                      ),
                      child: Row(mainAxisSize: MainAxisSize.min, children: const [
                        Text('Show more', style: TextStyle(color: Colors.white70)),
                        SizedBox(width: 8),
                        Icon(Icons.keyboard_arrow_down, color: Colors.white70),
                      ]),
                    ),
                  ),
                )
              else
                Center(
                  child: Text('End of activity', style: TextStyle(color: Colors.white30, fontSize: 12)),
                ),

              const SizedBox(height: 8),
            ],
          ),
        ),
      ],
    );
  }
}


