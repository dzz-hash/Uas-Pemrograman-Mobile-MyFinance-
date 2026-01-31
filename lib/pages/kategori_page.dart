import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class KategoriPage extends StatefulWidget {
  const KategoriPage({super.key});

  @override
  State<KategoriPage> createState() => _KategoriPageState();
}

class _KategoriPageState extends State<KategoriPage> {
  final supabase = Supabase.instance.client;

  @override
  Widget build(BuildContext context) {
    final user = supabase.auth.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: Text("Kategori",
            style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: supabase
            .from('categories')
            .select()
            .eq('user_id', user?.id ?? '')
            .order('name', ascending: true),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final categories = snapshot.data ?? [];

          return GridView.builder(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 15,
              mainAxisSpacing: 15,
              childAspectRatio: 1.3,
            ),
            // Jumlah item ditambah 1 untuk tombol "Tambah Kategori"
            itemCount: categories.length + 1,
            itemBuilder: (context, index) {
              // JIKA INDEX 0: Tampilkan Card Tombol Tambah
              if (index == 0) {
                return _buildAddCard(context);
              }

              // JIKA INDEX > 0: Tampilkan Data Kategori (Data asli di index - 1)
              final cat = categories[index - 1];
              return _buildCategoryCard(context, cat);
            },
          );
        },
      ),
    );
  }

  // WIDGET 1: Card Khusus Tombol Tambah
  Widget _buildAddCard(BuildContext context) {
    return InkWell(
      onTap: () => _showAddCategoryDialog(context),
      borderRadius: BorderRadius.circular(25),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.blue.withOpacity(0.05),
          borderRadius: BorderRadius.circular(25),
          border: Border.all(color: Colors.blue.withOpacity(0.3), width: 2, style: BorderStyle.solid),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.add_circle_outline, color: Colors.blue, size: 40),
            const SizedBox(height: 8),
            Text(
              "Tambah Baru",
              style: GoogleFonts.poppins(color: Colors.blue, fontWeight: FontWeight.bold, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }

  // WIDGET 2: Card Data Kategori
  Widget _buildCategoryCard(BuildContext context, Map<String, dynamic> cat) {
    return InkWell(
      borderRadius: BorderRadius.circular(25),
      onLongPress: () => _confirmDelete(context, cat['id'], cat['name']),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(25),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 5))],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: Colors.blue.withOpacity(0.1), shape: BoxShape.circle),
              child: const Icon(Icons.category, color: Colors.blue, size: 28),
            ),
            const SizedBox(height: 10),
            Text(cat['name'], style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600)),
            const Text("Tahan untuk hapus", style: TextStyle(fontSize: 9, color: Colors.grey)),
          ],
        ),
      ),
    );
  }

  // FUNGSI DIALOGS (Tetap Sama)
  void _showAddCategoryDialog(BuildContext context) {
    final controller = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
      builder: (context) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, top: 25, left: 25, right: 25),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text("Tambah Kategori Baru", style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            TextField(
              controller: controller,
              autofocus: true,
              decoration: InputDecoration(
                  hintText: "Nama Kategori", border: OutlineInputBorder(borderRadius: BorderRadius.circular(15))),
            ),
            const SizedBox(height: 25),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.blue[700], shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
                onPressed: () async {
                  if (controller.text.isNotEmpty) {
                    await supabase.from('categories').insert({'name': controller.text, 'user_id': supabase.auth.currentUser?.id});
                    setState(() {}); // REFRESH HALAMAN
                    Navigator.pop(context);
                  }
                },
                child: const Text("Simpan Kategori", style: TextStyle(color: Colors.white)),
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context, dynamic id, String name) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Hapus Kategori?"),
        content: Text("Yakin ingin menghapus '$name'?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Batal")),
          TextButton(
              onPressed: () async {
                await supabase.from('categories').delete().eq('id', id);
                setState(() {}); // REFRESH HALAMAN
                Navigator.pop(context);
              },
              child: const Text("Hapus", style: TextStyle(color: Colors.red))),
        ],
      ),
    );
  }
}