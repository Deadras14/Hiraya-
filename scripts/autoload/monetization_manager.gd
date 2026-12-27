extends Node
## Offline-first monetization & entitlement manager (Free Chapter 1 + One-Time Full Game Unlock).
## Designed for Google Play Billing (Android) and StoreKit (iOS) plugin integration.

signal entitlement_changed(full_game_unlocked: bool)
signal purchase_status(success: bool, message: String)

const PRODUCT_FULL_GAME := "hiraya_full_unlock"
const PRICE_PHP_DISPLAY := "₱199.00" # Philippine market one-time unlock

var full_game_unlocked: bool = false
var expansion_packs: Array[String] = []

func is_chapter_accessible(chapter_num: int) -> bool:
	if chapter_num <= 1:
		return true
	return full_game_unlocked

func request_full_game_unlock() -> void:
	# Platform billing plugin hook (Android GooglePlayBilling / iOS InAppStore)
	if Engine.has_singleton("GodotGooglePlayBilling") or Engine.has_singleton("InAppStore"):
		# Native store purchase flow would be invoked here
		purchase_status.emit(false, "Connecting to store billing...")
	else:
		# On non-store / local QA builds, report that store plugin is required for real billing
		purchase_status.emit(false, "Store billing requires Android Google Play or iOS App Store build.")

func restore_purchases() -> void:
	if Engine.has_singleton("GodotGooglePlayBilling") or Engine.has_singleton("InAppStore"):
		purchase_status.emit(true, "Checking store receipts...")
	else:
		purchase_status.emit(false, "Purchase restoration requires an official store build.")

func grant_entitlement(product_id: String) -> void:
	if product_id == PRODUCT_FULL_GAME:
		full_game_unlocked = true
		entitlement_changed.emit(true)

func to_save_dict() -> Dictionary:
	return {"full_game_unlocked": full_game_unlocked, "expansion_packs": expansion_packs.duplicate()}

func from_save_dict(data: Dictionary) -> void:
	full_game_unlocked = bool(data.get("full_game_unlocked", false))
	expansion_packs.assign(data.get("expansion_packs", []))
	entitlement_changed.emit(full_game_unlocked)
