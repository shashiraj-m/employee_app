import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_task/presentation/auth/bloc/auth_bloc.dart';
import 'package:flutter_task/presentation/auth/bloc/auth_state.dart';
import 'package:flutter_task/presentation/connectivity/connectivity_bloc.dart';
import 'package:flutter_task/presentation/mainscreens/bloc/users_bloc.dart';
import 'package:flutter_task/presentation/mainscreens/bloc/users_event.dart';
import 'package:flutter_task/presentation/mainscreens/bloc/users_state.dart';
import 'package:flutter_task/presentation/mainscreens/user_detail.dart';
import 'package:flutter_task/presentation/profile/profile_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final ScrollController _scrollController = ScrollController();
  UsersLoaded? _cachedUsers;

  @override
  void initState() {
    super.initState();
    context.read<UserBloc>().add(FetchUsers());

    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - 200) {
        final state = context.read<UserBloc>().state;
        if (state is UsersLoaded &&
            !state.isLoadingMore &&
            state.currentPage < state.totalPages) {
          context.read<UserBloc>().add(FetchUsers(loadMore: true));
        }
      }
    });
    _initNotifications();

    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      print(
        "📩 Message received in foreground: ${message.notification?.title}",
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message.notification?.title ?? "New Message")),
        );
      }
    });

    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      print("📲 User tapped notification: ${message.data}");
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _showCreateUserDialog() {
    final nameController = TextEditingController();
    final jobController = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Create User"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: "Name"),
            ),
            TextField(
              controller: jobController,
              decoration: const InputDecoration(labelText: "Job"),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              context.read<UserBloc>().add(
                CreateUser(nameController.text, jobController.text),
              );
            },
            child: const Text("Create"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: BlocBuilder<AuthBloc, AuthState>(
          builder: (context, state) {
            if (state is Authenticated) {
              return InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const ProfilePage(),
                    ),
                  );
                },
                child: Row(
                  children: [
                    CircleAvatar(
                      backgroundImage: NetworkImage(state.user.photoURL ?? ""),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        state.user.displayName ?? "Welcome",
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              );
            }
            return const Text("Users");
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _showCreateUserDialog,
          ),
        ],
      ),
      body: MultiBlocListener(
        listeners: [
          BlocListener<ConnectivityBloc, ConnectivityState>(
            listener: (context, state) {
              if (state is ConnectivityOnline) {
             
                context.read<UserBloc>().add(FetchUsers(page: 1));
              }
            },
          ),
        ],
        child: BlocBuilder<UserBloc, UserState>(
          builder: (context, state) {
            if (state is UsersLoaded) {
              _cachedUsers = state;
            }

            if (state is UserLoading && _cachedUsers == null) {
              return const Center(child: CircularProgressIndicator());
            } else if (_cachedUsers != null) {
              return RefreshIndicator(
                onRefresh: () async {
                  context.read<UserBloc>().add(FetchUsers(page: 1));
                  await Future.delayed(const Duration(seconds: 1));
                },
                child: ListView.builder(
                  controller: _scrollController,
                  itemCount:
                      _cachedUsers!.users.length +
                      (_cachedUsers!.isLoadingMore ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (index == _cachedUsers!.users.length) {
                      return const Center(
                        child: Padding(
                          padding: EdgeInsets.all(16),
                          child: CircularProgressIndicator(),
                        ),
                      );
                    }
                    final user = _cachedUsers!.users[index];
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundImage: NetworkImage(user.avatar),
                      ),
                      title: Text("${user.firstName} ${user.lastName}"),
                      subtitle: Text(user.email),
                      onTap: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => UserDetailPage(userId: user.id),
                          ),
                        );
                        if (mounted) {
                          context.read<UserBloc>().add(FetchUsers(page: 1));
                        }
                      },
                    );
                  },
                ),
              );
            } else if (state is UserError) {
              return Center(child: Text(state.message));
            } else {
              return const Center(child: Text("No data"));
            }
          },
        ),
      ),
    );
  }
    void _initNotifications() async {
    FirebaseMessaging messaging = FirebaseMessaging.instance;

    NotificationSettings settings = await messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      print("✅ Notifications granted");
    }

    String? token = await messaging.getToken();
    print("FCM Token: $token");
  }
}
