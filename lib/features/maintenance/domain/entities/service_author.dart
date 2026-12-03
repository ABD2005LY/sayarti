/// Who wrote a service record (MAINT-02 labels workshop records).
enum AuthorKind {
  /// The car's owner.
  owner,

  /// A workshop, through a QR token (WS-02).
  workshop,
}

/// The author stored with each service record as `addedBy`.
class ServiceAuthor {
  /// Creates an author.
  const new({required this.kind, required this.id, required this.name});

  /// Owner or workshop.
  final AuthorKind kind;

  /// The author's uid.
  final String id;

  /// The name shown in the history, such as the workshop's trading name.
  final String name;
}
