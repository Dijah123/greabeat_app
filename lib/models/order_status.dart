enum OrderStatus {
  order_received,
  driver_searching,
  driver_accepted,
  driver_to_restaurant,
  driver_arrived,
  order_picked_up,
  on_the_way,
  delivered,
  cancelled,
}

/// Convert string Firestore → Enum
OrderStatus statusFromString(String status) {
  return OrderStatus.values.firstWhere(
    (e) => e.name == status,
    orElse: () => OrderStatus.order_received,
  );
}

/// Convert enum → readable text
String statusReadable(OrderStatus status) {
  switch (status) {
    case OrderStatus.order_received:
      return "Pesanan Diterima";

    case OrderStatus.driver_searching:
      return "Mencari Driver";

    case OrderStatus.driver_accepted:
      return "Driver Menerima";

    case OrderStatus.driver_to_restaurant:
      return "Driver Menuju Restoran";

    case OrderStatus.driver_arrived:
      return "Driver Tiba di Restoran";

    case OrderStatus.order_picked_up:
      return "Pesanan Diambil";

    case OrderStatus.on_the_way:
      return "Pesanan Dalam Perjalanan";

    case OrderStatus.delivered:
      return "Pesanan Selesai";

    case OrderStatus.cancelled:
      return "Pesanan Dibatalkan";
  }
}
