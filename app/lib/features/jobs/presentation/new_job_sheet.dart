import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hometown_workforce/core/constants/app_sizes.dart';
import 'package:hometown_workforce/core/db/database.dart';
import 'package:hometown_workforce/core/db/database_provider.dart';
import 'package:hometown_workforce/core/db/enums.dart';
import 'package:hometown_workforce/core/errors/failure.dart';
import 'package:hometown_workforce/core/errors/failure_l10n.dart';
import 'package:hometown_workforce/core/errors/result.dart';
import 'package:hometown_workforce/core/extensions/context_extensions.dart';
import 'package:hometown_workforce/core/forms/fields/app_address_field.dart';
import 'package:hometown_workforce/core/forms/fields/app_datetime_field.dart';
import 'package:hometown_workforce/core/forms/fields/app_money_field.dart';
import 'package:hometown_workforce/core/forms/fields/app_search_picker.dart';
import 'package:hometown_workforce/core/forms/form_controller.dart';
import 'package:hometown_workforce/core/maps/map_preview.dart';
import 'package:hometown_workforce/core/maps/maps_api.dart';
import 'package:hometown_workforce/core/router/app_routes.dart';
import 'package:hometown_workforce/core/session/session_controller.dart';
import 'package:hometown_workforce/core/utils/formatters.dart';
import 'package:hometown_workforce/core/widgets/app_form_sheet.dart';
import 'package:hometown_workforce/core/widgets/app_icons.dart';
import 'package:hometown_workforce/core/widgets/app_snackbar.dart';
import 'package:hometown_workforce/core/widgets/app_text.dart';
import 'package:hometown_workforce/core/widgets/app_text_field.dart';
import 'package:hometown_workforce/core/widgets/premium_gate.dart';
import 'package:hometown_workforce/features/ai_estimator/data/estimator_repository.dart';
import 'package:hometown_workforce/features/ai_estimator/domain/estimate_draft.dart';
import 'package:hometown_workforce/features/ai_estimator/presentation/estimate_draft_page.dart';
import 'package:hometown_workforce/features/customers/data/customers_repository.dart';
import 'package:hometown_workforce/features/customers/presentation/new_customer_sheet.dart';
import 'package:hometown_workforce/features/estimates/data/estimates_repository.dart';
import 'package:hometown_workforce/features/jobs/data/job_guide_repository.dart';
import 'package:hometown_workforce/features/jobs/data/job_photo_sync.dart';
import 'package:hometown_workforce/features/jobs/data/job_task.dart';
import 'package:hometown_workforce/features/jobs/data/job_task_photo_sync.dart';
import 'package:hometown_workforce/features/jobs/data/job_text_parser_repository.dart';
import 'package:hometown_workforce/features/jobs/data/jobs_repository.dart';
import 'package:hometown_workforce/features/jobs/data/punch_list_repository.dart';
import 'package:hometown_workforce/features/jobs/domain/job_guide.dart';
import 'package:hometown_workforce/features/jobs/presentation/widgets/checklist_editor.dart';
import 'package:hometown_workforce/features/jobs/presentation/widgets/how_to_guide_box.dart';
import 'package:hometown_workforce/features/jobs/presentation/widgets/job_photo_image.dart';
import 'package:hometown_workforce/features/notifications/data/notification_service.dart';
import 'package:hometown_workforce/features/onboarding/data/onboarding_prefs.dart';
import 'package:hometown_workforce/features/schedule/data/appointments_api.dart';
import 'package:hometown_workforce/features/store/domain/tool_rights.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';

/// Bottom-sheet form to create or edit a job offline. Fully dynamic: a
/// searchable customer picker (with inline "add customer"), currency fields
/// with low/high range validation, a date/time picker with quick chips, and
/// Places address autocomplete + map preview. Save is blocked until valid.
class NewJobSheet extends ConsumerStatefulWidget {
  const NewJobSheet({
    super.key,
    this.existing,
    this.initialParsed,
    this.focusPaste = false,
    this.linkThreadId,
  });

  final Job? existing;

  /// The conversation this job came out of, when it came out of one.
  ///
  /// Jason, after the assistant stalled on a booking: "So I had to manually
  /// create it as a new job, that also confused the system by making extra
  /// message cards." Pinning the created job to its thread is what stops the
  /// backend's pending snapshot and the new local row from both showing.
  final int? linkThreadId;

  /// When opened from a received message (e.g. the inbox "turn into a job"
  /// action), the already-parsed fields to pre-fill the form with.
  final ParsedJob? initialParsed;

  /// Open with the "paste a message" box focused — the Text→Job entry point,
  /// so it is visibly distinct from the blank New Job form.
  final bool focusPaste;

