import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AddSavingPage extends StatefulWidget {
  final String? existingTargetName;
  final int? existingGoal;

  const AddSavingPage({super.key, this.existingTargetName, this.existingGoal});

  @override
  State<AddSavingPage> createState() => _AddSavingPageState();
}

class _AddSavingPageState extends State<AddSavingPage> {
  final _amountController = TextEditingController();
  final _targetNameController = TextEditingController();
  final _goalAmountController = TextEditingController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _targetNameController.text = widget.existingTargetName ?? "";
    _goalAmountController.text = widget.existingGoal?.toString() ?? "";
  }

  void _submit() async {
    // VALIDASI INPUT (Mencegah Invalid Number)
    final amount = int.tryParse(_amountController.text.replaceAll(RegExp(r'[^0-9]'), ''));
    final goal = int.tryParse(_goalAmountController.text.replaceAll(RegExp(r'[^0-9]'), ''));

    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Masukkan nominal tabungan yang valid")));
      return;
    }
    if (_targetNameController.text.isEmpty || goal == null || goal <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Lengkapi nama target dan nominal target")));
      return;
    }

    setState(() => _isLoading = true);
    try {
      final user = Supabase.instance.client.auth.currentUser;
      await Supabase.instance.client.from('transactions').insert({
        'user_id': user!.id,
        'title': _targetNameController.text,
        'amount': amount,
        'type': 'in',
        'category': "Tabungan|$goal",
        'created_at': DateTime.now().toIso8601String(),
      });
      if (mounted) Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Gagal menyimpan: $e")));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    bool isUpdate = widget.existingTargetName != null;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(backgroundColor: Colors.white, elevation: 0, iconTheme: const IconThemeData(color: Colors.black)),
      body: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(isUpdate ? "Tambah Saldo" : "Target Baru", style: GoogleFonts.poppins(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.teal[900])),
            Text(isUpdate ? "Menabung untuk ${widget.existingTargetName}" : "Rencanakan masa depan Anda", style: TextStyle(color: Colors.grey[600])),
            const SizedBox(height: 30),
            if (!isUpdate) ...[
              _inputField("Nama Target", _targetNameController, Icons.flag_rounded),
              const SizedBox(height: 20),
              _inputField("Nominal Target Keseluruhan", _goalAmountController, Icons.track_changes, isNumber: true),
              const SizedBox(height: 20),
            ],
            Text("NOMINAL YANG DITABUNG SEKARANG", style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.teal[800], letterSpacing: 1)),
            TextField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              autofocus: true,
              style: GoogleFonts.poppins(fontSize: 35, fontWeight: FontWeight.bold, color: Colors.teal),
              decoration: InputDecoration(
                prefixText: "Rp ",
                hintText: "0",
                border: InputBorder.none,
                hintStyle: TextStyle(color: Colors.teal.withOpacity(0.1)),
              ),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              height: 60,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal[800], 
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                ),
                child: _isLoading ? const CircularProgressIndicator(color: Colors.white) : const Text("SIMPAN TABUNGAN", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _inputField(String label, TextEditingController controller, IconData icon, {bool isNumber = false}) {
    return TextField(
      controller: controller,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.teal, fontSize: 13),
        prefixIcon: Icon(icon, color: Colors.teal, size: 20),
        focusedBorder: const UnderlineInputBorder(borderSide: BorderSide(color: Colors.teal, width: 2)),
      ),
    );
  }
}