/// Workshop Status -> Vehicle intake, phone side (pure, no I/O).
///
/// Mirrors supabase/migrations/20261128090000_workshop_intake.sql and the web
/// `src/lib/workshopStatus/intake.js`. The server decides every rule; this
/// only avoids offering an action it would refuse.
library;

/// Priorities the server accepts (CHECK workshop_status_records_priority_check).
const List<String> kIntakePriorities = <String>[
  'Low',
  'Medium',
  'High',
  'Critical',
];

/// Work types that map onto work_orders.work_type when a job card is linked.
const List<String> kIntakeWorkTypes = <String>[
  'Repair',
  'Emergency',
  'Preventive Maintenance',
  'Service',
  'Tyre Change',
  'Inspection',
  'Other',
];

/// The minimum reason length the server accepts.
const int kIntakeMinReason = 5;

/// The caller's intake flags from workshop_status_my_permissions(). Fails
/// closed: anything that is not exactly `true` is false.
final class WorkshopIntakePermissions {
  const WorkshopIntakePermissions({
    this.intake = false,
    this.intakeConfirm = false,
  });

  factory WorkshopIntakePermissions.fromJson(Object? raw) {
    if (raw is! Map) return const WorkshopIntakePermissions();
    return WorkshopIntakePermissions(
      intake: raw['intake'] == true,
      intakeConfirm: raw['intake_confirm'] == true,
    );
  }

  final bool intake;
  final bool intakeConfirm;
  bool get any => intake || intakeConfirm;
}

/// One vehicle waiting for (or already past) confirmation.
final class WorkshopIntakeRecord {
  const WorkshopIntakeRecord({
    required this.id,
    required this.assetNo,
    required this.confirmStatus,
    required this.source,
    required this.routedTo,
    required this.active,
    this.site,
    this.regNo,
    this.complaint,
    this.jobCardRef,
    this.priority,
    this.submittedBy,
    this.submittedByName,
    this.submittedAt,
    this.updatedAt,
  });

  factory WorkshopIntakeRecord.fromRow(Map<String, dynamic> row) {
    String? s(String k) {
      final Object? v = row[k];
      final String t = v == null ? '' : v.toString().trim();
      return t.isEmpty ? null : t;
    }

    final Object? routed = row['routed_to'];
    return WorkshopIntakeRecord(
      id: s('id') ?? '',
      assetNo: s('asset_no') ?? '',
      confirmStatus: s('confirm_status') ?? 'confirmed',
      source: s('intake_source') ?? 'excel_upload',
      routedTo: routed is List
          ? routed.map((Object? e) => e.toString()).toList(growable: false)
          : const <String>[],
      active: row['current_active'] == true,
      site: s('site'),
      regNo: s('reg_no'),
      complaint: s('complaint'),
      jobCardRef: s('job_card_ref'),
      priority: s('priority'),
      submittedBy: s('submitted_by'),
      submittedByName: s('submitted_by_name'),
      submittedAt: DateTime.tryParse(s('submitted_at') ?? ''),
      updatedAt: s('updated_at'),
    );
  }

  final String id;
  final String assetNo;
  final String confirmStatus;
  final String source;
  final List<String> routedTo;
  final bool active;
  final String? site;
  final String? regNo;
  final String? complaint;
  final String? jobCardRef;
  final String? priority;
  final String? submittedBy;
  final String? submittedByName;
  final DateTime? submittedAt;
  final String? updatedAt;

  bool get isPending => active && confirmStatus == 'pending_confirm';

  /// Routed to this person and still waiting.
  bool isWaitingFor(String userId) =>
      isPending && userId.isNotEmpty && routedTo.contains(userId);

  /// Nobody confirms a vehicle they entered (the database trigger refuses it
  /// too; this only hides the button).
  bool isOwnEntry(String userId) => userId.isNotEmpty && submittedBy == userId;