  /// Presents the sheet. Returns `true` if a job was created/updated.
  static Future<bool?> show(
    BuildContext context, {
    Job? existing,
    ParsedJob? initialParsed,
    bool focusPaste = false,
    int? linkThreadId,
    String? title,
  }) => AppFormSheet.show<bool>(
    context,
    title:
        title ??
        (existing == null ? context.l10n.jobNew : context.l10n.jobEdit),
    child: NewJobSheet(
      existing: existing,
      initialParsed: initialParsed,
      focusPaste: focusPaste,
      linkThreadId: linkThreadId,
    ),
  );

  @override
  ConsumerState<NewJobSheet> createState() => _NewJobSheetState();
}

class _NewJobSheetState extends ConsumerState<NewJobSheet> {
  late final _service = TextEditingController(
    text: widget.existing?.serviceTitle ?? '',
  );
  late final _priceLow = TextEditingController(
    text: widget.existing?.priceMin?.toStringAsFixed(0) ?? '',
  );
  late final _priceHigh = TextEditingController(
    text: widget.existing?.priceMax?.toStringAsFixed(0) ?? '',
  );
  late final _notes = TextEditingController(text: widget.existing?.notes ?? '');
  late final _address = TextEditingController(
    text: widget.existing?.address ?? '',
  );
  late DateTime? _scheduledAt = widget.existing?.scheduledAt;
  late int? _durationMinutes = widget.existing?.durationMinutes;
  late int? _customerId = widget.existing?.customerId;

  /// A quote built from this form, saved as the job's estimate with the job.
  EstimateForJob? _quote;

  /// Photos of the job — fed to the AI estimator (better price + materials
  /// list) and persisted on the job. Seeded from an existing job's photos.
  late final List<String> _photos = _initialPhotos(widget.existing);

  /// path -> before/during/after, for the photos this sheet added. Seeded from
  /// what the job already carries so re-saving never relabels an old photo.
  late final Map<String, String> _photoKinds = {
    for (final p in decodePhotoEntries(widget.existing?.photoPathsJson))
      if (p.kind != null) p.path: p.kind!,
  };
  final _picker = ImagePicker();

  static List<String> _initialPhotos(Job? job) => [
    ...decodePhotoPaths(job?.photoPathsJson),
  ];

  /// The job's punch list, seeded from the existing job. The ChecklistEditor
  /// owns the live editing; this holds the current value for save.
  late List<JobTask> _tasks = decodeTasks(widget.existing?.tasksJson);

  Future<void> _pickPhotos() async {
    final picked = await _picker.pickMultiImage(
      maxWidth: 1600,
      maxHeight: 1600,
      imageQuality: 80,
    );
    if (picked.isEmpty || !mounted) return;
    setState(() => _photos.addAll(picked.map((x) => x.path)));
    _labelNewPhotos(picked.length);
  }

  /// Label what was just added from where the job stands.
  ///
  /// Kept beside the picker rather than at upload time on purpose: the photo
  /// is a before shot because of the moment it was taken, and by the time it
  /// reaches the server the job may have finished.
  void _labelNewPhotos(int count) {
    final status = widget.existing?.status ?? JobStatus.pending;
    final kind = photoKindFor(status);
    for (var i = _photoKinds.length; i < _photos.length; i++) {
      _photoKinds[_photos[i]] = kind;
    }
    if (count > 0) _sync();
  }

  /// "Paste the customer's message" box (Tier 1 auto-fill from free text).
  final _paste = TextEditingController();
  final _pasteFocus = FocusNode();

  final _form = FormController();
  GeoPlace? _place;
  bool _saving = false;
  bool _parsing = false;
  bool _scanning = false;
  bool _suggesting = false;
  // Set once an AI price has been written into the range fields, so the
  // "Suggest price" CTA can show a subtle "AI-suggested" confirmation.
  bool _priceSuggested = false;

  // The How To Guide box: blank until the contractor asks for it, then the
  // method plus the arithmetic behind the price. Kept in state rather than in
  // a controller because none of it is editable — it is a reading, not a
  // field, and letting it be typed into would invite edits that the next tap
  // silently discards.
  bool _guiding = false;
  JobGuide? _guide;

