import 'package:freezed_annotation/freezed_annotation.dart';
import '../../domain/entities/win.dart';
import '../../../../core/utils/date_time_utils.dart';

part 'win_model.freezed.dart';
part 'win_model.g.dart';

@freezed
class WinModel with _$WinModel {
  const factory WinModel({
    required String type,
    required String title,
    required String description,
    required String icon,
    required DateTime date,
  }) = _WinModel;

  factory WinModel.fromJson(Map<String, dynamic> json) =>
      _$WinModelFromJson(json);

  const WinModel._();

  Win toDomain() => Win(
        type: type,
        title: title,
        description: description,
        icon: icon,
        date: utcToLocal(date),
      );
}
