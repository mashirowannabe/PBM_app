import 'package:flutter/material.dart';
import '../services/product_service.dart';
import '../widgets/custom_widgets.dart';

class SubmitScreen extends StatefulWidget {
  const SubmitScreen({super.key});

  @override
  State<SubmitScreen> createState() => _SubmitScreenState();
}

class _SubmitScreenState extends State<SubmitScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final _descController = TextEditingController();
  final _githubController = TextEditingController();
  bool _isLoading = false;
  bool _submitted = false;

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _descController.dispose();
    _githubController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Konfirmasi Submit'),
        content: const Text(
          'Pastikan data sudah benar.\nData tidak dapat diubah setelah disubmit.\n\nLanjutkan?',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.blue.shade600),
            child: const Text('Submit', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() => _isLoading = true);

    final result = await ProductService.submitTugas(
      name: _nameController.text.trim(),
      price: int.tryParse(_priceController.text.trim()) ?? 0,
      description: _descController.text.trim(),
      githubUrl: _githubController.text.trim(),
    );

    setState(() => _isLoading = false);

    if (!mounted) return;

    if (result['success'] == true) {
      setState(() => _submitted = true);
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(result['message'] ?? ''),
        backgroundColor: result['success'] == true ? Colors.green : Colors.red,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Submit Tugas'),
        backgroundColor: Colors.blue.shade600,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: LoadingOverlay(
        isLoading: _isLoading,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: _submitted
              ? _buildSuccessWidget()
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.orange.shade50,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.orange.shade200),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.warning_amber, color: Colors.orange.shade700),
                          const SizedBox(width: 10),
                          const Expanded(
                            child: Text(
                              'Pastikan data sudah benar! Data tidak bisa diubah setelah submit.',
                              style: TextStyle(fontSize: 13),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    Form(
                      key: _formKey,
                      child: Column(
                        children: [
                          CustomTextField(
                            controller: _nameController,
                            label: 'Nama Produk',
                            prefixIcon: Icons.inventory_2_outlined,
                            validator: (v) => (v == null || v.isEmpty) ? 'Wajib diisi' : null,
                          ),
                          const SizedBox(height: 16),
                          CustomTextField(
                            controller: _priceController,
                            label: 'Harga (Rp)',
                            keyboardType: TextInputType.number,
                            prefixIcon: Icons.attach_money,
                            validator: (v) {
                              if (v == null || v.isEmpty) return 'Wajib diisi';
                              if (int.tryParse(v) == null) return 'Harus berupa angka';
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),
                          CustomTextField(
                            controller: _descController,
                            label: 'Deskripsi',
                            prefixIcon: Icons.description_outlined,
                            maxLines: 3,
                            validator: (v) => (v == null || v.isEmpty) ? 'Wajib diisi' : null,
                          ),
                          const SizedBox(height: 16),
                          CustomTextField(
                            controller: _githubController,
                            label: 'Link GitHub Repository',
                            hint: 'https://github.com/username/repo',
                            prefixIcon: Icons.link,
                            validator: (v) {
                              if (v == null || v.isEmpty) return 'Wajib diisi';
                              if (!v.startsWith('https://github.com/')) return 'URL GitHub tidak valid';
                              return null;
                            },
                          ),
                          const SizedBox(height: 28),
                          ElevatedButton.icon(
                            onPressed: _isLoading ? null : _submit,
                            icon: const Icon(Icons.send_outlined),
                            label: const Text('Submit Tugas', style: TextStyle(fontSize: 16)),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green.shade600,
                              foregroundColor: Colors.white,
                              minimumSize: const Size(double.infinity, 50),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              elevation: 0,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _buildSuccessWidget() {
    return Column(
      children: [
        const SizedBox(height: 40),
        Icon(Icons.check_circle_outline, size: 80, color: Colors.green.shade500),
        const SizedBox(height: 16),
        const Text('Tugas Berhasil Disubmit!', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Text(
          'Data kamu sudah masuk ke dashboard asisten praktikum.',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.grey.shade600),
        ),
        const SizedBox(height: 24),
        ElevatedButton(
          onPressed: () => Navigator.pop(context),
          style: ElevatedButton.styleFrom(backgroundColor: Colors.blue.shade600),
          child: const Text('Kembali', style: TextStyle(color: Colors.white)),
        ),
      ],
    );
  }
}