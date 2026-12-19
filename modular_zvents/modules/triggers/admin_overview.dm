/// Every trigger made this round, so admins can list what gates progression
/datum/controller/subsystem/triggers/var/list/all_triggers = list()

ADMIN_VERB(event_progression_overview, R_ADMIN, "Event Progression Overview", "Lists every password, console and object that gates event progression, with jumps to what each one opens.", ADMIN_CATEGORY_EVENTS)
	var/datum/browser/popup = new(user.mob, "event_progression", "Event progression", 1000, 750)
	popup.set_content(SStriggers.progression_overview())
	popup.open()

/// Plain HTML: one table per kind of trigger, each row following its key through to the doors it ends up opening
/datum/controller/subsystem/triggers/proc/progression_overview()
	var/list/sections = list("Passwords" = list(), "Consoles" = list(), "Needs an item or tool" = list(), "Used by hand" = list(), "Automatic" = list())

	// Passwords are usually written down in a log somewhere, find where
	var/list/logs = list()
	for(var/obj/machinery/modular_computer/console as anything in SSmachines.get_machines_by_type_and_subtypes(/obj/machinery/modular_computer))
		for(var/datum/computer_file/data/log_entry/entry in console.cpu?.get_files(TRUE))
			logs[entry] = console

	for(var/datum/trigger_type/trigger as anything in all_triggers)
		if(QDELETED(trigger) || QDELETED(trigger.parent))
			continue
		var/section = "Automatic"
		var/how = "[trigger.type]"
		if(istype(trigger, /datum/trigger_type/hand_punch/password))
			var/datum/trigger_type/hand_punch/password/pad = trigger
			section = "Passwords"
			how = "Password: <b><code>[html_encode(pad.required_code)]</code></b>"
			for(var/datum/computer_file/data/log_entry/entry as anything in logs)
				if(findtext(entry.log_message, pad.required_code))
					how += "<br><small>Written in the log by [html_encode(entry.log_author)] at [ADMIN_VERBOSEJMP(logs[entry])]</small>"
		else if(istype(trigger, /datum/trigger_type/remote_controlled))
			var/datum/trigger_type/remote_controlled/remote = trigger
			section = "Consoles"
			how = "Console action: <b>[html_encode(remote.name)]</b> ([remote.ui_type])"
		else if(istype(trigger, /datum/trigger_type/use_item))
			var/datum/trigger_type/use_item/item_use = trigger
			var/obj/item/needed = item_use.required_item_type
			section = "Needs an item or tool"
			how = "Use <b>[ispath(needed) ? html_encode(initial(needed.name)) : "any item"]</b> on it"
			var/found = 0
			if(ispath(needed))
				for(var/obj/item/thing in world)
					if(!istype(thing, needed))
						continue
					how += "<br><small>One is at [ADMIN_VERBOSEJMP(thing)]</small>"
					if(++found >= 3)
						break
		else if(istype(trigger, /datum/trigger_type/tool_act))
			var/datum/trigger_type/tool_act/tool_use = trigger
			section = "Needs an item or tool"
			how = "Use a tool on it: <b>[html_encode(tool_use.required_tool)]</b>"
		else if(istype(trigger, /datum/trigger_type/hand_punch))
			var/datum/trigger_type/hand_punch/hand = trigger
			section = "Used by hand"
			how = hand.require_right_click ? "Right click it" : "Click it"
		sections[section] += "<tr><td>[how]</td><td><b>[html_encode(trigger.parent.name)]</b><br>[ADMIN_VERBOSEJMP(trigger.parent)]</td><td><code>[html_encode(trigger.trigger_key)]</code></td><td>[describe_key(trigger.trigger_key, list())]</td></tr>"

	var/list/html = list("<style>table{border-collapse:collapse;width:100%}td,th{border:1px solid #666;padding:4px;vertical-align:top;text-align:left}ul{margin:2px 0 2px 18px;padding:0}h3{margin:12px 0 4px}</style>")
	html += "<p>Triggers that are deleted after use drop off this list once they've fired.</p>"
	for(var/section in sections)
		var/list/rows = sections[section]
		if(!length(rows))
			continue
		html += "<h3>[section] ([length(rows)])</h3><table><tr><th>What to do</th><th>Where</th><th>Key</th><th>What it leads to</th></tr>[rows.Join()]</table>"
	return html.Join()

/// HTML list of everything listening on key, following broadcasts through to their own listeners
/datum/controller/subsystem/triggers/proc/describe_key(key, list/seen)
	if(key in seen)
		return "<i>(already shown above)</i>"
	seen += key
	var/list/lines = list()
	for(var/datum/entry as anything in key_to_listeners[key])
		// Combined listeners register their action datum directly instead of a component
		var/datum/listener_type/action = entry
		if(istype(entry, /datum/component/listener))
			var/datum/component/listener/holder = entry
			action = holder.real_listener
		if(QDELETED(action) || QDELETED(action.parent))
			continue
		lines += "<li>[describe_action(action, key, seen)]</li>"
	return length(lines) ? "<ul>[lines.Join()]</ul>" : "<i>nothing is listening</i>"

/datum/controller/subsystem/triggers/proc/describe_action(datum/listener_type/action, key, list/seen)
	var/where = "<b>[html_encode(action.parent.name)]</b> at [ADMIN_VERBOSEJMP(action.parent)]"
	if(istype(action, /datum/listener_type/open_door))
		return "Opens [where]"
	if(istype(action, /datum/listener_type/close_door))
		return "Closes [where]"
	if(istype(action, /datum/listener_type/toggle_door))
		return "Toggles [where]"
	if(istype(action, /datum/listener_type/announce))
		var/datum/listener_type/announce/announcement = action
		return "Announcement: [html_encode(announcement.title)]"
	if(istype(action, /datum/listener_type/broadcast))
		var/datum/listener_type/broadcast/relay = action
		var/list/relayed = list()
		for(var/next_key in relay.broadcast_keys)
			relayed += "<li>Signals <code>[html_encode(next_key)]</code>: [describe_key(next_key, seen)]</li>"
		return "Relay at [where]<ul>[relayed.Join()]</ul>"
	if(istype(action, /datum/listener_type/combined))
		var/datum/listener_type/combined/combo = action
		var/list/needs = list()
		for(var/signal in combo.signals)
			needs += "<code>[html_encode(signal)]</code> [(signal in combo.fired_signals) ? "(done)" : "(waiting)"]"
		var/text = (key == combo.main_trigger) ? "Final switch of the lock at [where]" : "One step of the lock at [where]"
		text += "<br>Needs all of: [needs.Join(", ")]"
		if(combo.main_trigger)
			text += ", then <code>[html_encode(combo.main_trigger)]</code>"
		text += "<br>When complete:"
		if(istype(combo.real_action, /datum/listener_type/broadcast) && islist(combo.addiction_args_for_other))
			var/list/relayed = list()
			for(var/next_key in combo.addiction_args_for_other)
				relayed += "<li>Signals <code>[html_encode(next_key)]</code>: [describe_key(next_key, seen)]</li>"
			return "[text]<ul>[relayed.Join()]</ul>"
		return "[text] [describe_action(combo.real_action, key, seen)]"
	return "[action.type] on [where]"
