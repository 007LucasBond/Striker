extends Control

const MAIN_PATH = "user://"

@onready var IDline = $Control/MarginContainer/VBoxContainer/IDArea/ROW1/ID
@onready var animated_choice_button: CheckButton = $Control/MarginContainer/VBoxContainer/IDArea/ROW2/VBoxContainer/AnimatedChoiceButton
@onready var run_button: Button = $Control/MarginContainer/VBoxContainer/IDArea/ROW2/RunButton
@onready var token_insert_popup: ConfirmationDialog = $InsertTokenPopup

var actual_settings: Dictionary;

func _ready() -> void:
	Singleton.search_finshed.connect(
		func (): run_button.disabled = false 
	)

	if !CFGMG.is_initialized():
		await Singleton.initialized
	
	actual_settings = CFGMG.get_settings()
	animated_choice_button.set_pressed_no_signal(actual_settings["ShowStaticAvatarAndBanner"])
	
	set_lang()

func set_lang() -> void:
	var lang = OS.get_locale_language()

	if lang in TranslationServer.get_loaded_locales():
		TranslationServer.set_locale(lang)
	else:
		TranslationServer.set_locale("en")
	
func clean_input() -> void:
	IDline.text = ""

func _on_open_main_folder_button_pressed() -> void:
	OS.shell_open(ProjectSettings.globalize_path(MAIN_PATH))

func _on_add_token_button_pressed() -> void:
	token_insert_popup.visible = true
	
func _on_doubt_button_pressed() -> void:
	DialogHandler.show_an_alert(tr("INFO_DOUBT_BUTTON"))
	
func _on_animated_choice_button_toggled(toggled_on: bool) -> void:
	match toggled_on:
		true:
			CFGMG.save_data("ShowStaticAvatarAndBanner", toggled_on)
		false:
			CFGMG.save_data("ShowStaticAvatarAndBanner", toggled_on)

func _on_run_button_pressed() -> void:
	var input: String = IDline.text.strip_edges()
	
	if (input != ""):
		var regex = RegEx.create_from_string("^\\d+$")
		var result = regex.search(input)
		
		if (result != null):
			var processed_input = result.get_string()
			run_button.disabled = true
			Fetch.fetch(processed_input)
		else:
			DialogHandler.show_an_alert(tr("ERR_INVALID_INPUT"))
	else:
		DialogHandler.show_an_alert(tr("ERR_EMPTY_ID"))

	clean_input()