  @override
  void initState() {
    super.initState();
    _form
      ..field('service', required: true)
      ..field('priceLow')
      ..field('priceHigh');
    for (final c in [_service, _priceLow, _priceHigh]) {
      c.addListener(_sync);
    }
    // Text→Job entry point: land in the paste box so it reads as a distinct
    // flow from the blank New Job form.
    if (widget.focusPaste) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _pasteFocus.requestFocus();
      });
    }
    _sync();
  }

  bool _appliedInitial = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Pre-fill from a message parsed elsewhere (inbox action / home composer).
    // Done here, not in initState, because _applyParsed reads context.l10n —
    // Localizations is only available once dependencies are ready.
    if (!_appliedInitial && widget.initialParsed != null) {
      _appliedInitial = true;
      _applyParsed(widget.initialParsed!);
    }
  }

  /// Apply parsed fields to the form, only overwriting empty fields so a
  /// re-parse never clobbers something the contractor already typed.
  void _applyParsed(ParsedJob p) {
    if (p.serviceTitle != null && _service.text.trim().isEmpty) {
      _service.text = p.serviceTitle!;
    }
    if (p.address != null && _address.text.trim().isEmpty) {
      _address.text = p.address!;
    }
    if (p.scheduledAt != null) _scheduledAt = p.scheduledAt;
    // Only the description goes to notes now. The name and phone used to be
    // appended here as prose, which is why Jason's pasted conversations came
    // out with the customer field still empty — see _attachParsedCustomer.
    if (p.serviceDescription != null) {
      final existing = _notes.text.trim();
      _notes.text = existing.isEmpty
          ? p.serviceDescription!
          : '$existing\n${p.serviceDescription!}';
    }
    // A pasted list becomes the punch list. Only when there isn't one already,
    // so a re-parse never wipes tasks the contractor has been editing.
    if (p.tasks.isNotEmpty && _tasks.isEmpty) {
      const uuid = Uuid();
      _tasks = [
        for (final t in p.tasks)
          JobTask(id: uuid.v4(), title: t.title, section: t.section),
      ];
    }
    _sync();
    unawaited(_attachParsedCustomer(p));
  }

  /// Put the parsed person in the customer field, not in the notes.
  ///
  /// Jason: "its annoying everytime i manually create a job by pasting a long
  /// text conversations in the auto fill job creator text box [...] The AI
  /// wont pull the person's name, phone number, etc. from the conversation and
  /// populate the that info in the appointment card. I think there is a
  /// different system that handles the name and phone number."
  ///
  /// He was right that it is a different system: the customer is a record with
  /// its own id, and the parse only ever produced loose strings. This bridges
  /// the two — matching an existing customer by phone before creating one, so
  /// a repeat customer keeps one file instead of gaining a duplicate on every
  /// pasted conversation.
  ///
  /// Runs off the critical path: the form is already filled and usable, and a
  /// customer lookup failing is not a reason to lose the rest of the parse.
  Future<void> _attachParsedCustomer(ParsedJob p) async {
    if (!p.hasContact || _customerId != null) return;
    final id = await ref
        .read(customersRepositoryProvider)
        .findOrCreateFromContact(
          name: p.contactName,
          phone: p.contactPhone,
          email: p.contactEmail,
          address: p.address,
        );
    if (!mounted || id == null) return;
    setState(() => _customerId = id);
    _sync();
  }

  Future<void> _autofillFromText() async {
    final text = _paste.text.trim();
    if (text.isEmpty || _parsing) return;
    FocusScope.of(context).unfocus();
    setState(() => _parsing = true);
    final result = await ref.read(jobTextParserRepositoryProvider).parse(text);
    if (!mounted) return;
    setState(() => _parsing = false);
    result.fold(
      (parsed) {
        if (!parsed.hasContent) {
          AppSnackBar.show(
            context,
            context.l10n.jobParseNothing,
            isError: true,
          );
          return;
        }
        setState(() => _applyParsed(parsed));
        AppSnackBar.show(context, context.l10n.jobParseFilled);
      },
      (f) =>
          AppSnackBar.show(context, f.localized(context.l10n), isError: true),
    );
  }

  /// Photograph a printed or handwritten punch list and let the AI turn it into
  /// tasks, appended to whatever's already there. Tier 1 — the button only
  /// shows when unlocked, and the server enforces it too.
  Future<void> _scanPunchList() async {
    if (_scanning) return;
    final picked = await _picker.pickMultiImage(
      maxWidth: 1600,
      maxHeight: 1600,
      imageQuality: 80,
    );
    if (picked.isEmpty || !mounted) return;
    FocusScope.of(context).unfocus();
    setState(() => _scanning = true);
    final result = await ref
        .read(punchListRepositoryProvider)
        .parsePhotos(picked.map((x) => x.path).toList());
    if (!mounted) return;
    setState(() => _scanning = false);
    result.fold(
      (tasks) {
        if (tasks.isEmpty) {
          AppSnackBar.show(
            context,
            context.l10n.punchListFailed,
            isError: true,
          );
          return;
        }
        const uuid = Uuid();
        setState(() {
          _tasks = [
            ..._tasks,
            for (final t in tasks)
              JobTask(id: uuid.v4(), title: t.title, section: t.section),
          ];
        });
        AppSnackBar.show(context, context.l10n.jobParseFilled);
      },
      (f) =>
          AppSnackBar.show(context, f.localized(context.l10n), isError: true),
    );
  }

  /// The text the estimator works from: the service title plus any notes the
  /// contractor (or the parser) filled in, so the price reflects the full job.
  String get _estimateDescription {
    final parts = <String>[
      _service.text.trim(),
      _notes.text.trim(),
    ].where((s) => s.isNotEmpty);
    return parts.join('\n');
  }

  // Estimating is possible with a service title OR photos — photos alone let
  // the AI vision model size up the job and build a materials list.
  bool get _canEstimate =>
      _service.text.trim().isNotEmpty || _photos.isNotEmpty;

  /// Run the estimator: with photos it uses the vision model (better price +
  /// materials list); without photos it falls back to text-only.
  Future<Result<EstimateDraft>> _runEstimator() {
    final repo = ref.read(estimatorRepositoryProvider);
    final rate = ref.read(defaultHourlyRateProvider);
    if (_photos.isNotEmpty) {
      return repo.analyze(
        photoPaths: _photos,
        note: _estimateDescription,
        customerId: _customerId,
        hourlyRate: rate,
      );
    }
    return repo.analyzeText(
      description: _estimateDescription,
      customerId: _customerId,
      hourlyRate: rate,
    );
  }

  /// Ask the AI estimator for a labor-only price range and drop it into the
  /// low/high fields. Fast, keeps the contractor in the job form.
  Future<void> _suggestPrice() async {
    if (_suggesting || !_canEstimate) return;
    FocusScope.of(context).unfocus();
    setState(() => _suggesting = true);
    final result = await _runEstimator();
    if (!mounted) return;
    setState(() => _suggesting = false);
    result.fold(
      (draft) {
        final lo = draft.estimateMin;
        final hi = draft.estimateMax;
        if (lo == null && hi == null) {
          AppSnackBar.show(
            context,
            context.l10n.jobParseNothing,
            isError: true,
          );
          return;
        }
        setState(() {
          if (lo != null) _priceLow.text = lo.toStringAsFixed(0);
          if (hi != null) _priceHigh.text = hi.toStringAsFixed(0);
          _priceSuggested = true;
        });
        _sync();
        AppSnackBar.show(context, context.l10n.jobPriceSuggested);
      },
      (f) =>
          AppSnackBar.show(context, f.localized(context.l10n), isError: true),
    );
  }

  /// Fill the guide box, and move the price if the engine could put a number
  /// on the work.
  ///
  /// Jason, 20 Aug: "when the form is filled out and the user pushes a button
  /// 'How To Guide' it will fill it with a description like you get on
  /// Google... Then that answer could automatically update the low and high
  /// estimated price."
  ///
  /// The two halves arrive together and are used separately on purpose. The
  /// method is prose; the low and high are arithmetic from the pricing engine.
  /// A guide with no price still fills the box — plenty of real work has no row
  /// in the rate table and the method is worth reading anyway — and a price is
  /// never written from anything but the engine's own numbers.
  Future<void> _howToGuide() async {
    if (_guiding || _service.text.trim().isEmpty) return;
    FocusScope.of(context).unfocus();
    setState(() => _guiding = true);

    final result = await ref
        .read(jobGuideRepositoryProvider)
        .forJob(
          serviceTitle: _service.text.trim(),
          notes: _notes.text.trim().isEmpty ? null : _notes.text.trim(),
        );

    if (!mounted) return;
    setState(() => _guiding = false);

    result.fold(
      (guide) {
        if (guide.isEmpty) {
          AppSnackBar.show(
            context,
            context.l10n.howToGuideNeedMore,
            isError: true,
          );
          return;
        }

        setState(() {
          _guide = guide;
          if (guide.hasPrice) {
            _priceLow.text = guide.priceMin!.toStringAsFixed(0);
            _priceHigh.text = guide.priceMax!.toStringAsFixed(0);
            _priceSuggested = true;
          }
        });

        if (guide.hasPrice) {
          _sync();
          AppSnackBar.show(context, context.l10n.howToGuidePriceApplied);
        }
      },
      (f) {
        // The guide is the AI of How To Guides on the server. Like Snap, a 403
        // opens where to get it (the store for a pro who bought the tool, the
        // plans otherwise): an error toast from inside this sheet lands on the
        // page behind it, where nobody sees it.
        if (f is ForbiddenFailure) {
          unawaited(context.push(unlockPathFor(ref, 'how_to')));
          return;
        }
        AppSnackBar.show(context, f.localized(context.l10n), isError: true);
      },
    );
  }

  /// Build a full quote (materials + labor, live-priced) from the job text and
  /// open the estimate draft. This is the bridge from a job into the connected
  /// quote flow — the draft can be saved or converted right back to a job.
  Future<void> _generateQuote() async {
    if (_suggesting || !_canEstimate) return;
    FocusScope.of(context).unfocus();
    setState(() => _suggesting = true);
    final result = await _runEstimator();
    if (!mounted) return;
    setState(() => _suggesting = false);
    result.fold(
      (draft) {
        unawaited(_takeQuote(draft));
      },
      (f) =>
          AppSnackBar.show(context, f.localized(context.l10n), isError: true),
    );
  }

  /// The quote comes back to this form: its price fills the price fields and
  /// it is saved as this job's estimate when the job is saved, linked to the
  /// job and the customer, so the job's invoice can import it.
  Future<void> _takeQuote(EstimateDraft draft) async {
    final quote = await Navigator.of(context).push<EstimateForJob>(
      MaterialPageRoute<EstimateForJob>(
        builder: (_) => EstimateDraftPage(draft: draft, forJobSheet: true),
      ),
    );
    if (quote == null || !mounted) return;
    setState(() {
      _quote = quote;
      _priceLow.text = quote.priceMin.toStringAsFixed(0);
      _priceHigh.text = quote.priceMax.toStringAsFixed(0);
      _sync();
    });
  }

  void _sync() {
    _form.field('service').setValue(_service.text);
    _form.field('priceLow').setValue(_priceLow.text);
    _form.field('priceHigh').setValue(_priceHigh.text);
  }

  @override
  void dispose() {
    _pasteFocus.dispose();
    for (final c in [
      _service,
      _priceLow,
      _priceHigh,
      _notes,
      _address,
      _paste,
    ]) {
      c.dispose();
    }
    _form.dispose();
    super.dispose();
  }

  bool get _priceRangeOk {
    final lo = AppMoneyField.valueOf(_priceLow.text);
    final hi = AppMoneyField.valueOf(_priceHigh.text);
    return lo == 0 || hi == 0 || hi >= lo;
  }

  Future<void> _addCustomer(String query) async {
    final createdId = await NewCustomerSheet.show(
      context,
      initialName: query.trim().isEmpty ? null : query.trim(),
    );
    if (!mounted || createdId == null) return;
    setState(() => _customerId = createdId);
  }

  Future<void> _save() async {
    if (_saving) return;
    if (!_form.isValid || !_priceRangeOk) {
      _form.revealAll();
      setState(() {});
      return;
    }
    final title = _service.text.trim();
    setState(() => _saving = true);
    final repo = ref.read(jobsRepositoryProvider);
    // Free anonymous cap (docs/01 magnet pillar): 50 local jobs, then nudge
    // to create an account. Signed-in users are uncapped.
    final anonymous = ref.read(ownerUserIdProvider).startsWith('local_');
    if (widget.existing == null && anonymous && await repo.atCap()) {
      if (!mounted) return;
      setState(() => _saving = false);
      AppSnackBar.show(context, context.l10n.jobCapReached, isError: true);
      return;
    }
    final priceMin = _priceLow.text.trim().isEmpty
        ? null
        : AppMoneyField.valueOf(_priceLow.text);
    final priceMax = _priceHigh.text.trim().isEmpty
        ? null
        : AppMoneyField.valueOf(_priceHigh.text);
    final notes = _notes.text.trim().isEmpty ? null : _notes.text.trim();
    final address = _address.text.trim().isEmpty ? null : _address.text.trim();

    // A booked job's time lives on its appointment, and the sync endpoint
    // will not move it — deliberately, because every edit carries a time and
    // a stale one would drag the customer. So if the contractor changed the
    // time of a booked job here, move the booking first, through the door
    // that checks the hour and tells the customer. If that is refused, say so
    // and keep the sheet open rather than saving a time nobody agreed to.
    final existing = widget.existing;
    if (existing?.appointmentRemoteId != null &&
        _scheduledAt != null &&
        existing!.scheduledAt != _scheduledAt) {
      final moved = await ref
          .read(appointmentsApiProvider)
          .reschedule(existing.appointmentRemoteId!, _scheduledAt!);
      if (!mounted) return;
      final refusal = moved.fold<String?>(
        (_) => null,
        (f) => f.localizedForScheduling(context.l10n),
      );
      if (refusal != null) {
        setState(() => _saving = false);
        AppSnackBar.show(context, refusal, isError: true);
        return;
      }
    }

    final result = widget.existing == null
        ? await repo.create(
            serviceTitle: title,
            priceMin: priceMin,
            priceMax: priceMax,
            notes: notes,
            scheduledAt: _scheduledAt,
            // Kept even on a dateless lead: the picker hides without a date,
            // but wiping the value made re-dating a 4-hour job silently reset
            // it to the 1-hour default.
            durationMinutes: _durationMinutes,
            address: address,
            customerId: _customerId,
            photoPaths: _photos,
            photoKinds: _photoKinds,
            tasks: _tasks,
          )
        : await repo.update(
            widget.existing!.copyWith(
              serviceTitle: title,
              priceMin: Value(priceMin),
              priceMax: Value(priceMax),
              notes: Value(notes),
              scheduledAt: Value(_scheduledAt),
              durationMinutes: Value(_durationMinutes),
              address: Value(address),
              customerId: Value(_customerId),
              // Without this, editing a job dropped every photo on it. The
              // labels ride along, or a before shot loses which end it was
              // the first time the job is edited.
              photoPathsJson: Value(
                _photos.isEmpty
                    ? null
                    : encodePhotoEntries([
                        for (final p in _photos)
                          JobPhoto(p, kind: _photoKinds[p]),
                      ]),
              ),
              tasksJson: Value(encodeTasks(_tasks)),
            ),
          );
    if (!mounted) return;
    result.fold(
      (value) {
        final jobId = widget.existing?.id ?? (value is int ? value : null);
        final quote = _quote;
        if (jobId != null && quote != null) {
          unawaited(
            ref
                .read(estimatesRepositoryProvider)
                .create(
                  serviceTitle: quote.draft.serviceTitle,
                  serviceDescription: quote.draft.serviceDescription,
                  laborTotal: quote.laborTotal,
                  materialsTotal: quote.materialsTotal,
                  markupPct: quote.markupPct,
                  priceMin: quote.priceMin,
                  priceMax: quote.priceMax,
                  confidence: quote.draft.confidence,
                  materials: quote.draft.materialsJson,
                  jobId: jobId,
                  customerId: _customerId,
                ),
          );
        }
        if (jobId != null) {
          // Point the conversation at the job it produced, so the thread stops
          // showing the backend's pending snapshot beside a real row and a
          // second save cannot make a second job.
          if (widget.linkThreadId != null) {
            unawaited(
              ref
                  .read(appDatabaseProvider)
                  .pinThreadJob(
                    widget.linkThreadId!,
                    jobId,
                  ),
            );
          }
          final notifier = ref.read(notificationServiceProvider);
          if (_scheduledAt != null) {
            unawaited(
              notifier.scheduleJobReminder(
                jobId: jobId,
                scheduledAt: _scheduledAt!,
                title: title,
                address: address,
              ),
            );
          } else {
            unawaited(notifier.cancelJobReminder(jobId));
          }
          // The camera hands back a path into a cache the OS can wipe, so the
          // photos aren't really kept until they're hosted. The job is already
          // saved; this catches up in the background and swaps the paths for
          // URLs, retrying on the next save if it can't right now.
          unawaited(ref.read(jobPhotoSyncProvider).push(jobId));
          // Task photos upload the same way, but re-enqueue a jobUpdate so the
          // hosted URLs reach the server's tasks column (not a photo relation).
          unawaited(ref.read(jobTaskPhotoSyncProvider).push(jobId));
        }
        AppSnackBar.success(context, context.l10n.jobSaved);
        Navigator.of(context).pop(true);
      },
      (f) {
        setState(() => _saving = false);
        AppSnackBar.show(context, f.localized(context.l10n), isError: true);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    _form.field('service').requiredMessage = l10n.fieldRequired;
    final customers = ref.watch(allCustomersProvider).value ?? const [];
    final selectedCustomer = _customerId == null
        ? null
        : customers.where((c) => c.id == _customerId).firstOrNull;

    // Tier 1 "paste a message → auto-fill" affordance, only when creating.
    final canParse = gateReasonFor(ref, GateTier.tier1) == GateReason.unlocked;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.existing == null) ...[
          if (canParse)
            _PasteToFill(
              controller: _paste,
              parsing: _parsing,
              focusNode: _pasteFocus,
              onAutofill: () => unawaited(_autofillFromText()),
            )
          else
            const PremiumGate(
              tier: GateTier.tier1,
              compact: true,
              child: SizedBox.shrink(),
            ),
          const SizedBox(height: Sp.s14),
        ],
        AppTextField(
          label: l10n.jobService,
          controller: _service,
          hint: l10n.jobServiceHint,
          autofocus: widget.existing == null,
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(height: Sp.s14),
        // Photos sit right under Service and above price, so the AI has the
        // full picture for a sharper estimate + materials list (Jason's ask).
        JobPhotoPicker(
          paths: _photos,
          onAdd: () => unawaited(_pickPhotos()),
          onRemove: (i) => setState(() => _photos.removeAt(i)),
        ),
        const SizedBox(height: Sp.s14),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: AppMoneyField(
                label: l10n.jobPriceLow,
                controller: _priceLow,
                onChanged: (_) => setState(() {}),
              ),
            ),
            const SizedBox(width: Sp.s12),
            Expanded(
              child: AppMoneyField(
                label: l10n.jobPriceHigh,
                controller: _priceHigh,
                errorText: _priceRangeOk ? null : l10n.fieldPriceRange,
                onChanged: (_) => setState(() {}),
              ),
            ),
          ],
        ),
        // AI pricing bridge (Tier 1): suggest a price for this job, or build a
        // full quote with materials and jump straight into the estimate flow —
        // so a job, its price and its quote are one connected motion.
        if (canParse && _canEstimate) ...[
          const SizedBox(height: Sp.s10),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _suggesting
                      ? null
                      : () => unawaited(_suggestPrice()),
                  icon: _suggesting
                      ? const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(AppIcons.sparkle, size: 16),
                  label: Text(
                    _suggesting
                        ? l10n.jobPricingThinking
                        : l10n.jobSuggestPrice,
                  ),
                ),
              ),
              const SizedBox(width: Sp.s10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _suggesting
                      ? null
                      : () => unawaited(_generateQuote()),
                  icon: const Icon(AppIcons.quote, size: 16),
                  label: Text(l10n.jobGenerateQuote),
                ),
              ),
            ],
          ),
          if (_priceSuggested) ...[
            const SizedBox(height: Sp.s6),
            Row(
              children: [
                Icon(
                  AppIcons.sparkleFill,
                  size: 12,
                  color: context.portal.accentStrong,
                ),
                const SizedBox(width: Sp.s4),
                Expanded(
                  child: LabelText.s(
                    l10n.jobPriceSuggested,
                    color: context.portal.accentStrong,
                  ),
                ),
              ],
            ),
          ],
        ],
        const SizedBox(height: Sp.s14),
        AppDateTimeField(
          label: l10n.jobScheduledFor,
          value: _scheduledAt,
          onChanged: (v) => setState(() => _scheduledAt = v),
        ),
        if (_scheduledAt != null) ...[
          const SizedBox(height: Sp.s14),
          _DurationPicker(
            start: _scheduledAt!,
            minutes: _durationMinutes,
            onChanged: (m) => setState(() => _durationMinutes = m),
          ),
        ],
        const SizedBox(height: Sp.s14),
        AppSearchPicker<Customer>(
          label: l10n.jobPickCustomer,
          hint: l10n.jobNoCustomer,
          leadingIcon: AppIcons.user,
          items: customers,
          value: selectedCustomer,
          labelOf: (c) => [c.firstName, c.lastName ?? ''].join(' ').trim(),
          subtitleOf: (c) => c.phone ?? c.email ?? '',
          onSelected: (c) => setState(() => _customerId = c.id),
          onCreateNew: _addCustomer,
        ),
        const SizedBox(height: Sp.s14),
        AppAddressField(
          label: l10n.jobAddress,
          controller: _address,
          onResolved: (place) => setState(() => _place = place),
          onChanged: (_) => setState(() {}),
          textInputAction: TextInputAction.next,
        ),
        if (_place != null) ...[
          const SizedBox(height: Sp.s12),
          MapPreview(
            lat: _place!.lat,
            lng: _place!.lng,
            height: 140,
            label: l10n.jobAddress,
          ),
        ],
        const SizedBox(height: Sp.s14),
        AppTextField(label: l10n.jobNotes, controller: _notes, maxLines: 3),
        // "another text box that expands below the notes" — Jason, 22 Aug.
        // Blank until asked for, and the button sits inside it so the box is
        // visibly the thing the button fills.
        const SizedBox(height: Sp.s10),
        HowToGuideBox(
          guide: _guide,
          busy: _guiding,
          // The controller, not a bool. Typing into a TextEditingController
          // rebuilds nothing, so a flag computed here left the button frozen
          // disabled on every new job — filled-in form, dead button, no error.
          service: _service,
          onPressed: () => unawaited(_howToGuide()),
        ),
        const SizedBox(height: Sp.s14),
        ChecklistEditor(
          value: _tasks,
          onChanged: (tasks) => _tasks = tasks,
        ),
        if (canParse) ...[
          const SizedBox(height: Sp.s8),
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton.icon(
              onPressed: _scanning ? null : () => unawaited(_scanPunchList()),
              icon: _scanning
                  ? const SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(AppIcons.camera, size: 16),
              label: Text(
                _scanning ? l10n.punchListParsing : l10n.taskAiFromPhoto,
              ),
            ),
          ),
        ],
        const SizedBox(height: Sp.s20),
        ListenableBuilder(
          listenable: _form,
          builder: (context, _) {
            final canSave = _form.isValid && _priceRangeOk && !_saving;
            return FilledButton(
              onPressed: canSave ? _save : null,
              child: Text(l10n.commonSave),
            );
          },
        ),
      ],
    );
  }
}

