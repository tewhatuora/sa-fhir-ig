// ---------------------------------------------------------------------------
// Code systems and value sets defined by this guide
// ---------------------------------------------------------------------------

RuleSet: SACodeSystem
* ^status = #draft
* ^experimental = false
* ^caseSensitive = true
* ^content = #fragment

RuleSet: SAValueSet
* ^status = #draft
* ^experimental = false

// --- Application status ----------------------------------------------------

CodeSystem: SAApplicationStatusCS
Id: sa-application-status
Title: "SA Application Status"
Description: "Lifecycle status of a Special Authority Application. Deliberately not mapped to QuestionnaireResponse.status or Claim.status, neither of which can distinguish PENDING_REVIEW from DONE."
* insert SACodeSystem
* #SUBMITTED "Submitted" "The Application has been received and accepted for assessment."
* #PENDING_REVIEW "Pending review" "The Application requires manual review before an outcome can be determined."
* #CANCELLED "Cancelled" "The Application was cancelled before an outcome was determined."
* #DONE "Done" "Assessment is complete and an outcome is available."

ValueSet: SAApplicationStatusVS
Id: sa-application-status
Title: "SA Application Status"
Description: "All SA Application status codes."
* insert SAValueSet
* include codes from system SAApplicationStatusCS

// --- Application outcome ---------------------------------------------------

CodeSystem: SAApplicationOutcomeCS
Id: sa-application-outcome
Title: "SA Application Outcome"
Description: "Outcome of a Special Authority Application. Present only where the Application status is DONE."
* insert SACodeSystem
* #APPROVED "Approved" "The Application was approved and an Approval Number issued."
* #INVALID "Invalid" "The Application could not be assessed because it was invalid."
* #DECLINED "Declined" "The Application was assessed and declined on a substantive ground."

ValueSet: SAApplicationOutcomeVS
Id: sa-application-outcome
Title: "SA Application Outcome"
Description: "All SA Application outcome codes."
* insert SAValueSet
* include codes from system SAApplicationOutcomeCS

// --- Application type --------------------------------------------------------

CodeSystem: SAApplicationTypeCS
Id: sa-application-type
Title: "SA Application Type"
Description: "Whether a Special Authority Application is an initial application or a renewal of an existing Approval."
* insert SACodeSystem
* #INITIAL "Initial" "An initial application for a Special Authority Approval."
* #RENEWAL "Renewal" "An application to renew an existing Special Authority Approval."

ValueSet: SAApplicationTypeVS
Id: sa-application-type
Title: "SA Application Type"
Description: "All SA Application type codes: INITIAL or RENEWAL."
* insert SAValueSet
* include codes from system SAApplicationTypeCS

// --- Approval status -------------------------------------------------------

CodeSystem: SAApprovalStatusCS
Id: sa-approval-status
Title: "SA Approval Status"
Description: "Status of a Special Authority Approval. Carried in the approval-detail extension because Coverage.status (financial resource status) cannot express these meanings."
* insert SACodeSystem
* #ACTIVE "Active" "The Approval is in force."
* #CANCELLED "Cancelled" "The Approval has been cancelled: its expiry date has been brought forward. It remains valid between its effective date and the new expiry date."
* #REVOKED "Revoked" "The Approval has been revoked: it is treated as never having been in force."
* #CLOSED "Closed" "The Approval has been closed, for example following the death of the patient."

ValueSet: SAApprovalStatusVS
Id: sa-approval-status
Title: "SA Approval Status"
Description: "All SA Approval status codes."
* insert SAValueSet
* include codes from system SAApprovalStatusCS

// --- Approval type ---------------------------------------------------------

CodeSystem: SAApprovalTypeCS
Id: sa-approval-type
Title: "SA Approval Type"
Description: "Type of Special Authority Approval. This code system is a fragment; further approval types may be added."
* insert SACodeSystem
* ^content = #fragment
* #CHEM "Chemical" "Standard Special Authority Approval derived from a Pharmaceutical Schedule form."
* #RISK "Risk" "Special Authority Approval for a risk-managed pharmaceutical."
* #HOSP "Hospital" "Hospital Special Authority Approval."
* #EXCP "Exceptional circumstances" "Exceptional circumstances (NPPA) Approval. No schedule form."
* #TEMPLETON "Templeton" "Panel approval. No schedule form."

ValueSet: SAApprovalTypeVS
Id: sa-approval-type
Title: "SA Approval Type"
Description: "All SA Approval type codes."
* insert SAValueSet
* include codes from system SAApprovalTypeCS

