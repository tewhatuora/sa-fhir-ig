// ---------------------------------------------------------------------------
// Claim and ClaimResponse
// ---------------------------------------------------------------------------

RuleSet: SANoFinancialClaimResponse
// Monetary amounts are never present on a Special Authority Application or Approval
* payeeType 0..0
* item 0..0
* addItem 0..0
* adjudication 0..0
* total 0..0
* payment 0..0
* fundsReserve 0..0
* formCode 0..0
* form 0..0
* insurance 0..0

Profile: SAClaim
Parent: Claim
Id: sa-claim
Title: "SA Claim"
Description: """
A Special Authority Application: a request for authorisation of funded pharmaceuticals in advance of their supply, i.e.
a `Claim` with `use = preauthorization`. Submitted inside an SA Submission Bundle to `Claim/$submit`.

* For a standard Special Authority Application, the clinical criteria and answers are carried by the
  `QuestionnaireResponse` referenced from `supportingInfo`. A non-standard Application (identified by `subType`), which
  is not assessed against a Pharmaceutical Schedule form, has no `QuestionnaireResponse` (invariant `sa-claim-3`).
* `provider` references the Applicant - the same `Practitioner` as `QuestionnaireResponse.author`, where there is one. FHIR R4 `Claim` has
  no `requestor` element; the custom `requestor` search parameter evaluates `Claim.provider`, so
  `requestor:Practitioner.identifier` searches and `_include=Claim:requestor` resolve to the Applicant.
* `identifier` carries the **Application Number only**. It is absent on submission and is populated by the API.
* `item` is used **only** for non-standard Applications that request specific pharmaceuticals (e.g. NPPA, RISK and
  panel approval), where no form declares coverage. Standard Special Authority Applications SHALL NOT supply `item`;
  coverage is derived from the resolved form at decision time.
* Financial elements are constrained out. Monetary amounts are never present.
* `insurance` is mandatory in FHIR R4 `Claim`. It carries a logical reference to the Pharmaceutical Schedule and has no
  other meaning (see Modelling Notes).
"""
* obeys sa-claim-2 and sa-claim-3 and sa-claim-4
* ^status = #draft
* extension contains
    SubmissionContext named submissionContext 0..1 MS and
    ApplicationStatus named applicationStatus 0..1 MS
