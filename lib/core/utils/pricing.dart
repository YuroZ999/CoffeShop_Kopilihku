import 'package:intl/intl.dart';

final NumberFormat _rupiah =
    NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

String formatRupiah(num value) => _rupiah.format(value);

/// Harga API tidak tersedia, jadi dibuat deterministik dari id menu.
int basePriceFor(int id) => 18000 + (id % 8) * 2000;

int sizeExtra(String size) => switch (size) {
      'M' => 5000,
      'L' => 9000,
      _ => 0,
    };

int unitPriceFor(int basePrice, String size) => basePrice + sizeExtra(size);

double ratingFor(int id) =>
    double.parse((4.5 + (id % 5) * 0.1).toStringAsFixed(1));

const int deliveryFee = 10000;
