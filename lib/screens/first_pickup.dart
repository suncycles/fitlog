import 'package:flutter/material.dart';
import 'home_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FirstPickUp extends StatefulWidget {
  const FirstPickUp({super.key});

  @override
  State<FirstPickUp> createState() => _FirstPickUpState();
}

class _FirstPickUpState extends State<FirstPickUp> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController ageController = TextEditingController();
  final TextEditingController weightController = TextEditingController();

  String? fitnessLevel;
  String? preferredExercise;
  String weightUnit = 'kg';
  bool _isLoading = false;

  final List<String> fitnessLevels = ['Beginner', 'Intermediate', 'Advanced'];
  final List<String> exercises = ['Cardio', 'Strength', 'Yoga', 'Pilates'];

  @override
  void dispose() {
    nameController.dispose();
    ageController.dispose();
    weightController.dispose();
    super.dispose();
  }

  Future<void> _saveAndContinue() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_name', nameController.text.trim());
      await prefs.setInt('user_age', int.parse(ageController.text.trim()));
      await prefs.setDouble(
          'user_weight', double.parse(weightController.text.trim()));
      await prefs.setString('weight_unit', weightUnit);
      await prefs.setString('fitness_level', fitnessLevel!);
      await prefs.setString('preferred_exercise', preferredExercise!);

      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const HomeScreen()),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Something went wrong. Please try again.')),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _onIDontKnow() {
    // Clear optional fields and let user proceed with defaults
    setState(() {
      fitnessLevel = null;
      preferredExercise = null;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("That's okay! We'll guide you 💪")),
    );
  }

  // ---------------------------------------------------------------------------
  // Sub-widgets
  // ---------------------------------------------------------------------------

  Widget _buildNameField() {
    return _LabeledField(
      label: 'Name',
      child: TextFormField(
        controller: nameController,
        decoration: const InputDecoration(
          hintText: 'Enter your name',
          border: OutlineInputBorder(),
        ),
        validator: (v) =>
            (v == null || v.trim().isEmpty) ? 'Name is required' : null,
      ),
    );
  }

  Widget _buildAgeField() {
    return _LabeledField(
      label: 'Age',
      child: TextFormField(
        controller: ageController,
        keyboardType: TextInputType.number,
        decoration: const InputDecoration(
          hintText: 'Enter your age',
          border: OutlineInputBorder(),
        ),
        validator: (v) {
          if (v == null || v.trim().isEmpty) return 'Age is required';
          final age = int.tryParse(v.trim());
          if (age == null || age <= 0 || age > 120) return 'Enter a valid age';
          return null;
        },
      ),
    );
  }

  Widget _buildWeightField() {
    return _LabeledField(
      label: 'Weight',
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: TextFormField(
              controller: weightController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                hintText: 'Enter your weight',
                border: OutlineInputBorder(),
              ),
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Weight is required';
                final w = double.tryParse(v.trim());
                if (w == null || w <= 0) return 'Enter a valid weight';
                return null;
              },
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            flex: 1,
            child: DropdownButtonFormField<String>(
              value: weightUnit,
              items: const [
                DropdownMenuItem(value: 'kg', child: Text('kg')),
                DropdownMenuItem(value: 'lb', child: Text('lb')),
              ],
              onChanged: (value) => setState(() => weightUnit = value!),
              decoration: const InputDecoration(border: OutlineInputBorder()),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFitnessLevelDropdown() {
    return _LabeledField(
      label: 'Fitness Level',
      child: DropdownButtonFormField<String>(
        value: fitnessLevel,
        items: fitnessLevels
            .map((l) => DropdownMenuItem(value: l, child: Text(l)))
            .toList(),
        onChanged: (value) => setState(() => fitnessLevel = value),
        decoration: const InputDecoration(
          hintText: 'Select fitness level',
          border: OutlineInputBorder(),
        ),
        validator: (v) => v == null ? 'Please select a fitness level' : null,
      ),
    );
  }

  Widget _buildExerciseDropdown() {
    return _LabeledField(
      label: 'Preferred Exercises',
      child: DropdownButtonFormField<String>(
        value: preferredExercise,
        items: exercises
            .map((e) => DropdownMenuItem(value: e, child: Text(e)))
            .toList(),
        onChanged: (value) => setState(() => preferredExercise = value),
        decoration: const InputDecoration(
          hintText: 'Select preferred exercise',
          border: OutlineInputBorder(),
        ),
        validator: (v) =>
            v == null ? 'Please select a preferred exercise' : null,
      ),
    );
  }

  Widget _buildActionButtons() {
    return Column(
      children: [
        ElevatedButton(
          onPressed: _isLoading ? null : _onIDontKnow,
          child: const Text("I don't know"),
        ),
        const SizedBox(height: 16),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.green,
            padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 12),
          ),
          onPressed: _isLoading ? null : _saveAndContinue,
          child: _isLoading
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: Colors.white,
                  ),
                )
              : const Text(
                  'Done',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Build
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('WELCOME to LiftLog'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 10),
                const Center(
                  child: Text(
                    'Please fill out the below fields',
                    style: TextStyle(fontSize: 18),
                  ),
                ),
                const SizedBox(height: 30),
                _buildNameField(),
                const SizedBox(height: 15),
                _buildAgeField(),
                const SizedBox(height: 15),
                _buildWeightField(),
                const SizedBox(height: 25),
                _buildFitnessLevelDropdown(),
                const SizedBox(height: 20),
                _buildExerciseDropdown(),
                const SizedBox(height: 40),
                Center(child: _buildActionButtons()),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Reusable helper widget
// ---------------------------------------------------------------------------

class _LabeledField extends StatelessWidget {
  const _LabeledField({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('$label:'),
        const SizedBox(height: 4),
        child,
      ],
    );
  }
}