* extension[submissionContext] ^short = "Asserted source context - provenance only"
* extension[applicationStatus] ^short = "Populated by the API on Application Enquiry. SHALL NOT be sent on submission."
* identifier 0..1 MS
* identifier ^short = "Application Number - populated by the API, absent on submission"
* identifier.system 1..1
* identifier.system = $SA-ApplicationNumber (exactly)
* identifier.value 1..1
* status = #active
* type = $claim-type#pharmacy
* subType 0..1 MS
* subType from SAApprovalTypeVS (required)
* subType ^short = "Pre-approval type - non-standard Applications only, e.g. EXCP, HOSP, TEMPLETON"
* subType ^comment = "Identifies the type of Approval requested for a non-standard Application, i.e. one that is not assessed against a Pharmaceutical Schedule form. Absent for standard Special Authority Applications, whose type is determined by the form. A non-standard Application is defined by subType being specified, and SHALL supply at least one of the non-standard elements: item, billablePeriod, prescription, or the application-reason or exemption supportingInfo entries (sa-claim-2). A standard Application, with no subType, SHALL NOT supply any of them (sa-claim-4)."
* use = #preauthorization
* patient MS
* patient only Reference(SAPatient)
* billablePeriod 0..1 MS
* billablePeriod ^short = "Requested effective (start) and expiry (end) dates - non-standard Applications only"
* billablePeriod ^comment = "The period for which the Approval is requested. Supplied only for non-standard Applications whose period is set by the submitter, such as exemptions; standard Applications SHALL NOT supply it, as their period is determined by the form on approval. start is required; end is omitted for an Approval with no expiry (a lifetime Approval). The approved dates are returned in ClaimResponse.preAuthPeriod and on the Entitlement (Coverage.period), and may differ from those requested."
* billablePeriod.start 1..1 MS
* billablePeriod.start ^short = "Requested effective date"
* billablePeriod.end MS
* billablePeriod.end ^short = "Requested expiry date - omitted for a lifetime Approval"
* created MS
* enterer 0..0
* insurer 0..0
* provider MS
* provider only Reference(SAPractitioner)
* provider ^short = "The Applicant - same Practitioner as QuestionnaireResponse.author"
* provider ^comment = "FHIR R4 Claim has no requestor element, so Claim.provider ('the provider responsible for the preauthorization') carries the Applicant. The custom 'requestor' search parameter on Claim evaluates Claim.provider, so requestor searches behave the same on Claim and ClaimResponse."
* priority = $processpriority#normal
* fundsReserve 0..0
* related 0..0
* prescription 0..1 MS
* prescription ^short = "The prescription a RISK Application relates to - identifier only"
* prescription ^comment = "Supplied as a logical (identifier-only) reference: type MedicationRequest, with identifier.system identifying the prescription identifier type (e.g. the SA PTDS Prescription Id naming system) and identifier.value the prescription id. The prescription itself is not included in the Bundle."
* prescription.reference 0..0
* prescription.type 1..1
* prescription.type = "MedicationRequest"
* prescription.identifier 1..1 MS
* prescription.identifier.system 1..1
* prescription.identifier.value 1..1
* originalPrescription 0..0
* payee 0..0
* referral 0..0
* referral ^comment = "The referrer is carried by the referring-practitioner extension on the QuestionnaireResponse."
* facility 0..0
* careTeam 0..1 MS
* careTeam ^short = "The pharmacy nominated to dispense - identified by pharmacy claimant number"
* careTeam ^comment = "Optional. Identifies the pharmacy nominated to dispense under the requested Approval. Where the Application is approved, the same identifier is carried on the resulting Entitlement in approval-detail.provider, and can be searched with the provider search parameter on Coverage."
* careTeam.sequence = 1
* careTeam.provider MS
* careTeam.provider only Reference(Organization)
* careTeam.provider ^short = "The nominated pharmacy - identifier only"
* careTeam.provider ^comment = "Supplied as a logical (identifier-only) reference: type Organization, with a secondary identifier in the SA Pharmacy Claimant Number system. No Organization resource is included in the Bundle."
* careTeam.provider.reference 0..0
* careTeam.provider.type 1..1
* careTeam.provider.type = "Organization"
* careTeam.provider.identifier 1..1 MS
* careTeam.provider.identifier.use 1..1
* careTeam.provider.identifier.use = #secondary
* careTeam.provider.identifier.system 1..1
* careTeam.provider.identifier.system = $SA-ClaimantNumber (exactly)
* careTeam.provider.identifier.value 1..1
* careTeam.provider.identifier.value ^short = "Pharmacy claimant number"
* careTeam.responsible 0..0
* careTeam.role 0..0
* careTeam.qualification 0..0
* supportingInfo 0..* MS
* supportingInfo ^slicing.discriminator.type = #pattern
* supportingInfo ^slicing.discriminator.path = "category"
* supportingInfo ^slicing.rules = #open
* supportingInfo contains questionnaireResponse 0..1 MS
* supportingInfo[questionnaireResponse] ^short = "The QuestionnaireResponse - required for standard Applications (sa-claim-3)"
* supportingInfo[questionnaireResponse].category = SASupportingInfoCategoryCS#questionnaire-response
* supportingInfo[questionnaireResponse].value[x] 1..1 MS
* supportingInfo[questionnaireResponse].value[x] only Reference(SAQuestionnaireResponse)
* supportingInfo contains
    applicationType 0..1 MS and
    applicationReason 0..1 MS and
    comment 0..1 MS and
    exemption 0..1 MS and
    noSignaturePresent 0..1 MS and
    requestForWaiver 0..1 MS and
    waiverSupportingInformation 0..1 MS and
    waiverClinicalRationale 0..1 MS
