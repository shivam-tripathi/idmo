import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/usecase.dart';
import '../entities/learning_track.dart';
import '../repositories/track_repository.dart';

class GetTracks implements UseCase<List<LearningTrack>, GetTracksParams> {
  final TrackRepository repository;

  GetTracks(this.repository);

  @override
  Future<Either<Failure, List<LearningTrack>>> call(GetTracksParams params) async {
    return await repository.getTracks(
      subject: params.subject,
      age: params.age,
      board: params.board,
    );
  }
}

class GetTracksParams {
  final String? subject;
  final int? age;
  final String? board;

  const GetTracksParams({
    this.subject,
    this.age,
    this.board,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is GetTracksParams &&
          runtimeType == other.runtimeType &&
          subject == other.subject &&
          age == other.age &&
          board == other.board;

  @override
  int get hashCode =>
      (subject?.hashCode ?? 0) ^
      (age?.hashCode ?? 0) ^
      (board?.hashCode ?? 0);
}
