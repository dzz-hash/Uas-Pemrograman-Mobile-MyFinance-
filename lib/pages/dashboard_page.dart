import 'package:flutter/material.dart';
import 'dashboard_content.dart';
import 'add_transaction_page.dart'; 
import 'laporan_page.dart';
import 'transaction_page.dart';
import 'kategori_page.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  int _selectedIndex = 0;

  final List<Widget> _pages = [
    const DashboardContent(),
    const TransaksiPage(),
    const SizedBox(), // Placeholder untuk tombol tengah
    const LaporanPage(),
    const KategoriPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true, // Membuat konten tampil di belakang bottom nav
      body: IndexedStack(
        index: _selectedIndex,
        children: _pages,
      ),
      
      // --- TOMBOL TAMBAH MENGAMBANG ---
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddTransactionPage()),
          );
        },
        backgroundColor: Colors.blue[700],
        elevation: 5,
        shape: const CircleBorder(),
        child: const Icon(Icons.add, color: Colors.white, size: 32),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,

      // --- NAVIGASI DENGAN LEKUKAN (NOTCH) ---
      bottomNavigationBar: BottomAppBar(
        padding: EdgeInsets.zero,
        notchMargin: 10.0,
        shape: const CircularNotchedRectangle(),
        color: Colors.white,
        child: BottomNavigationBar(
          elevation: 0,
          backgroundColor: Colors.transparent, // Transparan agar mengikuti warna BottomAppBar
          type: BottomNavigationBarType.fixed,
          currentIndex: _selectedIndex,
          selectedItemColor: Colors.blue[700],
          unselectedItemColor: Colors.grey,
          onTap: (index) {
            if (index == 2) return; // Jangan lakukan apa-apa jika menekan placeholder FAB
            setState(() {
              _selectedIndex = index;
            });
          },
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home_rounded), label: 'Home'),
            BottomNavigationBarItem(icon: Icon(Icons.swap_horiz_rounded), label: 'Transaksi'),
            BottomNavigationBarItem(icon: Icon(null), label: ''), // Space untuk FAB
            BottomNavigationBarItem(icon: Icon(Icons.bar_chart_rounded), label: 'Laporan'),
            BottomNavigationBarItem(icon: Icon(Icons.category_rounded), label: 'Kategori'),
            
            
          ],
        ),
      ),
    );
  }
}