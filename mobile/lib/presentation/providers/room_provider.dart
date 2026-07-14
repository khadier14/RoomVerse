import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:roomverse_ai/domain/entities/room/room.dart';
import 'package:roomverse_ai/domain/usecases/room/get_room_usecase.dart';

class RoomState {
  final Room? currentRoom;
  final List<Room> rooms;
  final bool isLoading;
  final String? error;

  const RoomState({
    this.currentRoom,
    this.rooms = const [],
    this.isLoading = false,
    this.error,
  });

  RoomState copyWith({
    Room? currentRoom,
    List<Room>? rooms,
    bool? isLoading,
    String? error,
  }) {
    return RoomState(
      currentRoom: currentRoom ?? this.currentRoom,
      rooms: rooms ?? this.rooms,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class RoomNotifier extends StateNotifier<RoomState> {
  final GetRoomUseCase _getRoomUseCase;

  RoomNotifier(this._getRoomUseCase) : super(const RoomState());

  Future<void> loadRoom(String roomId) async {
    state = state.copyWith(isLoading: true, error: null);
    
    try {
      final room = await _getRoomUseCase.execute(roomId);
      state = state.copyWith(
        currentRoom: room,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<void> loadUserRooms() async {
    // TODO: Implement
  }

  Future<void> deleteRoom(String roomId) async {
    // TODO: Implement
  }

  Future<void> duplicateRoom(String roomId) async {
    // TODO: Implement
  }
}

final roomProvider = StateNotifierProvider<RoomNotifier, RoomState>((ref) {
  return RoomNotifier(ref.watch(getRoomUseCaseProvider));
});

final getRoomUseCaseProvider = Provider<GetRoomUseCase>((ref) {
  return GetRoomUseCase(ref.watch(roomRepositoryProvider));
});