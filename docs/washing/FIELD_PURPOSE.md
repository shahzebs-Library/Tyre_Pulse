# Vehicle washing: what each field is for

Owner rule (2026-11-28): a wash always covers the whole vehicle, so marking
sides or parts is not logical, and every field on the form must have a clear
purpose. This table records the decision for every field the phone
(`tyre_pulse_flutter/lib/features/washing`) and the web Quick Log
(`src/pages/VehicleWashing.jsx`) showed before this change.

Live data behind the decisions (275 wash records): area filled on 5, bay 5,
water_liters 5, duration_min 5, odometer_km 7, washed_by 24, cost always 0,
photos on 270, wash_time and next_wash_due on all, verification on 264,
wash_type only Exterior or Full, status only Completed. `wash_details` held
only checklist, chemical_status, chemicals and version: no sides or areas were
ever stored.

No database column is dropped. Older records keep their values; the record
view and the vehicle PDF still show an area or bay when a record has one.

| Field | Decision | Why |
|---|---|---|
| Vehicle (asset number) | Keep | What was washed. Drives site, vehicle type and the due date. |
| Site | Keep (from the vehicle, not typed on the phone) | Where; used in every report filter. |
| Vehicle type | Keep (from the vehicle) | Reporting by class. |
| Wash date / time | Keep (date locked to today on the phone, time stamped at save) | When; drives compliance and next due. |
| Who washed / entered by | Keep (from the sign-in on the phone; optional operator name on the web for office entry) | Accountability. |
| Wash type | Keep, only Exterior or Full | The one real choice: was the cabin cleaned too. These are the only two values ever recorded. Other CHECK values stay valid for old records and filters. |
| Sides of the vehicle (front, left, rear, right, top) | Removed (phone) | A wash is the whole vehicle. Never stored. |
| Parts / areas (exterior body, engine bay, undercarriage, cabin, tyres and rims, drum and hopper, steam) | Removed (phone) | Same reason; Full vs Exterior already says whether the cabin was done. Never stored. |
| Waterless switch | Removed (phone) | Never used; no Waterless record exists. |
| Before and after photos | Keep, required on the phone | Proof the wash happened; stamped with time and GPS. Optional on the web Quick Log (office back entry). |
| Chemicals used | Keep | Printed in the wash PDF, the Excel export and a report filter. |
| Washing checklist (5 items) | Removed from the phone form | The web dropped it earlier (owner decision) and no report reads it; photos are the proof. Stored as an empty list; older checklists still show on the record. |
| Status (In Progress / Completed) | Removed from the forms; saved as Completed | A logged wash has its after photos, so it is done. Every live record is Completed. Schedules keep Scheduled, and supervisors can still correct status. |
| Area (yard location text, web) | Removed from forms, register, export and corrections | Filled on 5 of 275; no purpose for an in-house wash. |
| Wash bay | Removed from forms, register, export and corrections | Filled on 5 of 275. |
| Odometer | Removed from forms and corrections | Filled on 7 of 275; meter readings belong to meter logs. |
| Water litres, duration | Not on any form (removed earlier) | No purpose; kept in the database for old rows. |
| Cost | Not entered; removed from the form review, the register and the export | Washing is in house at no charge and is never a cost driver. The record view still says "No charge". |
| Notes | Keep (optional) | Anything unusual about the wash. |
| Verification | Keep | Supervisor check of a driver's wash. |
| Next wash due | Keep (computed) | Drives the overdue list. |

Still shown in reporting filters: area and bay filters remain on the web
reporting and log filters for the few old records that carry them.
