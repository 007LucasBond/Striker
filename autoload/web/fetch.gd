extends Node

@onready var http := HTTPRequest.new()

const DISCORD_DEFAULT_CDN: String = "https://cdn.discordapp.com"
const DISCORD_DEFAULT_API: String = "https://discord.com/api/v10/users/"
const STRIKER_USER_AGENT: String = "DiscordBot (https://github.com/LucEvenepoel/Striker, v1.0)"

var actual_dictionary = CFGMG.get_settings()

var user_id: String;
var avatar_id: Variant;
var banner_id: Variant;

func _ready() -> void:
	add_child(http)
	http.request_completed.connect(finish_fetch)
	http.timeout = 15

func fetch(UserID: String):
	if actual_dictionary["Token"] != "":
		user_id = UserID
		
		var url = DISCORD_DEFAULT_API + user_id
		var headers = [
			"Authorization: Bot %s" % actual_dictionary["Token"],
			"Content-Type: application/json",
			"User-Agent: %s" % STRIKER_USER_AGENT
		]
		var err := http.request(url, headers)
		if err != OK:
			Singleton.console_log.emit(tr("ERR_INIT_REQUEST_FAILED") % err)
			Singleton.search_finshed.emit()
			return
			
		return OK
	else:
		Singleton.console_log.emit(tr("ERR_CANT_MAKE_REQUEST"))
		Singleton.search_finshed.emit()
		return 

func finish_fetch(result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	if result != HTTPRequest.RESULT_SUCCESS:
		Singleton.console_log.emit(tr("ERR_NET_OR_TIMEOUT") % result)
		Singleton.search_finshed.emit()
		return
		
	var data = body.get_string_from_utf8()
	var json = JSON.new()
	
	if (data != ""):
		if (actual_dictionary["ShowRequestRawData"]): # It returns a bool value
			Singleton.console_log.emit(data)
		
		var info = json.parse(data)
		if info == OK:
			var requestdata = json.get_data()
			if response_code == 200:
				avatar_id = requestdata.get("avatar", "")
				banner_id = requestdata.get("banner", "")
				mount_urls()
			else:
				Singleton.console_log.emit(tr("SERVER_HTTP_CODE_REPORT") % [requestdata])
				Singleton.search_finshed.emit()
				return
		else:
			Singleton.console_log.emit(tr("ERR_PARSE_RESPONSE"))
			Singleton.search_finshed.emit()
			return
	else:
		Singleton.console_log.emit(tr("ERR_CANT_ACCESS_SERVER_RESPONSE"))
		Singleton.search_finshed.emit()
		return

func mount_urls() -> void:
	if avatar_id == null && banner_id == null:
		Singleton.console_log.emit(tr("ALERT_USER_WITHOUT_AVATAR_OR_BANNER"))
		Singleton.search_finshed.emit()
		return

	if !(avatar_id == null):
		var base_avatar_url = "%s/avatars/%s/%s" % [DISCORD_DEFAULT_CDN, user_id, avatar_id]
		
		var is_animated: bool = avatar_id.begins_with("a_")
		var show_static: bool = (!is_animated) || actual_dictionary["ShowStaticAvatarAndBanner"]
		
		if is_animated:
			Singleton.console_show_link.emit(base_avatar_url + ".gif?size=2048", tr("UI_ANIMATED_AVATAR"))

		if show_static:
			Singleton.console_show_link.emit(base_avatar_url + ".png?size=2048", tr("UI_STATIC_AVATAR"))

	if !(banner_id == null):
		var base_banner_url = "%s/banners/%s/%s" % [DISCORD_DEFAULT_CDN, user_id, banner_id]

		var is_animated: bool = banner_id.begins_with("a_")
		var show_static: bool = (!is_animated) || actual_dictionary["ShowStaticAvatarAndBanner"]
		
		if is_animated:
			Singleton.console_show_link.emit(base_banner_url + ".gif?size=2048", tr("UI_ANIMATED_BANNER"))

		if show_static:
			Singleton.console_show_link.emit(base_banner_url + ".png?size=2048", tr("UI_STATIC_BANNER"))

	Singleton.search_finshed.emit()
