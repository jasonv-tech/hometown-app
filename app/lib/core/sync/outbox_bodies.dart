/// Pure functions that shape an outbox payload into the JSON body each Laravel
/// endpoint expects. Kept out of `OutboxSender` so the switch stays readable
/// and the mapping for each resource lives in one place.
abstract final class OutboxBodies {
  static Map<String, dynamic> customer(Map<String, dynamic> p) => {
    'client_id': p['client_id'],
    'first_name': p['first_name'],
    'last_name': p['last_name'],
    'phone': p['phone'],
    'email': p['email'],
    'address': p['address'],
    'notes': p['notes'],
    'updated_at_ms': p['updated_at_ms'],
  };

  static Map<String, dynamic> job(Map<String, dynamic> p) => {
    'client_id': p['client_id'],
    'customer_client_id': p['customer_client_id'],
    'status': p['status'],
    'service_title': p['service_title'],
    'service_description': p['service_description'],
    'scheduled_at': p['scheduled_at'],
    // How long the job takes. Left out of this allowlist, it never reached the
    // server, so every pull wrote null back and the calendar fell to its 1-hour
    // default: a 4-hour job drew a 1-hour block.
    'duration_minutes': p['duration_minutes'],
    'completed_at': p['completed_at'],
    'address': p['address'],
    'price_min': p['price_min'],
    'price_max': p['price_max'],
    'notes': p['notes'],
    // The punch list, a JSON array of tasks (mirrors how estimate() sends
    // 'materials'). The server validates each entry's title.
    'tasks': p['tasks'],
    'updated_at_ms': p['updated_at_ms'],
  };

  static Map<String, dynamic> estimate(Map<String, dynamic> p) => {
    'client_id': p['client_id'],
    ..._links(p),
    'status': p['status'],
    'service_title': p['service_title'],
    'service_description': p['service_description'],
    'labor_total': p['labor_total'],
    'materials_total': p['materials_total'],
    'markup_pct': p['markup_pct'],
    'price_min': p['price_min'],
    'price_max': p['price_max'],
    'confidence': p['confidence'],
    // Full priced material line-items (mirrors how invoice() sends 'items').
    'materials': p['materials'],
    'updated_at_ms': p['updated_at_ms'],
  };

  static Map<String, dynamic> invoice(Map<String, dynamic> p) => {
    'client_id': p['client_id'],
    ..._links(p),
    'status': p['status'],
    'total_cents': p['total_cents'],
    'items': p['items'],
    'tax_rate': p['tax_rate'],
    'discount_cents': p['discount_cents'],
    'notes': p['notes'],
    'due_at': p['due_at'],
    'updated_at_ms': p['updated_at_ms'],
  };

  static Map<String, dynamic> receipt(Map<String, dynamic> p) => {
    'client_id': p['client_id'],
    'job_client_id': p['job_client_id'],
    'vendor': p['vendor'],
    'total_cents': p['total_cents'],
    'items': p['items'],
    'category': p['category'],
    'notes': p['notes'],
    'captured_at': p['captured_at'],
  };

  static Map<String, dynamic> mileage(Map<String, dynamic> p) => {
    'client_id': p['client_id'],
    'job_client_id': p['job_client_id'],
    'miles': p['miles'],
    'started_at': p['started_at'],
    'ended_at': p['ended_at'],
    'notes': p['notes'],
    'purpose': p['purpose'],
    'updated_at_ms': p['updated_at_ms'],
  };

  static Map<String, dynamic> message(Map<String, dynamic> p) => {
    // The Laravel request validates `message` (required_without:images).
    'message': p['content'],
    // Carry language so the queued send still yields a same-language AI reply.
    if (p['language'] != null) 'language': p['language'],
    // And carry privacy. A line the contractor meant only for the assistant
    // must not become a text to the customer just because it was sent with no
    // signal and delivered on reconnect.
    if (p['internal'] == true) 'internal': true,
  };

  static Map<String, dynamic> comment(Map<String, dynamic> p) => {
    'body': p['body'],
    'parent_comment_id': p['parent_comment_id'],
  };

  /// The job and customer an estimate or invoice belongs to, only when known.
  /// A null is stored by the server as "no job", so sending one on every edit
  /// erased the link; a write that does not know it leaves it alone.
  static Map<String, dynamic> _links(Map<String, dynamic> p) => {
    if (p['job_client_id'] != null) 'job_client_id': p['job_client_id'],
    if (p['customer_client_id'] != null)
      'customer_client_id': p['customer_client_id'],
  };
}
