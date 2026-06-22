import 'package:flutter/material.dart';
import '../../../constants/colors.dart';

class DonasiSuksesScreen extends StatelessWidget {
  final String amount;
  const DonasiSuksesScreen({Key? key, required this.amount}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(),
              // Icon Sukses Berhasil
              Center(
                child: Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.check_circle_rounded, color: Colors.green, size: 72),
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Donasi Berhasil Diterima!',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.textDark),
              ),
              const SizedBox(height: 8),
              Text(
                'Jazakumullah Khairan. Kontribusi Anda sebesar Rp $amount telah tercatat dalam sistem transparansi kas masjid.',
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.textGrey, fontSize: 14, height: 1.4),
              ),
              const SizedBox(height: 40),

              // Kartu Invoice Mini Ringkas
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.borderGrey),
                ),
                child: const Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Status', style: TextStyle(color: AppColors.textGrey, fontSize: 13)),
                        Text('SUKSES / BERHASIL', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 13)),
                      ],
                    ),
                    Divider(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Metode Pembayaran', style: TextStyle(color: AppColors.textGrey, fontSize: 13)),
                        Text('QRIS Otomatis', style: TextStyle(color: AppColors.textDark, fontWeight: FontWeight.w500, fontSize: 13)),
                      ],
                    ),
                  ],
                ),
              ),
              const Spacer(),

              // Tombol Kembali ke Beranda
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context); // Menutup halaman sukses dan kembali ke Main Nav Beranda
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('Kembali ke Beranda', style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}