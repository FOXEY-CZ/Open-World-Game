extends RefCounted
## English source strings are stable presentation keys; simulation state is language-independent.
const DEFAULT_PATH := "user://interface.cfg"
const CZECH := {
	"Personal world": "Osobní svět",
	"Your world. Your choices. Your story.": "Tvůj svět. Tvá rozhodnutí. Tvůj příběh.",
	"Continue": "Pokračovat",
	"New game": "Nová hra",
	"Quit": "Ukončit hru",
	"Settings": "Nastavení",
	"Language": "Jazyk",
	"Back": "Zpět",
	"Menu": "Menu",
	"No saved world found.": "Nebyl nalezen uložený svět.",
	"Loading personal world": "Načítání osobního světa",
	"Checking the saved location...": "Kontrola uložené pozice…",
	"Simulation paused. Your world is safe.": "Hra je pozastavena.",
	"Existing save protected. Saving this new world requires confirmation.": "Původní uložený svět je chráněn. Uložení nového světa vyžaduje potvrzení.",
	"Paused": "Pozastaveno",
	"Resume": "Pokračovat ve hře",
	"Save world": "Uložit svět",
	"Load saved world": "Načíst uložený svět",
	"Autosave: On": "Automatické ukládání: zapnuto",
	"Autosave: Off": "Automatické ukládání: vypnuto",
	"Return to title": "Zpět do hlavního menu",
	"Replace saved world?": "Přepsat uložený svět?",
	"This will replace the previous personal world. The previous valid snapshot is retained as a backup.": "Původní osobní svět bude přepsán. Poslední platný záznam zůstane jako záloha.",
	"Replace and save": "Přepsat a uložit",
	"Cancel": "Zrušit",
	"Return to title?": "Vrátit se do hlavního menu?",
	"Unsaved changes will be lost. Your existing save will remain untouched.": "Neuložené změny budou ztraceny. Existující uložený svět zůstane zachován.",
	"Choose interface language.": "Vyber jazyk uživatelského rozhraní.",
	"Settings could not be saved.": "Nastavení se nepodařilo uložit.",
	"Spring": "Jaro",
	"Summer": "Léto",
	"Autumn": "Podzim",
	"Winter": "Zima",
	"Clear": "Jasno",
	"Overcast": "Zataženo",
	"Rain": "Déšť",
	"Storm": "Bouřka",
	"Location discovered": "Objevena nová lokace",
	"Read log": "Přečíst",
	"Flashlight": "Baterka",
	"L: flashlight": "L: baterka",
	"Old Pine Relay": "Vysílač Old Pine",
	"Inspect": "Prozkoumat",
	"Inspect relay": "Prozkoumat vysílač",
	"Southwood Listening Post": "Odposlechová stanice Southwood",
	"Inspect transmitter": "Prozkoumat vysílač",
	"E: inspect transmitter": "E: prozkoumat vysílač",
	"Transmitter log: The distress call was scheduled to repeat. Someone sealed the original recording below Shelter 07.": "Záznam vysílače: Volání o pomoc se mělo opakovat automaticky. Někdo ukryl původní nahrávku pod krytem 07.",
	"Inspect receiver": "Prozkoumat přijímač",
	"E: inspect receiver": "E: prozkoumat přijímač",
	"Receiver log: The signal was a recorded distress call. The original transmitter is still missing.": "Záznam přijímače: Signál byl nahraným voláním o pomoc. Původní vysílač stále chybí.",
	"E: inspect relay": "E: prozkoumat vysílač",
	"Relay log: Signal received at 02:17. Origin unknown. Someone was here before us.": "Záznam vysílače: Ve 02:17 zachycen signál. Původ neznámý. Někdo tu byl před námi.",
	"Read ranger log": "Přečíst deník",
	"E: read ranger log": "E: přečíst deník",
	"Ranger log: The radio went silent last night. Check the old relay on the ridge.": "Deník strážce: Včera v noci se vysílačka odmlčela. Prověř starý retranslační bod na hřebeni.",
	"Old Pine Ranger Station": "Lesní stanice Old Pine",
	"Fog": "Mlha",
	"Snow": "Sníh",
	"Sleet": "Déšť se sněhem",
	"Light": "Lehké",
	"Everyday": "Běžné",
	"Winter outfit": "Zimní",
	"Very cold": "Velká zima",
	"Cold": "Zima",
	"Very hot": "Velké horko",
	"Hot": "Horko",
	"Comfortable": "Pohodlí",
	"COCKPIT": "KABINA",
	"DRIVE": "JÍZDA",
	"SNOW": "SNÍH",
	"WET ROAD": "MOKRÁ SILNICE",
	"Left drag: move | Right drag: look": "Vlevo: pohyb | Vpravo: rozhlížení",
	"WASD | Shift | Space | V: FPS/TPS | Esc: menu": "WASD: pohyb | Shift: běh | Mezerník: skok | V: FPS/TPS | Esc: menu",
	"WASD: drive | Space: brake | Shift: handbrake | L: lights | Q/R: indicators | H: hazards | V: view | E: exit": "WASD: jízda | Mezerník: brzda | Shift: ruční brzda | L: světla | Q/R: směrovky | H: výstražná | V: pohled | E: vystoupit",
	"Left drag: steer/drive | brake | handbrake | lights | FPS/TPS | Enter/Exit": "Vlevo: řízení/jízda | brzda | ruční brzda | světla | FPS/TPS | nastoupit/vystoupit",
	"E: enter car": "E: nastoupit",
	"F: greet %s": "F: pozdravit %s",
	"Outfit": "Oblečení",
	"O: outfit | F5: save | F9: load": "O: oblečení | F5: uložit | F9: načíst",
	"Jump / Brake": "Skok / brzda",
	"Enter / Exit": "Nastoupit / ven",
	"FPS / TPS": "FPS / TPS",
	"Run / Handbrake": "Běh / ruční brzda",
	"Lights": "Světla",
	"Talk / Mluvit": "Mluvit",
	"Left": "Vlevo",
	"Right": "Vpravo",
	"Hazard": "Výstražná",
	"Save": "Uložit",
	"Load": "Načíst",
	"Stop and stand on solid ground before saving": "Před uložením zastav a stůj na pevné zemi",
	"Cannot save here; move to an open area": "Zde nelze uložit; přesuň se na volné místo",
	"Save could not be opened": "Soubor pro uložení nelze otevřít",
	"Save write failed": "Zápis uloženého světa selhal",
	"Backup failed; previous save retained": "Záloha selhala; původní záznam zachován",
	"Save replacement failed": "Přepsání uloženého světa selhalo",
	"Personal world saved": "Osobní svět uložen",
	"No valid personal world save": "Nenalezen platný uložený svět",
	"Saved position is blocked; load not applied": "Uložená pozice je blokována; svět nebyl načten",
	"Backup restored": "Záloha obnovena",
	"Personal world loaded": "Osobní svět načten",
	"Existing save protected; confirm replacement in menu": "Původní svět chráněn; potvrď přepsání v menu",
	"Stop the car before exiting / Nejdrive zastav": "Před vystoupením zastav vozidlo",
	"Exit blocked / Vystup blokovan": "Výstup blokován",
	"Graphics and controls": "Grafika a ovládání",
	"Changes apply immediately. Lower quality reduces visual detail, not world simulation.": "Změny se projeví okamžitě. Nižší kvalita omezuje grafické detaily, nikoli simulaci světa.",
	"Quality": "Kvalita grafiky",
	"Low": "Nízká",
	"Balanced": "Střední",
	"High": "Vysoká",
	"FPS limit": "Limit FPS",
	"Unlimited": "Bez limitu",
	"Look sensitivity": "Citlivost pohledu",
	"Slow": "Nízká",
	"Normal": "Normální",
	"Fast": "Vysoká",
	"Restore defaults": "Obnovit výchozí",
	"Jump": "Skok",
	"Brake": "Brzda",
	"Run": "Běh",
	"Handbrake": "Ruční brzda",
	"Enter car": "Nastoupit",
	"Exit car": "Vystoupit",
	"Left drag: steer/drive": "Vlevo: řízení a jízda"
}
var locale := "en"
var path := DEFAULT_PATH

func label(key: String) -> String:
	return str(CZECH.get(key,key)) if locale=="cs" else key

func load_preferences() -> void:
	var config := ConfigFile.new()
	if config.load(path)!=OK:
		return
	var candidate: Variant = config.get_value("interface","language","en")
	if candidate is String and candidate in ["en","cs"]:
		locale = candidate

func set_locale(value: String, persist: bool = true) -> bool:
	if value not in ["en","cs"]:
		return false
	if persist:
		var config := ConfigFile.new()
		config.set_value("interface","language",value)
		if config.save(path)!=OK:
			return false
	locale = value
	return true
