import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/enums.dart';
import '../../../core/l10n/enum_labels.dart';
import '../../../core/utils/number_format.dart';
import '../../../core/widgets/choice_card.dart';
import '../../../l10n/app_localizations.dart';
import '../data/profile_repository.dart';

/// Three short steps: goal, about you, activity.
/// Used both as the welcome screen and to edit the profile later.
class ProfileQuestionnaireScreen extends ConsumerStatefulWidget {
  const ProfileQuestionnaireScreen({
    super.key,
    this.initial,
    this.onSkip,
    this.clock = DateTime.now,
  });

  /// Existing profile to edit (null = first time).
  final ProfileSnapshot? initial;

  /// Shown as "Ahora no" on the first step (welcome mode only).
  final VoidCallback? onSkip;
  final DateTime Function() clock;

  @override
  ConsumerState<ProfileQuestionnaireScreen> createState() =>
      _ProfileQuestionnaireScreenState();
}

class _ProfileQuestionnaireScreenState
    extends ConsumerState<ProfileQuestionnaireScreen> {
  static const _stepCount = 3;

  final _aboutFormKey = GlobalKey<FormState>();
  var _step = 0;

  late FitnessGoal? _goal = widget.initial?.profile.goal;
  late Sex _sex = widget.initial?.profile.sex ?? Sex.male;
  late final _age = TextEditingController(
    text: widget.initial == null
        ? ''
        : '${widget.initial!.ageAt(widget.clock())}',
  );
  late final _height = TextEditingController(
    text: widget.initial == null
        ? ''
        : formatWeight(widget.initial!.profile.heightCm),
  );
  late final _weight = TextEditingController(
    text: widget.initial?.weightKg == null
        ? ''
        : formatWeight(widget.initial!.weightKg!),
  );
  late DailyActivity? _daily = widget.initial?.profile.dailyActivity;
  late int _days = widget.initial?.profile.trainingDaysPerWeek ?? 3;
  late TrainingLocation _location =
      widget.initial?.profile.trainingLocation ?? TrainingLocation.gym;
  late ExperienceLevel _experience =
      widget.initial?.profile.experience ?? ExperienceLevel.beginner;

  @override
  void dispose() {
    _age.dispose();
    _height.dispose();
    _weight.dispose();
    super.dispose();
  }

  bool get _canContinue => switch (_step) {
    0 => _goal != null,
    2 => _daily != null,
    _ => true,
  };

  Future<void> _next() async {
    if (_step == 1 && !_aboutFormKey.currentState!.validate()) return;
    if (_step < _stepCount - 1) {
      setState(() => _step++);
      return;
    }
    await ref
        .read(profileRepositoryProvider)
        .saveProfile(
          ProfileInput(
            sex: _sex,
            birthYear: widget.clock().year - int.parse(_age.text),
            heightCm: parseDecimal(_height.text)!,
            weightKg: parseDecimal(_weight.text)!,
            goal: _goal!,
            experience: _experience,
            dailyActivity: _daily!,
            trainingDaysPerWeek: _days,
            trainingLocation: _location,
          ),
        );
    // When editing, go back. In welcome mode the app switches by itself
    // as soon as the profile exists.
    if (mounted && Navigator.of(context).canPop()) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final titles = [
      l10n.questionGoal,
      l10n.questionAboutYou,
      l10n.questionActivity,
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(titles[_step]),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4),
          child: LinearProgressIndicator(value: (_step + 1) / _stepCount),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: switch (_step) {
                  0 => _buildGoalStep(context),
                  1 => _buildAboutStep(context),
                  _ => _buildActivityStep(context),
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Row(
                children: [
                  if (_step > 0)
                    TextButton(
                      onPressed: () => setState(() => _step--),
                      child: Text(l10n.back),
                    )
                  else if (widget.onSkip != null)
                    TextButton(
                      onPressed: widget.onSkip,
                      child: Text(l10n.notNow),
                    ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: FilledButton(
                      onPressed: _canContinue ? _next : null,
                      child: Text(
                        _step == _stepCount - 1 ? l10n.seeMyPlan : l10n.next,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGoalStep(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.initial == null) ...[
          Text(
            l10n.onboardingWelcome,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 16),
        ],
        for (final goal in [
          FitnessGoal.recomp,
          FitnessGoal.cut,
          FitnessGoal.bulk,
          FitnessGoal.maintain,
        ])
          ChoiceCard(
            title: goal.label(l10n),
            description: goal.description(l10n),
            selected: _goal == goal,
            onTap: () => setState(() => _goal = goal),
          ),
      ],
    );
  }

  Widget _buildAboutStep(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    FormFieldValidator<String> between(int min, int max) => (value) {
      final number = parseDecimal(value ?? '');
      if (number == null || number < min || number > max) {
        return l10n.numberBetween(min, max);
      }
      return null;
    };

    return Form(
      key: _aboutFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.sexLabel, style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 8),
          SegmentedButton<Sex>(
            segments: [
              for (final sex in Sex.values)
                ButtonSegment(value: sex, label: Text(sex.label(l10n))),
            ],
            selected: {_sex},
            onSelectionChanged: (value) => setState(() => _sex = value.single),
          ),
          const SizedBox(height: 16),
          _NumberField(
            controller: _age,
            label: l10n.ageLabel,
            decimal: false,
            validator: between(13, 90),
          ),
          _NumberField(
            controller: _height,
            label: l10n.heightCmLabel,
            decimal: true,
            validator: between(120, 230),
          ),
          _NumberField(
            controller: _weight,
            label: l10n.weightLabel,
            decimal: true,
            validator: between(30, 300),
          ),
        ],
      ),
    );
  }

  Widget _buildActivityStep(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final titleStyle = Theme.of(context).textTheme.titleSmall;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final daily in DailyActivity.values)
          ChoiceCard(
            title: daily.label(l10n),
            description: daily.description(l10n),
            selected: _daily == daily,
            onTap: () => setState(() => _daily = daily),
          ),
        const SizedBox(height: 16),
        Text(l10n.trainingDaysLabel, style: titleStyle),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            for (var days = 1; days <= 7; days++)
              ChoiceChip(
                label: Text('$days'),
                selected: _days == days,
                onSelected: (_) => setState(() => _days = days),
              ),
          ],
        ),
        const SizedBox(height: 16),
        Text(l10n.trainingLocationLabel, style: titleStyle),
        const SizedBox(height: 8),
        SegmentedButton<TrainingLocation>(
          segments: [
            for (final location in TrainingLocation.values)
              ButtonSegment(value: location, label: Text(location.label(l10n))),
          ],
          selected: {_location},
          onSelectionChanged: (value) =>
              setState(() => _location = value.single),
        ),
        const SizedBox(height: 16),
        Text(l10n.experienceLabel, style: titleStyle),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            for (final level in ExperienceLevel.values)
              ChoiceChip(
                label: Text(level.label(l10n)),
                selected: _experience == level,
                onSelected: (_) => setState(() => _experience = level),
              ),
          ],
        ),
      ],
    );
  }
}

class _NumberField extends StatelessWidget {
  const _NumberField({
    required this.controller,
    required this.label,
    required this.decimal,
    required this.validator,
  });

  final TextEditingController controller;
  final String label;
  final bool decimal;
  final FormFieldValidator<String> validator;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        keyboardType: TextInputType.numberWithOptions(decimal: decimal),
        inputFormatters: [
          FilteringTextInputFormatter.allow(
            decimal ? RegExp(r'[0-9.,]') : RegExp(r'[0-9]'),
          ),
        ],
        decoration: InputDecoration(labelText: label),
        validator: validator,
      ),
    );
  }
}
