import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';

// Import halaman tujuan
import 'profil_page.dart'; 
import 'tabungan_page.dart';
import 'tagihan_page.dart';
import 'notification_page.dart';

class DashboardContent extends StatelessWidget {
  const DashboardContent({super.key});

  @override
  Widget build(BuildContext context) {
    final supabase = Supabase.instance.client;
    final user = supabase.auth.currentUser;
    final formatCurrency = NumberFormat.currency(locale: 'id', symbol: 'Rp ', decimalDigits: 0);
    final String fullName = user?.userMetadata?['full_name'] ?? "Pengguna";

    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: supabase
          .from('transactions')
          .stream(primaryKey: ['id'])
          .eq('user_id', user?.id ?? '')
          .order('created_at', ascending: false),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        List<Map<String, dynamic>> data = snapshot.data ?? [];
        
        int inTotal = 0;
        int outTotal = 0;
        int savingTotal = 0;

        for (var item in data) {
          int amt = (item['amount'] as num).toInt();
          String cat = item['category'].toString();
          if (cat.startsWith('Tabungan')) {
            savingTotal += amt;
          } else {
            item['type'] == 'in' ? inTotal += amt : outTotal += amt;
          }
        }

        int mainBalance = inTotal - outTotal - savingTotal;

        return Scaffold(
          backgroundColor: const Color(0xFFF8F9FD),
          body: CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              // --- HEADER PREMIUM ---
              SliverToBoxAdapter(
                child: _buildHeader(context, fullName, data, mainBalance),
              ),

              // --- SLIDER SALDO ANIMASI ---
              SliverToBoxAdapter(
                child: BalanceSlider(mainBalance: mainBalance, savingBalance: savingTotal),
              ),

              // --- INSIGHT TREND ---
              SliverToBoxAdapter(
                child: _buildInsight(inTotal, (outTotal + savingTotal)),
              ),

              // --- MENU CEPAT ---
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _menuBtn(context, Icons.savings_rounded, "Tabungan", Colors.teal, const TabunganPage()),
                      _menuBtn(context, Icons.receipt_long_rounded, "Tagihan", Colors.indigo, const TagihanPage()),
                    ],
                  ),
                ),
              ),

              // --- CHART MODERN ---
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 25),
                  child: _buildChartArea(inTotal, (outTotal + savingTotal)),
                ),
              ),

              // --- TRANSAKSI TERAKHIR ---
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(25, 30, 25, 15),
                  child: Text("Transaksi Terakhir", style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: data.isEmpty 
                  ? const SliverToBoxAdapter(child: Center(child: Padding(
                      padding: EdgeInsets.all(20.0),
                      child: Text("Belum ada transaksi"),
                    )))
                  : SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) => _txCard(data[index], formatCurrency),
                        childCount: data.length > 3 ? 3 : data.length,
                      ),
                    ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 100)),
            ],
          ),
        );
      },
    );
  }

  // --- WIDGET COMPONENTS ---

  Widget _buildHeader(BuildContext context, String name, List<Map<String, dynamic>> data, int currentBalance) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(25, 60, 25, 10),
      child: Row(
        children: [
          // UPDATE: BISA DIKLIK MENUJU PROFIL
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ProfilPage()),
              );
            },
            child: CircleAvatar(
              radius: 24, 
              backgroundColor: Colors.indigo[100], 
              child: Icon(Icons.person_rounded, color: Colors.indigo[900])
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start, 
              children: [
                Text("Selamat Datang,", style: GoogleFonts.poppins(color: Colors.grey, fontSize: 12)),
                Text(name, style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.indigo[900])),
              ]
            ),
          ),
          // TOMBOL LONCENG NOTIFIKASI
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => NotificationPage(
                    transactions: data,
                    currentBalance: currentBalance,
                  ),
                ),
              );
            },
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  const Icon(Icons.notifications_none_rounded, color: Colors.indigo),
                  if (data.isNotEmpty)
                    Positioned(
                      right: 0,
                      top: 0,
                      child: Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 1.5),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildInsight(int inc, int exp) {
    bool ok = inc > exp;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 25, vertical: 10),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(color: ok ? Colors.green[50] : Colors.orange[50], borderRadius: BorderRadius.circular(20)),
      child: Row(children: [
        Icon(ok ? Icons.check_circle : Icons.error_outline, color: ok ? Colors.green : Colors.orange),
        const SizedBox(width: 10),
        Expanded(child: Text(ok ? "Dompetmu sehat! Pemasukan lebih besar." : "Waduh, pengeluaranmu lagi tinggi nih.", style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w500, color: ok ? Colors.green[800] : Colors.orange[800]))),
      ]),
    );
  }

  Widget _buildChartArea(int inAmt, int outAmt) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(30), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.01), blurRadius: 20)]),
      child: Column(children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
          _chartLeg("MASUK", Colors.green),
          _chartLeg("KELUAR", Colors.red),
        ]),
        const SizedBox(height: 20),
        SizedBox(height: 120, child: BarChart(BarChartData(
          alignment: BarChartAlignment.spaceAround,
          maxY: (inAmt > outAmt ? inAmt : outAmt).toDouble() * 1.2,
          titlesData: const FlTitlesData(show: false),
          gridData: const FlGridData(show: false),
          borderData: FlBorderData(show: false),
          barGroups: [
            BarChartGroupData(x: 0, barRods: [BarChartRodData(toY: inAmt.toDouble(), color: Colors.green, width: 25, borderRadius: BorderRadius.circular(6))]),
            BarChartGroupData(x: 1, barRods: [BarChartRodData(toY: outAmt.toDouble(), color: Colors.red, width: 25, borderRadius: BorderRadius.circular(6))]),
          ],
        ))),
      ]),
    );
  }

  Widget _chartLeg(String t, Color c) => Row(children: [Container(width: 8, height: 8, decoration: BoxDecoration(color: c, shape: BoxShape.circle)), const SizedBox(width: 5), Text(t, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey))]);

  Widget _menuBtn(BuildContext c, IconData i, String l, Color col, Widget d) {
    return GestureDetector(
      onTap: () => Navigator.push(c, MaterialPageRoute(builder: (context) => d)),
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(25), boxShadow: [BoxShadow(color: col.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 4))]),
        child: Column(children: [Icon(i, color: col, size: 28), const SizedBox(height: 5), Text(l, style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.bold))]),
      ),
    );
  }

  Widget _txCard(Map<String, dynamic> item, NumberFormat f) {
    bool isIn = item['type'] == 'in';
    return Card(
      elevation: 0, margin: const EdgeInsets.only(bottom: 10), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: ListTile(
        leading: Icon(isIn ? Icons.add_circle_outline : Icons.remove_circle_outline, color: isIn ? Colors.green : Colors.red),
        title: Text(item['title'] ?? "-", style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
        trailing: Text(f.format(item['amount']), style: TextStyle(color: isIn ? Colors.green : Colors.red, fontWeight: FontWeight.bold)),
      ),
    );
  }
}

