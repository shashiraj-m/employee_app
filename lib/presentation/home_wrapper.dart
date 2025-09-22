import 'package:flutter_task/presentation/connectivity/connectivity_bloc.dart';
import 'package:flutter_task/presentation/connectivity/no_internet_page.dart';
import 'package:flutter_task/presentation/mainscreens/home_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';


class HomeWrapper extends StatelessWidget {
  const HomeWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ConnectivityBloc, ConnectivityState>(
      builder: (context, state) {
        print('Connectivity state in HomeWrapper: $state');
        if (state is ConnectivityOffline) {
          return const NoInternetPage();
        } else if (state is ConnectivityOnline) {
          return const HomePage();
        }

        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      },
    );
  }
}
