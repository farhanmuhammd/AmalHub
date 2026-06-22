import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import '../../../constants/colors.dart';

class SholatCard extends StatefulWidget {
  const SholatCard({Key? key}) : super(key: key);

  @override
  State<SholatCard> createState() => _SholatCardState();
}

class _SholatCardState extends State<SholatCard> {
  Map<String, String> _jadwalSholat = {};
  bool _isLoading = true;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _fetchJadwalSholat();
  }

  // Mengambil Data Jadwal Shalat untuk Kota Medan (ID Kota Medan di api.myquran.com adalah 1226)
  Future<void> _fetchJadwalSholat() async {
    final now = DateTime.now();
    final year = now.year;
    final month = now.month;
    final day = now.day;

    final url = Uri.parse('https://api.myquran.com/v2/sholat/jadwal/0228/$year/$month/$day');

    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final jadwal = data['data']['jadwal'];

        if (mounted) {
          setState(() {
            _jadwalSholat = {
              'Subuh': jadwal['subuh'],
              'Dzuhur': jadwal['dzuhur'],
              'Ashar': jadwal['ashar'],
              'Maghrib': jadwal['maghrib'],
              'Isya': jadwal['isya'],
            };
            _isLoading = false;
          });
        }
      } else {
        throw Exception('Gagal memuat data dari server');
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Gagal memuat jadwal shalat';
          _isLoading = false;
        });
      }
    }
  }

  // Fungsi untuk menentukan status waktu shalat (Sudah Lewat / Akan Datang)
  Map<String, dynamic> _getSholatStatus(String sholatTimeStr) {
    try {
      final now = DateTime.now();
      final timeFormat = DateFormat('HH:mm');
      
      // Parsing waktu shalat ke objek DateTime hari ini
      final parsedTime = timeFormat.parse(sholatTimeStr);
      final sholatDateTime = DateTime(now.year, now.month, now.day, parsedTime.hour, parsedTime.minute);

      if (now.isAfter(sholatDateTime)) {
        return {
          'status': 'Sudah Lewat',
          'color': Colors.white38, // Redup jika sudah lewat
          'badgeColor': Colors.grey[700],
          'textColor': Colors.white60,
        };
      } else {
        return {
          'status': 'Akan Datang',
          'color': Colors.white, // Terang jika belum lewat
          'badgeColor': Colors.orange[700],
          'textColor': Colors.white,
        };
      }
    } catch (e) {
      return {
        'status': '-',
        'color': Colors.white,
        'badgeColor': Colors.grey,
        'textColor': Colors.white,
      };
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(color: AppColors.primaryDark, borderRadius: BorderRadius.circular(16)),
        child: const Center(child: CircularProgressIndicator(color: Colors.white)),
      );
    }

    if (_errorMessage.isNotEmpty) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: AppColors.primaryDark, borderRadius: BorderRadius.circular(16)),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: Colors.orangeAccent),
            const SizedBox(width: 8),
            Text(_errorMessage, style: const TextStyle(color: Colors.white, fontSize: 13)),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primaryDark,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: AppColors.primaryDark.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header Card Lokasi
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(Icons.access_time, color: Colors.white70, size: 18),
                  SizedBox(width: 8),
                  Text(
                    'Jadwal Shalat Hari Ini',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: Colors.white.withOpacity(0.15), borderRadius: BorderRadius.circular(20)),
                child: const Row(
                  children: [
                    Icon(Icons.location_on, color: Colors.white, size: 12),
                    SizedBox(width: 4),
                    Text('Medan', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Divider(color: Colors.white12, height: 1),
          ),
          
          // List Semua Waktu Shalat
          Column(
            children: _jadwalSholat.entries.map((entry) {
              final sholatName = entry.key;
              final sholatTime = entry.value;
              final info = _getSholatStatus(sholatTime);

              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 6.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Nama Shalat dan Jam
                    Row(
                      children: [
                        Text(
                          sholatName,
                          style: TextStyle(
                            color: info['textColor'], 
                            fontWeight: info['status'] == 'Akan Datang' ? FontWeight.bold : FontWeight.normal,
                            fontSize: 14
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '—  $sholatTime',
                          style: TextStyle(color: info['textColor'], fontSize: 14, fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                    
                    // Badge Status penanda (Sudah Lewat / Akan Datang)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: info['badgeColor'],
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        info['status'],
                        style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                      ),
                    )
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}