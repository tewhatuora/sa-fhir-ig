// ---------------------------------------------------------------------------
// Extensions
// ---------------------------------------------------------------------------

// --- QuestionnaireResponse extensions ---------------------------------------

Extension: ReferringPractitioner
Id: referring-practitioner
Title: "Referring Practitioner"
Description: """
The referring practitioner for a Special Authority Application.

The referrer is **asserted by the applicant**. It is never authenticated and never verified, and the service does not establish
that the named referrer agreed to the referral. Only registration details are held for the referrer.
"""
* ^status = #draft
* ^context[0].type = #element
* ^context[0].expression = "QuestionnaireResponse"
* value[x] 1..1
* value[x] only Reference(SAPractitioner)

Extension: RequestForWaiver
Id: request-for-waiver
Title: "Request For Waiver"
Description: "Indicates the applicant is requesting a waiver. Treated as `false` when absent."
* ^status = #draft
* ^context[0].type = #element
* ^context[0].expression = "QuestionnaireResponse"
* value[x] 1..1
* value[x] only boolean

// --- Claim extensions --------------------------------------------------------

Extension: NominatedPharmacy
Id: nominated-pharmacy
Title: "Nominated Pharmacy"
Description: """
The pharmacy nominated to dispense under the requested Approval, identified by its pharmacy claimant number.

Optional. Where the Application is approved, the same identifier is carried on the resulting Entitlement in
`approval-detail.provider`, and can be searched with the `provider` search parameter on `Coverage`.
"""
* ^status = #draft
* ^context[0].type = #element
* ^context[0].expression = "Claim"
* value[x] 1..1
* value[x] only Identifier
* valueIdentifier.system 1..1
* valueIdentifier.system = $SA-ClaimantNumber (exactly)
* valueIdentifier.value 1..1

Extension: RequestedPeriod
Id: requested-period
Title: "Requested Period"
Description: """
The period for which the Approval is requested: the effective date (`start`) and the expiry date (`end`).

Supplied **only** for non-standard Applications whose period is set by the submitter, such as exemptions. Standard
Special Authority Applications SHALL NOT supply it: their period is determined by the form on approval.

`start` is required. `end` is omitted for an Approval with no expiry (a lifetime Approval). The dates actually approved
are returned in `ClaimResponse.preAuthPeriod` and on the Entitlement (`Coverage.period`), and may differ from those
requested.
"""
* ^status = #draft
* ^context[0].type = #element
* ^context[0].expression = "Claim"
* value[x] 1..1
* value[x] only Period
* valuePeriod.start 1..1
* valuePeriod.start ^short = "Requested effective date"
* valuePeriod.end ^short = "Requested expiry date - omitted for a lifetime Approval"

Extension: ApplicationType
Id: application-type
Title: "Application Type"
Description: """
Whether the Special Authority Application is an initial application (`INITIAL`) or a renewal of an existing Approval
(`RENEWAL`). Optional. Where it is absent, the service determines the type from the patient's existing Approvals.
"""
* ^status = #draft
* ^context[0].type = #element
* ^context[0].expression = "Claim"
* value[x] 1..1
* value[x] only code
* valueCode from SAApplicationTypeVS (required)

Extension: SubmissionContext
Id: submission-context
Title: "Submission Context"
Description: """
**Asserted** source context for a submission. This is provenance only: it MUST NOT override the authenticated identity,
and MUST NOT be used for authentication or authorisation.

Clients may omit it, in which case the API derives the values from the authenticated channel context.

In FHIR R4 `Bundle` is a `Resource`, not a `DomainResource`, and cannot carry extensions, so this extension is carried
on the focal `Claim`. See Modelling Notes.
"""
* ^status = #draft
* ^context[0].type = #element
* ^context[0].expression = "Claim"
* extension contains
    practiceId 0..1 MS and
    workstationId 0..1 MS and
    sourceSystemId 0..1 MS and
    sourceSystemVendor 0..1 MS and
    sourceSubmittedAt 0..1 MS and
    submittingUserName 0..1 MS and
    clientReference 0..1 MS
