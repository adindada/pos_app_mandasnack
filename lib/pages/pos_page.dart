import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; // Paket untuk format number
import 'history_page.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class POSPage extends StatefulWidget {
  const POSPage({super.key});

  @override
  State<POSPage> createState() => _POSPageState();
}

class _POSPageState extends State<POSPage> {
  final List<Map<String, dynamic>> menu = [
    {"nama": "Pie Buah", "harga": 2500},
    {"nama": "Soes Buah Kecil", "harga": 2500},
    {"nama": "Soes Buah Besar", "harga": 3000},
    {"nama": "Lumpur Surga Kecil", "harga": 2500},
    {"nama": "Lumpur Surga Besar", "harga": 3000},
    {"nama": "Talam Abon", "harga": 2500},
    {"nama": "Pudding Sutra", "harga": 3000},
    {"nama": "Pastel", "harga": 2500},
    {"nama": "Puding Regal", "harga": 5000},
    {"nama": "Risol Rogut", "harga": 2500},
    {"nama": "Lemper Ayam", "harga": 2500},
    {"nama": "Lemper Abon", "harga": 2500},
    {"nama": "Kroket Kentang", "harga": 2500},
    {"nama": "Arem-arem", "harga": 2500},
    {"nama": "Sosis Solo", "harga": 2500},
    {"nama": "Risol Mayo", "harga": 3000},
    {"nama": "Zebra Cake", "harga": 3500},
  ];

  final Map<String, int> keranjang = {};
  final TextEditingController namaCtrl = TextEditingController();
  final TextEditingController waktuCtrl = TextEditingController();
  DateTime? tanggalPesanan;
  Map<String, dynamic>? selectedMenu;

  // Format angka menjadi Rp dengan ribuan, misal Rp12,345
  final NumberFormat currencyFormat = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  // Font style konsisten semua teks
  final TextStyle fontStyle = const TextStyle(
    fontSize: 16,
    fontFamily: 'Roboto',
    color: Color(0xFF8B5E3C),
  );

