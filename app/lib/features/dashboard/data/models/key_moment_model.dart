import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/entities/key_moment.dart';
import '../../../../core/utils/date_time_utils.dart';

part 'key_moment_model.freezed.dart';
part 'key_moment_model.g.dart';

@freezed
class KeyMomentModel with _$KeyMomentModel {
  const factory KeyMomentModel({
    required DateTime timestamp,
    required String type,
    required String description,
    required String evidence,
    String? context,
  }) = _KeyMomentModel;

  factory KeyMomentModel.fromJson(Map<String, dynamic> json) =>
      _$KeyMomentModelFromJson(json);

  const KeyMomentModel._();

  KeyMoment toDomain() => KeyMoment(
        timestamp: utcToLocal(timestamp),
        type: type,
        description: description,
        evidence: evidence,
        context: context,
      );
}
