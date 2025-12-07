// lib/screens/profile_screen.dart
import 'package:flutter/material.dart';
import '../theme.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  // Mock user info
  String userName = 'Shyam';
  String userEmail = 'shyam@example.com';
  String kycStatus = 'Not submitted'; // 'Pending' / 'Verified'
  bool notifTrades = true;
  bool notifNews = true;
  bool notifOffers = false;
  bool twoFA = false;

  // linked banks mock
  final List<Map<String, String>> _banks = [
    {'id': 'b1', 'name': 'HDFC Bank', 'masked': 'xxxx-1234'},
    {'id': 'b2', 'name': 'State Bank', 'masked': 'xxxx-5678'},
  ];

  // MOCK: simulate KYC upload
  Future<void> _uploadKyc() async {
    setState(() => kycStatus = 'Pending');
    // simulate upload delay
    await Future.delayed(const Duration(seconds: 2));
    // simulate verification result
    setState(() => kycStatus = 'Verified');
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('KYC submitted — Verified (mock)')));
  }

  Future<void> _showAddBankSheet() async {
    final nameController = TextEditingController();
    final accController = TextEditingController();
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return DraggableScrollableSheet(
          initialChildSize: 0.5,
          maxChildSize: 0.9,
          builder: (_, controller) {
            return Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                  color: const Color(0xFF0B0B0B),
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
                  border: Border.all(color: kGold.withOpacity(0.9))),
              child: ListView(controller: controller, children: [
                Text('Add Bank Account', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                const SizedBox(height: 12),
                TextField(
                  controller: nameController,
                  decoration: InputDecoration(
                    labelText: 'Bank name',
                    filled: true,
                    fillColor: Colors.white10,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                    hintText: 'e.g., HDFC Bank',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: accController,
                  decoration: InputDecoration(
                    labelText: 'Account last 4 digits',
                    filled: true,
                    fillColor: Colors.white10,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 18),
                ElevatedButton(
                  onPressed: () {
                    final name = nameController.text.trim();
                    final acc = accController.text.trim();
                    if (name.isEmpty || acc.length < 3) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Enter valid bank name and last digits')));
                      return;
                    }
                    setState(() {
                      _banks.add({
                        'id': DateTime.now().millisecondsSinceEpoch.toString(),
                        'name': name,
                        'masked': 'xxxx-${acc.length >= 4 ? acc.substring(acc.length - 4) : acc}'
                      });
                    });
                    Navigator.of(ctx).pop();
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Bank added (mock)')));
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: kGold),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Text('Add Bank', style: TextStyle(color: Colors.black, fontWeight: FontWeight.w800)),
                  ),
                ),
              ]),
            );
          },
        );
      },
    );
  }

  Future<void> _showChangePinDialog() async {
    final oldController = TextEditingController();
    final newController = TextEditingController();
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: kBlack,
        title: const Text('Change PIN'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(
            controller: oldController,
            obscureText: true,
            decoration: InputDecoration(
              labelText: 'Current PIN',
              filled: true,
              fillColor: Colors.white10,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: newController,
            obscureText: true,
            decoration: InputDecoration(
              labelText: 'New PIN',
              filled: true,
              fillColor: Colors.white10,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            ),
          ),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('PIN changed (mock)')));
            },
            style: ElevatedButton.styleFrom(backgroundColor: kGold),
            child: const Text('Confirm', style: TextStyle(color: Colors.black)),
          ),
        ],
      ),
    );
  }

  // Remove bank
  void _removeBank(String id) {
    setState(() => _banks.removeWhere((b) => b['id'] == id));
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Bank removed (mock)')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBlack,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 12),
          // Animation removed: directly show the column content
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header row
              Row(
                children: [
                  Container(
                    width: 78,
                    height: 78,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: kGoldGradient,
                      boxShadow: [BoxShadow(color: kGold.withOpacity(0.14), blurRadius: 18, offset: const Offset(0, 8))],
                    ),
                    child: Center(
                      child: Text(userName.isNotEmpty ? userName[0].toUpperCase() : 'U', style: const TextStyle(color: Colors.black, fontSize: 28, fontWeight: FontWeight.bold)),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(userName, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900)),
                      const SizedBox(height: 6),
                      Text(userEmail, style: const TextStyle(color: Colors.white70, fontSize: 13)),
                    ]),
                  ),
                  IconButton(
                    onPressed: () {
                      // small action menu
                      showModalBottomSheet(
                        context: context,
                        backgroundColor: Colors.transparent,
                        builder: (ctx) {
                          return Container(
                            decoration: BoxDecoration(color: const Color(0xFF0B0B0B), borderRadius: const BorderRadius.vertical(top: Radius.circular(12)), border: Border.all(color: kGold.withOpacity(0.9))),
                            padding: const EdgeInsets.all(12),
                            child: Column(mainAxisSize: MainAxisSize.min, children: [
                              ListTile(leading: const Icon(Icons.share, color: Colors.white70), title: const Text('Share profile'), onTap: () => Navigator.of(ctx).pop()),
                              ListTile(leading: const Icon(Icons.logout, color: Colors.white70), title: const Text('Sign out'), onTap: () { Navigator.of(ctx).pop(); /* sign out logic */ }),
                            ]),
                          );
                        },
                      );
                    },
                    icon: const Icon(Icons.more_vert, color: Colors.white70),
                  )
                ],
              ),
              const SizedBox(height: 18),

              // KYC Card
              _cardContainer(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('KYC Status', style: TextStyle(color: kGold, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 6),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 350),
                        child: Text(
                          kycStatus,
                          key: ValueKey(kycStatus),
                          style: TextStyle(color: kycStatus == 'Verified' ? Colors.greenAccent : Colors.white70, fontWeight: FontWeight.w700),
                        ),
                      )
                    ]),
                    ElevatedButton(
                      onPressed: kycStatus == 'Verified' ? null : _uploadKyc,
                      style: ElevatedButton.styleFrom(backgroundColor: kGold),
                      child: Text(kycStatus == 'Verified' ? 'Verified' : 'Upload KYC', style: const TextStyle(color: Colors.black)),
                    ),
                  ]),
                  const SizedBox(height: 10),
                  const Text('Complete your KYC to unlock deposits, withdrawals and higher limits.', style: TextStyle(color: Colors.white54, fontSize: 12)),
                ]),
              ),

              const SizedBox(height: 12),

              // Linked Banks header
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text('Linked Bank Accounts', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                TextButton.icon(onPressed: _showAddBankSheet, icon: const Icon(Icons.add, color: kGold), label: const Text('Add', style: TextStyle(color: kGold)))
              ]),
              const SizedBox(height: 8),

              // banks list + remaining sections in scrollable area
              Expanded(
                child: ListView.separated(
                  itemCount: _banks.length + 1,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (ctx, i) {
                    if (i < _banks.length) {
                      final b = _banks[i];
                      return _cardContainer(
                        child: Row(
                          children: [
                            CircleAvatar(child: Text(b['name']!.substring(0, 1)), backgroundColor: Colors.white10),
                            const SizedBox(width: 12),
                            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text(b['name'] ?? '', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
                              const SizedBox(height: 6),
                              Text(b['masked'] ?? '', style: const TextStyle(color: Colors.white54, fontSize: 12)),
                            ])),
                            IconButton(onPressed: () => _removeBank(b['id']!), icon: const Icon(Icons.delete_outline, color: Colors.white54)),
                          ],
                        ),
                      );
                    }

                    // after banks -> Notifications + Security + Sign out
                    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      // Notifications
                      Text('Notifications', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                      const SizedBox(height: 8),
                      _cardContainer(
                        child: Column(children: [
                          SwitchListTile.adaptive(
                            value: notifTrades,
                            onChanged: (v) => setState(() => notifTrades = v),
                            title: const Text('Trade alerts', style: TextStyle(color: Colors.white)),
                            subtitle: const Text('Price changes & executed trades', style: TextStyle(color: Colors.white54, fontSize: 12)),
                            activeColor: kGold,
                          ),
                          const Divider(color: Colors.white10),
                          SwitchListTile.adaptive(
                            value: notifNews,
                            onChanged: (v) => setState(() => notifNews = v),
                            title: const Text('Market news', style: TextStyle(color: Colors.white)),
                            subtitle: const Text('Important market updates', style: TextStyle(color: Colors.white54, fontSize: 12)),
                            activeColor: kGold,
                          ),
                          const Divider(color: Colors.white10),
                          SwitchListTile.adaptive(
                            value: notifOffers,
                            onChanged: (v) => setState(() => notifOffers = v),
                            title: const Text('Offers & promos', style: TextStyle(color: Colors.white)),
                            subtitle: const Text('Product offers and promotions', style: TextStyle(color: Colors.white54, fontSize: 12)),
                            activeColor: kGold,
                          ),
                        ]),
                      ),
                      const SizedBox(height: 12),

                      // Security
                      Text('Security', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                      const SizedBox(height: 8),
                      _cardContainer(
                        child: Column(children: [
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: const Icon(Icons.lock_outline, color: Colors.white70),
                            title: const Text('Change PIN', style: TextStyle(color: Colors.white)),
                            subtitle: const Text('Update your trading PIN', style: TextStyle(color: Colors.white54, fontSize: 12)),
                            trailing: ElevatedButton(onPressed: _showChangePinDialog, style: ElevatedButton.styleFrom(backgroundColor: kGold), child: const Text('Change', style: TextStyle(color: Colors.black))),
                          ),
                          const Divider(color: Colors.white10),
                          SwitchListTile.adaptive(
                            value: twoFA,
                            onChanged: (v) => setState(() => twoFA = v),
                            title: const Text('Two-factor Authentication', style: TextStyle(color: Colors.white)),
                            subtitle: const Text('Use SMS/Authenticator app', style: TextStyle(color: Colors.white54, fontSize: 12)),
                            activeColor: kGold,
                          ),
                        ]),
                      ),

                      const SizedBox(height: 18),
                      Center(
                        child: ElevatedButton(
                          onPressed: () {
                            // sign out mock
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Signed out (mock)')));
                          },
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
                          child: const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                            child: Text('Sign out', style: TextStyle(color: Colors.black, fontWeight: FontWeight.w800)),
                          ),
                        ),
                      ),
                      const SizedBox(height: 28),
                    ]);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // small helper card styling
  Widget _cardContainer({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF0F0F0F),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: kGold.withOpacity(0.9), width: 1.0),
      ),
      child: child,
    );
  }
}
