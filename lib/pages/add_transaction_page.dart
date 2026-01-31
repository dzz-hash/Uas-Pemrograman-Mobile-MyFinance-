import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart';

class AddTransactionPage extends StatefulWidget {
  const AddTransactionPage({super.key});

  @override
  State<AddTransactionPage> createState() => _AddTransactionPageState();
}

class _AddTransactionPageState extends State<AddTransactionPage> {
  final _amountController = TextEditingController();
  final _descriptionController = TextEditingController();
  String type = 'Pengeluaran';
  String? selectedCategory;
  DateTime selectedDate = DateTime.now();
  bool _isLoading = false;

  // Hapus list static: final categories = [...]
  // Kita akan menggunakan Future untuk mengambil data dari Supabase
  late Future<List<Map<String, dynamic>>> _categoriesFuture;

  @override
  void initState() {
    super.initState();
    _categoriesFuture = _fetchCategories();
  }

  // FUNGSI DINAMIS: Mengambil kategori dari tabel 'categories'
  Future<List<Map<String, dynamic>>> _fetchCategories() async {
    final user = Supabase.instance.client.auth.currentUser;
    return await Supabase.instance.client
        .from('categories')
        .select()
        .eq('user_id', user?.id ?? '');
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2101),
    );
    if (picked != null && picked != selectedDate) {
      setState(() => selectedDate = picked);
    }
  }

  Future<void> _saveTransaction() async {
    if (_amountController.text.isEmpty || selectedCategory == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Lengkapi nominal dan kategori")),
      );
      return;
    }
    setState(() => _isLoading = true);
    
    try {
      final user = Supabase.instance.client.auth.currentUser;
      
      await Supabase.instance.client.from('transactions').insert({
        'user_id': user!.id,
        'title': _descriptionController.text.isEmpty ? selectedCategory : _descriptionController.text,
        'amount': int.parse(_amountController.text),
        'type': type == 'Pemasukan' ? 'in' : 'out',
        'category': selectedCategory, // Ini akan menyimpan nama kategori yang dipilih
        'created_at': selectedDate.toIso8601String(),
      });

      if (mounted) Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Gagal: $e")));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: Text("Tambah Transaksi", style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 18)),
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(25),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Switcher Tipe
            Container(
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(15)),
              child: Row(
                children: [
                  Expanded(child: _btnType("Pengeluaran", Colors.red)),
                  Expanded(child: _btnType("Pemasukan", Colors.green)),
                ],
              ),
            ),
            const SizedBox(height: 30),

            _buildLabel("Jumlah Nominal"),
            TextField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              style: GoogleFonts.poppins(fontSize: 24, fontWeight: FontWeight.bold),
              decoration: const InputDecoration(prefixText: "Rp ", hintText: "0"),
            ),
            const SizedBox(height: 30),

            _buildLabel("Tanggal Transaksi"),
            InkWell(
              onTap: () => _selectDate(context),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 15),
                decoration: BoxDecoration(border: Border(bottom: BorderSide(color: Colors.grey.shade300))),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(DateFormat('EEEE, dd MMMM yyyy').format(selectedDate)),
                    const Icon(Icons.calendar_month, color: Colors.blue),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 30),

            // DROP DOWN DINAMIS: Menggunakan FutureBuilder
            _buildLabel("Kategori"),
            FutureBuilder<List<Map<String, dynamic>>>(
              future: _categoriesFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const LinearProgressIndicator();
                }
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return Text("Belum ada kategori. Buat di menu Kategori.", 
                    style: TextStyle(color: Colors.red[400], fontSize: 12));
                }

                final dbCategories = snapshot.data!;

                return DropdownButtonFormField<String>(
                  value: selectedCategory,
                  items: dbCategories.map((cat) {
                    return DropdownMenuItem<String>(
                      value: cat['name'], 
                      child: Text(cat['name']),
                    );
                  }).toList(),
                  onChanged: (v) => setState(() => selectedCategory = v),
                  decoration: const InputDecoration(contentPadding: EdgeInsets.zero),
                );
              },
            ),
            const SizedBox(height: 30),

            _buildLabel("Keterangan (Opsional)"),
            TextField(
              controller: _descriptionController,
              decoration: InputDecoration(hintText: "Contoh: Beli Kopi", hintStyle: TextStyle(color: Colors.grey.shade400)),
            ),
            const SizedBox(height: 50),

            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _saveTransaction,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue[700],
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                ),
                child: _isLoading 
                  ? const CircularProgressIndicator(color: Colors.white) 
                  : Text("SIMPAN TRANSAKSI", style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(text, style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[600], fontWeight: FontWeight.w600)),
    );
  }

  Widget _btnType(String label, Color color) {
    bool active = type == label;
    return GestureDetector(
      onTap: () => setState(() => type = label),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: active ? color : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Center(
          child: Text(label, style: GoogleFonts.poppins(color: active ? Colors.white : Colors.grey[600], fontWeight: FontWeight.bold)),
        ),
      ),
    );
  }
}