import 'package:ezeatsdrivers/bloc/base_bloc.dart';
import 'package:ezeatsdrivers/services/api.dart';

class DriverBloc extends BaseBloc {
  final Api _api = Api.instance;

  void setStatus(String status) {
    _api.setDriverStatus(status).then((_) => {});
  }

  @override
  void dispose() {}

  void updateDriverLocation(double latitude, double longitude) {
    _api.updateDriverLocation(latitude, longitude);
  }
}
