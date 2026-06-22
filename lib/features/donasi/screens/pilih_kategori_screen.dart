import 'package:flutter/material.dart';
import '../../../constants/colors.dart';
import 'masukkan_nominal_screen.dart';

class PilihKategoriScreen extends StatelessWidget {
  const PilihKategoriScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0.5,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textDark),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Pilih Kategori Donasi', style: TextStyle(color: AppColors.textDark, fontWeight: FontWeight.bold, fontSize: 16)),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Pilih program kebaikan yang ingin Anda bantu hari ini:',
            style: TextStyle(color: AppColors.textGrey, fontSize: 14),
          ),
          const SizedBox(height: 20),
          _buildCategoryCard(context, 'Infaq Operasional Masjid', 'Bantuan pemeliharaan AC, listrik, kebersihan, dan kenyamanan ibadah.', Icons.mosque_outlined),
          _buildCategoryCard(context, 'Sedekah Anak Yatim & Dhuafa', 'Pemberian santunan sembako dan beasiswa pendidikan berkala.', Icons.volunteer_activism_outlined),
          _buildCategoryCard(context, 'Dana Sosial & Tanggap Bencana', 'Solidaritas untuk pembiayaan kesehatan jamaah sakit & musibah.', Icons.health_and_safety_outlined),
          _buildCategoryCard(context, 'Pembangunan Fasilitas / Wakaf', 'Perluasan area shaft sholat dan renovasi tempat wudhu.', Icons.handyman_outlined),
        ],
      ),
    );
  }

  Widget _buildCategoryCard(BuildContext context, String title, String subtitle, IconData icon) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderGrey),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: CircleAvatar(
          radius: 24,
          backgroundColor: AppColors.primary.withOpacity(0.1),
          child: Icon(icon, color: AppColors.primary, size: 24),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.textDark)),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(subtitle, style: const TextStyle(color: AppColors.textGrey, fontSize: 12, height: 1.3)),
        ),
        trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 16, color: AppColors.textGrey),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => MasukkanNominalScreen(categoryTitle: title)),
          );
        },
      ),
    );
  }
}