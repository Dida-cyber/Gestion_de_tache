abstract interface class Repository<T> {
  void add(T item);
  void remove(String id);
  T getById(String id);
  List<T> getAll();
  void save();
  void load();
}
