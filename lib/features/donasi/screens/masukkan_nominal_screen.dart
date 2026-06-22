import 'package:flutter/material.dart';
import '../../../constants/colors.dart';
import 'tampilkan_qris_screen.dart';

class MasukkanNominalScreen extends StatefulWidget {
  final String categoryTitle;
  const MasukkanNominalScreen({Key? key, required this.categoryTitle}) : super(key: key);

  @override
  State<MasukkanNominalScreen> createState() => _MasukkanNominalScreenState();
}

class _MasukkanNominalScreenState extends State<MasukkanNominalScreen> {
  final TextEditingController _amountController = TextEditingController(text: '50.000');

  void _selectPreset(String amount) {
    setState(() {
      _amountController.text = amount;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0.5,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textDark),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Masukkan Nominal', style: TextStyle(color: AppColors.textDark, fontWeight: FontWeight.bold, fontSize: 16)),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('KATEGORI YANG DIPILIH', style: TextStyle(color: AppColors.textGrey, fontSize: 11, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Text(widget.categoryTitle, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.primary)),
            const Divider(height: 32),
            
            const Text('Jumlah Donasi (Rp)', textAlign: TextAlign.center, style: TextStyle(color: AppColors.textGrey, fontWeight: FontWeight.w500)),
            const SizedBox(height: 12),
            
            // Input Nominal Besar
            TextField(
              controller: _amountController,
              textAlign: TextAlign.center,
              keyboardType: TextInputType.number,
              style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: AppColors.textDark),
              decoration: const InputDecoration(
                border: InputBorder.none,
                hintText: '0',
              ),
            ),
            const SizedBox(height: 32),

            // Pilihan Instan Grid
            GridView.count(
              shrinkWrap: true,
              crossAxisCount: 3,
              childAspectRatio: 2.2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              children: [
                _buildPresetButton('10.000'),
                _buildPresetButton('25.000'),
                _buildPresetButton('50.000'),
                _buildPresetButton('100.000'),
                _buildPresetButton('200.000'),
                _buildPresetButton('500.000'),
              ],
            ),
            const Spacer(),

            // Tombol Lanjut ke QRIS
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => TampilkanQrisScreen(
                      categoryTitle: widget.categoryTitle,
                      amount: _amountController.text,
                    ),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Lanjutkan Pembayaran', style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold)),
                  SizedBox(width: 8),
                  Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 18),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPresetButton(String amount) {
    bool isSelected = _amountController.text == amount;
    return OutlinedButton(
      onPressed: () => _selectPreset(amount),
      style: OutlinedButton.styleFrom(
        backgroundColor: isSelected ? AppColors.primary : Colors.transparent,
        side: BorderSide(color: isSelected ? AppColors.primary : AppColors.borderGrey),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      child: Text(
        'Rp $amount',
        style: TextStyle(
          fontSize: 12, 
          fontWeight: FontWeight.bold, 
          color: isSelected ? Colors.white : AppColors.textDark,
        ),
      ),
    );
  }
}