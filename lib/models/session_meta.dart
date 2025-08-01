class SessionMeta {
  final String id;
  final String title;
  final String path;

  SessionMeta({required this.id, required this.title, required this.path});

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'path': path,
  };

  factory SessionMeta.fromJson(Map<String, dynamic> json) => SessionMeta(
    id: json['id'],
    title: json['title'],
    path: json['path'],
  );
}
