import 'package:dartz/dartz.dart';
import 'package:app/core/error/failures.dart';
import 'package:app/core/usecase/usecase.dart';
import '../entities/character.dart';
import '../repositories/character_repository.dart';

class GetAllCharacters implements UseCase<List<Character>, NoParams> {
  final CharacterRepository repository;

  GetAllCharacters(this.repository);

  @override
  Future<Either<Failure, List<Character>>> call(NoParams params) async {
    return await repository.getAllCharacters();
  }
}
