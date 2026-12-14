import 'package:weather_forcast/data/response/status.dart';

class ApiResponse<T> {
  Status? status;
  T? data;
  String? message;

  ApiResponse([this.status, this.data, this.message]);

  // Loading State
  ApiResponse.loading() : status = Status.loading;

  // Completed State
  ApiResponse.completed(this.data) : status = Status.complete;

  // Error State
  ApiResponse.error(this.message) : status = Status.error;

  @override
  String toString() {
    return "Status: $status \n Message: $message \n Data: $data";
  }
}