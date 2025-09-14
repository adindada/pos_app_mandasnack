import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  final NumberFormat currencyFormat = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  void editTransaksi(DocumentSnapshot doc) {
    final t = doc.data()! as Map<String, dynamic>;
    final TextEditingController namaCtrl = TextEditingController(
      text: t["nama"],
    );
    String status = t["status"];

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setStateDialog) => AlertDialog(
          backgroundColor: const Color(0xFF8B5E3C),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text(
            "Edit Transaksi",
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: namaCtrl,
                decoration: const InputDecoration(
                  labelText: "Nama Pemesan",
                  labelStyle: TextStyle(color: Colors.white),
                  enabledBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: Colors.white),
                  ),
                  focusedBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: Colors.white),
                  ),
                ),
                style: const TextStyle(color: Colors.white),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: status,
                dropdownColor: const Color(0xFF8B5E3C),
                items: ["Belum Selesai", "Selesai"]
                    .map(
                      (e) => DropdownMenuItem(
                        value: e,
                        child: Text(
                          e,
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (val) =>
                    setStateDialog(() => status = val ?? status),
                decoration: const InputDecoration(
                  labelText: "Status",
                  labelStyle: TextStyle(color: Colors.white),
                  enabledBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: Colors.white),
                  ),
                  focusedBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: Colors.white),
                  ),
                ),
                style: const TextStyle(color: Colors.white),
              ),
            ],
          ),
          actionsPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 8,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Batal", style: TextStyle(color: Colors.white)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: const Color(0xFF8B5E3C),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: () async {
                await FirebaseFirestore.instance
                    .collection('transaksi')
                    .doc(doc.id)
                    .update({"nama": namaCtrl.text, "status": status});
                Navigator.pop(context);
              },
              child: const Text("Simpan"),
            ),
          ],
        ),
      ),
    );
  }

  void deleteTransaksi(String docId) async {
    await FirebaseFirestore.instance
        .collection('transaksi')
        .doc(docId)
        .delete();
  }

  Widget buildCell(String text, {bool isHeader = false}) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.white, width: 1),
        color: isHeader ? const Color(0xFF8B5E3C) : Colors.transparent,
      ),
      padding: const EdgeInsets.all(8),
      child: Text(
        text,
        style: TextStyle(
          color: isHeader ? Colors.white : const Color(0xFF8B5E3C),
          fontWeight: isHeader ? FontWeight.bold : FontWeight.normal,
          fontSize: 14,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final minTableWidth = MediaQuery.of(context).size.width * 1.1;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Riwayat Transaksi"),
        backgroundColor: const Color(0xFF8B5E3C),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('transaksi')
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final docs = snapshot.data!.docs;
          if (docs.isEmpty) {
            return Container(
              height: MediaQuery.of(context).size.height * 0.7,
              alignment: Alignment.center,
              color: Colors.white,
              child: const Text(
                "Belum ada data transaksi",
                style: TextStyle(fontSize: 18, color: Color(0xFF8B5E3C)),
              ),
            );
          }
          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Container(
              width: minTableWidth,
              color: const Color(0xFF8B5E3C),
              child: SingleChildScrollView(
                scrollDirection: Axis.vertical,
                child: Column(
                  children: [
                    Table(
                      border: TableBorder.all(color: Colors.white, width: 1),
                      defaultVerticalAlignment:
                          TableCellVerticalAlignment.middle,
                      columnWidths: const {
                        0: FlexColumnWidth(2),
                        1: FlexColumnWidth(1.5),
                        2: FlexColumnWidth(1.5),
                        3: FlexColumnWidth(1.5),
                        4: FlexColumnWidth(1.2),
                        5: FlexColumnWidth(1.5),
                      },
                      children: [
                        TableRow(
                          decoration: const BoxDecoration(
                            color: Color(0xFF8B5E3C),
                          ),
                          children: [
                            buildCell("Nama Pemesan", isHeader: true),
                            buildCell("Tanggal", isHeader: true),
                            buildCell("Jam", isHeader: true),
                            buildCell("Total", isHeader: true),
                            buildCell("Status", isHeader: true),
                            buildCell("Aksi", isHeader: true),
                          ],
                        ),
                        ...docs.asMap().entries.map((entry) {
                          int index = entry.key;
                          final doc = entry.value;
                          final t = doc.data()! as Map<String, dynamic>;
                          return TableRow(
                            decoration: const BoxDecoration(
                              color: Colors.white,
                            ),
                            children: [
                              buildCell(t["nama"] ?? "-"),
                              buildCell(t["tanggal"] ?? "-"),
                              buildCell(t["jam"] ?? "-"),
                              buildCell(currencyFormat.format(t["total"] ?? 0)),
                              buildCell(t["status"] ?? "-"),
                              Container(
                                padding: const EdgeInsets.all(4),
                                decoration: const BoxDecoration(
                                  border: Border(
                                    left: BorderSide(
                                      color: Colors.white,
                                      width: 1,
                                    ),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: const Icon(
                                        Icons.visibility,
                                        color: Color(0xFF8B5E3C),
                                      ),
                                      tooltip: "Lihat detail",
                                      onPressed: () {
                                        showDialog(
                                          context: context,
                                          builder: (_) => AlertDialog(
                                            backgroundColor: Colors.white,
                                            title: Text(
                                              "Detail Pesanan - ${t["nama"]}",
                                              style: const TextStyle(
                                                color: Color(0xFF8B5E3C),
                                              ),
                                            ),
                                            content: SingleChildScrollView(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  if (t["items"] != null)
                                                    ...List<Map<String, dynamic>>.from(
                                                      t["items"],
                                                    ).map((item) {
                                                      return Padding(
                                                        padding:
                                                            const EdgeInsets.symmetric(
                                                              vertical: 4,
                                                            ),
                                                        child: Text(
                                                          "${item["nama"]} x${item["qty"]} = ${currencyFormat.format((item["harga"] ?? 0) * (item["qty"] ?? 0))}",
                                                          style:
                                                              const TextStyle(
                                                                fontSize: 14,
                                                                color: Color(
                                                                  0xFF8B5E3C,
                                                                ),
                                                              ),
                                                        ),
                                                      );
                                                    }).toList(),
                                                  const Divider(),
                                                  Text(
                                                    "Total: ${currencyFormat.format(t["total"] ?? 0)}",
                                                    style: const TextStyle(
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      color: Color(0xFF8B5E3C),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            actions: [
                                              TextButton(
                                                onPressed: () =>
                                                    Navigator.pop(context),
                                                child: const Text(
                                                  "Tutup",
                                                  style: TextStyle(
                                                    color: Color(0xFF8B5E3C),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        );
                                      },
                                    ),
                                    IconButton(
                                      icon: const Icon(
                                        Icons.edit,
                                        color: Color(0xFF8B5E3C),
                                      ),
                                      tooltip: "Edit transaksi",
                                      onPressed: () => editTransaksi(doc),
                                    ),
                                    IconButton(
                                      icon: const Icon(
                                        Icons.delete,
                                        color: Colors.red,
                                      ),
                                      tooltip: "Hapus transaksi",
                                      onPressed: () => deleteTransaksi(doc.id),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          );
                        }),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
