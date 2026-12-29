extends Node

func show_an_alert(AlertMsg: String) -> void:
	var alert_dialog = AcceptDialog.new()
	var alert_label = Label.new()
	
	alert_label.text = AlertMsg
	alert_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	alert_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	
	alert_dialog.title = tr("UI_ALERT")
	alert_dialog.add_child(alert_label)
	
	get_tree().root.add_child(alert_dialog)
	
	alert_dialog.popup_centered()
	alert_dialog.confirmed.connect(func(): alert_dialog.queue_free())
