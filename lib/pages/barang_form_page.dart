import 'package:flutter/material.dart';
import '../services/api_service.dart';

class BarangFormPage extends StatefulWidget {
  final Map<String, dynamic>? barang;

  const BarangFormPage({super.key, this.barang});

  @override
  State<BarangFormPage> createState() => _BarangFormPageState();
}

class _BarangFormPageState extends State<BarangFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _kodeController = TextEditingController();
  final _namaController = TextEditingController();
  final _stokController = TextEditingController();
  final _hargaController = TextEditingController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // ⭐ PENTING: Jika mode edit, isi form dengan data yang ada
    if (widget.barang != null) {
      _kodeController.text = widget.barang!['kode'] ?? '';
      _namaController.text = widget.barang!['nama'] ?? '';
      _stokController.text = widget.barang!['stok']?.toString() ?? '';
      _hargaController.text = widget.barang!['harga']?.toString() ?? '';
    }
  }

  @override
  void dispose() {
    _kodeController.dispose();
    _namaController.dispose();
    _stokController.dispose();
    _hargaController.dispose();
    super.dispose();
  }

  // ⭐ PENTING: Fungsi untuk simpan data (create atau update)
  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final data = {
      'kode': _kodeController.text.trim(),
      'nama': _namaController.text.trim(),
      'stok': int.parse(_stokController.text),
      'harga': double.parse(_hargaController.text),
    };

    Map<String, dynamic> result;

    if (widget.barang != null) {
      // Mode edit
      result = await ApiService.updateBarang(widget.barang!['id'], data);
    } else {
      // Mode create
      result = await ApiService.createBarang(data);
    }

    setState(() => _isLoading = false);

    if (mounted) {
      if (result['success']) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.barang != null
                  ? 'Barang berhasil diupdate'
                  : 'Barang berhasil ditambahkan',
            ),
          ),
        );
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message'] ?? 'Gagal menyimpan data'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.barang != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Edit Barang' : 'Tambah Barang'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // Kode Barang
            TextFormField(
              controller: _kodeController,
              decoration: InputDecoration(
                labelText: 'Kode Barang',
                prefixIcon: const Icon(Icons.qr_code),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Kode barang tidak boleh kosong';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Nama Barang
            TextFormField(
              controller: _namaController,
              decoration: InputDecoration(
                labelText: 'Nama Barang',
                prefixIcon: const Icon(Icons.inventory_2),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Nama barang tidak boleh kosong';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Stok
            TextFormField(
              controller: _stokController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Stok',
                prefixIcon: const Icon(Icons.format_list_numbered),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Stok tidak boleh kosong';
                }
                if (int.tryParse(value) == null) {
                  return 'Stok harus berupa angka';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Harga
            TextFormField(
              controller: _hargaController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Harga',
                prefixIcon: const Icon(Icons.attach_money),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Harga tidak boleh kosong';
                }
                if (double.tryParse(value) == null) {
                  return 'Harga harus berupa angka';
                }
                return null;
              },
            ),
            const SizedBox(height: 24),

            // Tombol Simpan
            SizedBox(
              height: 50,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _handleSubmit,
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : Text(
                        isEdit ? 'Update Barang' : 'Simpan Barang',
                        style: const TextStyle(fontSize: 16),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
