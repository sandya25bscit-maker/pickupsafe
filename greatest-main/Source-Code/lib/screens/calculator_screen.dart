import 'package:material_ui/material_ui.dart';

import '../models/calculation_entry.dart';

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key, this.onSave});

  final ValueChanged<CalculationEntry>? onSave;

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _areaController = TextEditingController(text: '100');
  final _rainfallController = TextEditingController(text: '25');
  double _runoffCoefficient = 0.85;

  static const _surfaceOptions = <String, double>{
    'Metal / Tile Roof (0.90)': 0.90,
    'Concrete Roof (0.85)': 0.85,
    'Asphalt Shingles (0.75)': 0.75,
    'Gravel / Flat Roof (0.65)': 0.65,
  };

  double get _estimatedLiters {
    final area = double.tryParse(_areaController.text.trim()) ?? 0.0;
    final rain = double.tryParse(_rainfallController.text.trim()) ?? 0.0;
    if (area <= 0 || rain <= 0) return 0.0;
    return area * rain * _runoffCoefficient;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _areaController.dispose();
    _rainfallController.dispose();
    super.dispose();
  }

  String? _validatePositive(String? value, String label) {
    final parsed = double.tryParse((value ?? '').trim());
    if (parsed == null || parsed <= 0) {
      return 'Enter a positive number for $label';
    }
    return null;
  }

  void _handleSave() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final area = double.parse(_areaController.text.trim());
    final rain = double.parse(_rainfallController.text.trim());
    final title = _titleController.text.trim().isEmpty
        ? 'Roof Estimate (${area.toStringAsFixed(0)} m²)'
        : _titleController.text.trim();

    final entry = CalculationEntry(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      title: title,
      inputValues: {
        'area_m2': area,
        'rainfall_mm': rain,
        'runoff': _runoffCoefficient,
      },
      resultValue: _estimatedLiters,
      createdAt: DateTime.now(),
    );

    widget.onSave?.call(entry);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Saved "${entry.title}" (${entry.resultValue.toStringAsFixed(0)} L)',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return SafeArea(
      child: Form(
        key: _formKey,
        onChanged: () => setState(() {}),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
          children: [
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Estimate Label (optional)',
                hintText: 'e.g., Main House Roof',
                prefixIcon: Icon(Icons.label_outline),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _areaController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Roof Area (m²)',
                prefixIcon: Icon(Icons.square_foot),
                border: OutlineInputBorder(),
              ),
              validator: (v) => _validatePositive(v, 'roof area'),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _rainfallController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Rainfall (mm)',
                prefixIcon: Icon(Icons.grain),
                border: OutlineInputBorder(),
              ),
              validator: (v) => _validatePositive(v, 'rainfall'),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<double>(
              initialValue: _runoffCoefficient,
              decoration: const InputDecoration(
                labelText: 'Roof Surface (Runoff Coefficient)',
                prefixIcon: Icon(Icons.layers_outlined),
                border: OutlineInputBorder(),
              ),
              items: _surfaceOptions.entries
                  .map(
                    (e) => DropdownMenuItem<double>(
                      value: e.value,
                      child: Text(e.key),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() => _runoffCoefficient = value);
                }
              },
            ),
            const SizedBox(height: 24),
            Card(
              color: colors.primaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Estimated Harvestable Water',
                      style: textTheme.labelLarge?.copyWith(
                        color: colors.onPrimaryContainer,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${_estimatedLiters.toStringAsFixed(0)} Liters',
                      style: textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: colors.onPrimaryContainer,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Formula: Area (m²) × Rainfall (mm) × Runoff',
                      style: textTheme.bodySmall?.copyWith(
                        color: colors.onPrimaryContainer,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _handleSave,
              icon: const Icon(Icons.save_outlined),
              label: const Text('Save to History'),
            ),
          ],
        ),
      ),
    );
  }
}
