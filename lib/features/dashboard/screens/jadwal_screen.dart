import 'package:amalhub/features/jadwal/screens/tambah_kajian_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../constants/colors.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class JadwalScreen extends StatefulWidget {
  const JadwalScreen({Key? key}) : super(key: key);

  @override
  State<JadwalScreen> createState() => _JadwalScreenState();
}

class _JadwalScreenState extends State<JadwalScreen> {
  List<Map<String, String>> _daysInMonth = [];
  bool _isLoadingCalendar = true;
  int _selectedDayIndex = 0;
  String _currentMonthYear = '';
  String _selectedDateString = '';

  String userRole = '';
  bool isLoadingRole = true;
  bool isAdmin = false;

  @override
  void initState() {
    super.initState();
    loadUserRole();
    _generateCalendar();
  }

  Future<void> loadUserRole() async {
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;

      if (uid == null) return;

      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .get();

      if (doc.exists) {
        setState(() {
          isAdmin = doc.data()?['role'] == 'admin';
        });
      }

      setState(() {
        isLoadingRole = false;
      });
    } catch (e) {
      print(e);
    }
  }

  // Fungsi untuk menyusun kalender berdasarkan bulan & tahun saat ini secara dinamis
  Future<void> _generateCalendar() async {
    final now = DateTime.now();
    final List<String> bulanIndonesia = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];

    final formatterDate = DateFormat('yyyy-MM-dd');
    final String currentMonthYear =
        '${bulanIndonesia[now.month - 1]} ${now.year}';

    // List nama hari pendek dalam bahasa Indonesia
    final List<String> namaHari = [
      'Sen',
      'Sel',
      'Rab',
      'Kam',
      'Jum',
      'Sab',
      'Aha',
    ];

    List<Map<String, String>> tempDays = [];

    // Mencari jumlah hari dalam bulan berjalan
    int totalDays = DateUtils.getDaysInMonth(now.year, now.month);

    for (int i = 1; i <= totalDays; i++) {
      final urutanHari = DateTime(now.year, now.month, i);
      // weekday bernilai 1 (Senin) sampai 7 (Minggu)
      String hariShort = namaHari[urutanHari.weekday - 1];

      tempDays.add({
        'day': hariShort,
        'date': i.toString(),
        'fullDate': formatterDate.format(urutanHari),
      });
    }

    setState(() {
      _daysInMonth = tempDays;
      _currentMonthYear = currentMonthYear;
      // Set default index ke hari ini (tanggal sekarang - 1)
      _selectedDayIndex = now.day - 1;
      _selectedDateString =
          '${_daysInMonth[_selectedDayIndex]['date']} ${bulanIndonesia[now.month - 1]}';
      _isLoadingCalendar = false;
    });
  }

  void _onDaySelected(int index) {
    setState(() {
      _selectedDayIndex = index;
      _selectedDateString = '${_daysInMonth[index]['date']} Mei';
    });
    // TIPS: Di sini kamu bisa memanggil fungsi _fetchKajianByDate(_daysInMonth[index]['fullDate'])
    // jika nanti backend / database kajianmu sudah siap!
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0.5,
        title: const Text(
          'Jadwal & Kalender Kajian',
          style: TextStyle(
            color: AppColors.textDark,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        centerTitle: true,
        actions: [
          if (isAdmin)
            IconButton(
              icon: const Icon(
                Icons.add_circle_outline,
                color: AppColors.primary,
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const TambahKajianScreen()),
                );
              },
            ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 1. Bagian Header Kalender Horizontal dari API
          Container(
            color: AppColors.background,
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _isLoadingCalendar ? 'Memuat...' : _currentMonthYear,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textDark,
                      ),
                    ),
                    const Icon(
                      Icons.calendar_today_rounded,
                      size: 18,
                      color: AppColors.primary,
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                _isLoadingCalendar
                    ? const SizedBox(
                        height: 70,
                        child: Center(child: CircularProgressIndicator()),
                      )
                    : SizedBox(
                        height: 70,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: _daysInMonth.length,
                          // Mengatur agar list otomatis scroll ke tanggal hari ini saat pertama dibuka
                          controller: ScrollController(
                            initialScrollOffset: _selectedDayIndex * 60.0 >= 0
                                ? _selectedDayIndex * 50.0
                                : 0,
                          ),
                          itemBuilder: (context, index) {
                            bool isSelected = _selectedDayIndex == index;
                            return GestureDetector(
                              onTap: () => _onDaySelected(index),
                              child: Container(
                                width: 48,
                                margin: const EdgeInsets.only(right: 12),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? AppColors.primary
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: isSelected
                                        ? AppColors.primary
                                        : AppColors.borderGrey,
                                  ),
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      _daysInMonth[index]['day']!,
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: isSelected
                                            ? Colors.white70
                                            : AppColors.textGrey,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      _daysInMonth[index]['date']!,
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.bold,
                                        color: isSelected
                                            ? Colors.white
                                            : AppColors.textDark,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // 2. Daftar List Kajian Disesuaikan Tanggal
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Agenda Kajian Pada Tanggal',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textDark,
                      ),
                    ),
                    Text(
                      _selectedDateString,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Konten simulasi data dinamis berdasarkan tanggal yang dipilih
                _buildKajianFirestore(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildJadwalCard({
    required String time,
    required String title,
    required String speaker,
    required String location,
    required String tag,
    required Color tagColor,
    String? documentId,
    Map<String, dynamic>? kajian,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderGrey),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.access_time_filled,
                          size: 14,
                          color: AppColors.textGrey,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          time,
                          style: const TextStyle(
                            color: AppColors.textGrey,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: tagColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        tag,
                        style: TextStyle(
                          color: tagColor,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textDark,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Icon(
                      Icons.person_pin_rounded,
                      size: 16,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      speaker,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textDark,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(
                      Icons.location_on_rounded,
                      size: 16,
                      color: Colors.redAccent,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      location,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textGrey,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Container(
            decoration: const BoxDecoration(
              color: Color(0xFFF9FAFB),
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(16)),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Terbuka untuk Umum',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.green,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (isAdmin)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(
                          Icons.delete_outline,
                          color: Colors.red,
                        ),
                        onPressed: documentId == null
                            ? null
                            : () async {
                                await FirebaseFirestore.instance
                                    .collection('kajian')
                                    .doc(documentId)
                                    .delete();
                              },
                      ),

                      IconButton(
                        icon: const Icon(
                          Icons.edit_outlined,
                          color: Colors.orange,
                        ),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => TambahKajianScreen(
                                documentId: documentId,
                                kajian: kajian,
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKajianFirestore() {
    final selectedDate = _daysInMonth[_selectedDayIndex]['fullDate'];

    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('kajian')
          .where('date', isEqualTo: selectedDate)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return Container(
            padding: const EdgeInsets.all(24),
            child: const Center(
              child: Column(
                children: [
                  Icon(Icons.event_busy, size: 48, color: AppColors.textGrey),
                  SizedBox(height: 12),
                  Text(
                    'Belum ada jadwal kajian',
                    style: TextStyle(color: AppColors.textGrey),
                  ),
                ],
              ),
            ),
          );
        }

        return Column(
          children: snapshot.data!.docs.map((doc) {
            final data = doc.data() as Map<String, dynamic>;

            Color tagColor = AppColors.primary;

            switch (data['category']) {
              case 'Kajian Muslimah':
                tagColor = Colors.purple;
                break;

              case 'Kajian Pemuda':
                tagColor = Colors.orange;
                break;

              case 'Tahsin':
                tagColor = Colors.green;
                break;
            }

            return _buildJadwalCard(
              documentId: doc.id,
              kajian: data,
              time: '${data['startTime']} - ${data['endTime']}',
              title: data['title'] ?? '',
              speaker: data['speaker'] ?? '',
              location: data['location'] ?? '',
              tag: data['category'] ?? '',
              tagColor: tagColor,
            );
          }).toList(),
        );
      },
    );
  }
}