/// A "paste the customer's message → auto-fill the form" panel. The contractor
/// drops in an SMS/email/chat and the app extracts the job fields (Tier 1).
class _PasteToFill extends StatelessWidget {
  const _PasteToFill({
    required this.controller,
    required this.parsing,
    required this.onAutofill,
    this.focusNode,
  });

  final TextEditingController controller;
  final bool parsing;
  final VoidCallback onAutofill;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    // A clean card (not the mint accentSoft, which fought the teal button
    // right below it) with a soft accent hairline — the teal FilledButton
    // stays the only saturated element, so the box reads calm and premium.
    return Container(
      padding: const EdgeInsets.all(Sp.s14),
      decoration: BoxDecoration(
        color: context.colors.surface,
        borderRadius: BorderRadius.circular(Rd.large),
        border: Border.all(
          color: context.portal.accent.withValues(alpha: 0.18),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTextField(
            label: l10n.jobPasteMessage,
            controller: controller,
            focusNode: focusNode,
            hint: l10n.jobPasteHint,
            maxLines: 3,
          ),
          const SizedBox(height: Sp.s10),
          FilledButton.icon(
            onPressed: parsing ? null : onAutofill,
            icon: parsing
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(AppIcons.sparkle, size: 18),
            label: Text(parsing ? l10n.jobParsing : l10n.jobAutofill),
          ),
        ],
      ),
    );
  }
}

