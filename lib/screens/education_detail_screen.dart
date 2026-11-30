import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/app_colors.dart';
import 'package:myportofolio_mobile/models/education.dart';
import 'package:myportofolio_mobile/screens/project_list_screen.dart'
    show techStackStyle;

/// Shows every field of one [Education] entry.
class EducationDetailScreen extends StatelessWidget {
  const EducationDetailScreen({required this.education, super.key});

  final Education education;

  @override
  Widget build(BuildContext context) {
    final end = education.endedAt;
    return Scaffold(
      appBar: AppBar(title: const Text('Education Detail')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(education.period.toUpperCase(), style: techStackStyle),
            const SizedBox(height: 8),
            Text(
              education.institution,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              education.facultyOrMajor,
              style: const TextStyle(fontSize: 16, color: AppColors.textMuted),
            ),
            const SizedBox(height: 8),
            const Divider(color: AppColors.divider, height: 32),
            _DetailField(label: 'Degree', value: education.degree),
            _DetailField(
              label: 'Faculty / Major',
              value: education.facultyOrMajor,
            ),
            _DetailField(
              label: 'Start Date',
              value: Education.formatDate(education.startedAt),
            ),
            _DetailField(
              label: 'End Date',
              value: end == null ? 'Present' : Education.formatDate(end),
            ),
            _DetailField(
              label: 'Description',
              value: education.description.isEmpty
                  ? 'No description.'
                  : education.description,
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailField extends StatelessWidget {
  const _DetailField({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label.toUpperCase(), style: techStackStyle),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(fontSize: 16, height: 1.5)),
        ],
      ),
    );
  }
}
