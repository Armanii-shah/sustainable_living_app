import 'package:flutter/material.dart';
import 'package:sustainable_living_app/models/waste_log.dart';
import 'package:sustainable_living_app/services/waste_service.dart';
import 'package:sustainable_living_app/services/auth_service.dart';
import 'package:sustainable_living_app/theme/app_colors.dart';

/// Add or Edit Waste Log Screen
/// Allows users to log their daily waste by category
class AddWasteLogScreen extends StatefulWidget {
  final WasteLog? wasteLog; // If editing, pass existing log
  final DateTime? selectedDate; // Pre-selected date

  const AddWasteLogScreen({
    super.key,
    this.wasteLog,
    this.selectedDate,
  });

  @override
  State<AddWasteLogScreen> createState() => _AddWasteLogScreenState();
}

class _AddWasteLogScreenState extends State<AddWasteLogScreen> {
  final _formKey = GlobalKey<FormState>();
  final _wasteService = WasteService();
  final _authService = AuthService();

  // Controllers for each waste category
  final _plasticController = TextEditingController();
  final _paperController = TextEditingController();
  final _glassController = TextEditingController();
  final _organicController = TextEditingController();
  final _notesController = TextEditingController();

  late DateTime _selectedDate;
  bool _isLoading = false;
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    
    // Initialize date
    _selectedDate = widget.selectedDate ?? DateTime.now();
    
    // If editing existing log, populate fields
    if (widget.wasteLog != null) {
      _isEditing = true;
      final log = widget.wasteLog!;
      _plasticController.text = log.plasticKg.toString();
      _paperController.text = log.paperKg.toString();
      _glassController.text = log.glassKg.toString();
      _organicController.text = log.organicKg.toString();
      _notesController.text = log.notes ?? '';
      _selectedDate = log.date;
    }
  }

  @override
  void dispose() {
    // Clean up controllers
    _plasticController.dispose();
    _paperController.dispose();
    _glassController.dispose();
    _organicController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  /// Calculate total waste from all categories
  double _calculateTotal() {
    final plastic = double.tryParse(_plasticController.text) ?? 0.0;
    final paper = double.tryParse(_paperController.text) ?? 0.0;
    final glass = double.tryParse(_glassController.text) ?? 0.0;
    final organic = double.tryParse(_organicController.text) ?? 0.0;
    return WasteLog.calculateTotal(
      plastic: plastic,
      paper: paper,
      glass: glass,
      organic: organic,
    );
  }

  /// Save waste log to database
  Future<void> _saveWasteLog() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isLoading = true);

    try {
      // Create WasteLog object
      final wasteLog = WasteLog(
        id: widget.wasteLog?.id, // null for new, set for edit
        userId: _authService.currentUser!.id,
        date: _selectedDate,
        plasticKg: double.tryParse(_plasticController.text) ?? 0.0,
        paperKg: double.tryParse(_paperController.text) ?? 0.0,
        glassKg: double.tryParse(_glassController.text) ?? 0.0,
        organicKg: double.tryParse(_organicController.text) ?? 0.0,
        totalKg: _calculateTotal(),
        notes: _notesController.text.trim().isEmpty 
            ? null 
            : _notesController.text.trim(),
      );

      // Save to database (add or update)
      if (_isEditing) {
        await _wasteService.updateWasteLog(wasteLog);
      } else {
        await _wasteService.addWasteLog(wasteLog);
      }

      if (mounted) {
        // Show success message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _isEditing 
                  ? 'Waste log updated! ✅' 
                  : 'Waste log saved! ✅',
            ),
            backgroundColor: AppColors.success,
          ),
        );

        // Go back to previous screen
        Navigator.pop(context, true); // Return true to indicate success
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  /// Show date picker
  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Waste Log' : 'Add Waste Log'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // ========== DATE SELECTOR ==========
            Card(
              child: ListTile(
                leading: const Icon(Icons.calendar_today, color: AppColors.primary),
                title: const Text('Date'),
                subtitle: Text(
                  '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: _selectDate,
              ),
            ),

            const SizedBox(height: 24),

            // ========== WASTE CATEGORIES ==========
            const Text(
              'Waste Categories (kg)',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 16),

            // Plastic Input
            _WasteInputField(
              controller: _plasticController,
              label: 'Plastic',
              icon: Icons.water_drop,
              color: Colors.blue,
              hint: 'e.g., 0.5',
            ),
            const SizedBox(height: 12),

            // Paper Input
            _WasteInputField(
              controller: _paperController,
              label: 'Paper',
              icon: Icons.article,
              color: Colors.brown,
              hint: 'e.g., 1.2',
            ),
            const SizedBox(height: 12),

            // Glass Input
            _WasteInputField(
              controller: _glassController,
              label: 'Glass',
              icon: Icons.local_drink,
              color: Colors.green,
              hint: 'e.g., 0.3',
            ),
            const SizedBox(height: 12),

            // Organic Input
            _WasteInputField(
              controller: _organicController,
              label: 'Organic',
              icon: Icons.eco,
              color: Colors.orange,
              hint: 'e.g., 2.0',
            ),

            const SizedBox(height: 24),

            // ========== TOTAL DISPLAY ==========
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.primary.withAlpha(25),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.primary.withAlpha(76),
                  width: 2,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Total Waste:',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    '${_calculateTotal().toStringAsFixed(2)} kg',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // ========== NOTES FIELD ==========
            const Text(
              'Notes (Optional)',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _notesController,
              maxLines: 3,
              decoration: const InputDecoration(
                hintText: 'Add any notes about your waste...',
                prefixIcon: Icon(Icons.note),
              ),
            ),

            const SizedBox(height: 32),

            // ========== SAVE BUTTON ==========
            SizedBox(
              height: 50,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _saveWasteLog,
                child: _isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : Text(_isEditing ? 'Update Log' : 'Save Log'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ==================== WASTE INPUT FIELD WIDGET ====================
/// Custom input field for waste categories
class _WasteInputField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final IconData icon;
  final Color color;
  final String hint;

  const _WasteInputField({
    required this.controller,
    required this.label,
    required this.icon,
    required this.color,
    required this.hint,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon, color: color),
        suffixText: 'kg',
      ),
      validator: (value) {
        if (value != null && value.isNotEmpty) {
          final number = double.tryParse(value);
          if (number == null) {
            return 'Enter a valid number';
          }
          if (number < 0) {
            return 'Cannot be negative';
          }
        }
        return null;
      },
    );
  }
}