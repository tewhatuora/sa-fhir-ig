// ---------------------------------------------------------------------------
// Example form (illustrative). The submission and response Bundle examples are JSON files in input/examples.
// ---------------------------------------------------------------------------

Instance: SA9999
InstanceOf: SAQuestionnaire
Usage: #example
Title: "Example SA Form SA9999 (illustrative)"
Description: "An illustrative, fictional Special Authority form. In Phase 1 no Questionnaire is published at the canonical URL of a real form; this example only demonstrates the url, version and linkId conventions."
* url = "https://fhir-ig.digital.health.nz/special-authority/Questionnaire/SA9999"
* version = "a3f2b8c91d4e7062"
* name = "SA9999"
* title = "Example Special Authority form SA9999 - Initial application"
* status = #draft
* item[0].linkId = "initial"
* item[0].type = #group
* item[0].text = "Initial application - applications from any relevant practitioner. Approvals valid for 1 year."
* item[0].item[0].linkId = "00001"
* item[0].item[0].type = #boolean
* item[0].item[0].text = "Patient has a confirmed diagnosis of the relevant condition"
* item[0].item[1].linkId = "00002"
* item[0].item[1].type = #boolean
* item[0].item[1].text = "Patient has had an inadequate response to at least 3 months of first-line treatment"
* item[0].item[2].linkId = "00003"
* item[0].item[2].type = #string
* item[0].item[2].text = "First-line treatment trialled"
