extends Node

func _ready():
	await get_tree().process_frame
	
	if OS.has_feature("web"):
		# Пробуем безопасный метод
		detect_language_safe()
	else:
		# Для редактора
		detect_system_language()

func detect_language_safe():
	print("🌐 Определяем язык безопасно...")
	
	# Способ 1: через window.gameLanguage (без eval)
	var window = JavaScriptBridge.get_interface("window")
	if window and window.hasOwnProperty("gameLanguage"):
		var lang = window.gameLanguage
		print("✅ Язык из window.gameLanguage: ", lang)
		apply_language(str(lang))
		return
	
	# Способ 2: через URL параметр
	var url_code = "new URLSearchParams(window.location.search).get('lang') || 'ru'"
	var url_lang = JavaScriptBridge.eval(url_code, true)
	
	if url_lang and url_lang != "":
		print("✅ Язык из URL: ", url_lang)
		apply_language(str(url_lang))
		return
	
	# Если ничего не сработало
	print("⚠️ Язык не определён, ставлю русский")
	apply_language("ru")

func detect_system_language():
	var locale = OS.get_locale().to_lower()
	print("💻 Системная локаль: ", locale)
	
	if "ru" in locale:
		apply_language("ru")
	else:
		apply_language("en")

func apply_language(lang_code: String):
	lang_code = lang_code.to_lower()
	
	# Приводим к ru/en
	if "ru" in lang_code:
		lang_code = "ru"
	else:
		lang_code = "en"
	
	print("🎯 Итоговый язык: ", lang_code)
	
	# Загружаем переводы
	load_translations()
	
	# Устанавливаем
	TranslationServer.set_locale(lang_code)
	
	# Проверка
	await get_tree().create_timer(0.1).timeout
	print("✅ Проверка перевода: ", tr("start_game"))

func load_translations():
	var translations = [
		"res://translations/ru.po",
		"res://translations/en.po"
	]
	
	for path in translations:
		if ResourceLoader.exists(path):
			var trans = load(path)
			if trans:
				TranslationServer.add_translation(trans)
				print("📚 Загружен: ", path)
