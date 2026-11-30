/// Shared enums persisted in Drift via `textEnum`. Keep the value order
/// stable; Drift stores the enum name, so renames are breaking.
library;

enum UserRole { consumer, contractor }

enum VerificationStatus { none, pending, verified, rejected }

enum ThreadSource { sms, inApp, magicLink, manual, lead }

enum ThreadStatus { open, snoozed, archived }

enum MessageRole { user, assistant, system, contractor }

/// A job's lifecycle. [pending] is a lead the assistant is still working out:
/// the customer and service are known but no time is set yet, so it shows in
/// the inbox with the price and date blank.
enum JobStatus { pending, estimated, scheduled, inProgress, completed, cancelled }

enum EstimateStatus { draft, sent, accepted, expired }

enum EstimateConfidence { high, medium, low, unsure }

enum AppointmentStatus { scheduled, enRoute, inProgress, completed, cancelled }

enum InvoiceStatus { draft, sent, paid, overdue }

enum PriceVisibility { public, ranged, hidden }

enum PostAudience { local, followers, private }

enum PostStatus { draft, published, flagged, removed }

enum OutboxStatus { pending, sent, failed }