  Future<void> showTanggalPicker() async {
    final now = DateTime.now();
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: tanggalPesanan ?? now,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 5),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF8B5E3C), // coklat di datepicker
              onPrimary: Colors.white,
              onSurface: Color(0xFF8B5E3C),
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFF8B5E3C),
              ),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        tanggalPesanan = picked;
      });
    }
  }

  void popupTambahQty() {
    if (selectedMenu == null) return;

    final TextEditingController qtyCtrl = TextEditingController(text: "1");
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(
          0xFF8B5E3C,
        ), // coklat sebagai background dialog
        title: Text(
          "Isi Jumlah Pesanan - ${selectedMenu!["nama"]}",
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontFamily: 'Roboto',
          ),
        ),
        content: TextField(
          controller: qtyCtrl,
          keyboardType: TextInputType.number,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontFamily: 'Roboto',
          ),
          decoration: const InputDecoration(
            labelText: "Jumlah",
            labelStyle: TextStyle(color: Colors.white),
            enabledBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: Colors.white),
            ),
            focusedBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: Colors.white),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              "Batal",
              style: TextStyle(color: Colors.white, fontSize: 16),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.white),
            onPressed: () {
              final qty = int.tryParse(qtyCtrl.text);
              if (qty != null && qty > 0) {
                setState(() {
                  final nama = selectedMenu!["nama"];
                  keranjang[nama] = (keranjang[nama] ?? 0) + qty;
                });
                Navigator.pop(context);
              }
            },
            child: Text(
              "Tambah",
              style: fontStyle.copyWith(
                color: const Color(0xFF8B5E3C),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void kurangiPesanan(String nama) {
    setState(() {
      if (keranjang[nama] != null && keranjang[nama]! > 1) {
        keranjang[nama] = keranjang[nama]! - 1;
      } else {
        keranjang.remove(nama);
      }
    });
  }

  int get total {
    int sum = 0;
    keranjang.forEach((key, qty) {
      final harga = menu.firstWhere((m) => m["nama"] == key)["harga"];
      sum += (harga as int) * qty;
    });
    return sum;
  }

  String formatTanggal(DateTime t) {
    return "${t.year}-${t.month.toString().padLeft(2, '0')}-${t.day.toString().padLeft(2, '0')}";
  }

  void validasiDanSimpan() {
    if (namaCtrl.text.isEmpty) {
      _showAlert('Mohon isi nama pemesan');
      return;
    }
    if (tanggalPesanan == null) {
      _showAlert('Mohon pilih tanggal pesanan');
      return;
    }
    if (waktuCtrl.text.isEmpty) {
      _showAlert('Mohon isi waktu pesanan');
      return;
    }
    if (keranjang.isEmpty) {
      _showAlert('Keranjang kosong, tambahkan minimal satu pesanan');
      return;
    }
    simpanTransaksi();
  }

  void _showAlert(String pesan) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          'Peringatan',
          style: fontStyle.copyWith(fontWeight: FontWeight.bold),
        ),
        content: Text(pesan, style: fontStyle),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(
              'OK',
              style: fontStyle.copyWith(
                color: const Color(0xFF8B5E3C),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Integrasi Firestore pada simpanTransaksi
  void simpanTransaksi() async {
    final tanggal = tanggalPesanan != null
        ? formatTanggal(tanggalPesanan!)
        : "";

    final transaksiData = {
      "nama": namaCtrl.text,
      "items": keranjang.entries
          .map(
            (e) => {
              "nama": e.key,
              "qty": e.value,
              "harga": menu.firstWhere((m) => m["nama"] == e.key)["harga"],
            },
          )
          .toList(),
      "total": total,
      "tanggal": tanggal,
      "jam": waktuCtrl.text,
      "status": "Belum Selesai",
      "createdAt": FieldValue.serverTimestamp(),
    };

    try {
      await FirebaseFirestore.instance
          .collection('transaksi')
          .add(transaksiData);

      setState(() {
        keranjang.clear();
        namaCtrl.clear();
        tanggalPesanan = null;
        waktuCtrl.clear();
        selectedMenu = null;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "Transaksi disimpan ke Firebase!",
            style: fontStyle.copyWith(color: Colors.white),
          ),
          backgroundColor: const Color(0xFF8B5E3C),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "Gagal menyimpan transaksi: $e",
            style: fontStyle.copyWith(color: Colors.white),
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Masukkan Data Pesanan",
          style: TextStyle(fontSize: 18, fontFamily: 'Roboto'),
        ),
        backgroundColor: const Color(0xFF8B5E3C), // Header coklat
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Input nama pemesan
            TextField(
              controller: namaCtrl,
              style: fontStyle,
              decoration: InputDecoration(
                labelText: "Nama Pemesan",
                labelStyle: fontStyle,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Tombol pilih tanggal pesanan, teks rata kiri dan warna coklat
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: showTanggalPicker,
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Color(0xFF8B5E3C)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 16,
                      ),
                    ),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        tanggalPesanan != null
                            ? "Tanggal Pesanan: ${formatTanggal(tanggalPesanan!)}"
                            : "Pilih Tanggal Pesanan",
                        style: fontStyle.copyWith(fontWeight: FontWeight.w500),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Input waktu pesanan manual
            TextField(
              controller: waktuCtrl,
              style: fontStyle,
              decoration: InputDecoration(
                labelText: "Waktu Pesanan (HH:MM)",
                labelStyle: fontStyle,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Dropdown menu dan tombol tambah dengan popup qty, tombol dan border coklat
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<Map<String, dynamic>>(
                    value: selectedMenu,
                    hint: Text("Pilih Menu", style: fontStyle),
                    items: menu.map((m) {
                      return DropdownMenuItem(
                        value: m,
                        child: Text(
                          "${m["nama"]} - ${currencyFormat.format(m["harga"])}",
                          style: fontStyle,
                        ),
                      );
                    }).toList(),
                    onChanged: (val) => setState(() => selectedMenu = val),
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF8B5E3C),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 16,
                    ),
                  ),
                  onPressed: popupTambahQty,
                  child: const Text(
                    "Tambah",
                    style: TextStyle(fontFamily: 'Roboto', fontSize: 16),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Tabel keranjang dengan header & font coklat, isi font & border coklat
            Expanded(
              child: SingleChildScrollView(
                child: DataTable(
                  headingRowColor: MaterialStateColor.resolveWith(
                    (states) => const Color(0xFF8B5E3C),
                  ),
                  headingTextStyle: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Roboto',
                    fontSize: 16,
                  ),
                  columns: const [
                    DataColumn(label: Text("Item")),
                    DataColumn(label: Text("Qty")),
                    DataColumn(label: Text("Subtotal")),
                    DataColumn(label: Text("Tanggal")),
                    DataColumn(label: Text("Waktu")),
                    DataColumn(label: Text("Aksi")),
                  ],
                  rows: keranjang.entries.map((e) {
                    final harga = menu.firstWhere(
                      (m) => m["nama"] == e.key,
                    )["harga"];
                    final subtotal = (harga as int) * e.value;
                    final tanggalTampil = tanggalPesanan != null
                        ? formatTanggal(tanggalPesanan!)
                        : "-";
                    final waktuTampil = waktuCtrl.text.isNotEmpty
                        ? waktuCtrl.text
                        : "-";

                    return DataRow(
                      cells: [
                        DataCell(Text(e.key, style: fontStyle)),
                        DataCell(Text("${e.value}", style: fontStyle)),
                        DataCell(
                          Text(
                            currencyFormat.format(subtotal),
                            style: fontStyle,
                          ),
                        ),
                        DataCell(Text(tanggalTampil, style: fontStyle)),
                        DataCell(Text(waktuTampil, style: fontStyle)),
                        DataCell(
                          IconButton(
                            icon: const Icon(
                              Icons.remove_circle,
                              color: Colors.red,
                            ),
                            onPressed: () => kurangiPesanan(e.key),
                          ),
                        ),
                      ],
                    );
                  }).toList(),
                ),
              ),
            ),

            // Divider dan bar total serta tombol simpan dengan warna coklat
            const Divider(height: 30, thickness: 1.5),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Total: ${currencyFormat.format(total)}",
                  style: fontStyle.copyWith(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF8B5E3C),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 16,
                    ),
                  ),
                  onPressed: validasiDanSimpan,
                  child: const Text(
                    "Simpan Transaksi",
                    style: TextStyle(fontFamily: 'Roboto', fontSize: 16),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
