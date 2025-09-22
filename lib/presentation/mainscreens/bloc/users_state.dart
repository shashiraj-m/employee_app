import 'package:flutter_task/data/models/api_user_model.dart';



abstract class UserState {}

class UserInitial extends UserState {}

class UserLoading extends UserState {}

class UsersLoaded extends UserState {
  final List<ApiUserModel> users;
  final int currentPage;
  final int totalPages;
  final bool isLoadingMore;

  UsersLoaded(
    this.users,
    this.currentPage,
    this.totalPages, {
    this.isLoadingMore = false,
  });
}

class UserDetailLoaded extends UserState {
  final ApiUserModel user;
  UserDetailLoaded(this.user);
}

class UserCreated extends UserState {
  final Map<String, dynamic> response;
  UserCreated(this.response);
}

class UserUpdated extends UserState {
  final Map<String, dynamic> response;
  UserUpdated(this.response);
}

class UserDeleted extends UserState {}

class UserError extends UserState {
  final String message;
  UserError(this.message);
}
