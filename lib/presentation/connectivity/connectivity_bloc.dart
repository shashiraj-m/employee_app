import 'package:bloc/bloc.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

abstract class ConnectivityEvent {}

class CheckConnectivity extends ConnectivityEvent {}

class ConnectivityChanged extends ConnectivityEvent {
  final bool isConnected;
  ConnectivityChanged(this.isConnected);
}

abstract class ConnectivityState {}

class ConnectivityInitial extends ConnectivityState {}

class ConnectivityOnline extends ConnectivityState {}

class ConnectivityOffline extends ConnectivityState {}

class ConnectivityBloc extends Bloc<ConnectivityEvent, ConnectivityState> {
  final Connectivity _connectivity = Connectivity();

  ConnectivityBloc() : super(ConnectivityInitial()) {
    on<CheckConnectivity>((event, emit) async {
      final result = await _connectivity.checkConnectivity();
      if (result == ConnectivityResult.none) {
        emit(ConnectivityOffline());
      } else {
        emit(ConnectivityOnline());
      }
    });

    _connectivity.onConnectivityChanged.listen((result) {
      add(ConnectivityChanged(result != ConnectivityResult.none));
    });

    on<ConnectivityChanged>((event, emit) {
      print('Connectivity changed: isConnected=${event.isConnected}');
      if (event.isConnected) {
        emit(ConnectivityOnline());
      } else {
        emit(ConnectivityOffline());
      }
    });
  }
}
