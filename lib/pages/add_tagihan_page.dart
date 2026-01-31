import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AddTagihanPage extends StatefulWidget {
  final String? existingName;
  final int? existingTotal;

  const AddTagihanPage({super.key, this.existingName, this.existingTotal});

  @override
  State<AddTagihanPage> createState() => _AddTagihanPageState();
}

class _AddTagihanPageState extends State<AddTagihanPage> {
  late TextEditingController _nameController;
  late TextEditingController _totalController;
  final _paidNowController = TextEditingController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // Jika ada data kiriman, isi controller dan buat readonly
    _nameController = TextEditingController(text: widget.existingName ?? "");
    _totalController = TextEditingController(text: widget.existingTotal?.toString() ?? "");
  }

  Future<void> _submitTagihan() async {
    final name = _nameController.text;
    final total = int.tryParse(_totalController.text.replaceAll(RegExp(r'[^0-9]'), ''));
    final paid = int.tryParse(_paidNowController.text.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;

    if (name.isEmpty || total == null || paid <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Masukkan nominal pembayaran")));
      return;
    }

    setState(() => _isLoading = true);
    try {
      final user = Supabase.instance.client.auth.currentUser;
      await Supabase.instance.client.from('transactions').insert({
        'user_id': user!.id,
        'title': name,
        'amount': paid,
        'type': 'out',
        'category': "Tagihan|$total",
        'created_at': DateTime.now().toIso8601String(),
      });
      if (mounted) Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    bool isUpdate = widget.existingName != null;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(elevation: 0, backgroundColor: Colors.white, iconTheme: const IconThemeData(color: Colors.black)),
      body: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(isUpdate ? "Bayar Cicilan" : "Tagihan Baru", 
              style: GoogleFonts.poppins(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.indigo[900])),
            const SizedBox(height: 30),
            
            _buildInputLabel("NAMA TAGIHAN"),
            TextField(
              controller: _nameController,
              readOnly: isUpdate,
              decoration: InputDecoration(
                filled: isUpdate,
                fillColor: isUpdate ? Colors.grey[100] : Colors.transparent,
                prefixIcon: const Icon(Icons.receipt_long),
              ),
            ),
            
            const SizedBox(height: 20),
            
            _buildInputLabel("TOTAL TAGIHAN"),
            TextField(
              controller: _totalController,
              readOnly: isUpdate,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                filled: isUpdate,
                fillColor: isUpdate ? Colors.grey[100] : Colors.transparent,
                prefixIcon: const Icon(Icons.account_balance),
              ),
            ),
            
            const SizedBox(height: 30),
            
            _buildInputLabel("NOMINAL YANG DIBAYAR SEKARANG"),
            TextField(
              controller: _paidNowController,
              autofocus: true,
              keyboardType: TextInputType.number,
              style: GoogleFonts.poppins(fontSize: 30, fontWeight: FontWeight.bold, color: Colors.redAccent),
              decoration: const InputDecoration(
                prefixText: "Rp ",
                border: InputBorder.none,
                hintText: "0"
              ),
            ),
            
            const Spacer(),
            SizedBox(
              width: double.infinity,
              height: 60,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _submitTagihan,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.indigo[900],
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                ),
                child: _isLoading ? const CircularProgressIndicator() : const Text("KONFIRMASI PEMBAYARAN", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputLabel(String label) => Text(label, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey));
}