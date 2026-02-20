import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/providers/app_providers.dart';
import '../../domain/entities/child_profile.dart';

/// Provider for child profile data
final childProfileProvider = FutureProvider.family<ChildProfile, String>((ref, childId) async {
  final repository = ref.watch(profileRepositoryProvider);
  final result = await repository.getProfile(childId);
  
  return result.fold(
    (failure) => throw Exception(failure.message),
    (profile) => profile,
  );
});

/// Provider for updating child profile
final updateChildProfileProvider = FutureProvider.family<ChildProfile, ChildProfile>((ref, profile) async {
  final repository = ref.watch(profileRepositoryProvider);
  final result = await repository.updateProfile(profile);
  
  return result.fold(
    (failure) => throw Exception(failure.message),
    (updatedProfile) {
      // Invalidate the profile provider to refresh data
      ref.invalidate(childProfileProvider(profile.id));
      // Also invalidate children list if name changed
      ref.invalidate(childrenListProvider);
      return updatedProfile;
    },
  );
});

/// Provider for deleting child profile
final deleteChildProfileProvider = FutureProvider.family<void, String>((ref, childId) async {
  final repository = ref.watch(profileRepositoryProvider);
  final result = await repository.deleteProfile(childId);
  
  return result.fold(
    (failure) => throw Exception(failure.message),
    (_) {
      // Invalidate children list
      ref.invalidate(childrenListProvider);
      // Reset selected child if it was the deleted one
      if (ref.read(currentChildProvider) == childId) {
        ref.read(currentChildProvider.notifier).state = null;
      }
    },
  );
});
