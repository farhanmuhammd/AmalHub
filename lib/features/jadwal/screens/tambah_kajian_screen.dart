import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../constants/colors.dart';
import '../../jadwal/services/kajian_service.dart';

class TambahKajianScreen extends StatefulWidget {
  final String? documentId;
  final Map<String, dynamic>? kajian;

  const TambahKajianScreen({super.key, this.documentId, this.kajian});

  @override
  State<TambahKajianScreen> createState() => _TambahKajianScreenState();
}

class _TambahKajianScreenState extends State<TambahKajianScreen> {
  final _formKey = GlobalKey<FormState>();

  final titleController = TextEditingController();
  final speakerController = TextEditingController();
  final locationController = TextEditingController();
  final descriptionController = TextEditingController();

  DateTime? selectedDate;
  TimeOfDay? startTime;
  TimeOfDay? endTime;

  bool isLoading = false;

  String selectedCategory = 'Kajian Umum';

  final List<String> categories = [
    'Kajian Umum',
    'Kajian Muslimah',
    'Kajian Pemuda',
    'Kajian Anak',
    'Tahsin',
    'Tahfidz',
  ];

  Future<void> pickDate() async {
    final result = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2025),
      lastDate: DateTime(2035),
    );

    if (result != null) {
      setState(() {
        selectedDate = result;
      });
    }
  }

  Future<void> pickStartTime() async {
    final result = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (result != null) {
      setState(() {
        startTime = result;
      });
    }
  }

  Future<void> pickEndTime() async {
    final result = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (result != null) {
      setState(() {
        endTime = result;
      });
    }
  }

  String formatTime(TimeOfDay? time) {
    if (time == null) return '-';

    final now = DateTime.now();

    final dateTime = DateTime(
      now.year,
      now.month,
      now.day,
      time.hour,
      time.minute,
    );

    return DateFormat('HH:mm').format(dateTime);
  }

  Future<void> saveKajian() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (selectedDate == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Silakan pilih tanggal')));
      return;
    }

    if (startTime == null || endTime == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Silakan pilih jam kajian')));
      return;
    }

    try {
      setState(() {
        isLoading = true;
      });

      if (widget.documentId == null) {
        await KajianService().createKajian(
          title: titleController.text.trim(),
          speaker: speakerController.text.trim(),
          location: locationController.text.trim(),
          description: descriptionController.text.trim(),
          category: selectedCategory,
          date: DateFormat('yyyy-MM-dd').format(selectedDate!),
          startTime: formatTime(startTime),
          endTime: formatTime(endTime),
        );
      } else {
        await KajianService().updateKajian(
          id: widget.documentId!,
          title: titleController.text.trim(),
          speaker: speakerController.text.trim(),
          location: locationController.text.trim(),
          description: descriptionController.text.trim(),
          category: selectedCategory,
          date: DateFormat('yyyy-MM-dd').format(selectedDate!),
          startTime: formatTime(startTime),
          endTime: formatTime(endTime),
        );
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Jadwal kajian berhasil ditambahkan')),
      );

      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  void initState() {
    super.initState();

    if (widget.kajian != null) {
      titleController.text = widget.kajian!['title'] ?? '';

      speakerController.text = widget.kajian!['speaker'] ?? '';

      locationController.text = widget.kajian!['location'] ?? '';

      descriptionController.text = widget.kajian!['description'] ?? '';

      selectedCategory = widget.kajian!['category'] ?? 'Kajian Umum';

      selectedDate = DateTime.parse(widget.kajian!['date']);

      final start = widget.kajian!['startTime'].toString().split(':');

      startTime = TimeOfDay(
        hour: int.parse(start[0]),
        minute: int.parse(start[1]),
      );

      final end = widget.kajian!['endTime'].toString().split(':');

      endTime = TimeOfDay(hour: int.parse(end[0]), minute: int.parse(end[1]));
    }
  }

  Widget buildTextField({
    required String label,
    required TextEditingController controller,
    int maxLines = 1,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return '$label wajib diisi';
          }
          return null;
        },
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }

  @override
  void dispose() {
    titleController.dispose();
    speakerController.dispose();
    locationController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,

      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0.5,
        title: Text(
          widget.documentId == null
              ? 'Tambah Jadwal Kajian'
              : 'Edit Jadwal Kajian',
          style: TextStyle(
            color: AppColors.textDark,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),

      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              buildTextField(
                label: 'Judul Kajian',
                controller: titleController,
              ),

              buildTextField(
                label: 'Nama Pemateri',
                controller: speakerController,
              ),

              buildTextField(label: 'Lokasi', controller: locationController),

              DropdownButtonFormField<String>(
                value: selectedCategory,
                decoration: InputDecoration(
                  labelText: 'Kategori Kajian',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                items: categories.map((category) {
                  return DropdownMenuItem(
                    value: category,
                    child: Text(category),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    selectedCategory = value!;
                  });
                },
              ),

              const SizedBox(height: 16),

              InkWell(
                onTap: pickDate,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade400),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.calendar_month),
                      const SizedBox(width: 12),
                      Text(
                        selectedDate == null
                            ? 'Pilih Tanggal Kajian'
                            : DateFormat('dd MMMM yyyy').format(selectedDate!),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: pickStartTime,
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey.shade400),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          startTime == null
                              ? 'Jam Mulai'
                              : formatTime(startTime),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(width: 12),

                  Expanded(
                    child: InkWell(
                      onTap: pickEndTime,
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey.shade400),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          endTime == null ? 'Jam Selesai' : formatTime(endTime),
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              buildTextField(
                label: 'Deskripsi Kajian',
                controller: descriptionController,
                maxLines: 4,
              ),

              const SizedBox(height: 24),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: isLoading ? null : saveKajian,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text(
                          'Simpan Jadwal',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