  bool canConfirm(String userId) => isWaitingFor(userId) && !isOwnEntry(userId);
}

/// Upper case, no spaces: the server's asset key.
String intakeAssetKey(String value) =>
    value.replaceAll(RegExp(r'\s+'), '').toUpperCase();

/// Is a reason long enough for the server?
bool intakeReasonOk(String reason) => reason.trim().length >= kIntakeMinReason;

/// The ingest outcome of one row, as the server reports it.
enum IntakeOutcome {
  added,
  updated,
  unchanged,
  alreadyListed,
  invalid,
  released,
  unknown
}

IntakeOutcome intakeOutcomeOf(Object? raw) {
  if (raw is! Map) return IntakeOutcome.unknown;
  final Object? rows = raw['rows'];
  final Object? first = rows is List && rows.isNotEmpty ? rows.first : null;
  final String o = first is Map ? (first['outcome']?.toString() ?? '') : '';
  return switch (o) {
    'new' => IntakeOutcome.added,
    'updated' => IntakeOutcome.updated,
    'unchanged' => IntakeOutcome.unchanged,
    'already_listed' => IntakeOutcome.alreadyListed,
    'invalid' => IntakeOutcome.invalid,
    'released' => IntakeOutcome.released,
    _ => IntakeOutcome.unknown,
  };
}

/// The confirm outcome for one id (`confirmed`, `refused`, `already_confirmed`,
/// `not_routed_to_you`, `released`).
String intakeConfirmOutcome(Object? raw, String id) {
  if (raw is! Map) return 'unknown';
  final Object? results = raw['results'];
  if (results is! List) return 'unknown';
  for (final Object? r in results) {
    if (r is Map && r['id']?.toString() == id) {
      return r['outcome']?.toString() ?? 'unknown';
    }
  }
  return 'unknown';
}

// ---- auto-fill (mirror of web openItemsByAsset in intake.js) ---------------

/// Statuses that still count as open (live CHECK values, read 2026-11-29).
const List<String> kOpenRepairStatuses = <String>['submitted', 'acknowledged'];
const List<String> kOpenActionStatuses = <String>['Open', 'In Progress'];
const List<String> kClosedWorkOrderStatuses = <String>[
  'Completed',
  'Closed',
  'Cancelled',
];

/// The vehicle as the fleet register knows it. Shown read only.
final class IntakeFleetVehicle {
  const IntakeFleetVehicle({
    required this.assetNo,
    this.plate = '',
    this.type = '',
    this.make = '',
    this.site = '',
  });

  factory IntakeFleetVehicle.fromRow(Map<String, dynamic> r) =>
      IntakeFleetVehicle(
        assetNo: _s(r['asset_no']),
        plate: _s(r['registration_no']),
        type: _s(r['vehicle_type']),
        make: <String>[
          _s(r['make']),
          _s(r['model']),
        ].where((String v) => v.isNotEmpty).join(' '),
        site: _s(r['site']).toUpperCase(),
      );

  final String assetNo;
  final String plate;
  final String type;
  final String make;
  final String site;
}

/// One open item of a vehicle that can fill the complaint and job card.
final class IntakeOpenItem {
  const IntakeOpenItem({
    required this.id,
    required this.source,
    this.ref = '',
    this.complaint = '',
    this.jobCard = '',
    this.workType,
    this.priority,
    this.at = '',
  });

  /// `repair_request`, `corrective_action` or `work_order`.
  final String source;
  final String id;
  final String ref;
  final String complaint;
  final String jobCard;
  final String? workType;
  final String? priority;
  final String at;
}

String _s(Object? v) => v == null ? '' : v.toString().trim();

String? _okPriority(Object? v) {
  final String s = _s(v).toLowerCase();
  if (s.isEmpty) return null;
  final String p = s[0].toUpperCase() + s.substring(1);
  return kIntakePriorities.contains(p) ? p : null;
}