* supportingInfo[applicationType] ^short = "INITIAL | RENEWAL - optional; determined by the service when absent"
* supportingInfo[applicationType].category = SASupportingInfoCategoryCS#application-type
* supportingInfo[applicationType].code 1..1 MS
* supportingInfo[applicationType].code from SAApplicationTypeVS (required)
* supportingInfo[applicationType].value[x] 0..0
* supportingInfo[applicationReason] ^short = "Why a non-standard Application is being made, e.g. a RISK Application"
* supportingInfo[applicationReason].category = SASupportingInfoCategoryCS#application-reason
* supportingInfo[applicationReason].code 0..0
* supportingInfo[applicationReason].value[x] 1..1 MS
* supportingInfo[applicationReason].value[x] only string
* supportingInfo[comment] ^short = "Free-text comment - any Application, e.g. clinical justification for an NPPA Application"
* supportingInfo[comment].category = SASupportingInfoCategoryCS#comment
* supportingInfo[comment].code 0..0
* supportingInfo[comment].value[x] 1..1 MS
* supportingInfo[comment].value[x] only string
* supportingInfo[exemption] ^short = "The exemption applied for - type in code, optional reason in valueString"
* supportingInfo[exemption].category = SASupportingInfoCategoryCS#exemption
* supportingInfo[exemption].code 1..1 MS
* supportingInfo[exemption].code from SAExemptionTypeVS (required)
* supportingInfo[exemption].value[x] 0..1 MS
* supportingInfo[exemption].value[x] only string
* supportingInfo[noSignaturePresent] ^short = "Whether the Application has no signature - any Application"
* supportingInfo[noSignaturePresent].category = SASupportingInfoCategoryCS#no-signature-present
* supportingInfo[noSignaturePresent].code 0..0
* supportingInfo[noSignaturePresent].value[x] 1..1 MS
* supportingInfo[noSignaturePresent].value[x] only boolean
* supportingInfo[requestForWaiver] ^short = "Whether the applicant requests a waiver - standard Applications only; false when absent"
* supportingInfo[requestForWaiver].category = SASupportingInfoCategoryCS#request-for-waiver
* supportingInfo[requestForWaiver].code 0..0
* supportingInfo[requestForWaiver].value[x] 1..1 MS
* supportingInfo[requestForWaiver].value[x] only boolean
* supportingInfo[waiverSupportingInformation] ^short = "Supporting information for a waiver request - waiver Applications only"
* supportingInfo[waiverSupportingInformation].category = SASupportingInfoCategoryCS#waiver-supporting-information
* supportingInfo[waiverSupportingInformation].code 0..0
* supportingInfo[waiverSupportingInformation].value[x] 1..1 MS
* supportingInfo[waiverSupportingInformation].value[x] only string
* supportingInfo[waiverClinicalRationale] ^short = "Clinical rationale for a waiver request - waiver Applications only"
* supportingInfo[waiverClinicalRationale].category = SASupportingInfoCategoryCS#waiver-clinical-rationale
* supportingInfo[waiverClinicalRationale].code 0..0
* supportingInfo[waiverClinicalRationale].value[x] 1..1 MS
* supportingInfo[waiverClinicalRationale].value[x] only string
* diagnosis 0..0
* procedure 0..0
* insurance 1..1
* insurance ^short = "Mandatory in FHIR R4 - logical reference to the Pharmaceutical Schedule only"
* insurance.sequence = 1
* insurance.focal = true (exactly)
* insurance.identifier 0..0
* insurance.coverage.reference 0..0
* insurance.coverage.display 1..1
* insurance.coverage.display = "Pharmaceutical Schedule"
* insurance.businessArrangement 0..0
* insurance.preAuthRef 0..0
* insurance.claimResponse 0..0
* accident 0..0
* item MS
* item ^short = "Requested pharmaceuticals - non-standard Applications only (e.g. NPPA, RISK, panel)"
* item obeys sa-claim-1
* item.careTeamSequence 0..0
* item.diagnosisSequence 0..0
* item.procedureSequence 0..0
* item.informationSequence 0..0
* item.revenue 0..0
* item.category 0..0
* item.modifier 0..0
* item.programCode 0..0
* item.serviced[x] 0..0
* item.location[x] 0..0
* item.unitPrice 0..0
* item.factor 0..0
* item.net 0..0
* item.udi 0..0
* item.bodySite 0..0
* item.subSite 0..0
* item.encounter 0..0
* item.detail 0..0
* item.productOrService MS
* item.productOrService.coding 1..* MS
* item.productOrService.coding ^slicing.discriminator.type = #value
* item.productOrService.coding ^slicing.discriminator.path = "system"
* item.productOrService.coding ^slicing.rules = #open
* item.productOrService.coding contains
    ctpp 0..1 MS and
    pharmacode 0..1 MS
