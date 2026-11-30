import 'package:drift/drift.dart';
import 'package:hometown_workforce/core/db/enums.dart';

/// Drift table definitions (schema from docs/21_data_models).
///
/// Every business entity has a local autoincrement `id` and a nullable
/// `remoteId` (server id, null until synced). `updatedAtMs` drives
/// last-write-wins sync. Anonymous rows carry a temporary `ownerUserId`
/// reassigned on sign-up.

class Users extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get remoteId => text().nullable().unique()();
  TextColumn get firstName => text()();
  TextColumn get lastName => text().withDefault(const Constant(''))();
  TextColumn get email => text().nullable()();
  TextColumn get phone => text().nullable()();
  TextColumn get businessName => text().nullable()();
  TextColumn get role => textEnum<UserRole>()();
  TextColumn get verificationStatus => textEnum<VerificationStatus>()
      .withDefault(Constant(VerificationStatus.none.name))();
  TextColumn get telnyxPhone => text().nullable()();
  TextColumn get serviceAreaZip => text().nullable()();
  IntColumn get serviceRadiusMi => integer().nullable()();
  RealColumn get hourlyRate => real().nullable()();
  TextColumn get avatarUrl => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
}

class Customers extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get remoteId => text().nullable().unique()();
  TextColumn get ownerUserId => text()();
  TextColumn get firstName => text()();
  TextColumn get lastName => text().nullable()();
  TextColumn get phone => text().nullable()();
  TextColumn get email => text().nullable()();
  TextColumn get address => text().nullable()();
  RealColumn get lat => real().nullable()();
  RealColumn get lng => real().nullable()();
  TextColumn get notes => text().nullable()();
  BoolColumn get smsOptOut => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
}

class Jobs extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get remoteId => text().nullable().unique()();
  // Server Appointment id (stringified) when this job fulfills a consumer
  // appointment — set server-side and pulled via sync. Drives the live
  // "On my way" tracking entry; null for contractor-only CRM jobs.
  TextColumn get appointmentRemoteId => text().nullable()();
  TextColumn get ownerUserId => text()();
  IntColumn get customerId => integer().nullable().references(Customers, #id)();
  TextColumn get status => textEnum<JobStatus>()();
  TextColumn get serviceTitle => text()();
  TextColumn get serviceDescription => text().nullable()();
  TextColumn get serviceIntent => text().nullable()();
  RealColumn get priceMin => real().nullable()();
  RealColumn get priceMax => real().nullable()();
  RealColumn get laborTotal => real().nullable()();
  RealColumn get materialsTotal => real().nullable()();
  RealColumn get materialsMarkupPct =>
      real().withDefault(const Constant(0.15))();
  IntColumn get durationMinutes => integer().nullable()();
  DateTimeColumn get scheduledAt => dateTime().nullable()();
  TextColumn get address => text().nullable()();
  RealColumn get lat => real().nullable()();
  RealColumn get lng => real().nullable()();
  TextColumn get notes => text().nullable()();
  TextColumn get photoPathsJson => text().nullable()();
  // The job's punch list as a JSON array of tasks (see JobTask). Nullable:
  // most jobs have none. Whole-row LWW like the rest of the job.
  TextColumn get tasksJson => text().nullable()();
  DateTimeColumn get completedAt => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
}

class ChatThreads extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get remoteId => text().nullable().unique()();
  TextColumn get ownerUserId => text()();
  IntColumn get customerId => integer().nullable().references(Customers, #id)();
  TextColumn get sourceType => textEnum<ThreadSource>()();

  /// What the conversation is titled with — a name once we know one, so it is
  /// NOT a phone number despite the name. Use [customerPhone] to call someone.
  TextColumn get sourceNumber => text().nullable()();

  /// v18: the customer's actual number, kept apart from the title so tapping
  /// "Call" dials instead of trying to dial their name.
  TextColumn get customerPhone => text().nullable()();
  BoolColumn get isAiActive => boolean().withDefault(const Constant(true))();

  /// A 1:1 direct message (pro-to-pro or person-to-person), not an AI or
  /// appointment chat — so the conversation hides the AI take-over control.
  BoolColumn get isDirect => boolean().withDefault(const Constant(false))();
  TextColumn get status =>
      textEnum<ThreadStatus>().withDefault(Constant(ThreadStatus.open.name))();
  IntColumn get pinnedJobId => integer().nullable()();
  IntColumn get unreadCount => integer().withDefault(const Constant(0))();
  DateTimeColumn get lastMessageAt => dateTime().nullable()();

  /// One-line preview of the most recent message, for the thread list (so it
  /// reads like a real messaging inbox instead of just a name + date).
  TextColumn get lastMessagePreview => text().nullable()();

  /// Whether the last message was sent by the account owner (drives the
  /// "You: …" prefix and read-receipt ticks in the list).
  BoolColumn get lastMessageMine =>
      boolean().withDefault(const Constant(false))();

  /// Scheduled time of the linked appointment, when the thread has one.
  /// Powers the appointment chip and the "by appointment date" sort.
  DateTimeColumn get appointmentAt => dateTime().nullable()();
  TextColumn get appointmentStatus => text().nullable()();

  /// Appointment snapshot: service name, price range, customer display name and
  /// service address. Populated by _upsertThread when the backend thread
  /// carries an appointment object — lets MessengerJobCard + the in-chat pinned
  /// context (incl. its map) render without a local Job row.
  TextColumn get apptServiceTitle => text().nullable()();
  TextColumn get apptPriceRange => text().nullable()();
  TextColumn get apptCustomerName => text().nullable()();
  TextColumn get apptAddress => text().nullable()();
  TextColumn get apptRemoteId => text().nullable()();

  /// JSON array of the customer's ACTIVE appointments when there's more than
  /// one, mirrored from the backend's thread.appointments[]. Powers the
  /// swipeable multi-job carousel in the chat. Null/empty = single appointment
  /// (use the appt* snapshot fields above).
  TextColumn get apptListJson => text().nullable()();

  /// Inbox organization (device-local, like a real messenger): pinned threads
  /// sort to the top; muted threads suppress notifications.
  BoolColumn get pinned => boolean().withDefault(const Constant(false))();
  BoolColumn get muted => boolean().withDefault(const Constant(false))();

  /// Which surface this thread belongs to for the owner ('contractor' /
  /// 'client'), set from the server's index. Keeps a dual-profile user's
  /// contractor inbox and customer inbox separate — the inbox filters by the
  /// active surface so the two never mix.
  TextColumn get surface => text().nullable()();

  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
}

