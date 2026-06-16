import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/reservation_provider.dart';
import '../utils/app_theme.dart';
import '../utils/formatters.dart';

class ReservationListScreen extends StatelessWidget {
  const ReservationListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final reservations = context.watch<ReservationProvider>().reservations;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Reservasi Saya',
            style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: SafeArea(
        child: reservations.isEmpty
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.calendar_month_outlined,
                        size: 70, color: Colors.grey[300]),
                    const SizedBox(height: 16),
                    const Text(
                      'Belum ada reservasi',
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Reservasi yang Anda buat akan muncul di sini',
                      style: TextStyle(
                          fontSize: 13, color: AppColors.textSecondary),
                    ),
                  ],
                ),
              )
            : ListView.builder(
                padding: const EdgeInsets.all(20),
                itemCount: reservations.length,
                itemBuilder: (context, index) {
                  final r = reservations[index];
                  Color statusColor;
                  switch (r.status) {
                    case 'Dikonfirmasi':
                      statusColor = AppColors.secondary;
                      break;
                    case 'Dibatalkan':
                      statusColor = AppColors.error;
                      break;
                    default:
                      statusColor = AppColors.star;
                  }

                  return Container(
                    margin: const EdgeInsets.only(bottom: 14),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: Image.network(
                                r.restaurantImage,
                                width: 56,
                                height: 56,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => Container(
                                  width: 56,
                                  height: 56,
                                  color: Colors.grey[200],
                                  child: const Icon(Icons.restaurant,
                                      color: Colors.grey),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    r.restaurantName,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 15),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${Formatters.shortDate(r.date)} • ${r.time}',
                                    style: const TextStyle(
                                        fontSize: 12,
                                        color: AppColors.textSecondary),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: statusColor.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                r.status,
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: statusColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const Divider(height: 20),
                        _detailRow(Icons.people_outline, 'Jumlah tamu',
                            '${r.guestCount} orang'),
                        const SizedBox(height: 6),
                        _detailRow(
                            Icons.person_outline, 'Atas nama', r.customerName),
                        const SizedBox(height: 6),
                        _detailRow(
                            Icons.phone_outlined, 'No. telepon', r.customerPhone),
                        if (r.note != null) ...[
                          const SizedBox(height: 6),
                          _detailRow(Icons.edit_note, 'Catatan', r.note!),
                        ],
                        if (r.status != 'Dibatalkan') ...[
                          const SizedBox(height: 12),
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton.icon(
                              onPressed: () {
                                _showCancelDialog(context, r.id);
                              },
                              icon: const Icon(Icons.close,
                                  size: 16, color: AppColors.error),
                              label: const Text(
                                'Batalkan',
                                style: TextStyle(color: AppColors.error),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  );
                },
              ),
      ),
    );
  }

  Widget _detailRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: AppColors.textSecondary),
        const SizedBox(width: 8),
        Text('$label: ', style: const TextStyle(fontSize: 13)),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
          ),
        ),
      ],
    );
  }

  void _showCancelDialog(BuildContext context, String reservationId) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Batalkan Reservasi?'),
        content: const Text(
            'Apakah Anda yakin ingin membatalkan reservasi ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Tidak'),
          ),
          TextButton(
            onPressed: () {
              context
                  .read<ReservationProvider>()
                  .cancelReservation(reservationId);
              Navigator.pop(ctx);
            },
            child: const Text('Ya, Batalkan',
                style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
  }
}
