Changes to this implementation guide, most recent first.

| Date | Version | Change |
|---|---|---|
| 2026-12-14 | 0.3.11 | Added optional `supportingInfo` entries for waiver requests: `waiver-supporting-information` and `waiver-clinical-rationale`. Moved `request-for-waiver` from QuestionnaireResponse to `supportingInfo`.  |
| 2026-12-11 | 0.3.10 | Added an optional `supportingInfo` entry with category `no-signature-present`. |
| 2026-12-11 | 0.3.9 | [SA Practitioner](StructureDefinition-sa-practitioner.html) has an optional `email` `telecom` slice for the Applicant's email address. |
| 2026-12-11 | 0.3.8 | Update constraints for [SA Claim](StructureDefinition-sa-claim.html), comments are now optional on all applications.  |
| 2026-12-09 | 0.3.7 | [SA Patient](StructureDefinition-sa-patient.html) `name` and `address` are now required, with exactly one of each (`1..1`). |
| 2026-12-04 | 0.3.6 | Updated examples for submit application. The [SA Outcome Code](CodeSystem-sa-outcome-code.html) code system is now a fragment, with one example `SAD000.001`. |
| 2026-12-04 | 0.3.5 | `QuestionnaireResponse.authored` is now optional, `Claim.created` is used instead. Application type moved from a claim extension to supportingInfo. The requested effective and expiry dates move from the `requested-period` extension to `Claim.billablePeriod`. The nominated pharmacy moves from the `nominated-pharmacy` extension to `Claim.careTeam`. |
| 2026-12-03 | 0.3.4 | Non-standard Application details on `Claim`: `prescription` (identifier-only, e.g. [SA PTDS Prescription Id](NamingSystem-sa-ptds-prescription-id.html)) and `supportingInfo` entries for `application-reason`, `comment` and `exemption` (type from the new [SA Exemption Type](ValueSet-sa-exemption-type.html) value set). These require a `subType` (`sa-claim-2`). Added a RISK example. |
| 2026-12-03 | 0.3.3 | The QuestionnaireResponse is now required only for standard Applications (invariant `sa-claim-3`). A non-standard Application, identified by `Claim.subType`, is submitted without one. Added `clientReference` to the [submission-context](StructureDefinition-submission-context.html) extension for Applications without a QuestionnaireResponse. |
| 2026-12-03 | 0.3.2 | `Claim.subType` now carries the pre-approval type of a non-standard Application, from the [SA Approval Type](ValueSet-sa-approval-type.html) value set. Added the optional `nominated-pharmacy` extension on `Claim`, identifying the pharmacy nominated to dispense by its pharmacy claimant number. |
| 2026-12-03 | 0.3.1 | Added the optional `requested-period` extension on `Claim`, carrying the requested effective and expiry dates for non-standard Applications such as exemptions. |
| 2026-12-02 | 0.3.0 | The optional `Organization` is removed from the [SA Submission Bundle](StructureDefinition-sa-submission-bundle.html). Added the optional `application-type` extension on `Claim` (`INITIAL` or `RENEWAL`). |
| 2026-12-02 | 0.2.3 | Move Enquire Entitlement page to `enquire-entitlement.html` from `enquire-approval.html`. |
| 2026-12-02 | 0.2.2 | Update Entitlement Enquiry to improve documentation. |
| 2026-12-02 | 0.2.1 | Update to use new HNZ FHIR template. |
| 2026-11-30 | 0.2.0 | Entitlement (Approval) Enquiry now returns `Coverage` ([SA Entitlement Coverage](StructureDefinition-sa-entitlement-coverage.html)) instead of SA Approval ClaimResponse, which is removed. |
| 2026-11-17 | 0.1.3 | Search Applications and Search Approvals now use `POST [type]/_search`. Added the minimum search criteria for Search Applications. SA Practitioner `address` now uses the NZ Base `NzAddress` datatype, so the Applicant's suburb is carried in the NZ Base suburb extension. |
| 2026-10-15 | 0.1.0 | Initial draft. |
{:.grid}
