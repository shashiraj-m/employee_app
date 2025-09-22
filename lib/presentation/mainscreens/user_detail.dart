import 'package:flutter_task/presentation/mainscreens/bloc/users_bloc.dart';
import 'package:flutter_task/presentation/mainscreens/bloc/users_event.dart';
import 'package:flutter_task/presentation/mainscreens/bloc/users_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';


class UserDetailPage extends StatelessWidget {
  final int userId;
  const UserDetailPage({super.key, required this.userId});

  void _showUpdateDialog(BuildContext context, int id) {
    final nameController = TextEditingController();
    final jobController = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text("Update User"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: InputDecoration(labelText: "Name"),
            ),
            TextField(
              controller: jobController,
              decoration: InputDecoration(labelText: "Job"),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              context.read<UserBloc>().add(
                UpdateUser(id, nameController.text, jobController.text),
              );
            },
            child: Text("Update"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    context.read<UserBloc>().add(FetchUserDetail(userId));

    return Scaffold(
      appBar: AppBar(title: Text("User Detail")),
      body: BlocBuilder<UserBloc, UserState>(
        builder: (context, state) {
          if (state is UserLoading) {
            return Center(child: CircularProgressIndicator());
          } else if (state is UserDetailLoaded) {
            final user = state.user;
            return Column(
              children: [
                SizedBox(height: 20),
                CircleAvatar(
                  radius: 50,
                  backgroundImage: NetworkImage(user.avatar),
                ),
                SizedBox(height: 10),
                Text(
                  "${user.firstName} ${user.lastName}",
                  style: TextStyle(fontSize: 20),
                ),
                Text(user.email),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ElevatedButton(
                      child: Text("Update"),
                      onPressed: () => _showUpdateDialog(context, user.id),
                    ),
                    SizedBox(width: 10),
                    ElevatedButton(
                      child: Text("Delete"),
                      onPressed: () {
                        context.read<UserBloc>().add(DeleteUser(user.id));
                        Navigator.pop(context);
                      },
                    ),
                  ],
                ),
              ],
            );
          } else if (state is UserError) {
            return Center(child: Text(state.message));
          } else {
            return Center(child: Text("No detail"));
          }
        },
      ),
    );
  }
}
