import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';
import '../models/restaurant.dart';
import '../providers/reservation_provider.dart';
import '../providers/user_provider.dart';
import '../utils/app_theme.dart';
import 'reservation_success_screen.dart';

class ReservationFormScreen extends StatefulWidget {
  final Restaurant restaurant;

  const ReservationFormScreen({super.key, required this.restaurant});

  @override
  State<ReservationFormScreen> createState() => _ReservationFormScreenState();
}

class _ReservationFormScreenState extends State<ReservationFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _noteController = TextEditingController();

  DateTime _selectedDate = DateTime.now();
  DateTime _focusedDate = DateTime.now();
  String? _selectedTime;
  int _guestCount = 2;

  final List<String> _allTimeSlots = [
    '09:00', '10:00', '11:00', '12:00', '13:00', '14:00',
    '15:00', '16:00', '17:00', '18:00', '19:00', '20:00', '21:00'
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _submitReservation() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Pilih waktu terlebih dahulu")));
      return;
    }

    final userProv = context.read<UserProvider>();
    final userId = userProv.currentUser?['id'] ?? '0';

    // Panggil provider untuk simpan ke database
    final result = await context.read<ReservationProvider>().addReservation(
          restaurant: widget.restaurant,
          date: _selectedDate,
          time: _selectedTime!,
          guestCount: _guestCount,
          customerName: _nameController.text,
          customerPhone: _phoneController.text,
          userId: userId, // Parameter baru yang tadi error
          note: _noteController.text.isEmpty ? null : _noteController.text,
        );

    if (mounted) {
      if (result['success'] == true) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => ReservationSuccessScreen(
              restaurant: widget.restaurant,
              date: _selectedDate,
              time: _selectedTime!,
              guestCount: _guestCount,
            ),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(result['message'])));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Reservasi')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            TextFormField(controller: _nameController, decoration: const InputDecoration(labelText: 'Nama Pemesan'), validator: (v) => v!.isEmpty ? 'Wajib diisi' : null),
            TextFormField(controller: _phoneController, decoration: const InputDecoration(labelText: 'No HP'), keyboardType: TextInputType.phone),
            const SizedBox(height: 20),
            const Text("Pilih Tanggal:"),
            TableCalendar(
              firstDay: DateTime.now(),
              lastDay: DateTime.now().add(const Duration(days: 30)),
              focusedDay: _focusedDate,
              selectedDayPredicate: (day) => isSameDay(_selectedDate, day),
              onDaySelected: (selected, focused) => setState(() => _selectedDate = selected),
            ),
            const SizedBox(height: 20),
            Wrap(
              spacing: 10,
              children: _allTimeSlots.map((time) => ChoiceChip(
                label: Text(time),
                selected: _selectedTime == time,
                onSelected: (selected) => setState(() => _selectedTime = time),
              )).toList(),
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: _submitReservation,
              child: const Text('Konfirmasi Reservasi'),
            ),
          ],
        ),
      ),
    );
  }
}