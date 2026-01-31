import 'dart:io';
import 'package:flutter/foundation.dart'; 
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:image_picker/image_picker.dart';

class ProfilPage extends StatefulWidget {
  const ProfilPage({super.key});

  @override
  State<ProfilPage> createState() => _ProfilPageState();
}

class _ProfilPageState extends State<ProfilPage> {
  File? _imageFile;          
  Uint8List? _webImage;     
  final ImagePicker _picker = ImagePicker();

  // Controller untuk Ganti Kata Sandi
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();

  // --- FUNGSI UPLOAD & PICK IMAGE ---
  Future<void> _pickImage() async {
    try {
      final XFile? selectedImage = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 50,
      );

      if (selectedImage == null) return;

      final supabase = Supabase.instance.client;
      final user = supabase.auth.currentUser;
      final fileName = '${user!.id}/profile.png';

      if (kIsWeb) {
        final bytes = await selectedImage.readAsBytes();
        await supabase.storage.from('avatars').uploadBinary(
          fileName,
          bytes,
          fileOptions: const FileOptions(upsert: true),
        );
        setState(() => _webImage = bytes);
      } else {
        final file = File(selectedImage.path);
        await supabase.storage.from('avatars').upload(
          fileName,
          file,
          fileOptions: const FileOptions(upsert: true),
        );
        setState(() => _imageFile = file);
      }
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Foto profil berhasil diperbarui!")),
        );
      }
    } catch (e) {
      debugPrint("Gagal mengunggah: $e");
    }
  }

  // --- FUNGSI GANTI KATA SANDI ---
  Future<void> _changePassword() async {
    final password = _passwordController.text.trim();
    final confirm = _confirmPasswordController.text.trim();

    if (password.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Kata sandi minimal 6 karakter")),
      );
      return;
    }

    if (password != confirm) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Konfirmasi kata sandi tidak cocok")),
      );
      return;
    }

    try {
      await Supabase.instance.client.auth.updateUser(
        UserAttributes(password: password),
      );
      
      if (mounted) {
        Navigator.pop(context);
        _passwordController.clear();
        _confirmPasswordController.clear();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(backgroundColor: Colors.green, content: Text("Kata sandi berhasil diperbarui!")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(backgroundColor: Colors.red, content: Text("Gagal: $e")),
      );
    }
  }

  void _showChangePasswordDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text("Ganti Kata Sandi", style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _passwordController,
              obscureText: true,
              decoration: const InputDecoration(labelText: "Kata Sandi Baru", prefixIcon: Icon(Icons.lock_outline)),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: _confirmPasswordController,
              obscureText: true,
              decoration: const InputDecoration(labelText: "Konfirmasi Kata Sandi", prefixIcon: Icon(Icons.lock_reset)),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Batal")),
          ElevatedButton(
            onPressed: _changePassword,
            style: ElevatedButton.styleFrom(backgroundColor: Colors.indigo),
            child: const Text("Simpan", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  // --- FUNGSI LOGOUT ---
  Future<void> _logout() async {
    try {
      await Supabase.instance.client.auth.signOut();
      if (mounted) {
        Navigator.of(context, rootNavigator: true).pushNamedAndRemoveUntil('/login', (route) => false);
      }
    } catch (e) {
      debugPrint("Error saat logout: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    final supabase = Supabase.instance.client;
    final user = supabase.auth.currentUser;
    final String email = user?.email ?? "Email tidak ditemukan";
    final String name = email.split('@')[0].toUpperCase();

    // URL Foto Profil
    final String imageUrl = supabase.storage.from('avatars').getPublicUrl('${user?.id}/profile.png') + 
        "?t=${DateTime.now().millisecondsSinceEpoch}";

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FD),
      appBar: AppBar(
        title: Text("Profil Saya", 
          style: GoogleFonts.poppins(fontWeight: FontWeight.w700, fontSize: 18, color: Colors.black87)),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black87, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          children: [
            // --- HEADER SECTION ---
            Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(bottom: Radius.circular(40)),
                boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 20, offset: Offset(0, 10))],
              ),
              padding: const EdgeInsets.only(bottom: 40, top: 20),
              child: Column(
                children: [
                  Stack(
                    alignment: Alignment.bottomRight,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(colors: [Colors.blue.shade400, Colors.indigo.shade600]),
                        ),
                        child: CircleAvatar(
                          radius: 60,
                          backgroundColor: Colors.white,
                          backgroundImage: kIsWeb 
                              ? (_webImage != null ? MemoryImage(_webImage!) : NetworkImage(imageUrl) as ImageProvider)
                              : (_imageFile != null ? FileImage(_imageFile!) : NetworkImage(imageUrl) as ImageProvider),
                          onBackgroundImageError: (_, __) {},
                          child: (kIsWeb ? _webImage == null : _imageFile == null) 
                              ? const Icon(Icons.person_rounded, size: 65, color: Colors.indigo) 
                              : null,
                        ),
                      ),
                      GestureDetector(
                        onTap: _pickImage,
                        child: Container(
                          height: 38, width: 38,
                          decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle, boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 10)]),
                          child: const Icon(Icons.camera_alt_rounded, size: 18, color: Colors.indigo),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text(name, style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.indigo[900])),
                  Text(email, style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey[600], letterSpacing: 0.5)),
                ],
              ),
            ),

            const SizedBox(height: 30),

            // --- INFO SECTION ---
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 25),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _sectionLabel("Informasi Akun"),
                  _buildMenuGroup([
                    _profileTile(Icons.alternate_email_rounded, "ID Pengguna", user?.id.substring(0, 15) ?? "-"),
                    _profileTile(Icons.verified_user_outlined, "Status", "Premium Member"),
                    _profileTile(Icons.calendar_month_outlined, "Bergabung Pada", user?.createdAt.substring(0, 10) ?? "-", isLast: true),
                  ]),
                  
                  const SizedBox(height: 25),
                  
                  _sectionLabel("Keamanan"),
                  _buildMenuGroup([
                    GestureDetector(
                      onTap: _showChangePasswordDialog,
                      child: _profileTile(Icons.lock_reset_rounded, "Ganti Kata Sandi", "Ubah", isAction: true),
                    ),
                    _profileTile(Icons.fingerprint_rounded, "Biometrik", "Aktif", isLast: true),
                  ]),

                  const SizedBox(height: 40),

                  // --- LOGOUT BUTTON ---
                  SizedBox(
                    width: double.infinity,
                    height: 58,
                    child: ElevatedButton(
                      onPressed: () => _showLogoutDialog(context, _logout),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: Colors.red,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                          side: BorderSide(color: Colors.red.shade100, width: 1.5),
                        ),
                      ),
                      child: Text("LOGOUT", style: GoogleFonts.poppins(fontWeight: FontWeight.w700, letterSpacing: 1.5)),
                    ),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- WIDGET HELPERS ---
  Widget _sectionLabel(String text) => Padding(
    padding: const EdgeInsets.only(left: 10, bottom: 10),
    child: Text(text, style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.indigo[300])),
  );

  Widget _buildMenuGroup(List<Widget> children) => Container(
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(25), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 20, offset: const Offset(0, 10))]),
    child: Column(children: children),
  );

  Widget _profileTile(IconData icon, String title, String value, {bool isLast = false, bool isAction = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: Colors.indigo.shade50, borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, size: 20, color: Colors.indigo),
          ),
          const SizedBox(width: 15),
          Text(title, style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey[800], fontWeight: FontWeight.w500)),
          const Spacer(),
          Text(value, style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.bold, color: isAction ? Colors.blue : Colors.black54)),
        ],
      ),
    );
  }

  void _showLogoutDialog(BuildContext context, VoidCallback onConfirm) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
        title: const Text("Konfirmasi Keluar"),
        content: const Text("Apakah Anda yakin ingin keluar?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text("Batal")),
          ElevatedButton(
            onPressed: () { Navigator.pop(dialogContext); onConfirm(); },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text("Keluar", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}