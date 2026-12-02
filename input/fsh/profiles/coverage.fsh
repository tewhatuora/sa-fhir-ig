// ---------------------------------------------------------------------------
// Entitlement (Approval) - Coverage
// ---------------------------------------------------------------------------

Profile: SAEntitlementCoverage
Parent: Coverage
Id: sa-entitlement-coverage
Title: "SA Entitlement Coverage"
Description: """
A Special Authority Entitlement (Approval), returned by Search Entitlements
(`POST [base]/Coverage/_search`). Constructed from the current Entitlement record on every enquiry; it is **not** a
replay of the ClaimResponse returned at submission.

* `identifier` carries the Approval Number; `period` the effective and expiry dates. A lifetime Approval carries a
  far-future expiry date - there is no sentinel value.
* `beneficiary` is the patient to whom the Approval applies, identified by NHI (`beneficiary.identifier`). The Patient
  resource is not returned.
* The Special Authority Approval status (ACTIVE, CANCELLED, REVOKED or CLOSED), approval type, originating Application Number,
  requestor (prescriber), provider (pharmacy), form number and form version are carried in the `approval-detail`
  extension. `approval-detail.status` is authoritative.
* Coverage is carried in `approval-coverage` only for NPPA and panel Approvals.
* Approval versions are **not** FHIR resource versions. `meta.versionId` is not used and `vread`/`_history` are not
  supported. When `version-state=ALL` returns several versions, each is a distinct Coverage and recency is carried on
  `meta.lastUpdated` (when the Approval version was created).
* `status` and `payor` are mandatory in FHIR R4. `status` is derived from `approval-detail.status` (ACTIVE is `active`;
  CANCELLED, REVOKED and CLOSED are `cancelled`). `payor` is display-only.
"""
* ^status = #draft
* obeys sa-ent-1
* meta 1..1
* meta.versionId 0..0
* meta.lastUpdated 1..1 MS
* meta.lastUpdated ^short = "When the Approval version was created - orders versions by recency"
* extension contains
    ApprovalDetail named approvalDetail 1..1 MS and
    ApprovalCoverage named approvalCoverage 0..1 MS
* identifier 1..1 MS
* identifier ^short = "Approval Number"
* identifier.system 1..1
* identifier.system = $SA-ApprovalNumber (exactly)
* identifier.value 1..1
* status MS
* status ^short = "active | cancelled - derived from approval-detail.status"
* status ^comment = "Mandatory in FHIR R4. ACTIVE is active; CANCELLED, REVOKED and CLOSED are cancelled (sa-ent-1). The Special Authority status, including the distinction between CANCELLED, REVOKED and CLOSED, is carried only in approval-detail.status."
* type 0..0
* policyHolder 0..0
* subscriber 0..0
* subscriberId 0..0
* beneficiary MS
* beneficiary only Reference(SAPatient)
* beneficiary ^short = "The patient to whom the Approval applies - NHI identifier reference"
* dependent 0..0
* relationship 0..0
* period 1..1 MS
* period.start 1..1 MS
* period.end 1..1 MS
* period ^short = "Approval effective and expiry dates"
* payor 1..1 MS
* payor.reference 0..0
* payor.display 1..1
* payor ^short = "The funder. Mandatory in FHIR R4 - display only, e.g. Pharmac"
* class 0..0
* order 0..0
* network 0..0
* costToBeneficiary 0..0
* subrogation 0..0
* contract 0..0
