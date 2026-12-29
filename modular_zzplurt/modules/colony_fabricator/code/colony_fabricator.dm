// Modularly overrides the flatpacked machines to deploy like normal. Bubberslop begone
/obj/item/flatpacked_machine/give_deployable_component()
	AddComponent(/datum/component/deployable, deploy_time, type_to_deploy)
