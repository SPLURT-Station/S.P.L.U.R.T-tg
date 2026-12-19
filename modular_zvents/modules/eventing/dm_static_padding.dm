/**
 * dm.exe workaround, do not remove without building first.
 *
 * With the current codebase size, 516.1686 wrongly rejects one proc-level `var/static/list/loc_connections`
 * ("loc_connections: invalid variable" in an unrelated upstream file, it moves around between builds).
 * Shifting the static var allocation with this unused block makes it go away. If the error comes back,
 * add or remove a few of these (it is not a capacity limit, more statics fixed it).
 */
/proc/_dm_static_padding()
	var/static/_dm_pad_0
	var/static/_dm_pad_1
	var/static/_dm_pad_2
	var/static/_dm_pad_3
	var/static/_dm_pad_4
	var/static/_dm_pad_5
	var/static/_dm_pad_6
	var/static/_dm_pad_7
	var/static/_dm_pad_8
	var/static/_dm_pad_9
	var/static/_dm_pad_10
	var/static/_dm_pad_11
	var/static/_dm_pad_12
	var/static/_dm_pad_13
	var/static/_dm_pad_14
	var/static/_dm_pad_15
	var/static/_dm_pad_16
	var/static/_dm_pad_17
	var/static/_dm_pad_18
	var/static/_dm_pad_19
	var/static/_dm_pad_20
	var/static/_dm_pad_21
	var/static/_dm_pad_22
	var/static/_dm_pad_23
	var/static/_dm_pad_24
	var/static/_dm_pad_25
	var/static/_dm_pad_26
	var/static/_dm_pad_27
	var/static/_dm_pad_28
	var/static/_dm_pad_29
	var/static/_dm_pad_30
	var/static/_dm_pad_31
	var/static/_dm_pad_32
	var/static/_dm_pad_33
	var/static/_dm_pad_34
	var/static/_dm_pad_35
	var/static/_dm_pad_36
	var/static/_dm_pad_37
	var/static/_dm_pad_38
	var/static/_dm_pad_39
	var/static/_dm_pad_40
	var/static/_dm_pad_41
	var/static/_dm_pad_42
	var/static/_dm_pad_43
	var/static/_dm_pad_44