// --- Coverage type ---------------------------------------------------------

CodeSystem: SACoverageTypeCS
Id: sa-coverage-type
Title: "SA Approval Coverage Type"
Description: "Coverage variants returned on the approval-coverage extension. Schedule-derived (SCHEDULE_HIERARCHY) coverage is not returned over FHIR and so is not included."
* insert SACodeSystem
* #EXPLICIT_PHARMACEUTICALS "Explicit pharmaceuticals" "Coverage is an explicit list of pharmaceuticals."
* #PRODUCT_CATEGORY "Product category" "Coverage is a product category."
* #ALL_PHARMACEUTICALS "All pharmaceuticals" "Coverage extends to all pharmaceuticals."

ValueSet: SACoverageTypeVS
Id: sa-coverage-type
Title: "SA Approval Coverage Type"
Description: "All SA Approval coverage type codes returned over FHIR."
* insert SAValueSet
* include codes from system SACoverageTypeCS

// --- Approval version state ------------------------------------------------

CodeSystem: SAApprovalVersionStateCS
Id: sa-approval-version-state
Title: "SA Approval Version State"
Description: "Values for the version-state search parameter on Coverage."
* insert SACodeSystem
* #LATEST "Latest" "Only the current version of each Approval (default)."
* #PREVIOUS "Previous" "Only superseded versions of each Approval."
* #ALL "All" "Current and superseded versions of each Approval."

ValueSet: SAApprovalVersionStateVS
Id: sa-approval-version-state
Title: "SA Approval Version State"
Description: "All SA Approval version state codes."
* insert SAValueSet
* include codes from system SAApprovalVersionStateCS

// --- Claim supporting info category ----------------------------------------

CodeSystem: SASupportingInfoCategoryCS
Id: sa-supporting-info-category
Title: "SA Claim Supporting Info Category"
Description: "Categories of Claim.supportingInfo used on a Special Authority Application."
* insert SACodeSystem
* #questionnaire-response "Questionnaire response" "The QuestionnaireResponse carrying the clinical criteria and answers for the Application."
* #application-type "Application type" "Whether the Application is an initial application or a renewal. The type is carried in supportingInfo.code."
* #application-reason "Application reason" "The reason a non-standard Application is being made, e.g. why a RISK Approval is needed."
* #comment "Comment" "A free-text comment on the Application, e.g. the clinical justification for an NPPA Application."
* #request-for-waiver "Request for waiver" "Whether the applicant requests a waiver of the form's clinical criteria: valueBoolean true for a waiver request. Treated as false when absent."
* #waiver-supporting-information "Waiver supporting information" "Free-text supporting information for a waiver request. Stored for review of the waiver; not used in decisioning."
* #waiver-clinical-rationale "Waiver clinical rationale" "Free-text clinical rationale for a waiver request. Stored for review of the waiver; not used in decisioning."
* #no-signature-present "No signature present" "Whether the Application has no signature: valueBoolean true where no signature is present, false where the Application is signed."
* #exemption "Exemption" "The exemption being applied for. The exemption type is carried in supportingInfo.code."

// --- Exemption type --------------------------------------------------------

CodeSystem: SAExemptionTypeCS
Id: sa-exemption-type
Title: "SA Exemption Type"
Description: "Types of exemption that may be applied for on a non-standard Special Authority Application. This code system is a fragment; further exemption types may be added."
* insert SACodeSystem
* ^content = #fragment
* #EB_BANDAGES "Epidermolysis bullosa bandages" "Exemption for bandages and dressings for patients with epidermolysis bullosa."

ValueSet: SAExemptionTypeVS
Id: sa-exemption-type
Title: "SA Exemption Type"
Description: "All SA exemption type codes."
* insert SAValueSet
* include codes from system SAExemptionTypeCS

// --- Outcome codes (Error Code Catalogue) ----------------------------------

CodeSystem: SAOutcomeCodeCS
Id: sa-outcome-code
Title: "SA Outcome Code"
Description: "Machine readable outcome codes from the Special Authority Error Code Catalogue. **The catalogue has not yet been published, so this code system is a fragment: it lists only the codes defined so far, and further codes will be added.**"
* insert SACodeSystem
* #SAD000.001 "NHI unavailable and retries exhausted" "NHI unavailable and retries exhausted."

ValueSet: SAOutcomeCodeVS
Id: sa-outcome-code
Title: "SA Outcome Code"
Description: "All codes in the SA Error Code Catalogue."
* insert SAValueSet
* include codes from system SAOutcomeCodeCS
