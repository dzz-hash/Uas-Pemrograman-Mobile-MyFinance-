import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart';

class TransaksiPage extends StatefulWidget {
  const TransaksiPage({super.key});

  @override
  State<TransaksiPage> createState() => _TransaksiPageState();
}

class _TransaksiPageState extends State<TransaksiPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  // --- FUNGSI DETAIL TRANSAKSI (POP-UP) ---
  void _showTransactionDetail(BuildContext context, Map<String, dynamic> item) {
    final bool isIncome = item['type'] == 'in';
    final formatCurrency = NumberFormat.currency(locale: 'id', symbol: 'Rp ', decimalDigits: 0);
    final DateTime date = DateTime.parse(item['created_at']).toLocal();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 40, height: 5, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(10))),
            const SizedBox(height: 20),
            Text("Detail Transaksi", style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 18)),
            const SizedBox(height: 25),
            
            // Icon Nominal
            CircleAvatar(
              radius: 35,
              backgroundColor: isIncome ? Colors.green[50] : Colors.red[50],
              child: Icon(isIncome ? Icons.add_chart : Icons.shopping_cart, color: isIncome ? Colors.green : Colors.red, size: 30),
            ),
            const SizedBox(height: 15),
            Text(
              "${isIncome ? '+' : '-'} ${formatCurrency.format(item['amount'])}",
              style: GoogleFonts.poppins(fontSize: 24, fontWeight: FontWeight.bold, color: isIncome ? Colors.green : Colors.red),
            ),
            const Divider(height: 40),

            // Info Rows
            _buildDetailRow("Keterangan", item['title'] ?? "-"),
            _buildDetailRow("Kategori", item['category'] ?? "Umum"),
            _buildDetailRow("Tanggal", DateFormat('EEEE, dd MMMM yyyy').format(date)),
            _buildDetailRow("Jam", DateFormat('HH:mm').format(date)),
            
            const SizedBox(height: 40),

            // Tombol Hapus (Syarat Dinamis CRUD)
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton.icon(
                onPressed: () => _confirmDelete(context, item['id']),
                icon: const Icon(Icons.delete_outline, color: Colors.red),
                label: const Text("Hapus Transaksi", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red[50],
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                ),
              ),
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: GoogleFonts.poppins(color: Colors.grey, fontSize: 14)),
          Text(value, style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 14)),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, dynamic id) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Hapus Data?"),
        content: const Text("Tindakan ini tidak dapat dibatalkan."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Batal")),
          TextButton(
            onPressed: () async {
              await Supabase.instance.client.from('transactions').delete().eq('id', id);
              Navigator.pop(context); // Tutup dialog
              Navigator.pop(context); // Tutup bottom sheet
            },
            child: const Text("Hapus", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final supabase = Supabase.instance.client;
    final user = supabase.auth.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: Text("Riwayat Transaksi", style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: Colors.black, fontSize: 18)),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.blue[700],
          unselectedLabelColor: Colors.grey,
          indicatorColor: Colors.blue[700],
          tabs: const [Tab(text: "Semua"), Tab(text: "Masuk"), Tab(text: "Keluar")],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildList(supabase, user?.id, null),
          _buildList(supabase, user?.id, 'in'),
          _buildList(supabase, user?.id, 'out'),
        ],
      ),
    );
  }

  Widget _buildList(SupabaseClient supabase, String? userId, String? typeFilter) {
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: supabase.from('transactions').stream(primaryKey: ['id']).eq('user_id', userId ?? '').order('created_at', ascending: false),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
        if (!snapshot.hasData || snapshot.data!.isEmpty) return _buildEmptyState();

        final allData = snapshot.data!;
        final filteredData = typeFilter == null ? allData : allData.where((item) => item['type'] == typeFilter).toList();
        if (filteredData.isEmpty) return _buildEmptyState();

        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(20, 15, 20, 100),
          itemCount: filteredData.length,
          itemBuilder: (context, index) {
            final item = filteredData[index];
            final DateTime date = DateTime.parse(item['created_at']).toLocal();
            final bool isIncome = item['type'] == 'in';
            final formatCurrency = NumberFormat.currency(locale: 'id', symbol: 'Rp ', decimalDigits: 0);

            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10)],
              ),
              child: ListTile(
                onTap: () => _showTransactionDetail(context, item), // PANGGIL DETAIL DI SINI
                leading: CircleAvatar(
                  backgroundColor: isIncome ? Colors.green[50] : Colors.red[50],
                  child: Icon(isIncome ? Icons.add : Icons.remove, color: isIncome ? Colors.green : Colors.red),
                ),
                title: Text(item['title'] ?? item['category'], style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 14)),
                subtitle: Text(DateFormat('dd MMM yyyy').format(date), style: const TextStyle(fontSize: 11)),
                trailing: Text(
                  "${isIncome ? '+' : '-'} ${formatCurrency.format(item['amount'])}",
                  style: GoogleFonts.poppins(color: isIncome ? Colors.green : Colors.red, fontWeight: FontWeight.bold, fontSize: 14),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.receipt_long_outlined, size: 70, color: Colors.grey[200]),
          const SizedBox(height: 10),
          Text("Tidak ada data", style: GoogleFonts.poppins(color: Colors.grey)),
        ],
      ),
    );
  }
}