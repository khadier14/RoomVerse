import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:roomverse_ai/domain/repositories/room_repository.dart';
import 'package:roomverse_ai/data/repositories/room_repository_impl.dart';

final roomRepositoryProvider = Provider<RoomRepository>((ref) {
  return RoomRepositoryImpl(
    remoteDataSource: ref.watch(apiClientProvider),
    localDataSource: ref.watch(localDatabaseProvider),
    arService: ref.watch(arServiceProvider),
    aiService: ref.watch(aiServiceProvider),
  );
});

final apiClientProvider = Provider((ref) => ApiClient(ref.watch(dioProvider)));
final localDatabaseProvider = Provider((ref) => LocalDatabase());
final dioProvider = Provider((ref) => Dio());