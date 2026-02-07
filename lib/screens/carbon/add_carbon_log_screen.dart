import 'package:flutter/material.dart';
import 'package:sustainable_living_app/models/carbon_log.dart';
import 'package:sustainable_living_app/services/carbon_service.dart';
import 'package:sustainable_living_app/services/auth_service.dart';
import 'package:sustainable_living_app/theme/app_colors.dart';

/// Add or Edit Carbon Log Screen
/// Allows users to log their daily carbon footprint by category
class AddCarbonLogScreen extends StatefulWidget {
  final CarbonLog? carbonLog; // If editing, pass existing log
  final DateTime? selectedDate; // Pre-selected date

  const AddCarbonLogScreen({
    super.key,
    this.carbonLog,
    this.selectedDate,
  });

  @override
  State<AddCarbonLogScreen> createState() => _AddCarbonLogScreenState();
}

class _AddCarbonLogScreenState extends State<AddCarbonLogScreen> {
  final _formKey = GlobalKey<FormState>();
  final _carbonService = CarbonService();
  final _authService = AuthService();

  // Controllers for each carbon category
  final _transportController = TextEditingController();
  final _energyController = TextEditingController();
  final _foodController = TextEditingController();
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
    if (widget.carbonLog != null) {
      _isEditing = true;
      final log = widget.carbonLog!;
      _transportController.text = log.transportKg.toString();
      _energyController.text = log.energyKg.toString();
      _foodController.text = log.foodKg.toString();
      _notesController.text = log.notes ?? '';
      _selectedDate = log.date;
    }
  }

  @override
  void dispose() {
    // Clean up controllers
    _transportController.dispose();
    _energyController.dispose();
    _foodController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  /// Calculate total carbon from all categories
  double _calculateTotal() {
    final transport = double.tryParse(_transportController.text) ?? 0.0;
    final energy = double.tryParse(_energyController.text) ?? 0.0;
    final food = double.tryParse(_foodController.text) ?? 0.0;
    return CarbonLog.calculateTotal(
      transport: transport,
      energy: energy,
      food: food,
    );
  }

  /// Save carbon log to database
  Future<void> _saveCarbonLog() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isLoading = true);

    try {
      // Create CarbonLog object
      final carbonLog = CarbonLog(
        id: widget.carbonLog?.id, // null for new, set for edit
        userId: _authService.currentUser!.id,
        date: _selectedDate,
        transportKg: double.tryParse(_transportController.text) ?? 0.0,
        energyKg: double.tryParse(_energyController.text) ?? 0.0,
        foodKg: double.tryParse(_foodController.text) ?? 0.0,
        totalKg: _calculateTotal(),
        notes: _notesController.text.trim().isEmpty 
            ? null 
            : _notesController.text.trim(),
      );

      // Save to database (add or update)
      if (_isEditing) {
        await _carbonService.updateCarbonLog(carbonLog);
      } else {
        await _carbonService.addCarbonLog(carbonLog);
      }

      if (mounted) {
        // Show success message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _isEditing 
                  ? 'Carbon log updated! ✅' 
                  : 'Carbon log saved! ✅',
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
        title: Text(_isEditing ? 'Edit Carbon Log' : 'Add Carbon Log'),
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

            // ========== CARBON CATEGORIES ==========
            const Text(
              'Carbon Emissions (kg CO₂)',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 16),

            // Transport Input
            _CarbonInputField(
              controller: _transportController,
              label: 'Transportation',
              icon: Icons.directions_car,
              color: Colors.blue,
              hint: 'e.g., 5.2',
              helpText: 'Car, bus, train, flight emissions',
            ),
            const SizedBox(height: 12),

            // Energy Input
            _CarbonInputField(
              controller: _energyController,
              label: 'Energy Usage',
              icon: Icons.electric_bolt,
              color: Colors.orange,
              hint: 'e.g., 8.5',
              helpText: 'Electricity, gas, heating',
            ),
            const SizedBox(height: 12),

            // Food Input
            _CarbonInputField(
              controller: _foodController,
              label: 'Food Consumption',
              icon: Icons.restaurant,
              color: Colors.green,
              hint: 'e.g., 3.0',
              helpText: 'Meat, dairy, vegetables',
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
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Total Carbon Footprint:',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'CO₂ emissions for this day',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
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
                hintText: 'Add any notes about your carbon footprint...',
                prefixIcon: Icon(Icons.note),
              ),
            ),

            const SizedBox(height: 32),

            // ========== SAVE BUTTON ==========
            SizedBox(
              height: 50,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _saveCarbonLog,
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

// ==================== CARBON INPUT FIELD WIDGET ====================
/// Custom input field for carbon categories with help text
class _CarbonInputField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final IconData icon;
  final Color color;
  final String hint;
  final String helpText;

  const _CarbonInputField({
    required this.controller,
    required this.label,
    required this.icon,
    required this.color,
    required this.hint,
    required this.helpText,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextFormField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText: label,
            hintText: hint,
            prefixIcon: Icon(icon, color: color),
            suffixText: 'kg CO₂',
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
        ),
        const SizedBox(height: 4),
        Padding(
          padding: const EdgeInsets.only(left: 16),
          child: Text(
            helpText,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
              fontStyle: FontStyle.italic,
            ),
          ),
        ),
      ],
    );
  }
}