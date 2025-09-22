abstract class UserEvent {}

class FetchUsers extends UserEvent {
  final int page;
  final bool loadMore;
  FetchUsers({this.page = 1, this.loadMore = false});
}

class FetchUserDetail extends UserEvent {
  final int id;
  FetchUserDetail(this.id);
}



class CreateUser extends UserEvent {
  final String name;
  final String job;
  CreateUser(this.name, this.job);
}

class UpdateUser extends UserEvent {
  final int id;
  final String name;
  final String job;
  UpdateUser(this.id, this.name, this.job);
}

class DeleteUser extends UserEvent {
  final int id;
  DeleteUser(this.id);
}
