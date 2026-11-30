import 'dart:async';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:myportofolio_mobile/models/education.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:myportofolio_mobile/widgets/auth_guard.dart';
import 'package:myportofolio_mobile/widgets/left_drawer.dart';
import 'package:provider/provider.dart';

Future<bool> openEducationForm(BuildContext context) async {
  if (!await ensureLoggedIn(context) || !context.mounted) return false;
  final created = await Navigator.push<bool>(
    context,
    MaterialPageRoute<bool>(builder: (_) => const EducationFormPage()),
  );
  return created == true;
}

class EducationFormPage extends StatefulWidget {
  const EducationFormPage({super.key});

  @override
  State<EducationFormPage> createState() => _EducationFormPageState();
}

class _EducationFormPageState extends State<EducationFormPage> {
  final _formKey = GlobalKey<FormState>();

  String _institutionName = "";
  String _degree = "";
  String _description = "";
  DateTime? _startDate;
  DateTime? _endDate;
  bool _isSubmitting = false;

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day/$month/${date.year}';
  }

  String _formatIsoDate(DateTime date) =>
      date.toIso8601String().split('T').first;

  Future<void> _submit() async {
    if (_isSubmitting || !_formKey.currentState!.validate()) return;

    final startDate = _startDate!;
    final endDate = _endDate!;
    final education = Education(
      institutionName: _institutionName.trim(),
      degree: _degree.trim(),
      description: _description.trim(),
      startedAt: _formatIsoDate(startDate),
      endedAt: _formatIsoDate(endDate),
    );
    setState(() => _isSubmitting = true);

    try {
      if (!await ensureLoggedIn(context) || !mounted) return;
      final auth = context.read<AuthState>();
      final token = auth.token;
      if (token == null) return;

      final saved = await context.read<ApiClient>().createEducation(
        education,
        token: token,
      );
      if (!mounted) return;
      setState(() => _isSubmitting = false);

      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Pendidikan berhasil ditambahkan!'),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Nama Institusi: ${saved.institutionName}'),
                Text(
                  'Gelar / Program Studi: ${saved.degree.isEmpty ? '—' : saved.degree}',
                ),
                Text(
                  'Deskripsi: ${saved.description.isEmpty ? '—' : saved.description}',
                ),
                Text('Tanggal Mulai: ${_formatDate(startDate)}'),
                Text('Tanggal Selesai: ${_formatDate(endDate)}'),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('OK'),
            ),
          ],
        ),
      );
      if (mounted) Navigator.pop(context, true);
    } on ApiException catch (error) {
      if (!mounted) return;
      if (error.statusCode == 401) {
        context.read<AuthState>().clearSession();
        _showError('Sesi berakhir. Silakan login kembali.');
        if (await ensureLoggedIn(context) && mounted) {
          ScaffoldMessenger.of(context).removeCurrentSnackBar();
        }
      } else if (error.statusCode == 403) {
        _showError('Akun ini tidak memiliki izin menambah pendidikan.');
      } else {
        _showError('Gagal menyimpan pendidikan (HTTP ${error.statusCode}).');
      }
    } on http.ClientException {
      _showError('Tidak bisa menghubungi server. Coba lagi.');
    } on TimeoutException {
      _showError('Server belum merespons. Cek daftar sebelum menyimpan ulang.');
    } finally {
      if (mounted && _isSubmitting) setState(() => _isSubmitting = false);
    }
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Widget _dateField({
    required String label,
    required ValueChanged<DateTime> onChanged,
    required FormFieldValidator<DateTime> validator,
  }) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: FormField<DateTime>(
        validator: validator,
        builder: (field) {
          final date = field.value;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              InkWell(
                onTap: () async {
                  final picked = await showDatePicker(
                    context: field.context,
                    initialDate: date ?? DateTime.now(),
                    firstDate: DateTime(1900),
                    lastDate: DateTime(2100, 12, 31),
                  );
                  if (field.mounted && picked != null) {
                    onChanged(picked);
                    field.didChange(picked);
                  }
                },
                child: InputDecorator(
                  decoration: InputDecoration(
                    border: const OutlineInputBorder(),
                    errorText: field.errorText,
                    suffixIcon: const Icon(Icons.calendar_today_outlined),
                  ),
                  child: Text(date == null ? 'dd/mm/yyyy' : _formatDate(date)),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Center(child: Text('Add Education Form')),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      drawer: const LeftDrawer(),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // === Institution Name ===
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextFormField(
                  decoration: InputDecoration(
                    hintText: "Nama Institusi",
                    labelText: "Nama Institusi",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(5.0),
                    ),
                  ),
                  onChanged: (String? value) {
                    setState(() {
                      _institutionName = value!;
                    });
                  },
                  validator: (String? value) {
                    if (value == null || value.trim().isEmpty) {
                      return "Nama institusi tidak boleh kosong!";
                    }
                    if (value.trim().runes.length > 255) {
                      return 'Nama institusi maksimal 255 karakter';
                    }
                    return null;
                  },
                ),
              ),

              // === Major ===
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextFormField(
                  decoration: InputDecoration(
                    hintText: "Gelar / Program Studi",
                    labelText: "Gelar / Program Studi",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(5.0),
                    ),
                  ),
                  onChanged: (String? value) {
                    setState(() {
                      _degree = value!;
                    });
                  },
                  validator: (value) {
                    if ((value ?? '').trim().runes.length > 255) {
                      return 'Gelar / program studi maksimal 255 karakter';
                    }
                    return null;
                  },
                ),
              ),

              // === Description ===
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextFormField(
                  maxLines: 5,
                  decoration: InputDecoration(
                    hintText: "Deskripsi Pendidikan",
                    labelText: "Deskripsi Pendidikan",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(5.0),
                    ),
                  ),
                  onChanged: (String? value) {
                    setState(() {
                      _description = value!;
                    });
                  },
                ),
              ),

              _dateField(
                label: 'Tanggal Mulai',
                onChanged: (date) => _startDate = date,
                validator: (date) =>
                    date == null ? 'Tanggal mulai wajib diisi' : null,
              ),
              _dateField(
                label: 'Tanggal Selesai',
                onChanged: (date) => _endDate = date,
                validator: (date) {
                  if (date == null) {
                    return 'Tanggal selesai wajib diisi';
                  }
                  final start = _startDate;
                  if (start != null && date.isBefore(start)) {
                    return 'Tanggal selesai tidak boleh sebelum tanggal mulai';
                  }
                  return null;
                },
              ),

              // === Tombol Simpan ===
              Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: ElevatedButton(
                    style: ButtonStyle(
                      backgroundColor: WidgetStateProperty.all(Colors.indigo),
                    ),
                    onPressed: _isSubmitting ? null : _submit,
                    child: _isSubmitting
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Text(
                            "Save",
                            style: TextStyle(color: Colors.white),
                          ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
