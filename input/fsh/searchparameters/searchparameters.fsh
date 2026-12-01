// ---------------------------------------------------------------------------
// Custom SearchParameters
// ---------------------------------------------------------------------------

RuleSet: SASearchParameter(id, code)
* url = "https://fhir-ig.digital.health.nz/special-authority/SearchParameter/{id}"
* version = "0.2.1"
* status = #draft
* experimental = false
* date = "2026-11-30"
* publisher = "Health New Zealand | Te Whatu Ora"
* jurisdiction = urn:iso:std:iso:3166#NZ "New Zealand"
* code = #{code}

// --- Claim -----------------------------------------------------------------

Instance: claim-requestor
InstanceOf: SearchParameter
Usage: #definition
Title: "Claim requestor"
* insert SASearchParameter(claim-requestor, requestor)
* name = "ClaimRequestor"
* description = "The Applicant of the Special Authority Application. FHIR R4 Claim has no requestor element, so the Applicant is carried in Claim.provider and this parameter evaluates Claim.provider. It supports requestor:Practitioner.identifier and _include=Claim:requestor. The chained identifier accepts the HPI CPN system or an NZ responsible-authority registration system. The core provider parameter is equivalent."
* base[0] = #Claim
* type = #reference
* expression = "Claim.provider"
* xpathUsage = #normal
* target[0] = #Practitioner
* chain[0] = "identifier"

Instance: claim-supportinginfo
InstanceOf: SearchParameter
Usage: #definition
Title: "Claim supportinginfo"
* insert SASearchParameter(claim-supportinginfo, supportinginfo)
* name = "ClaimSupportingInfo"
* description = "Resources referenced from Claim.supportingInfo, i.e. the QuestionnaireResponse. FHIR R4 defines no such search parameter on Claim; this parameter supports _include=Claim:supportinginfo."
* base[0] = #Claim
* type = #reference
* expression = "Claim.supportingInfo.value.ofType(Reference)"
* xpathUsage = #normal
* target[0] = #QuestionnaireResponse

Instance: application-status
InstanceOf: SearchParameter
Usage: #definition
Title: "Application status"
* insert SASearchParameter(application-status, application-status)
* name = "ApplicationStatus"
* description = "Application status: SUBMITTED, PENDING_REVIEW, CANCELLED or DONE. Claim.status cannot express these values."
* base[0] = #Claim
* base[1] = #ClaimResponse
* type = #token
* expression = "Claim.extension('https://fhir-ig.digital.health.nz/special-authority/StructureDefinition/application-status').extension('status').value | ClaimResponse.extension('https://fhir-ig.digital.health.nz/special-authority/StructureDefinition/application-status').extension('status').value"
* xpathUsage = #normal

// --- Coverage (Entitlement) -------------------------------------------------

Instance: approval-status
InstanceOf: SearchParameter
Usage: #definition
Title: "Approval status"
* insert SASearchParameter(approval-status, approval-status)
* name = "ApprovalStatus"
* description = "Special Authority Approval status: ACTIVE, CANCELLED or REVOKED, as carried in approval-detail.status. Narrows a result set."
* base[0] = #Coverage
* type = #token
* expression = "Coverage.extension('https://fhir-ig.digital.health.nz/special-authority/StructureDefinition/approval-detail').extension('status').value"
* xpathUsage = #normal

Instance: coverage-period
InstanceOf: SearchParameter
Usage: #definition
Title: "Entitlement valid on"
* insert SASearchParameter(coverage-period, period)
* name = "CoveragePeriod"
* description = "Matches Entitlements whose period contains the supplied date, i.e. period.start <= date <= period.end. This is containment of a single date. FHIR R4 defines no period search parameter on Coverage, hence a custom parameter. Only the eq comparator is supported. Mutually exclusive with period-end."
* base[0] = #Coverage
* type = #date
* expression = "Coverage.period"
* xpathUsage = #normal
* comparator[0] = #eq

Instance: coverage-period-end
InstanceOf: SearchParameter
Usage: #definition
Title: "Entitlement expiry"
* insert SASearchParameter(coverage-period-end, period-end)
* name = "CoveragePeriodEnd"
* description = "Range query on the Entitlement expiry date (period.end), e.g. period-end=ge2026-10-01&period-end=le2026-12-31. Mutually exclusive with period."
* base[0] = #Coverage
* type = #date
* expression = "Coverage.period.end"
* xpathUsage = #normal
* comparator[0] = #eq
* comparator[1] = #ge
* comparator[2] = #le
* comparator[3] = #gt
* comparator[4] = #lt

Instance: coverage-requestor
InstanceOf: SearchParameter
Usage: #definition
Title: "Entitlement requestor"
* insert SASearchParameter(coverage-requestor, requestor)
* name = "CoverageRequestor"
* description = "The prescriber associated with the originating Application, as carried in approval-detail.requestor. SHALL be system-qualified. Accepts the HPI CPN system, or an NZ responsible-authority registration system (e.g. https://standards.digital.health.nz/ns/medical-council-id). Entitlements are held against the CPN, so a registration identifier is resolved to a CPN before searching: if it resolves to no practitioner an empty search result is returned; if the lookup cannot be completed an error is returned."
* base[0] = #Coverage
* type = #token
* expression = "Coverage.extension('https://fhir-ig.digital.health.nz/special-authority/StructureDefinition/approval-detail').extension('requestor').value"
* xpathUsage = #normal

Instance: coverage-provider
InstanceOf: SearchParameter
Usage: #definition
Title: "Entitlement provider"
* insert SASearchParameter(coverage-provider, provider)
* name = "CoverageProvider"
* description = "The provider (pharmacy) on the Entitlement, as carried in approval-detail.provider. SHALL be system-qualified, e.g. provider=https://fhir-ig.digital.health.nz/special-authority/ns/pharmacy-claimant-number|1234."
* base[0] = #Coverage
* type = #token
* expression = "Coverage.extension('https://fhir-ig.digital.health.nz/special-authority/StructureDefinition/approval-detail').extension('provider').value"
* xpathUsage = #normal

Instance: version-state
InstanceOf: SearchParameter
Usage: #definition
Title: "Entitlement version state"
* insert SASearchParameter(version-state, version-state)
* name = "VersionState"
* description = "Controls which Entitlement versions are returned: LATEST (default), PREVIOUS or ALL. This is a result-control parameter with no FHIRPath expression - Entitlement versions are not FHIR resource versions and this is not a replacement for _history. Each version is returned as a distinct Coverage ordered by meta.lastUpdated. Values are from the SA Approval Version State value set."
* base[0] = #Coverage
* type = #token
