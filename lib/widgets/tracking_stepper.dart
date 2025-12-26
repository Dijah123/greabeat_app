import 'package:flutter/material.dart';

class TrackingStepper extends StatelessWidget {
  final String status;

  const TrackingStepper({Key? key, required this.status}) : super(key: key);

  int _currentIndex() {
    const orderSteps = [
      "order_received", // Pesanan Diterima
      "preparing", // Pesanan Sedang Dibuat
      "ready", // Pesanan Selesai
      "on_the_way", // Pesanan Diantar
      "delivered", // Selesai
    ];
    return orderSteps.indexOf(status);
  }

  @override
  Widget build(BuildContext context) {
    final current = _currentIndex();

    const titles = [
      "Pesanan Diterima",
      "Pesanan Sedang Dibuat",
      "Pesanan Selesai",
      "Pesanan Diantar",
      "Selesai",
    ];

    return Column(
      children: List.generate(titles.length, (i) {
        final active = current >= 0 && i <= current;
        final nextActive = current >= 0 && i < current;

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Circle + Animated line
            Column(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 400),
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    color: active
                        ? const Color(0xff4C33E0)
                        : Colors.grey.shade300,
                    shape: BoxShape.circle,
                  ),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 400),
                    child: active
                        ? const Icon(
                            Icons.check,
                            key: ValueKey('check'),
                            color: Colors.white,
                            size: 14,
                          )
                        : const SizedBox.shrink(key: ValueKey('empty')),
                  ),
                ),
                if (i != titles.length - 1)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 400),
                    width: 4,
                    height: 50,
                    color: nextActive
                        ? const Color(0xff4C33E0)
                        : Colors.grey.shade300,
                  ),
              ],
            ),
            const SizedBox(width: 12),
            Expanded(
              child: AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 400),
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: active ? FontWeight.bold : FontWeight.normal,
                  color: active ? const Color(0xff4C33E0) : Colors.grey,
                ),
                child: Text(titles[i]),
              ),
            ),
          ],
        );
      }),
    );
  }
}
