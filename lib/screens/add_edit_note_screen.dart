import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/note.dart';
import '../utils/text_formatter.dart';

class AddEditNoteScreen extends StatefulWidget {
  final Note? note;
  const AddEditNoteScreen({super.key, this.note});

  @override
  State<AddEditNoteScreen> createState() => _AddEditNoteScreenState();
}

class _AddEditNoteScreenState extends State<AddEditNoteScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();

  String _selectedLabel = 'Umum';
  String _selectedColor = '#2196F3';
  String? _imagePath;
  String _previousText = '';

  final List<String> _labels = [
    'Umum',
    'Pekerjaan',
    'Pribadi',
    'Belanja',
    'Kesehatan'
  ];
  final Map<String, Color> _colors = {
    '#2196F3': Colors.black,
    '#4CAF50': Colors.green,
    '#FF9800': Colors.orange,
    '#F44336': Colors.red,
    '#9C27B0': Colors.purple,
  };

  @override
  void initState() {
    super.initState();
    if (widget.note != null) {
      _titleController.text = widget.note!.title;
      _descriptionController.text = widget.note!.description;
      _selectedLabel = widget.note!.label;
      _selectedColor = widget.note!.color;
      _imagePath = widget.note!.imagePath;
    }
    _previousText = _descriptionController.text;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(source: ImageSource.gallery);
      if (pickedFile != null) {
        setState(() => _imagePath = pickedFile.path);
      }
    } catch (e) {
      _showError('Gagal memilih gambar');
    }
  }

  void _removeImage() => setState(() => _imagePath = null);

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(message),
      backgroundColor: Colors.red,
    ));
  }

  void _saveNote() {
    if (_formKey.currentState!.validate()) {
      final result = {
        'title': _titleController.text.trim(),
        'description': _descriptionController.text.trim(),
        'label': _selectedLabel,
        'color': _selectedColor,
        'imagePath': _imagePath,
      };
      Navigator.of(context).pop(result);
    }
  }

  void _handleTextChange(String newValue) {
    if (newValue.length > _previousText.length &&
        newValue.contains('\n') &&
        newValue.endsWith('\n')) {
      final cursorPosition = _descriptionController.selection.baseOffset;
      final result = TextFormatter.handleEnterPress(newValue, cursorPosition);
      if (result['shouldUpdate'] == true) {
        final newText = result['newText'] as String;
        final newCursorPos = result['newCursorPosition'] as int;
        _descriptionController.text = newText;
        _descriptionController.selection =
            TextSelection.fromPosition(TextPosition(offset: newCursorPos));
        _previousText = newText;
        return;
      }
    }
    _previousText = newValue;
  }

  Widget _formatButton(IconData icon, String tooltip, VoidCallback onPressed) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 18, color: Colors.grey.shade700),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.note != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Catatan' : 'Tambah Catatan'),
        centerTitle: true,
        backgroundColor: _colors[_selectedColor],
        foregroundColor: Colors.white,
        elevation: 2,
      ),
      body: Container(
        color: Colors.grey.shade50,
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              // Title
              TextFormField(
                controller: _titleController,
                decoration: InputDecoration(
                  labelText: 'Judul',
                  hintText: 'Masukkan judul catatan...',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: const Icon(Icons.title),
                ),
                validator: (v) => v == null || v.trim().isEmpty
                    ? 'Judul tidak boleh kosong'
                    : null,
              ),
              const SizedBox(height: 16),

              // Format Toolbar
              Card(
                elevation: 0,
                color: Colors.grey.shade100,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _formatButton(Icons.check_box_outline_blank,
                          'Tambah Checklist', () => _addChecklistItem(false)),
                      _formatButton(Icons.check_box, 'Checklist Centang',
                          () => _addChecklistItem(true)),
                      _formatButton(Icons.format_list_numbered, 'List Bernomor',
                          _addNumberedItem),
                      _formatButton(Icons.toggle_on, 'Toggle Checklist',
                          _toggleChecklistItem),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Description
              TextFormField(
                controller: _descriptionController,
                maxLines: 8,
                onChanged: _handleTextChange,
                decoration: InputDecoration(
                  labelText: 'Deskripsi',
                  alignLabelWithHint: true,
                  hintText:
                      'Masukkan detail catatan...\n☐ Item checklist\n1. Item bernomor\nTekan Enter untuk lanjut otomatis!',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                validator: (v) => v == null || v.trim().isEmpty
                    ? 'Deskripsi tidak boleh kosong'
                    : null,
              ),
              const SizedBox(height: 16),

              // Label & Warna
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _selectedLabel,
                      decoration: InputDecoration(
                        labelText: 'Label',
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      items: _labels
                          .map((label) => DropdownMenuItem(
                                value: label,
                                child: Text(label),
                              ))
                          .toList(),
                      onChanged: (v) => setState(() => _selectedLabel = v!),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _selectedColor,
                      decoration: InputDecoration(
                        labelText: 'Warna',
                        border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      items: _colors.entries.map((e) {
                        return DropdownMenuItem(
                          value: e.key,
                          child: Row(
                            children: [
                              Container(
                                width: 20,
                                height: 20,
                                decoration: BoxDecoration(
                                  color: e.value,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(e.key),
                            ],
                          ),
                        );
                      }).toList(),
                      onChanged: (v) => setState(() => _selectedColor = v!),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Image Picker
              Card(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                elevation: 0,
                color: Colors.grey.shade100,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Gambar',
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16)),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          ElevatedButton.icon(
                            icon: const Icon(Icons.photo_library),
                            label: const Text('Pilih dari Galeri'),
                            onPressed: _pickImage,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blueAccent,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          if (_imagePath != null)
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Gambar dipilih',
                                      style: TextStyle(
                                          color: Colors.green,
                                          fontWeight: FontWeight.bold)),
                                  Text(
                                    _imagePath!.split('/').last,
                                    style: const TextStyle(
                                        fontSize: 12, color: Colors.grey),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                      if (_imagePath != null)
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton.icon(
                            onPressed: _removeImage,
                            icon: const Icon(Icons.delete, color: Colors.red),
                            label: const Text('Hapus Gambar',
                                style: TextStyle(color: Colors.red)),
                          ),
                        ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 28),

              // Save Button
              ElevatedButton.icon(
                onPressed: _saveNote,
                icon: const Icon(Icons.save),
                label: Text(
                  isEditing ? 'Update Catatan' : 'Simpan Catatan',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _colors[_selectedColor],
                  foregroundColor: Colors.white,
                  padding:
                      const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  textStyle: const TextStyle(fontSize: 16),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Formatter actions
  void _addChecklistItem(bool checked) {
    final cursor = _descriptionController.selection.baseOffset;
    final newText = TextFormatter.addChecklistItem(
      _descriptionController.text,
      cursor,
      checked: checked,
    );
    _descriptionController.text = newText;
    _descriptionController.selection =
        TextSelection.fromPosition(TextPosition(offset: newText.length));
  }

  void _addNumberedItem() {
    final cursor = _descriptionController.selection.baseOffset;
    final newText =
        TextFormatter.addNumberedItem(_descriptionController.text, cursor);
    _descriptionController.text = newText;
    _descriptionController.selection =
        TextSelection.fromPosition(TextPosition(offset: newText.length));
  }

  void _toggleChecklistItem() {
    final cursor = _descriptionController.selection.baseOffset;
    final newText = TextFormatter.toggleChecklistAtCursor(
        _descriptionController.text, cursor);
    _descriptionController.text = newText;
    _descriptionController.selection =
        TextSelection.fromPosition(TextPosition(offset: cursor));
  }
}