String? _okWorkType(Object? v) {
  final String s = _s(v);
  return kIntakeWorkTypes.contains(s) ? s : null;
}

/// Open items newest first. A repair request already turned into an open work
/// order is shown once, as the work order.
List<IntakeOpenItem> intakeOpenItems({
  List<Map<String, dynamic>> repairs = const <Map<String, dynamic>>[],
  List<Map<String, dynamic>> actions = const <Map<String, dynamic>>[],
  List<Map<String, dynamic>> workOrders = const <Map<String, dynamic>>[],
}) {
  final Set<String> woNos = workOrders
      .map((Map<String, dynamic> w) => _s(w['work_order_no']))
      .where((String v) => v.isNotEmpty)
      .toSet();
  final Map<String, Map<String, dynamic>> woById =
      <String, Map<String, dynamic>>{
    for (final Map<String, dynamic> w in workOrders) _s(w['id']): w,
  };
  final List<IntakeOpenItem> out = <IntakeOpenItem>[];
  for (final Map<String, dynamic> r in repairs) {
    if (!kOpenRepairStatuses.contains(_s(r['status']))) continue;
    final String wo = _s(r['work_order_no']);
    if (wo.isNotEmpty && woNos.contains(wo)) continue;
    out.add(
      IntakeOpenItem(
        id: 'rr:${_s(r['id'])}',
        source: 'repair_request',
        ref: _s(r['rfr_no']),
        complaint: <String>[
          _s(r['fault_category']),
          _s(r['description']),
        ].where((String v) => v.isNotEmpty).join(': '),
        jobCard: wo,
        workType: 'Repair',
        priority: _okPriority(r['priority']),
        at: _s(r['reported_at']).isEmpty
            ? _s(r['created_at'])
            : _s(r['reported_at']),
      ),
    );
  }
  for (final Map<String, dynamic> a in actions) {
    if (!kOpenActionStatuses.contains(_s(a['status']))) continue;
    final Map<String, dynamic>? wo = woById[_s(a['work_order_id'])];
    out.add(
      IntakeOpenItem(
        id: 'ca:${_s(a['id'])}',
        source: 'corrective_action',
        ref: _s(a['title']),
        complaint:
            _s(a['title']).isEmpty ? _s(a['description']) : _s(a['title']),
        jobCard: _s(wo?['work_order_no']),
        workType: _okWorkType(wo?['work_type']),
        priority: _okPriority(a['priority']),
        at: _s(a['created_at']),
      ),
    );
  }
  for (final Map<String, dynamic> w in workOrders) {
    if (kClosedWorkOrderStatuses.contains(_s(w['status']))) continue;
    out.add(
      IntakeOpenItem(
        id: 'wo:${_s(w['id'])}',
        source: 'work_order',
        ref: _s(w['work_order_no']),
        complaint: _s(w['description']),
        jobCard: _s(w['work_order_no']),
        workType: _okWorkType(w['work_type']),
        priority: _okPriority(w['priority']),
        at: _s(w['opened_at']).isEmpty
            ? _s(w['created_at'])
            : _s(w['opened_at']),
      ),
    );
  }
  const List<String> order = <String>[
    'repair_request',
    'corrective_action',
    'work_order',
  ];
  out.sort((IntakeOpenItem x, IntakeOpenItem y) {
    final int t = y.at.compareTo(x.at);
    return t != 0
        ? t
        : order.indexOf(x.source).compareTo(order.indexOf(y.source));
  });
  return out;
}

/// What the phone knows about a typed asset code.
final class IntakeVehicleLookup {
  const IntakeVehicleLookup({
    this.vehicle,
    this.items = const <IntakeOpenItem>[],
    this.sites = const <String>[],
  });

  /// Null when the code is not in this country's fleet register.
  final IntakeFleetVehicle? vehicle;
  final List<IntakeOpenItem> items;

  /// Active site names of the site register (upper case).
  final List<String> sites;
}
