import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:hupier/features/category/domain/entities/category.dart';

part 'category_state.freezed.dart';

@freezed
abstract class CategoryState with _$CategoryState {
  const factory CategoryState({
    required List<Category> categories,
  }) = _CategoryState;
}