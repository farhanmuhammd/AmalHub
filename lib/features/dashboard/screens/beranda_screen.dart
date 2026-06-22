import 'package:amalhub/features/dashboard/screens/jadwal_screen.dart';
import 'package:flutter/material.dart';
import '../../../constants/colors.dart';
import '../widgets/menu_icon_button.dart';
import '../widgets/sholat_card.dart';
import 'keuangan_screen.dart';
import '../../donasi/screens/pilih_kategori_screen.dart';
import '../../donasi/aktivitas_donasi_screen.dart';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';

class BerandaScreen extends StatefulWidget {
  const BerandaScreen({Key? key}) : super(key: key);

  @override
  State<BerandaScreen> createState() => _BerandaScreenState();
}

class _BerandaScreenState extends State<BerandaScreen> {
  String userName = '';

  double totalSaldo = 0;
  double totalPemasukan = 0;
  double totalPengeluaran = 0;

  Map<String, dynamic>? nearestKajian;
  List<Map<String, dynamic>> todayKajian = [];

  Future<void> loadDashboard() async {
    await loadUser();
    await loadKeuangan();
    await loadNearestKajian();
    await loadTodayKajian();

    if (mounted) {
      setState(() {});
    }
  }

  Future<void> loadUser() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;

    if (uid == null) return;

    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .get();

    if (doc.exists) {
      userName = doc.data()?['name'] ?? '';
    }
  }

  Future<void> loadKeuangan() async {
    final snapshot = await FirebaseFirestore.instance
        .collection('transactions')
        .get();

    double pemasukan = 0;
    double pengeluaran = 0;

    for (final doc in snapshot.docs) {
      final data = doc.data();

      final amount = (data['amount'] as num? ?? 0).toDouble();

      if (data['type'] == 'income') {
        pemasukan += amount;
      }

      if (data['type'] == 'expense') {
        pengeluaran += amount;
      }
    }

    totalPemasukan = pemasukan;
    totalPengeluaran = pengeluaran;
    totalSaldo = pemasukan - pengeluaran;
  }

  Future<void> loadNearestKajian() async {
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());

    final snapshot = await FirebaseFirestore.instance
        .collection('kajian')
        .where('date', isGreaterThanOrEqualTo: today)
        .orderBy('date')
        .limit(1)
        .get();

    if (snapshot.docs.isNotEmpty) {
      nearestKajian = snapshot.docs.first.data();
    }
  }

  Future<void> loadTodayKajian() async {
    try {
      final today = DateFormat('yyyy-MM-dd').format(DateTime.now());

      final snapshot = await FirebaseFirestore.instance
          .collection('kajian')
          .where('date', isEqualTo: today)
          .get();

      todayKajian = snapshot.docs.map((e) => e.data()).toList();
    } catch (e) {
      print(e);
    }
  }

  String formatCurrency(num value) {
    return NumberFormat.currency(symbol: 'Rp ', decimalDigits: 0).format(value);
  }

  @override
  void initState() {
    super.initState();
    loadDashboard();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50] ?? const Color(0xFFFAFAFA),
      body: RefreshIndicator(
        onRefresh: loadDashboard,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header Profil Ringkas & Notifikasi
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 22,
                        backgroundColor: AppColors.primary,
                        child: Icon(Icons.person, color: Colors.white),
                      ),
                      SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Selamat datang,',
                            style: TextStyle(
                              color: AppColors.textGrey,
                              fontSize: 12,
                            ),
                          ),
                          Text(
                            userName.isEmpty ? 'Pengguna' : userName,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: AppColors.textDark,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  IconButton(
                    icon: const Badge(
                      label: Text('2', style: TextStyle(fontSize: 10)),
                      child: Icon(
                        Icons.notifications_none,
                        color: AppColors.textDark,
                        size: 28,
                      ),
                    ),
                    onPressed: () {},
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Widget Hitung Mundur Sholat
              const SholatCard(),
              const SizedBox(height: 24),

              // Card Ringkasan Transparansi Keuangan
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.borderGrey),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.02),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Total Saldo Kas Masjid',
                      style: TextStyle(color: AppColors.textGrey, fontSize: 13),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      formatCurrency(totalSaldo),
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(
                          Icons.verified,
                          color: Colors.green,
                          size: 14,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Diperbarui 10 menit yang lalu',
                          style: TextStyle(
                            color: Colors.green[700],
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 14),
                      child: Divider(),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _buildMiniFinanceInfo(
                          Icons.arrow_downward,
                          'Pemasukan',
                          formatCurrency(totalPemasukan),
                          Colors.green,
                        ),
                        _buildMiniFinanceInfo(
                          Icons.arrow_upward,
                          'Pengeluaran',
                          formatCurrency(totalPengeluaran),
                          Colors.red,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),

              // Bagian Menu Fitur Utama
              const Text(
                'Menu Utama',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  MenuIconButton(
                    icon: Icons.favorite_outline,
                    label: 'Kirim Donasi',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const PilihKategoriScreen(),
                        ),
                      );
                    },
                  ),
                  MenuIconButton(
                    icon: Icons.calendar_month_outlined,
                    label: 'Jadwal Kajian',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const JadwalScreen()),
                      );
                    },
                  ),
                  MenuIconButton(
                    icon: Icons.analytics_outlined,
                    label: 'Laporan Kas',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const KeuanganScreen(),
                        ),
                      );
                    },
                  ),
                  MenuIconButton(
                    icon: Icons.volunteer_activism_outlined,
                    label: 'Aktivitas',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AktivitasDonasiScreen(),
                        ),
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: 28),

              // Banner / Informasi Tambahan Akhir
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.primary, AppColors.primaryDark],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, color: Colors.white, size: 24),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        nearestKajian == null
                            ? 'Belum ada jadwal kajian terdekat'
                            : '${nearestKajian!['title']} bersama ${nearestKajian!['speaker']}',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              const Text(
                'Jadwal Kajian Hari Ini',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textDark,
                ),
              ),

              const SizedBox(height: 12),

              if (todayKajian.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.borderGrey),
                  ),
                  child: const Text(
                    'Belum ada jadwal kajian hari ini',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.textGrey),
                  ),
                ),

              ...todayKajian.map((kajian) => _buildTodayKajianCard(kajian)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMiniFinanceInfo(
    IconData icon,
    String label,
    String amount,
    Color color,
  ) {
    return Row(
      children: [
        CircleAvatar(
          radius: 14,
          backgroundColor: color.withOpacity(0.1),
          child: Icon(icon, color: color, size: 14),
        ),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(color: AppColors.textGrey, fontSize: 11),
            ),
            Text(
              amount,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: AppColors.textDark,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildTodayKajianCard(Map<String, dynamic> kajian) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderGrey),
      ),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.menu_book, color: AppColors.primary),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  kajian['title']?.toString() ?? '-',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  kajian['speaker']?.toString() ?? '-',
                  style: const TextStyle(
                    color: AppColors.textGrey,
                    fontSize: 12,
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  '${kajian['startTime']?.toString() ?? '-'} - ${kajian['endTime']?.toString() ?? '-'}',
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