// --- BALANCE SLIDER CLASS ---
class BalanceSlider extends StatefulWidget {
  final int mainBalance;
  final int savingBalance;
  const BalanceSlider({super.key, required this.mainBalance, required this.savingBalance});

  @override
  State<BalanceSlider> createState() => _BalanceSliderState();
}

class _BalanceSliderState extends State<BalanceSlider> {
  final PageController _controller = PageController();
  int _curr = 0;
  Timer? _t;

  @override
  void initState() {
    super.initState();
    _t = Timer.periodic(const Duration(seconds: 10), (t) {
      if (_controller.hasClients) {
        _curr = (_curr + 1) % 2;
        _controller.animateToPage(_curr, duration: const Duration(seconds: 1), curve: Curves.easeInOut);
      }
    });
  }

  @override
  void dispose() { _t?.cancel(); _controller.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      SizedBox(height: 180, child: PageView(
        controller: _controller,
        onPageChanged: (v) => setState(() => _curr = v),
        children: [
          _card("Saldo Utama", widget.mainBalance, [const Color(0xFF0D47A1), const Color(0xFF1976D2)]),
          _card("Tabungan", widget.savingBalance, [const Color(0xFF004D40), const Color(0xFF00897B)]),
        ],
      )),
      Row(mainAxisAlignment: MainAxisAlignment.center, children: List.generate(2, (i) => AnimatedContainer(duration: const Duration(milliseconds: 300), margin: const EdgeInsets.all(4), width: _curr == i ? 20 : 8, height: 8, decoration: BoxDecoration(color: _curr == i ? Colors.indigo : Colors.grey[300], borderRadius: BorderRadius.circular(10))))),
    ]);
  }

  Widget _card(String t, int amt, List<Color> c) {
    return TweenAnimationBuilder(
      tween: IntTween(begin: 0, end: amt),
      duration: const Duration(seconds: 2),
      builder: (context, int val, child) => Container(
        margin: const EdgeInsets.all(20),
        padding: const EdgeInsets.all(25),
        decoration: BoxDecoration(gradient: LinearGradient(colors: c), borderRadius: BorderRadius.circular(35), boxShadow: [BoxShadow(color: c[0].withOpacity(0.3), blurRadius: 15, offset: const Offset(0, 8))]),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
          Text(t, style: const TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          Text(NumberFormat.currency(locale: 'id', symbol: 'Rp ', decimalDigits: 0).format(val), style: GoogleFonts.poppins(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
        ]),
      ),
    );
  }
}