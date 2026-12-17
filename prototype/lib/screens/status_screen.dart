import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:stocrm_mobile_app/data/mock.dart';
import 'package:stocrm_mobile_app/theme.dart';
import 'package:stocrm_mobile_app/widgets/app_page_scaffold.dart';
import 'package:stocrm_mobile_app/widgets/booking_actions.dart';

class StatusScreen extends StatelessWidget {
  const StatusScreen({super.key, required this.store, this.visit});
  final MockStore store;
  final Visit? visit;

  @override
  Widget build(BuildContext context) {
    final ready = store.visits.where((v) => v.isReady);
    final current = visit ?? (ready.isEmpty ? store.readinessVisit : ready.first);
    final car = _carFor(store, current);
    final works = (current?.works ?? const <String>[]).where((w) => !_noise(w)).toList();
    final parts = (current?.parts ?? const <String>[]).where((w) => !_noise(w)).toList();
    final when = current == null ? null : DateFormat('d MMMM, HH:mm', 'ru').format(current.when);
    return AppPageScaffold(
      store: store,
      title: 'Статус автомобиля',
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: vagRed,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    car?.title ?? ((current?.carPlate.trim().isNotEmpty ?? false) ? current!.carPlate : 'Автомобиль'),
                    style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800),
                  ),
                  if (car != null && car.plate.trim().isNotEmpty)
                    Text(car.plate, style: TextStyle(color: Colors.white.withValues(alpha: 0.85))),
                  const SizedBox(height: 10),
                  Text(
                    _headline(current),
                    style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                  if (when != null) ...[
                    const SizedBox(height: 4),
                    Text(when, style: TextStyle(color: Colors.white.withValues(alpha: 0.9), fontSize: 13)),
                  ],
                  if (current != null && current.branchName.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(current.branchName, style: TextStyle(color: Colors.white.withValues(alpha: 0.9), fontSize: 13)),
                  ],
                ],
              ),
            ),
          ),
          if (current != null && _isAppointment(current)) ...[
            const SizedBox(height: 12),
            BookingManageButtons(store: store, visit: current),
          ],
          if (works.isNotEmpty) ...[
            const SizedBox(height: 16),
            const Text('Что делаем', style: TextStyle(fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            for (final line in works)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(line),
              ),
          ],
          if (parts.isNotEmpty) ...[
            const SizedBox(height: 12),
            const Text('Запчасти', style: TextStyle(fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            for (final line in parts)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(line),
              ),
          ],
        ],
      ),
    );
  }
}

Vehicle? _carFor(MockStore store, Visit? visit) {
  final id = visit?.carProfileId;
  if (id != null) {
    for (final car in store.cars) {
      if (int.tryParse(car.id) == id) return car;
    }
    return null;
  }
  if (visit == null) return store.activeCar;
  final plate = visit.carPlate.trim().toLowerCase();
  if (plate.isEmpty) return store.activeCar;
  final matches = store.cars.where((car) => car.plate.trim().toLowerCase() == plate).toList();
  return matches.length == 1 ? matches.first : null;
}

bool _isAppointment(Visit visit) {
  final s = visit.status.toLowerCase();
  return visit.canManageBooking && (visit.stage == 'booked' || s.contains('записан'));
}

bool _noise(String line) {
  final n = line.toLowerCase();
  return n.startsWith('сумма заказа') ||
      n.startsWith('работы по сделке') ||
      n.startsWith('оплата:') ||
      n.startsWith('пробег:') ||
      n.contains('состав работ в crm');
}

String _headline(Visit? visit) {
  if (visit == null) return 'Сейчас машина не в сервисе';
  final s = visit.status.toLowerCase();
  if (s.contains('отказ') || s.contains('мусор') || s.contains('отмен')) return 'Заявка закрыта';
  if (s.contains('готов') && !s.contains('успешн')) return 'Машина готова, можно забирать';
  if (s.contains('выполнен') || s.contains('успешн')) return 'Работы выполнены';
  if (s.contains('работ')) return 'Авто в работе';
  if (s.contains('записан')) return 'Вы записаны';
  if (s.contains('неразобр')) return 'Заявку получили. Сервис ещё не взял её в работу';
  if (visit.status.trim().isEmpty) return 'Статус уточняется';
  return visit.status.trim();
}
