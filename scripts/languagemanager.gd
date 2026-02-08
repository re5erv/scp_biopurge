extends Node
class_name LanguageManager

# Сигнал при смене языка
signal language_changed(lang_code)

# Доступные языки
var available_languages = ["ru", "en"]
var current_language = "en"

func _ready():
	# Ждем немного чтобы всё прогрузилось
	await get_tree().process_frame
	
	# Автоопределение языка
	auto_detect_language()
	
	print("LanguageManager готов. Язык: ", current_language)

func auto_detect_language():
	if OS.has_feature("web"):
		# Для Яндекс Игр
		detect_yandex_language()
	else:
		# Для десктопной/дебаг версии
		detect_system_language()

func detect_yandex_language():
	var js_code = """
        // 1. Пробуем получить язык из Яндекс SDK
        try {
            if (typeof ysdk !== 'undefined' && ysdk.environment && ysdk.environment.i18n) {
                var yandex_lang = ysdk.environment.i18n.lang;
                console.log("Яндекс определил язык:", yandex_lang);
                return yandex_lang;
            }
        } catch(e) {
            console.log("Ошибка Яндекс SDK:", e);
        }
        
        // 2. Пробуем из URL параметров
        var urlParams = new URLSearchParams(window.location.search);
        var langParam = urlParams.get('lang');
        if (langParam) {
            console.log("Язык из URL:", langParam);
            return langParam;
        }
        
        // 3. Пробуем из браузера
        var browserLang = navigator.language || navigator.userLanguage || 'en';
        console.log("Язык браузера:", browserLang);
        return browserLang.substring(0, 2).toLowerCase(); // Берем только 2 буквы
    """
	
	var detected_lang = JavaScriptBridge.eval(js_code, true)
	print("Определен язык (сырой):", detected_lang)
	
	if detected_lang is String:
		# Приводим к формату ru/en
		detected_lang = detected_lang.to_lower().substr(0, 2)
		
		# Проверяем, есть ли такой язык у нас
		if detected_lang in available_languages:
			set_language(detected_lang)
		else:
			# Если язык не поддерживается, ставим английский
			set_language("en")
	else:
		# Если не удалось определить
		set_language("en")

func detect_system_language():
	# Для десктопной версии
	var system_lang = OS.get_locale()
	print("Системный язык:", system_lang)
	
	# Берем первые 2 буквы
	var short_lang = system_lang.substr(0, 2).to_lower()
	
	if short_lang == "ru":
		set_language("ru")
	else:
		set_language("en")

func set_language(lang_code: String):
	# Проверяем, что язык доступен
	if not lang_code in available_languages:
		print("Язык", lang_code, "не найден. Использую английский.")
		lang_code = "en"
	
	# Устанавливаем язык в TranslationServer
	TranslationServer.set_locale(lang_code)
	current_language = lang_code
	
	print("Установлен язык:", lang_code)
	
	# Отправляем сигнал
	language_changed.emit(lang_code)
	
	# Сохраняем в настройках (если не веб)
	if not OS.has_feature("web"):
		save_language_preference(lang_code)

func get_current_language() -> String:
	return current_language

func toggle_language():
	# Переключение между ru и en
	if current_language == "ru":
		set_language("en")
	else:
		set_language("ru")

# Для сохранения настроек (опционально)
func save_language_preference(lang_code: String):
	var config = ConfigFile.new()
	config.set_value("settings", "language", lang_code)
	config.save("user://settings.cfg")

func load_language_preference() -> String:
	var config = ConfigFile.new()
	if config.load("user://settings.cfg") == OK:
		return config.get_value("settings", "language", "en")
	return "en"