* item.productOrService.coding[ctpp] ^short = "NZMT CTPP ID (preferred)"
* item.productOrService.coding[ctpp].system = $NZMT (exactly)
* item.productOrService.coding[ctpp].code 1..1
* item.productOrService.coding[ctpp].display MS
* item.productOrService.coding[pharmacode] ^short = "Pharmac Pharmacode"
* item.productOrService.coding[pharmacode].system = $SA-Pharmacode (exactly)
* item.productOrService.coding[pharmacode].code 1..1
* item.productOrService.coding[pharmacode].display MS
* total 0..0

Profile: SAApplicationClaimResponse
Parent: ClaimResponse
Id: sa-application-claimresponse
Title: "SA Application ClaimResponse"
Description: """
The status and outcome of a Special Authority Application. Returned in the SA Response Bundle from `Claim/$submit`, and
from Application Enquiry (`GET [base]/ClaimResponse?request.identifier=...`).

* Application status, outcome, outcome code and outcome reason are carried in the `application-status` extension. The shape is
  identical at submission and enquiry.
* `existing-approval` is returned **only** on the synchronous `$submit` response, where the Application was declined
  because a conflicting Approval exists.
* The Approval Number, once approved, is carried on `identifier` and `preAuthRef`.
* `error` carries the single machine readable outcome code. The same code and reason are also rendered in the
  `OperationOutcome` in the response Bundle.
* `status`, `type`, `use`, `insurer` and `outcome` are mandatory in FHIR R4. `outcome` is set per the mapping on the
  Validation and Outcomes page; it does not replace `application-status`.
"""
* ^status = #draft
* obeys sa-cr-1 and sa-cr-2 and sa-cr-3
* extension contains
    ApplicationStatus named applicationStatus 1..1 MS and
    ExistingApproval named existingApproval 0..1 MS
* identifier 0..1 MS
* identifier ^short = "Approval Number - present only once approved"
* identifier.system 1..1
* identifier.system = $SA-ApprovalNumber (exactly)
* identifier.value 1..1
* status = #active
* type = $claim-type#pharmacy
* subType 0..0
* use = #preauthorization
* patient MS
* patient only Reference(SAPatient)
* created MS
* insurer MS
* insurer.reference 0..0
* insurer.display 1..1
* requestor MS
* requestor only Reference(SAPractitioner)
* request 1..1 MS
* request only Reference(SAClaim)
* request ^short = "The Application (Claim). Carries the Application Number in request.identifier"
* request.identifier 1..1 MS
* request.identifier.system = $SA-ApplicationNumber (exactly)
* request.identifier.value 1..1
* outcome MS
* disposition MS
* disposition ^short = "Human readable outcome reason (mirrors application-status.outcomeReason)"
* preAuthRef MS
* preAuthRef ^short = "Approval Number - same value as identifier"
* preAuthPeriod MS
* preAuthPeriod ^short = "Approval effective and expiry dates"
* insert SANoFinancialClaimResponse
* error 0..1 MS
* error ^short = "The single outcome code (fail fast)"
* error.itemSequence 0..0
* error.detailSequence 0..0
* error.subDetailSequence 0..0
* error.code from SAOutcomeCodeVS (extensible)
