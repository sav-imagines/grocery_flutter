extension IteratorExtensions<T> on Iterable<T> {
  bool all(bool Function(T) t) => !any((T x) => !t(x));
}