* extension[practiceId] ^short = "Practice Id"
* extension[practiceId].value[x] only string
* extension[workstationId] ^short = "PMS workstation / PC Id"
* extension[workstationId].value[x] only string
* extension[sourceSystemId] ^short = "PMS Id"
* extension[sourceSystemId].value[x] only string
* extension[sourceSystemVendor] ^short = "Client vendor"
* extension[sourceSystemVendor].value[x] only string
* extension[sourceSubmittedAt] ^short = "Client timestamp, source system clock"
* extension[sourceSubmittedAt].value[x] only dateTime
* extension[submittingUserName] ^short = "PMS login user name - not an authenticated identity"
* extension[submittingUserName].value[x] only string
* extension[clientReference] ^short = "Submitter's own reference - for Applications without a QuestionnaireResponse"
* extension[clientReference] ^definition = "The submitter's own reference for the Application, used for support and duplicate investigation. For a standard Application it is carried in QuestionnaireResponse.identifier instead; supply it here only for an Application that has no QuestionnaireResponse."
* extension[clientReference].value[x] only string

// --- ClaimResponse extensions ------------------------------------------------

Extension: ApplicationStatus
Id: application-status
Title: "Application Status"
Description: """
The status and outcome of a Special Authority Application. The same shape is returned whether the status
arrives synchronously from `$submit` or later through Application Enquiry.

Carried on `ClaimResponse`. It may also be carried on `Claim` in Application Enquiry results so that the
`application-status` search parameter on `Claim` has an element to evaluate (see Modelling Notes).
"""
* ^status = #draft
* ^context[0].type = #element
* ^context[0].expression = "ClaimResponse"
* ^context[1].type = #element
* ^context[1].expression = "Claim"
* obeys sa-appstatus-1
* extension contains
    status 1..1 MS and
    outcome 0..1 MS and
    outcomeCode 0..1 MS and
    outcomeReason 0..1 MS
* extension[status] ^short = "SUBMITTED | PENDING_REVIEW | CANCELLED | DONE"
* extension[status].value[x] only code
* extension[status].valueCode from SAApplicationStatusVS (required)
* extension[outcome] ^short = "APPROVED | INVALID | DECLINED - present only where status is DONE"
* extension[outcome].value[x] only code
* extension[outcome].valueCode from SAApplicationOutcomeVS (required)
* extension[outcomeCode] ^short = "Machine readable reason, from the Error Code Catalogue"
* extension[outcomeCode].value[x] only Coding
* extension[outcomeCode].valueCoding from SAOutcomeCodeVS (extensible)
* extension[outcomeReason] ^short = "Human readable reason"
* extension[outcomeReason].value[x] only string

Extension: ExistingApproval
Id: existing-approval
Title: "Existing Approval"
Description: """
Detail of a conflicting Approval, returned only on the synchronous `$submit` response where the Application was
declined because a conflicting Approval exists. Not returned on Application Enquiry.
"""
* ^status = #draft
* ^context[0].type = #element
* ^context[0].expression = "ClaimResponse"
* extension contains
    approvalType 1..1 MS and
    approvalNumber 1..1 MS and
    effectiveDate 0..1 MS and
    expiryDate 0..1 MS
* extension[approvalType].value[x] only code
* extension[approvalType].valueCode from SAApprovalTypeVS (extensible)
* extension[approvalNumber].value[x] only Identifier
* extension[approvalNumber].valueIdentifier.system = $SA-ApprovalNumber
* extension[approvalNumber].valueIdentifier.value 1..1
* extension[effectiveDate].value[x] only date
* extension[expiryDate].value[x] only date

Extension: ApprovalDetail
Id: approval-detail
Title: "Approval Detail"
Description: """
Special Authority facts about an Entitlement (Approval) that have no existing `Coverage` element: the Approval status,
approval type, originating Application Number, requestor (prescriber), provider (pharmacy), and schedule form number
and version.

The Approval status is carried here because `Coverage.status` (financial resource status) cannot express ACTIVE,
CANCELLED, REVOKED and CLOSED. `formNumber` and `formVersion` are facts about the Approval. They deliberately do **not** reuse
the `Questionnaire.url|version` canonical used for submission.
"""
* ^status = #draft
* ^context[0].type = #element
* ^context[0].expression = "Coverage"
* extension contains
    approvalType 1..1 MS and
    status 1..1 MS and
    applicationNumber 0..1 MS and
    requestor 0..1 MS and
    provider 0..1 MS and
    formNumber 0..1 MS and
    formVersion 0..1 MS