/// Horizontal strip of job photos with an "add" tile. Photos feed the AI
/// estimator and persist on the job.

/// Quick duration selector for a scheduled job: preset chips (1h, 2h, half /
/// full day) plus a custom picker, and a live "ends at" line so the contractor
/// knows exactly when the job frees up — the fix for overlapping manual jobs.
class _DurationPicker extends StatelessWidget {
  const _DurationPicker({
    required this.start,
    required this.minutes,
    required this.onChanged,
  });

  final DateTime start;
  final int? minutes;
  final ValueChanged<int?> onChanged;

  static const _presets = <int>[60, 120, 240, 480];

  String _label(BuildContext context, int m) {
    final l10n = context.l10n;
    return switch (m) {
      60 => l10n.jobDuration1h,
      120 => l10n.jobDuration2h,
      240 => l10n.jobDurationHalfDay,
      480 => l10n.jobDurationFullDay,
      _ => l10n.jobDurationCustom,
    };
  }

  Future<void> _pickCustom(BuildContext context) async {
    final initial = minutes ?? 60;
    final picked = await showModalBottomSheet<int>(
      context: context,
      builder: (ctx) {
        var hours = initial ~/ 60;
        var mins = initial % 60;
        return StatefulBuilder(
          builder: (ctx, setSheet) => SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(Sp.s20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TitleText.m(ctx.l10n.jobDuration),
                  const SizedBox(height: Sp.s12),
                  Row(
                    children: [
                      Expanded(
                        child: _Stepper(
                          label: 'h',
                          value: hours,
                          max: 12,
                          onChanged: (v) => setSheet(() => hours = v),
                        ),
                      ),
                      const SizedBox(width: Sp.s12),
                      Expanded(
                        child: _Stepper(
                          label: 'min',
                          value: mins,
                          max: 45,
                          step: 15,
                          onChanged: (v) => setSheet(() => mins = v),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: Sp.s16),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () {
                        final total = hours * 60 + mins;
                        Navigator.of(ctx).pop(total > 0 ? total : 60);
                      },
                      child: Text(ctx.l10n.commonDone),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
    if (picked != null) onChanged(picked);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isPreset = minutes != null && _presets.contains(minutes);
    final end = minutes == null ? null : start.add(Duration(minutes: minutes!));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LabelText.s(l10n.jobDuration, uppercase: true),
        const SizedBox(height: Sp.s8),
        Wrap(
          spacing: Sp.s8,
          runSpacing: Sp.s8,
          children: [
            for (final p in _presets)
              ChoiceChip(
                label: Text(_label(context, p)),
                selected: minutes == p,
                onSelected: (_) => onChanged(p),
              ),
            ChoiceChip(
              label: Text(
                minutes != null && !isPreset
                    ? _label(context, minutes!)
                    : l10n.jobDurationCustom,
              ),
              selected: minutes != null && !isPreset,
              onSelected: (_) => unawaited(_pickCustom(context)),
            ),
          ],
        ),
        if (end != null) ...[
          const SizedBox(height: Sp.s6),
          Row(
            children: [
              Icon(
                AppIcons.timer,
                size: 13,
                color: context.colors.onSurface.withValues(alpha: 0.5),
              ),
              const SizedBox(width: Sp.s4),
              BodyText.s(
                l10n.scheduleEndsAt(Fmt.time(end)),
                muted: true,
              ),
            ],
          ),
        ],
      ],
    );
  }
}

/// A compact +/- stepper used inside the custom-duration sheet.
class _Stepper extends StatelessWidget {
  const _Stepper({
    required this.label,
    required this.value,
    required this.max,
    required this.onChanged,
    this.step = 1,
  });

  final String label;
  final int value;
  final int max;
  final int step;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        IconButton.filledTonal(
          onPressed: value <= 0 ? null : () => onChanged(value - step),
          icon: const Icon(AppIcons.minus, size: 16),
        ),
        Column(
          children: [
            TitleText.m('$value'),
            LabelText.s(
              label,
              color: context.colors.onSurface.withValues(alpha: 0.5),
            ),
          ],
        ),
        IconButton.filledTonal(
          onPressed: value >= max ? null : () => onChanged(value + step),
          icon: const Icon(AppIcons.add, size: 16),
        ),
      ],
    );
  }
}
