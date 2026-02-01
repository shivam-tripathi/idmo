import 'package:dartz/dartz.dart';
import 'package:app/core/error/failures.dart';
import 'package:app/core/usecase/usecase.dart';
import '../repositories/character_repository.dart';
import '../../presentation/bloc/character_bloc.dart';

class SelectCharacter implements UseCase<bool, SelectCharacterParams> {
  final CharacterRepository characterRepository;

  SelectCharacter(this.characterRepository);

  @override
  Future<Either<Failure, bool>> call(SelectCharacterParams params) async {
    // Verify character exists and is active
    final result = await characterRepository.getCharacterById(params.characterId);

    return result.fold(
      (failure) => Left(failure),
      (character) {
        // Character is valid and active
        // The BLoC will handle updating the profile and emitting the selected state
        return const Right(true);
      },
    );
  }
}

class SelectCharacterParams {
  final String childId;
  final String characterId;

  SelectCharacterParams({
    required this.childId,
    required this.characterId,
  });
}
