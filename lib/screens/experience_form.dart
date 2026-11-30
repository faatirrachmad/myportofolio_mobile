import 'package:flutter/material.dart';
import 'package:myportofolio_mobile/models/experience.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:myportofolio_mobile/widgets/auth_guard.dart';
import 'package:myportofolio_mobile/widgets/date_text.dart';
import 'package:myportofolio_mobile/widgets/left_drawer.dart';
import 'package:myportofolio_mobile/widgets/validators.dart';
import 'package:provider/provider.dart';

/// Opens [ExperienceFormPage] only after the user is logged in.
///
/// Resolves to `true` when a new experience was created so the caller can
/// refresh its list.
Future<bool> openExperienceForm(BuildContext context) async {
  if (!await ensureLoggedIn(context) || !context.mounted) return false;
  final created = await Navigator.push<bool>(
    context,
    MaterialPageRoute(builder: (_) => const ExperienceFormPage()),
  );
  return created ?? false;
}

class ExperienceFormPage extends StatefulWidget {
  const ExperienceFormPage({super.key});

  @override
  State<ExperienceFormPage> createState() => _ExperienceFormPageState();
}

class _ExperienceFormPageState extends State<ExperienceFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _endedAtController = TextEditingController();
  String _title = '';
  String _description = '';
  String _category = Experience.defaultCategory;
  String _thumbnail = '';
  DateTime? _endedAt;
  bool _submitting = false;

  @override
  void dispose() {
    _endedAtController.dispose();
    super.dispose();
  }

  Future<void> _pickEndedAt() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _endedAt ?? now,
      firstDate: DateTime(1990),
      lastDate: DateTime(now.year + 10),
      helpText: 'Tanggal selesai',
    );
    if (picked == null) return;
    setState(() {
      // Store as UTC midnight so the server receives the chosen date as-is.
      _endedAt = DateTime.utc(picked.year, picked.month, picked.day);
      _endedAtController.text = formatDate(picked);
    });
  }

  void _clearEndedAt() {
    setState(() {
      _endedAt = null;
      _endedAtController.clear();
    });
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();

    final auth = context.read<AuthState>();
    final token = auth.token;
    if (token == null) {
      // Session ended while the form was open; ask for login again.
      if (!await ensureLoggedIn(context) || !mounted) return;
      return _submit();
    }

    setState(() => _submitting = true);
    try {
      final created = await context.read<ApiClient>().createExperience(
        experience: Experience(
          title: _title,
          description: _description,
          category: _category,
          thumbnail: _thumbnail.isEmpty ? null : _thumbnail,
          endedAt: _endedAt,
        ),
        token: token,
      );
      if (!mounted) return;
      _showSnackBar('Pengalaman "${created.title}" berhasil disimpan.');
      Navigator.pop(context, true);
    } on ApiException catch (error) {
      if (!mounted) return;
      if (error.statusCode == 401) {
        // The token is no longer valid on the server: drop it locally
        // (no server logout call) and ask the user to log in again.
        auth.clearSession();
        _showSnackBar('Sesi berakhir. Silakan login kembali.');
        await ensureLoggedIn(context);
      } else {
        _showSnackBar('Gagal menyimpan pengalaman: ${error.message}');
      }
    } catch (error) {
      if (mounted) _showSnackBar('Gagal menyimpan pengalaman: $error');
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  InputDecoration _decoration(String label, {String? hint}) => InputDecoration(
    labelText: label,
    hintText: hint,
    alignLabelWithHint: true,
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(5)),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tambah Pengalaman'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      drawer: const LeftDrawer(),
      body: SafeArea(
        top: false,
        child: Form(
          key: _formKey,
          child: ListView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.all(16),
            children: [
              TextFormField(
                decoration: _decoration(
                  'Judul pengalaman',
                  hint: 'Contoh: Asisten Dosen PBP',
                ),
                textCapitalization: TextCapitalization.words,
                maxLength: 255,
                onSaved: (value) => _title = value!.trim(),
                validator: (value) =>
                    requiredText(value, 'Judul pengalaman tidak boleh kosong.'),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                initialValue: _category,
                decoration: _decoration('Kategori'),
                items: Experience.categoryLabels.entries
                    .map(
                      (entry) => DropdownMenuItem(
                        value: entry.key,
                        child: Text(entry.value),
                      ),
                    )
                    .toList(),
                onChanged: (value) =>
                    setState(() => _category = value ?? _category),
                onSaved: (value) => _category = value ?? _category,
              ),
              const SizedBox(height: 16),
              TextFormField(
                maxLines: 5,
                decoration: _decoration(
                  'Deskripsi',
                  hint: 'Ceritakan peran dan kontribusimu',
                ),
                onSaved: (value) => _description = value!.trim(),
                validator: (value) =>
                    requiredText(value, 'Deskripsi tidak boleh kosong.'),
              ),
              const SizedBox(height: 16),
              TextFormField(
                keyboardType: TextInputType.url,
                autocorrect: false,
                decoration: _decoration(
                  'Thumbnail URL (opsional)',
                  hint: 'https://example.com/foto.png',
                ),
                onSaved: (value) => _thumbnail = value!.trim(),
                validator: optionalHttpUrl,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _endedAtController,
                readOnly: true,
                onTap: _pickEndedAt,
                decoration:
                    _decoration(
                      'Tanggal selesai (opsional)',
                      hint: 'Kosongkan jika masih berjalan',
                    ).copyWith(
                      prefixIcon: const Icon(Icons.event),
                      suffixIcon: _endedAt == null
                          ? null
                          : IconButton(
                              tooltip: 'Hapus tanggal',
                              icon: const Icon(Icons.clear),
                              onPressed: _clearEndedAt,
                            ),
                    ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                height: 48,
                child: ElevatedButton(
                  onPressed: _submitting ? null : _submit,
                  child: _submitting
                      ? const SizedBox.square(
                          dimension: 24,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Save'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
