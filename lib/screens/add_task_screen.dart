import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/task.dart';
import '../utils/app_theme.dart';

class AddTaskScreen extends StatefulWidget {
  final Task? taskToEdit;
  const AddTaskScreen({super.key, this.taskToEdit});

  @override
  State<AddTaskScreen> createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends State<AddTaskScreen> {
  final _formKey = GlobalKey<FormState>();
  final _judulController = TextEditingController();
  final _deskripsiController = TextEditingController();
  DateTime? _selectedDeadline;
  Priority? _selectedPriority;
  bool _isLoading = false;

  bool get _isEdit => widget.taskToEdit != null;

  @override
  void initState() {
    super.initState();
    if (_isEdit) {
      _judulController.text = widget.taskToEdit!.judul;
      _deskripsiController.text = widget.taskToEdit!.deskripsi;
      _selectedDeadline = widget.taskToEdit!.deadline;
      _selectedPriority = widget.taskToEdit!.prioritas;
    }
  }

  @override
  void dispose() {
    _judulController.dispose();
    _deskripsiController.dispose();
    super.dispose();
  }

  Future<void> _pickDateTime() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDeadline ?? now,
      firstDate: now,
      lastDate: DateTime(now.year + 2),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primary,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: AppColors.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );
    if (date == null || !mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_selectedDeadline ?? now),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primary,
              onPrimary: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );
    if (time == null || !mounted) return;

    setState(() {
      _selectedDeadline = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );
    });
  }

  void _saveTask() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedDeadline == null) {
      _showError('Pilih deadline terlebih dahulu');
      return;
    }
    if (_selectedPriority == null) {
      _showError('Pilih prioritas terlebih dahulu');
      return;
    }

    setState(() => _isLoading = true);
    await Future.delayed(const Duration(milliseconds: 300));

    final task = Task(
      id:
          _isEdit
              ? widget.taskToEdit!.id
              : DateTime.now().millisecondsSinceEpoch.toString(),
      judul: _judulController.text.trim(),
      deskripsi: _deskripsiController.text.trim(),
      deadline: _selectedDeadline!,
      prioritas: _selectedPriority!,
      status: _isEdit ? widget.taskToEdit!.status : TaskStatus.belumSelesai,
    );

    if (!mounted) return;
    Navigator.pop(context, task);
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.danger,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(_isEdit ? 'Edit Tugas' : 'Tambah Tugas'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        backgroundColor: AppColors.surface,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // Judul
            _buildLabel('Judul Tugas', required: true),
            const SizedBox(height: 8),
            TextFormField(
              controller: _judulController,
              decoration: const InputDecoration(
                hintText: 'Masukkan judul tugas',
              ),
              maxLength: 100,
              textCapitalization: TextCapitalization.sentences,
              validator: (val) {
                if (val == null || val.trim().isEmpty) {
                  return 'Judul tugas tidak boleh kosong';
                }
                if (val.trim().length < 3) {
                  return 'Judul tugas minimal 3 karakter';
                }
                return null;
              },
            ),
            const SizedBox(height: 20),

            // Deskripsi
            _buildLabel('Deskripsi'),
            const SizedBox(height: 8),
            TextFormField(
              controller: _deskripsiController,
              decoration: const InputDecoration(
                hintText: 'Masukkan deskripsi tugas',
                alignLabelWithHint: true,
              ),
              maxLines: 4,
              maxLength: 500,
              textCapitalization: TextCapitalization.sentences,
            ),
            const SizedBox(height: 20),

            // Deadline
            _buildLabel('Deadline', required: true),
            const SizedBox(height: 8),
            GestureDetector(
              onTap: _pickDateTime,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border, width: 1.5),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.calendar_today_rounded,
                      size: 18,
                      color:
                          _selectedDeadline != null
                              ? AppColors.primary
                              : AppColors.textHint,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _selectedDeadline != null
                            ? DateFormat(
                              'dd MMMM yyyy, HH:mm',
                              'id_ID',
                            ).format(_selectedDeadline!)
                            : 'Pilih tanggal & waktu',
                        style: TextStyle(
                          fontSize: 14,
                          color:
                              _selectedDeadline != null
                                  ? AppColors.textPrimary
                                  : AppColors.textHint,
                          fontWeight:
                              _selectedDeadline != null
                                  ? FontWeight.w500
                                  : FontWeight.w400,
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: AppColors.textHint,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Prioritas
            _buildLabel('Prioritas', required: true),
            const SizedBox(height: 8),
            _buildPrioritySelector(),
            const SizedBox(height: 36),

            // Simpan button
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _saveTask,
                child:
                    _isLoading
                        ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation(Colors.white),
                          ),
                        )
                        : Text(_isEdit ? 'Simpan Perubahan' : 'Simpan Tugas'),
              ),
            ),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildLabel(String text, {bool required = false}) {
    return Row(
      children: [
        Text(
          text,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        if (required)
          const Text(
            ' *',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.highlight,
            ),
          ),
      ],
    );
  }

  Widget _buildPrioritySelector() {
    final selected = _selectedPriority;

    return GestureDetector(
      onTap: _showPriorityPicker,
      child: Container(
        height: 54,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border, width: 1.5),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                _priorityLabel(selected),
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: selected == null ? FontWeight.w400 : FontWeight.w600,
                  color: selected == null ? AppColors.textHint : AppColors.textPrimary,
                ),
              ),
            ),
            const Icon(
              Icons.keyboard_arrow_down_rounded,
              color: AppColors.textHint,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showPriorityPicker() async {
    await showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      backgroundColor: AppColors.background,
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 50,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'Pilih Prioritas Tugas',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Pilih tingkat urgensi tugas dari daftar di bawah.',
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 18),
              ...Priority.values.map(_buildPriorityOption),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPriorityOption(Priority priority) {
    final isSelected = _selectedPriority == priority;
    final color = _priorityColor(priority);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isSelected ? color : AppColors.border,
          width: isSelected ? 2 : 1.5,
        ),
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.16),
          child: Icon(
            _priorityIcon(priority),
            color: color,
          ),
        ),
        title: Text(
          _priorityLabel(priority),
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        subtitle: Text(
          _prioritySubtitle(priority),
          style: const TextStyle(color: AppColors.textSecondary),
        ),
        trailing: isSelected
            ? Icon(Icons.check_circle_rounded, color: color)
            : null,
        onTap: () {
          setState(() => _selectedPriority = priority);
          Navigator.pop(context);
        },
      ),
    );
  }

  String _priorityLabel(Priority? priority) {
    switch (priority) {
      case Priority.rendah:
        return 'Rendah';
      case Priority.sedang:
        return 'Sedang';
      case Priority.tinggi:
        return 'Tinggi';
      default:
        return 'Pilih prioritas';
    }
  }

  String _prioritySubtitle(Priority priority) {
    switch (priority) {
      case Priority.rendah:
        return 'Prioritas santai';
      case Priority.sedang:
        return 'Prioritas menengah';
      case Priority.tinggi:
        return 'Prioritas penting';
    }
  }

  Color _priorityColor(Priority priority) {
    switch (priority) {
      case Priority.rendah:
        return AppColors.success;
      case Priority.sedang:
        return AppColors.warning;
      case Priority.tinggi:
        return AppColors.highlight;
    }
  }

  IconData _priorityIcon(Priority priority) {
    switch (priority) {
      case Priority.rendah:
        return Icons.keyboard_arrow_down_rounded;
      case Priority.sedang:
        return Icons.remove_rounded;
      case Priority.tinggi:
        return Icons.keyboard_arrow_up_rounded;
    }
  }
}