* extension[approvalType] ^short = "CHEM | RISK | HOSP | EXCP | TEMPLETON ..."
* extension[approvalType].value[x] only code
* extension[approvalType].valueCode from SAApprovalTypeVS (extensible)
* extension[status] ^short = "ACTIVE | CANCELLED | REVOKED | CLOSED"
* extension[status].value[x] only code
* extension[status].valueCode from SAApprovalStatusVS (required)
* extension[applicationNumber] ^short = "Application Number of the originating Application, where available"
* extension[applicationNumber].value[x] only Identifier
* extension[applicationNumber].valueIdentifier.system 1..1
* extension[applicationNumber].valueIdentifier.system = $SA-ApplicationNumber (exactly)
* extension[applicationNumber].valueIdentifier.value 1..1
* extension[requestor] ^short = "Prescriber who requested the Approval - HPI CPN"
* extension[requestor] ^definition = "The practitioner associated with the originating Application. Entitlements are always held against the practitioner's HPI CPN, and the requestor search parameter accepts the HPI CPN only."
* extension[requestor].value[x] only Identifier
* extension[requestor].valueIdentifier.system 1..1
* extension[requestor].valueIdentifier.system = $HPI-CPN (exactly)
* extension[requestor].valueIdentifier.value 1..1
* extension[provider] ^short = "Pharmacy (provider) eligible to dispense under the Approval"
* extension[provider] ^definition = "The pharmacy identifier, system-qualified so that the provider token search can match on system|value. Currently the pharmacy claimant number. Present only where the Approval carries a provider."
* extension[provider].value[x] only Identifier
* extension[provider].valueIdentifier.system 1..1
* extension[provider].valueIdentifier.value 1..1
* extension[formNumber] ^short = "Schedule form number. Absent where not applicable, e.g. EXCP and TEMPLETON."
* extension[formNumber].value[x] only string
* extension[formVersion] ^short = "Schedule form version. May be absent for older Approvals."
* extension[formVersion].value[x] only string

Extension: ApprovalCoverage
Id: approval-coverage
Title: "Approval Coverage"
Description: """
Coverage of an Approval, carried **only** for EXPLICIT_PHARMACEUTICALS, PRODUCT_CATEGORY and ALL_PHARMACEUTICALS.
Absent for SCHEDULE_HIERARCHY coverage: a standard CHEM/RISK Approval's coverage is re-derivable from
`approval-detail.formNumber` and `formVersion` against the schedule. NPPA and panel Approvals have no schedule
form to derive coverage from, so their coverage is carried explicitly.
"""
* ^status = #draft
* ^context[0].type = #element
* ^context[0].expression = "Coverage"
* obeys sa-cov-1 and sa-cov-2
* extension contains
    type 1..1 MS and
    pharmaceutical 0..* MS and
    category 0..1 MS
* extension[type].value[x] only code
* extension[type].valueCode from SACoverageTypeVS (required)
* extension[pharmaceutical] ^short = "Covered pharmaceutical - only when type is EXPLICIT_PHARMACEUTICALS"
* extension[pharmaceutical] obeys sa-cov-3
* extension[pharmaceutical].value[x] 0..0
* extension[pharmaceutical].extension contains
    pharmacode 0..1 MS and
    ctppId 0..1 MS and
    description 0..1 MS
* extension[pharmaceutical].extension[pharmacode].value[x] only string
* extension[pharmaceutical].extension[ctppId].value[x] only string
* extension[pharmaceutical].extension[description].value[x] only string
* extension[category] ^short = "Product category - only when type is PRODUCT_CATEGORY"
* extension[category].value[x] only string
