import 'package:equatable/equatable.dart';

enum ModuleType {
  story,
  game,
  mystery,
  experiment,
  challenge,
}

class PreparedModule extends Equatable {
  final String id;
  final String name;
  final ModuleType type;
  final String description;
  final String entryText;
  final List<String> skillHooks; // Compatible skill IDs
  final List<String> interestTags; // For matching
  final ModuleContent content;
  final int recommendedAgeMin;
  final int recommendedAgeMax;

  const PreparedModule({
    required this.id,
    required this.name,
    required this.type,
    required this.description,
    required this.entryText,
    required this.skillHooks,
    required this.interestTags,
    required this.content,
    required this.recommendedAgeMin,
    required this.recommendedAgeMax,
  });

  @override
  List<Object?> get props => [
        id,
        name,
        type,
        description,
        entryText,
        skillHooks,
        interestTags,
        content,
        recommendedAgeMin,
        recommendedAgeMax,
      ];
}

class ModuleContent extends Equatable {
  final String contentText;
  final List<ModuleBranch> branches;
  final Map<String, String> skillPromptSlots;

  const ModuleContent({
    required this.contentText,
    required this.branches,
    required this.skillPromptSlots,
  });

  @override
  List<Object?> get props => [contentText, branches, skillPromptSlots];
}

class ModuleBranch extends Equatable {
  final String id;
  final String condition;
  final String nextText;

  const ModuleBranch({
    required this.id,
    required this.condition,
    required this.nextText,
  });

  @override
  List<Object?> get props => [id, condition, nextText];
}
