part of 'model.dart';

class ApiReturnValueModel<T> {
  final bool? status;
  final int? draw;
  final T? data;
  final int? recordsTotal;
  final int? recordsFiltered;
  final ApiReturnValuePaginateModel? meta;
  final String? message;
  final bool? unauthorized;
  final Map<String, dynamic>? exception;

  const ApiReturnValueModel({
    this.status,
    this.draw,
    this.data,
    this.recordsTotal,
    this.recordsFiltered,
    this.meta,
    this.message,
    this.unauthorized,
    this.exception,
  });
}

class ApiReturnValuePaginateModel {
  final int? currentPage;
  final int? lastPage;
  final int? perPage;
  final int? total;

  const ApiReturnValuePaginateModel({
    this.currentPage,
    this.lastPage,
    this.perPage,
    this.total,
  });

  factory ApiReturnValuePaginateModel.fromJson(Map<String, dynamic> data) =>
      ApiReturnValuePaginateModel(
        currentPage: data['current_page'],
        lastPage: data['last_page'],
        perPage: data['per_page'],
        total: data['total'],
      );
}
