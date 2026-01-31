import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart';
import 'add_saving_page.dart';

class TabunganPage extends StatelessWidget {
  const TabunganPage({super.key});

  void _showTargetDetail(BuildContext context, String name, int current, int target, List<Map<String, dynamic>> history, bool isAchieved) {
    final formatCurrency = NumberFormat.currency(locale: 'id', symbol: 'Rp ', decimalDigits: 0);
    double percent = target > 0 ? (current / target) : 0;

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
        padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(10)))),
            const SizedBox(height: 30),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(color: isAchieved ? Colors.green.shade100 : Colors.teal.shade100, borderRadius: BorderRadius.circular(15)),
                  child: Icon(isAchieved ? Icons.workspace_premium : Icons.savings_outlined, color: isAchieved ? Colors.green : Colors.teal),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name, style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black87)),
                      Text("Target: ${formatCurrency.format(target)}", style: GoogleFonts.poppins(color: Colors.grey[600], fontSize: 13)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 30),
            Text("Riwayat Tabungan", style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 15),
            Expanded(
              child: history.isEmpty 
                ? Center(child: Text("Belum ada setoran", style: GoogleFonts.poppins(color: Colors.grey)))
                : ListView.separated(
                    itemCount: history.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (context, i) {
                      final item = history[i];
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text("Setoran Ke-${history.length - i}", style: const TextStyle(fontWeight: FontWeight.w600)),
                                Text(DateFormat('dd MMM yyyy').format(DateTime.parse(item['created_at'])), style: const TextStyle(color: Colors.grey, fontSize: 12)),
                              ],
                            ),
                            Text("+ ${formatCurrency.format(item['amount'])}", style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.teal)),
                          ],
                        ),
                      );
                    },
                  ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 60,
              child: ElevatedButton(
                onPressed: isAchieved ? null : () {
                  Navigator.pop(context);
                  Navigator.push(context, MaterialPageRoute(builder: (context) => AddSavingPage(existingTargetName: name, existingGoal: target)));
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1D1B20),
                  disabledBackgroundColor: Colors.green,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  elevation: 0,
                ),
                child: Text(isAchieved ? "TARGET SELESAI 🎉" : "TAMBAH SALDO", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 1)),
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
        title: Text("My Goals", style: GoogleFonts.poppins(fontWeight: FontWeight.w800, color: Colors.teal[900])),
        centerTitle: false,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: supabase.from('transactions').stream(primaryKey: ['id']).order('created_at', ascending: false),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

          final mySavings = snapshot.data!.where((item) => 
            item['user_id'] == user?.id && item['category'].toString().startsWith('Tabungan')
          ).toList();

          final distinctTargets = mySavings.map((e) => e['title'] as String).toSet().toList();

          if (distinctTargets.isEmpty) return _buildEmptyState();

          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 120),
            itemCount: distinctTargets.length,
            itemBuilder: (context, index) {
              final targetName = distinctTargets[index];
              final historyPerTarget = mySavings.where((s) => s['title'] == targetName).toList();
              int current = 0;
              int goal = 0;

              for (var s in historyPerTarget) {
                current += (s['amount'] as num).toInt();
                final parts = s['category'].toString().split('|');
                if (parts.length > 1) goal = int.tryParse(parts[1]) ?? 0;
              }

              bool isAchieved = current >= goal && goal > 0;

              return Dismissible(
                key: Key(targetName),
                direction: DismissDirection.endToStart,
                onDismissed: (_) => _deleteTarget(targetName),
                background: _buildDeleteBg(),
                child: _buildGoalCard(context, targetName, current, goal, formatCurrency, isAchieved, historyPerTarget),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: "fab_saving",
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const AddSavingPage())),
        label: Text("Target Baru", style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: Colors.white)),
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        backgroundColor: Colors.teal[800],
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }

  Widget _buildGoalCard(BuildContext context, String title, int current, int goal, NumberFormat format, bool isAchieved, List<Map<String, dynamic>> history) {
    double percent = goal > 0 ? (current / goal) : 0;
    if (percent > 1.0) percent = 1.0;

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [BoxShadow(color: Colors.teal.withOpacity(0.05), blurRadius: 20, offset: const Offset(0, 10))],
      ),
      child: InkWell(
        onTap: () => _showTargetDetail(context, title, current, goal, history, isAchieved),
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
                    child: Text(title, style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 18, color: Colors.teal[900])),
                  ),
                  if (isAchieved) 
                    const Icon(Icons.stars, color: Colors.orange, size: 28)
                  else
                    Text("${(percent * 100).toInt()}%", style: GoogleFonts.poppins(fontWeight: FontWeight.w800, color: Colors.teal)),
                ],
              ),
              const SizedBox(height: 15),
              Stack(
                children: [
                  Container(height: 12, decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(10))),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 800),
                    height: 12,
                    width: (MediaQuery.of(context).size.width - 88) * percent,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(colors: isAchieved ? [Colors.green, Colors.greenAccent] : [Colors.teal, Colors.tealAccent]),
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: [BoxShadow(color: (isAchieved ? Colors.green : Colors.teal).withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 4))],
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
                      const Text("TERKUMPUL", style: TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: Colors.grey, letterSpacing: 1)),
                      Text(format.format(current), style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.black87)),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Text("GOAL", style: TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: Colors.grey, letterSpacing: 1)),
                      Text(format.format(goal), style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.black54)),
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
    child: const Icon(Icons.delete_outline, color: Colors.white, size: 30),
  );

  Future<void> _deleteTarget(String name) async {
    await Supabase.instance.client.from('transactions').delete().eq('title', name).like('category', 'Tabungan%');
  }

  Widget _buildEmptyState() => Center(child: Text("Start your first saving goal!", style: GoogleFonts.poppins(color: Colors.grey)));
}