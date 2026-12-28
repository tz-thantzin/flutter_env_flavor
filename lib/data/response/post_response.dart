import 'package:flutter_env_flavor/domain/entities/post.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'post_response.freezed.dart';
part 'post_response.g.dart';

@freezed
abstract class PostResponse with _$PostResponse {
  const factory PostResponse({
    required int userId,
    required int id,
    required String title,
    required String body,
  }) = _PostResponse;

  const PostResponse._();

  factory PostResponse.fromJson(Map<String, dynamic> json) =>
      _$PostResponseFromJson(json);

  Post toEntity() => Post(userId: userId, id: id, title: title, body: body);
}
