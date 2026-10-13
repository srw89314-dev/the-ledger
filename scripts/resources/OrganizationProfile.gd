class_name OrganizationProfile
extends Resource

@export var organization_id: String = ""
@export var display_name: String = ""
@export var organization_type: String = "organization"
@export_multiline var public_description: String = ""
@export_multiline var intelligence_summary: String = ""
@export var leadership_entry_ids: Array[String] = []
@export var member_entry_ids: Array[String] = []
@export var allied_organization_ids: Array[String] = []
@export var hostile_organization_ids: Array[String] = []
@export var linked_evidence_ids: Array[String] = []
@export var status: String = "active"
@export var unlocked: bool = false
