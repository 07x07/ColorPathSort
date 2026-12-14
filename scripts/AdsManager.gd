extends Node

# Заглушка менеджера рекламы.
# В тестовой сборке ничего не показывает.
# В релизной — здесь будет вызов AdMob / AppLovin / Yandex Ads и т.д.

signal rewarded_ad_finished(success: bool)
signal interstitial_closed

func _ready() -> void:
	pass

func show_rewarded(callback: Callable = Callable()) -> void:
	if GameConfig.no_ads:
		print("[AdsManager] TEST BUILD → rewarded ad skipped, giving reward immediately")
		# Сразу даём награду в тестовой сборке
		if callback.is_valid():
			callback.call(true)
		rewarded_ad_finished.emit(true)
		return
	
	# TODO: здесь реальный вызов рекламы
	print("[AdsManager] PRODUCTION → showing rewarded ad...")
	# Имитация для примера
	await get_tree().create_timer(0.5).timeout
	if callback.is_valid():
		callback.call(true)
	rewarded_ad_finished.emit(true)


func show_interstitial() -> void:
	if GameConfig.no_ads:
		print("[AdsManager] TEST BUILD → interstitial skipped")
		interstitial_closed.emit()
		return
	
	print("[AdsManager] PRODUCTION → showing interstitial...")
	await get_tree().create_timer(0.3).timeout
	interstitial_closed.emit()


func is_ads_enabled() -> bool:
	return not GameConfig.no_ads
