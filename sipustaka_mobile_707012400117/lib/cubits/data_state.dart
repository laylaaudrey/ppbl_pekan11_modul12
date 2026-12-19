class DataState<T> {
  final List<T> items;
  final T? detail;
  final bool loading;
  final String? error;
  const DataState({this.items = const [], this.detail, this.loading = false, this.error});
}
