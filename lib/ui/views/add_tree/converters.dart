class SkeletonFruits {
  final String name;
  final int id;
  SkeletonFruits({required this.name, required this.id});

  @override
  String toString() {
    return name;
  }

  bool filter(String query) {
    return name.toLowerCase().contains(query.toLowerCase());
  }
}
