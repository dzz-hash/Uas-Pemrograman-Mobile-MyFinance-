import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart';
import 'add_tagihan_page.dart';

class TagihanPage extends StatelessWidget {
  const TagihanPage({super.key});

  // --- MODAL DETAIL DENGAN TOMBOL AKTIF ---
  void _showBillDetail(BuildContext context, String name, int current, int total, List<Map<String, dynamic>> history, bool isPaid) {
    final formatCurrency = NumberFormat.currency(locale: 'id', symbol: 'Rp ', decimalDigits: 0);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.8,
        decoration: const BoxDecoration(
          color: Color(0xFFFBFBFB),
          borderRadius: BorderRadius.vertical(top: Radius.circular(40)),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(10)))),
            const SizedBox(height: 30),
            
            // Header Info
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isPaid ? Colors.blue.shade50 : Colors.indigo.shade50,
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Icon(
                    isPaid ? Icons.verified_user_rounded : Icons.account_balance_wallet_rounded,
                    color: isPaid ? Colors.blue : Colors.indigo,
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name, style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.bold)),
                      Text("Total Kewajiban: ${formatCurrency.format(total)}", 
                        style: GoogleFonts.poppins(color: Colors.grey[600], fontSize: 13)),
                    ],
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 30),
            Text("Riwayat Pembayaran", style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 15),
            
            // List History
            Expanded(
              child: history.where((item) => item['amount'] > 0).isEmpty
                  ? Center(child: Text("Belum ada cicilan terbayar", style: GoogleFonts.poppins(color: Colors.grey)))
                  : ListView.separated(
                      itemCount: history.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (context, i) {
                        final item = history[i];
                        if (item['amount'] == 0) return const SizedBox.shrink();
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text("Cicilan Terbayar", style: TextStyle(fontWeight: FontWeight.w600)),
                                  Text(DateFormat('dd MMM yyyy').format(DateTime.parse(item['created_at'])),
                                      style: const TextStyle(color: Colors.grey, fontSize: 12)),
                                ],
                              ),
                              Text("- ${formatCurrency.format(item['amount'])}",
                                  style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.redAccent)),
                            ],
                          ),
                        );
                      },
                    ),
            ),
            
            const SizedBox(height: 20),
            
            // TOMBOL BAYAR (SEKARANG SUDAH BERFUNGSI)
            SizedBox(
              width: double.infinity,
              height: 60,
              child: ElevatedButton(
                onPressed: isPaid ? null : () {
                  Navigator.pop(context); // Tutup Modal
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => AddTagihanPage(
                        existingName: name,
                        existingTotal: total,
                      ),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1D1B20),
                  disabledBackgroundColor: Colors.blue[300],
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  elevation: 0,
                ),
                child: Text(
                  isPaid ? "TAGIHAN SUDAH LUNAS 🎉" : "BAYAR CICILAN SEKARANG",
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 0.5),
                ),
              ),
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final supabase = Supabase.instance.client;
    final user = supabase.auth.currentUser;
    final formatCurrency = NumberFormat.currency(locale: 'id', symbol: 'Rp ', decimalDigits: 0);

    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6),
      appBar: AppBar(
        title: Text("Kewajiban", style: GoogleFonts.poppins(fontWeight: FontWeight.w800, color: Colors.indigo[900])),
        centerTitle: false,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: supabase.from('transactions').stream(primaryKey: ['id']).order('created_at', ascending: false),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

          final myBills = snapshot.data!.where((item) => 
            item['user_id'] == user?.id && item['category'].toString().startsWith('Tagihan')
          ).toList();

          final distinctBills = myBills.map((e) => e['title'] as String).toSet().toList();

          if (distinctBills.isEmpty) return _buildEmptyState();

          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 120),
            itemCount: distinctBills.length,
            itemBuilder: (context, index) {
              final billName = distinctBills[index];
              final historyPerBill = myBills.where((s) => s['title'] == billName).toList();
              
              int currentPaid = 0;
              int totalGoal = 0;

              for (var s in historyPerBill) {
                currentPaid += (s['amount'] as num).toInt();
                final parts = s['category'].toString().split('|');
                if (parts.length > 1) totalGoal = int.tryParse(parts[1]) ?? 0;
              }

              bool isPaid = currentPaid >= totalGoal && totalGoal > 0;

              return Dismissible(
                key: Key(billName),
                direction: DismissDirection.endToStart,
                onDismissed: (_) => _deleteBill(billName),
                background: _buildDeleteBg(),
                child: _buildBillCard(context, billName, currentPaid, totalGoal, formatCurrency, isPaid, historyPerBill),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: "fab_tagihan_unique",
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const AddTagihanPage())),
        label: Text("Tagihan Baru", style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: Colors.white)),
        icon: const Icon(Icons.add_card_rounded, color: Colors.white),
        backgroundColor: Colors.indigo[900],
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }

  // --- REUSABLE BILL CARD ---
  Widget _buildBillCard(BuildContext context, String title, int current, int total, NumberFormat format, bool isPaid, List<Map<String, dynamic>> history) {
    double percent = total > 0 ? (current / total) : 0;
    if (percent > 1.0) percent = 1.0;

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [BoxShadow(color: Colors.indigo.withOpacity(0.05), blurRadius: 20, offset: const Offset(0, 10))],
      ),
      child: InkWell(
        onTap: () => _showBillDetail(context, title, current, total, history, isPaid),
        borderRadius: BorderRadius.circular(30),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(title, style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 17, color: Colors.indigo[900])),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: isPaid ? Colors.blue.shade50 : Colors.red.shade50,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      isPaid ? "LUNAS" : "PENDING",
                      style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: isPaid ? Colors.blue : Colors.red),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Stack(
                children: [
                  Container(height: 10, decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(10))),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 800),
                    height: 10,
                    width: (MediaQuery.of(context).size.width - 88) * percent,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(colors: isPaid ? [Colors.blue, Colors.blueAccent] : [Colors.indigo, Colors.indigoAccent]),
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: [BoxShadow(color: (isPaid ? Colors.blue : Colors.indigo).withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 4))],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("TERBAYAR", style: TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: Colors.grey, letterSpacing: 0.5)),
                      Text(format.format(current), style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.black87)),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Text("SISA", style: TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: Colors.grey, letterSpacing: 0.5)),
                      Text(format.format(total - current < 0 ? 0 : total - current), 
                        style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 14, color: isPaid ? Colors.blue : Colors.redAccent)),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDeleteBg() => Container(
    alignment: Alignment.centerRight, padding: const EdgeInsets.only(right: 30), margin: const EdgeInsets.only(bottom: 20),
    decoration: BoxDecoration(color: Colors.red[400], borderRadius: BorderRadius.circular(30)),
    child: const Icon(Icons.delete_outline_rounded, color: Colors.white, size: 28),
  );

  Future<void> _deleteBill(String name) async {
    await Supabase.instance.client.from('transactions').delete().eq('title', name).like('category', 'Tagihan%');
  }

  Widget _buildEmptyState() => Center(child: Text("Tidak ada tagihan tertunda", style: GoogleFonts.poppins(color: Colors.grey)));
}