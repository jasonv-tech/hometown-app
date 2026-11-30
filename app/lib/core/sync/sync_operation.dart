/// The set of mutations that can be enqueued in the outbox. Each value maps to
/// a `resource.verb` string the Laravel sync endpoints understand. Keeping
/// these as an enum (not loose strings) means a typo is a compile error and the
/// OutboxSender can switch over them exhaustively.
enum SyncOperation {
  // Jobs
  jobCreate('job.create'),
  jobUpdate('job.update'),
  jobDelete('job.delete'),
  // Customers
  customerCreate('customer.create'),
  customerUpdate('customer.update'),
  customerDelete('customer.delete'),
  // Estimates (sync to /api/quotes)
  estimateCreate('estimate.create'),
  estimateUpdate('estimate.update'),
  estimateSend('estimate.send'),
  estimateDelete('estimate.delete'),
  // Invoices
  invoiceCreate('invoice.create'),
  invoiceUpdate('invoice.update'),
  invoiceSend('invoice.send'),
  invoiceDelete('invoice.delete'),
  // Receipts (metadata only; the photo uploads inline when online)
  receiptCreate('receipt.create'),
  receiptUpdate('receipt.update'),
  receiptDelete('receipt.delete'),
  // Mileage
  mileageCreate('mileage.create'),
  mileageUpdate('mileage.update'),
  mileageDelete('mileage.delete'),
  // Chat / messaging
  threadCreate('thread.create'),
  messageSend('thread.send_message'),
  // Appointments
  appointmentCreate('appointment.create'),
  appointmentUpdate('appointment.update'),
  appointmentCancel('appointment.cancel'),
  appointmentReschedule('appointment.reschedule'),
  appointmentRate('appointment.rate'),
  // Social feed
  postCreate('post.create'),
  postDelete('post.delete'),
  postLike('post.like'),
  postUnlike('post.unlike'),
  postComment('post.comment'),
  postReport('post.report'),
  followCreate('follow.create'),
  followDelete('follow.delete'),
  // Magic links
  magicLinkCreate('magic_link.create'),
  // Verification + phone settings
  verificationSubmit('verification.submit'),
  phoneSettingsUpdate('settings.phone.update'),
  // Contractor availability — one idempotent PUT of the whole record.
  availabilityUpdate('availability.update')
  ;

  const SyncOperation(this.wire);

  /// The wire string sent to the server and stored in the outbox row.
  final String wire;

  static SyncOperation? fromWire(String wire) {
    for (final op in SyncOperation.values) {
      if (op.wire == wire) return op;
    }
    return null;
  }
}