class ChatMessages extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get remoteId => text().nullable().unique()();
  IntColumn get threadId => integer().references(ChatThreads, #id)();

  /// Server-side author (`user_<id>`); null for locally-written bubbles.
  /// Needed to align human-vs-human chats and to render read receipts.
  TextColumn get senderUserId => text().nullable()();
  TextColumn get role => textEnum<MessageRole>()();
  TextColumn get content => text()();
  TextColumn get attachmentsJson => text().nullable()();
  TextColumn get aiActionJson => text().nullable()();

  /// A line between the contractor and the assistant that the customer never
  /// receives and never sees. Kept locally too, so the bubble the contractor
  /// just typed renders as private before the server round-trip lands.
  BoolColumn get isInternal =>
      boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
}

class Estimates extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get remoteId => text().nullable().unique()();
  TextColumn get ownerUserId => text()();
  IntColumn get jobId => integer().nullable().references(Jobs, #id)();
  IntColumn get customerId => integer().nullable().references(Customers, #id)();
  TextColumn get status => textEnum<EstimateStatus>()();
  TextColumn get serviceTitle => text()();
  TextColumn get serviceDescription => text().nullable()();
  RealColumn get laborTotal => real().withDefault(const Constant(0))();
  TextColumn get materialsJson => text().nullable()();
  RealColumn get materialsTotal => real().withDefault(const Constant(0))();
  RealColumn get markupPct => real().withDefault(const Constant(0.15))();
  RealColumn get priceMin => real().nullable()();
  RealColumn get priceMax => real().nullable()();
  TextColumn get confidence => textEnum<EstimateConfidence>().withDefault(
    Constant(EstimateConfidence.medium.name),
  )();
  TextColumn get photosJson => text().nullable()();
  DateTimeColumn get sentAt => dateTime().nullable()();
  DateTimeColumn get acceptedAt => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
}

class Appointments extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get remoteId => text().nullable().unique()();
  IntColumn get jobId => integer().references(Jobs, #id)();
  TextColumn get status => textEnum<AppointmentStatus>()();
  DateTimeColumn get startsAt => dateTime()();
  DateTimeColumn get endsAt => dateTime().nullable()();
  TextColumn get notes => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
}

/// The contractor's working availability — a single row per owner (mirrors the
/// server's global ProviderAvailability). JSON arrays are stored as TEXT to
/// match the backend's JSON casts so the data round-trips through sync 1:1.
class ContractorAvailability extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get remoteId => text().nullable()();
  TextColumn get ownerUserId => text().unique()();
  TextColumn get workDaysJson => text().withDefault(const Constant('[1,2,3,4,5]'))();
  TextColumn get slotsJson => text().withDefault(const Constant('[]'))();
  TextColumn get vacationDaysJson => text().nullable()();
  TextColumn get busySlotsJson => text().nullable()();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  DateTimeColumn get updatedAt => dateTime()();
}

