import 'package:flutter_task/data/models/api_user_model.dart';
import 'package:flutter_task/data/repositories/user_api_service.dart';
import 'package:flutter_task/presentation/mainscreens/bloc/users_event.dart';
import 'package:flutter_task/presentation/mainscreens/bloc/users_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class UserBloc extends Bloc<UserEvent, UserState> {
  final UserApiService _userApiService;

  UserBloc(this._userApiService) : super(UserInitial()) {
    // Fetch users (with pagination)
    on<FetchUsers>((event, emit) async {
      try {
        if (state is UsersLoaded && event.loadMore) {
          final currentState = state as UsersLoaded;
          emit(
            UsersLoaded(
              currentState.users,
              currentState.currentPage,
              currentState.totalPages,
              isLoadingMore: true,
            ),
          );

          final nextPage = currentState.currentPage + 1;
          if (nextPage > currentState.totalPages) return;

          final result = await _userApiService.getUsers(nextPage);
          final newUsers = result["users"] as List<ApiUserModel>;
          emit(
            UsersLoaded(
              [...currentState.users, ...newUsers],
              result["currentPage"],
              result["totalPages"],
            ),
          );
        } else {
          emit(UserLoading());
          final result = await _userApiService.getUsers(event.page);
          emit(
            UsersLoaded(
              result["users"],
              result["currentPage"],
              result["totalPages"],
            ),
          );
        }
      } catch (e) {
        emit(UserError("Failed to fetch users: $e"));
      }
    });

    // Create user → then refetch
    on<CreateUser>((event, emit) async {
      emit(UserLoading());
      try {
        await _userApiService.createUser(event.name, event.job);
        final result = await _userApiService.getUsers(1);
        emit(
          UsersLoaded(
            result["users"],
            result["currentPage"],
            result["totalPages"],
          ),
        );
      } catch (e) {
        emit(UserError("Failed to create user: $e"));
      }
    });

    // Update user → then refetch
    on<UpdateUser>((event, emit) async {
      emit(UserLoading());
      try {
        await _userApiService.updateUser(event.id, event.name, event.job);
        final result = await _userApiService.getUsers(1);
        emit(
          UsersLoaded(
            result["users"],
            result["currentPage"],
            result["totalPages"],
          ),
        );
      } catch (e) {
        emit(UserError("Failed to update user: $e"));
      }
    });

    // Delete user → then refetch
    on<DeleteUser>((event, emit) async {
      emit(UserLoading());
      try {
        final success = await _userApiService.deleteUser(event.id);
        if (success) {
          final result = await _userApiService.getUsers(1);
          emit(
            UsersLoaded(
              result["users"],
              result["currentPage"],
              result["totalPages"],
            ),
          );
        } else {
          emit(UserError("Delete failed"));
        }
      } catch (e) {
        emit(UserError("Failed to delete user: $e"));
      }
    });

    // Fetch single user detail
    on<FetchUserDetail>((event, emit) async {
      emit(UserLoading());
      try {
        final user = await _userApiService.fetchUserDetail(event.id);
        emit(UserDetailLoaded(user));
      } catch (e) {
        emit(UserError("Failed to fetch user detail"));
      }
    });
  }
}
