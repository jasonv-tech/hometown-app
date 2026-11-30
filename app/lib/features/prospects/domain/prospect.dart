/// Where a prospect stands. Jason's four buckets, mapped onto the CRM lead
/// statuses that already exist server-side so the pipeline stays one system.
enum ProspectStatus {
  /// Found, nobody has called yet.
  toContact('new'),

  /// Reached out; waiting on them.
  contacted('qualifying'),

  /// They're in.
  yes('qualified'),

  /// Not interested.
  no('lost');

  const ProspectStatus(this.wire);

  /// The `leads.status` value the backend stores.
  final String wire;

  static ProspectStatus parse(String? raw) => switch (raw) {
    'qualifying' => ProspectStatus.contacted,
    'qualified' || 'converted' => ProspectStatus.yes,
    'lost' || 'unqualified' => ProspectStatus.no,
    _ => ProspectStatus.toContact,
  };
}

/// A dated note on a prospect. Notes are append-only, so the history of who
/// said what and when stays honest.
class ProspectNote {
  const ProspectNote({required this.id, required this.body, this.createdAt});

  factory ProspectNote.fromJson(Map<String, dynamic> j) => ProspectNote(
    id: (j['id'] as num?)?.toInt() ?? 0,
    body: (j['body'] as String?) ?? '',
    createdAt: DateTime.tryParse(j['created_at'] as String? ?? '')?.toLocal(),
  );

  final int id;
  final String body;
  final DateTime? createdAt;
}

/// A local business a contractor might sign up.
///
/// The business details (name, phone, rating) are NOT stored anywhere: Google
/// Maps Platform terms §3.2.3 allow keeping only the place id, so the server
/// re-reads them live and sends them down with each response. The status and
/// notes are ours and do persist.
class Prospect {
  const Prospect({
    required this.placeId,
    required this.name,
    this.id,
    this.status = ProspectStatus.toContact,
    this.address,
    this.phone,
    this.website,
    this.rating,
    this.reviewCount,
    this.category,
    this.notes = const [],
    this.alreadySaved = false,
    this.alreadyACustomer = false,
  });

  factory Prospect.fromJson(Map<String, dynamic> j) => Prospect(
    id: (j['id'] as num?)?.toInt(),
    placeId: (j['place_id'] as String?) ?? '',
    name: (j['name'] as String?) ?? '',
    status: ProspectStatus.parse(j['status'] as String?),
    address: j['address'] as String?,
    phone: j['phone'] as String?,
    website: j['website'] as String?,
    rating: (j['rating'] as num?)?.toDouble(),
    reviewCount: (j['review_count'] as num?)?.toInt(),
    category: j['category'] as String?,
    notes: [
      for (final n in (j['notes'] as List?) ?? const [])
        ProspectNote.fromJson((n as Map).cast<String, dynamic>()),
    ],
    alreadySaved: j['already_saved'] == true,
    alreadyACustomer: j['already_a_customer'] == true,
  );

  /// Null until it's saved to the list — a search result isn't a record yet.
  final int? id;
  final String placeId;
  final String name;
  final ProspectStatus status;
  final String? address;
  final String? phone;
  final String? website;
  final double? rating;
  final int? reviewCount;
  final String? category;
  final List<ProspectNote> notes;

  /// Search-only: this one is already on the list, so don't work it twice.
  final bool alreadySaved;

  /// Search-only: this phone number is already in the customer book.
  final bool alreadyACustomer;

  Prospect copyWith({ProspectStatus? status, bool? alreadySaved, int? id}) =>
      Prospect(
        id: id ?? this.id,
        placeId: placeId,
        name: name,
        status: status ?? this.status,
        address: address,
        phone: phone,
        website: website,
        rating: rating,
        reviewCount: reviewCount,
        category: category,
        notes: notes,
        alreadySaved: alreadySaved ?? this.alreadySaved,
        alreadyACustomer: alreadyACustomer,
      );
}
