extends Node

# ============================================
#  GAME CONFIG - TEST / PRODUCTION SWITCH
# ============================================
# Поставь true  → тестовая сборка (нет рекламы, нет покупок)
# Поставь false → релизная сборка (реклама и монетизация включены)
const IS_TEST_BUILD: bool = true

# Можно потом читать из export preset или environment
var no_ads: bool = IS_TEST_BUILD
var no_iap: bool = IS_TEST_BUILD

func _ready() -> void:
	if IS_TEST_BUILD:
		print("=== TEST BUILD: Ads and IAP are DISABLED ===")
	else:
		print("=== PRODUCTION BUILD: Ads and IAP are ENABLED ===")
