import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart';

class LaporanPage extends StatelessWidget {
  const LaporanPage({super.key});

  @override
  Widget build(BuildContext context) {
    final supabase = Supabase.instance.client;
    final user = supabase.auth.currentUser;
    final formatCurrency = NumberFormat.currency(locale: 'id', symbol: 'Rp ', decimalDigits: 0);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: Text("Laporan Keuangan", style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.ios_share_rounded, color: Colors.blue),
            onSelected: (value) {
              // Hubungkan ke fungsi ekspor Anda di sini
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Mengekspor ke $value...")));
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'pdf', child: Text("Ekspor ke PDF")),
              const PopupMenuItem(value: 'excel', child: Text("Ekspor ke Excel")),
            ],
          ),
        ],
      ),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: supabase
            .from('transactions')
            .stream(primaryKey: ['id'])
            .eq('user_id', user?.id ?? '')
            .order('created_at', ascending: false),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

          final data = snapshot.data!;
          int totalMasuk = 0;
          int totalKeluar = 0;
          
          for (var item in data) {
            int amt = (item['amount'] as num).toInt();
            item['type'] == 'in' ? totalMasuk += amt : totalKeluar += amt;
          }

          double efisiensi = totalMasuk > 0 ? ((totalMasuk - totalKeluar) / totalMasuk) : 0;
          if (efisiensi < 0) efisiensi = 0;
          int rataRata = data.isEmpty ? 0 : (totalKeluar ~/ 30);

          return SingleChildScrollView(
            // Padding bawah 120 agar tidak terhalang Navbar
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 120), 
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildEfficiencyCard(efisiensi),
                const SizedBox(height: 25),
                
                Text("Analisis Data", style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 15),

                _buildReportItem("Total Tabungan", formatCurrency.format(totalMasuk - totalKeluar), Icons.savings, Colors.blue),
                _buildReportItem("Total Pemasukan", formatCurrency.format(totalMasuk), Icons.add_chart, Colors.green),
                _buildReportItem("Total Pengeluaran", formatCurrency.format(totalKeluar), Icons.shopping_cart_checkout, Colors.red),
                _buildReportItem("Rata-rata Pengeluaran", "${formatCurrency.format(rataRata)} / hari", Icons.analytics, Colors.orange),
                
                const SizedBox(height: 20),
                _buildInsightCard(efisiensi),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildEfficiencyCard(double value) {
    int percentage = (value * 100).toInt();
    return Container(
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [Colors.blue.shade800, Colors.blue.shade500]),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Column(
        children: [
          const Text("Skor Kesehatan Keuangan", style: TextStyle(color: Colors.white70, fontSize: 13)),
          const SizedBox(height: 10),
          Text("$percentage%", style: const TextStyle(color: Colors.white, fontSize: 48, fontWeight: FontWeight.bold)),
          const SizedBox(height: 15),
          LinearProgressIndicator(value: value, backgroundColor: Colors.white24, color: Colors.greenAccent, minHeight: 10),
          const SizedBox(height: 15),
          Text(
            percentage > 50 ? "Keuangan Anda Sehat!" : "Ayo lebih hemat lagi!",
            style: const TextStyle(color: Colors.white, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildReportItem(String title, String value, IconData icon, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
      child: Row(
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 15),
          Expanded(child: Text(title, style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500))),
          Text(value, style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 14)),
        ],
      ),
    );
  }

  Widget _buildInsightCard(double efficiency) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.amber[50], borderRadius: BorderRadius.circular(22), border: Border.all(color: Colors.amber.shade200)),
      child: Row(
        children: [
          const Icon(Icons.tips_and_updates, color: Colors.orange),
          const SizedBox(width: 15),
          Expanded(child: Text("Saran: ${efficiency > 0.5 ? 'Pertahankan tabungan Anda!' : 'Kurangi pengeluaran yang tidak perlu.'}", style: TextStyle(color: Colors.amber[900], fontSize: 12))),
        ],
      ),
    );
  }
}