class Invoices extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get remoteId => text().nullable().unique()();
  TextColumn get ownerUserId => text()();
  IntColumn get jobId => integer().nullable().references(Jobs, #id)();
  IntColumn get customerId => integer().nullable().references(Customers, #id)();
  TextColumn get status => textEnum<InvoiceStatus>()();
  RealColumn get totalCents => real().withDefault(const Constant(0))();
  TextColumn get pdfUrl => text().nullable()();
  DateTimeColumn get sentAt => dateTime().nullable()();
  DateTimeColumn get paidAt => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  // Professional invoice fields (v8): JSON line items
  // [{description, quantity, unitPriceCents, kind}], a tax rate (0..1), a flat
  // discount in cents, free-text notes, and an optional due date.
  TextColumn get itemsJson => text().nullable()();
  RealColumn get taxRate => real().withDefault(const Constant(0))();
  RealColumn get discountCents => real().withDefault(const Constant(0))();
  TextColumn get notes => text().nullable()();
  DateTimeColumn get dueAt => dateTime().nullable()();
}

class Receipts extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get remoteId => text().nullable().unique()();
  TextColumn get ownerUserId => text()();
  IntColumn get jobId => integer().nullable().references(Jobs, #id)();
  TextColumn get vendor => text().nullable()();
  RealColumn get totalCents => real().nullable()();
  TextColumn get itemsJson => text().nullable()();
  TextColumn get photoPath => text()();
  DateTimeColumn get capturedAt => dateTime()();
  DateTimeColumn get createdAt => dateTime()();
  // v8: expense category slug (materials/fuel/tools/...) + free-text notes.
  TextColumn get category => text().nullable()();
  TextColumn get notes => text().nullable()();

  /// v17: where the photo lives in the account. [photoPath] is this device's
  /// copy and is what shows offline; on a new phone that file is gone and this
  /// is the only way the proof behind the deduction still exists.
  TextColumn get photoUrl => text().nullable()();
}

class MileageLogs extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get remoteId => text().nullable().unique()();
  TextColumn get ownerUserId => text()();
  IntColumn get jobId => integer().nullable().references(Jobs, #id)();
  RealColumn get miles => real()();
  TextColumn get polylineJson => text().nullable()();
  DateTimeColumn get startedAt => dateTime()();
  DateTimeColumn get endedAt => dateTime().nullable()();
  TextColumn get notes => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  // v8: trip purpose (business/personal/medical/charity) for IRS categorisation.
  TextColumn get purpose => text().nullable()();
}

class Posts extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get remoteId => text().nullable().unique()();
  TextColumn get ownerUserId => text()();
  TextColumn get authorName => text().nullable()();
  IntColumn get jobId => integer().nullable().references(Jobs, #id)();
  TextColumn get caption => text().nullable()();
  TextColumn get beforePhotosJson => text().nullable()();
  TextColumn get afterPhotosJson => text().nullable()();
  /// Video media (JSON list of {url, thumbnail, processing, duration}), kept
  /// apart from photos so the card can render a player + an encoding state.
  TextColumn get videoJson => text().nullable()();
  TextColumn get categoriesJson => text().nullable()();
  TextColumn get priceBreakdownJson => text().nullable()();
  TextColumn get priceVisibility => textEnum<PriceVisibility>().withDefault(
    Constant(PriceVisibility.ranged.name),
  )();
  TextColumn get audience =>
      textEnum<PostAudience>().withDefault(Constant(PostAudience.local.name))();
  TextColumn get neighborhood => text().nullable()();
  TextColumn get city => text().nullable()();
  TextColumn get state => text().nullable()();
  RealColumn get starRating => real().nullable()();
  IntColumn get likeCount => integer().withDefault(const Constant(0))();
  IntColumn get commentCount => integer().withDefault(const Constant(0))();
  IntColumn get shareCount => integer().withDefault(const Constant(0))();
  BoolColumn get likedByMe => boolean().withDefault(const Constant(false))();
  TextColumn get status =>
      textEnum<PostStatus>().withDefault(Constant(PostStatus.published.name))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
}

/// Cached comments for feed posts. Local rows with `pending=true` are shown
/// with a "Sending…" badge until the outbox drains them to the cloud.
class Comments extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get remoteId => text().nullable().unique()();
  TextColumn get postRemoteId => text()();
  TextColumn get ownerUserId => text()();
  TextColumn get authorName => text()();
  TextColumn get body => text()();
  TextColumn get parentCommentRemoteId => text().nullable()();
  BoolColumn get pending => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
}

class MagicLinks extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get remoteId => text().nullable().unique()();
  IntColumn get customerId => integer().nullable().references(Customers, #id)();
  TextColumn get ownerUserId => text()();
  TextColumn get token => text()();
  TextColumn get note => text().nullable()();
  DateTimeColumn get expiresAt => dateTime()();
  DateTimeColumn get createdAt => dateTime()();
}

/// The offline write queue. Every mutation enqueues a row here; the
/// SyncCoordinator drains it to the cloud when online + signed in.
@DataClassName('OutboxEntry')
class OutboxEntries extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get idempotencyKey => text().unique()();
  TextColumn get operation => text()(); // e.g. 'job.create'
  TextColumn get payloadJson => text()();
  IntColumn get attempts => integer().withDefault(const Constant(0))();
  DateTimeColumn get lastAttemptAt => dateTime().nullable()();
  TextColumn get lastError => text().nullable()();
  TextColumn get status =>
      textEnum<OutboxStatus>().withDefault(const Constant('pending'))();
  DateTimeColumn get createdAt => dateTime()();
}
