import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:planmyweekend/core/constants/app_colors.dart';
import 'package:planmyweekend/core/constants/app_constants.dart';
import 'package:planmyweekend/feature/activities/domain/entities/activity_entity.dart';
import 'package:planmyweekend/feature/activities/presentation/bloc/activity_bloc.dart';
import 'package:planmyweekend/feature/auth/presentation/bloc/auth_bloc.dart';
import 'package:uuid/uuid.dart';

class ActivityFormPage extends StatefulWidget {
  final ActivityEntity? existing;
  const ActivityFormPage({super.key, this.existing});

  @override
  State<ActivityFormPage> createState() => _ActivityFormPageState();
}

class _ActivityFormPageState extends State<ActivityFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _description;
  late final TextEditingController _location;
  late final TextEditingController _cost;
  late final TextEditingController _duration;
  late String _category;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _title = TextEditingController(text: e?.title ?? '');
    _description = TextEditingController(text: e?.description ?? '');
    _location = TextEditingController(text: e?.locationName ?? '');
    _cost = TextEditingController(
      text: e == null ? '' : e.estimatedCostLkr.toStringAsFixed(0),
    );
    _duration = TextEditingController(
      text: e == null ? '' : '${e.durationMinutes}',
    );
    _category = e?.category ?? AppConstants.categories.first;
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _location.dispose();
    _cost.dispose();
    _duration.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthBloc>().state;
    if (auth is! Authenticated) return;

    final cost = double.parse(_cost.text.trim());
    final minutes = int.parse(_duration.text.trim());
    final existing = widget.existing;
    final now = DateTime.now().toUtc();

    final ActivityEntity activity;
    if (existing == null) {
      final id = 'act_${const Uuid().v4()}';
      activity = ActivityEntity(
        id: id,
        title: _title.text.trim(),
        description: _description.text.trim(),
        category: _category,
        imageUrl: 'https://picsum.photos/seed/$id/800/500',
        estimatedCostLkr: cost,
        durationMinutes: minutes,
        locationName: _location.text.trim(),
        createdBy: auth.user.uid,
        createdAt: now,
        updatedAt: now,
      );
    } else {
      activity = existing.copyWith(
        title: _title.text.trim(),
        description: _description.text.trim(),
        category: _category,
        estimatedCostLkr: cost,
        durationMinutes: minutes,
        locationName: _location.text.trim(),
      );
    }

    final bloc = context.read<ActivityBloc>();
    bloc.add(
      existing == null
          ? CreateCustomActivityEvent(activity)
          : UpdateCustomActivityEvent(activity),
    );
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.existing != null;
    return BlocListener<ActivityBloc, ActivityState>(
      listener: (context, state) {
        if (state is ActivityActionSuccess) Navigator.of(context).pop();
      },
      child: Scaffold(
        appBar: AppBar(title: Text(editing ? 'Edit activity' : 'New activity')),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _title,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(labelText: 'Title'),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Title is required'
                      : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _description,
                  maxLines: 3,
                  decoration: const InputDecoration(labelText: 'Description'),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _location,
                  decoration: const InputDecoration(labelText: 'Location'),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _cost,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Cost (LKR)',
                        ),
                        validator: (v) {
                          final n = double.tryParse((v ?? '').trim());
                          if (n == null || n < 0) return 'Enter a valid amount';
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _duration,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Minutes'),
                        validator: (v) {
                          final n = int.tryParse((v ?? '').trim());
                          if (n == null || n <= 0) return 'Enter minutes > 0';
                          return null;
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const Text('Category'),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final c in AppConstants.categories)
                      ChoiceChip(
                        label: Text(c),
                        selected: _category == c,
                        onSelected: (_) => setState(() => _category = c),
                      ),
                  ],
                ),
                const SizedBox(height: 24),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primaryDark,
                    minimumSize: const Size(0, 48),
                  ),
                  onPressed: _save,
                  child: Text(editing ? 'Save changes' : 'Create activity'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
