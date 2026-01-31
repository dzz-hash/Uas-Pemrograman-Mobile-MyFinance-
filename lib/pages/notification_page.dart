import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

class NotificationPage extends StatelessWidget {
  final List<Map<String, dynamic>> transactions;
  final int currentBalance;

  const NotificationPage({
    super.key, 
    required this.transactions, 
    required this.currentBalance
  });

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> alerts = _generateSmartAlerts();

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FD),
      appBar: AppBar(
        title: Text("Pusat Notifikasi", 
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 18)),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: alerts.isEmpty
          ? _buildEmptyState()
          : ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: alerts.length,
              itemBuilder: (context, index) {
                final item = alerts[index];
                return _buildNotificationCard(item);
              },
            ),
    );
  }

  List<Map<String, dynamic>> _generateSmartAlerts() {
    List<Map<String, dynamic>> list = [];

    // 1. Cek Saldo Rendah
    if (currentBalance < 500000 && currentBalance > 0) {
      list.add({
        "type": "warning",
        "title": "Saldo Menipis!",
        "desc": "Saldo kamu sisa ${NumberFormat.compactCurrency(locale: 'id', symbol: 'Rp').format(currentBalance)}. Yuk, rem pengeluaran dulu.",
        "icon": Icons.warning_amber_rounded,
        "color": Colors.orange,
      });
    }

    // 2. Cek Pengeluaran Sangat Besar (> 1 Juta)
    for (var tx in transactions) {
      if (tx['type'] == 'out' && (tx['amount'] as num) >= 1000000) {
        list.add({
          "type": "alert",
          "title": "Transaksi Besar Terdeteksi",
          "desc": "Kamu mengeluarkan ${NumberFormat.compactCurrency(locale: 'id', symbol: 'Rp').format(tx['amount'])} untuk ${tx['title']}.",
          "icon": Icons.account_balance_wallet_rounded,
          "color": Colors.red,
        });
      }
    }

    // 3. Cek Progress Tabungan (Kategori Start dengan 'Tabungan')
    int totalSaved = 0;
    for (var tx in transactions) {
      if (tx['category'].toString().contains("Tabungan")) totalSaved += (tx['amount'] as num).toInt();
    }
    
    if (totalSaved > 0) {
      list.add({
        "type": "success",
        "title": "Pejuang Tabungan!",
        "desc": "Keren! Total tabunganmu bulan ini sudah mencapai ${NumberFormat.compactCurrency(locale: 'id', symbol: 'Rp').format(totalSaved)}.",
        "icon": Icons.auto_graph_rounded,
        "color": Colors.teal,
      });
    }

    return list;
  }

  Widget _buildNotificationCard(Map<String, dynamic> item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: item['color'].withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 10),
          )
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(25),
        child: IntrinsicHeight(
          child: Row(
            children: [
              Container(
                width: 6,
                color: item['color'],
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CircleAvatar(
                        backgroundColor: item['color'].withOpacity(0.1),
                        child: Icon(item[IconData] ?? item['icon'], color: item['color'], size: 20),
                      ),
                      const SizedBox(width: 15),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(item['title'], 
                              style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 14)),
                            const SizedBox(height: 5),
                            Text(item['desc'], 
                              style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[600], height: 1.5)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.notifications_off_outlined, size: 80, color: Colors.grey[300]),
          const SizedBox(height: 20),
          Text("Belum ada kabar baru untukmu", 
            style: GoogleFonts.poppins(color: Colors.grey, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}