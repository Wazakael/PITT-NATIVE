class_name TextSanitizer
extends RefCounted

# ==============================================================================
# TextSanitizer.gd — Validation anti-crash & Filtre anti-insultes multilingue
# Appliqué aux noms de parties (LAN / En ligne) et aux pseudos des joueurs.
# ==============================================================================

const MIN_LEN: int = 3
const MAX_LEN: int = 24

# Liste blanche stricte : lettres latines + accents courants, chiffres, espace, '-', '_'
const ALLOWED_EXTRA: String = " -_àâäáãåçéèêëíìîïñóòôöõúùûüýÿÀÂÄÁÃÅÇÉÈÊËÍÌÎÏÑÓÒÔÖÕÚÙÛÜÝŸßœæŒÆ"

# Table de normalisation des diacritiques vers ASCII
const ACCENT_MAP: Dictionary = {
	"à": "a", "â": "a", "ä": "a", "á": "a", "ã": "a", "å": "a",
	"ç": "c",
	"é": "e", "è": "e", "ê": "e", "ë": "e",
	"í": "i", "ì": "i", "î": "i", "ï": "i",
	"ñ": "n",
	"ó": "o", "ò": "o", "ô": "o", "ö": "o", "õ": "o",
	"ú": "u", "ù": "u", "û": "u", "ü": "u",
	"ý": "y", "ÿ": "y",
	"ß": "ss", "œ": "oe", "æ": "ae",
}

# Conversion leetspeak -> lettres latines
const LEET_MAP: Dictionary = {
	"0": "o",
	"1": "i",
	"3": "e",
	"4": "a",
	"5": "s",
	"7": "t",
	"@": "a",
	"$": "s",
	"!": "i",
}

# Liste extensible de termes interdits / insultes / propos haineux (normalisés sans accents)
# Couvre : Français, Anglais, Espagnol, Allemand, Italien, Portugais & international.
const BANNED_WORDS: PackedStringArray = [
	# Français
	"pute", "putain", "salope", "connard", "connasse", "encule", "enculer", "batard",
	"fdp", "ntm", "nique", "niquer", "niker", "merde", "chier", "couille", "couilles",
	"bite", "chatte", "branleur", "branleuse", "pd", "pede", "tapette", "gouine",
	"negro", "negre", "bougnoule", "bicot", "youpin", "feuj", "chinetoque", "mongolien",
	"trisomique", "viol", "violeur", "pedophile", "suceur", "suceuse", "grognasse",
	"trouduc", "ordure", "fumier", "enfoire", "crevard", "abruti", "debile", "tg",
	# Anglais
	"fuck", "fucker", "fucking", "motherfucker", "shit", "bullshit", "bitch", "bastard",
	"asshole", "dick", "cock", "pussy", "cunt", "whore", "slut", "faggot", "fag",
	"nigger", "nigga", "retard", "retarded", "kike", "chink", "spic", "wetback",
	"rape", "rapist", "pedo", "pedophile", "wanker", "twat", "prick", "stfu", "kys",
	"hitler", "nazi", "heil", "holocaust", "isis", "terrorist",
	# Espagnol
	"puta", "puto", "cabron", "gilipollas", "joder", "mierda", "pendejo", "maricon",
	"marica", "zorra", "concha", "verga", "chinga", "chingar", "culero", "cojone",
	"hijo de puta", "hijodeputa", "hdp", "boludo", "pelotudo", "imbecil", "idiota",
	# Allemand
	"scheisse", "scheise", "arschloch", "hurensohn", "hure", "fotze", "wichser",
	"schlampe", "bastard", "missgeburt", "spast", "spasti", "kanake", "schwuchtel",
	"verpiss", "ficken", "fick",
	# Italien
	"cazzo", "merda", "stronzo", "stronza", "vaffanculo", "puttana", "troia",
	"coglione", "coglioni", "frocio", "negro", "porcodio", "diocane", "madonna",
	"figlio di puttana", "bastardo", "minchia",
	# Portugais
	"caralho", "porra", "merda", "puta", "filhodaputa", "viado", "bicha", "cuzao",
	"arrombado", "babaca", "desgraca", "corno", "buceta", "xoxota", "foder", "foda",
	# International / Racisme / Haine
	"cyka", "blyat", "kurwa", "jeba", "chuj", "pizda", "suka", "allahakbar",
]

# Mots courts à vérifier uniquement en mot entier (pour éviter les faux positifs dans "rapid", "spider", etc.)
const SHORT_EXACT_ONLY: PackedStringArray = [
	"pd", "tg", "fdp", "ntm", "hdp", "kys", "fag",
]


## Valide et nettoie un texte (nom de partie ou pseudo).
## Retourne un dictionnaire : { "ok": bool, "clean": String, "error": String }
static func validate(raw_text: String, allow_empty: bool = false) -> Dictionary:
	var stripped := _clean_whitespace_and_check(raw_text)
	if stripped == "":
		if allow_empty:
			return {"ok": true, "clean": "", "error": ""}
		return {"ok": false, "clean": "", "error": "EMPTY"}

	# Vérification BBCode explicite ([color], [url], etc.)
	if stripped.contains("[") or stripped.contains("]") or stripped.contains("\"") or stripped.contains("\\"):
		return {"ok": false, "clean": "", "error": "INVALID_CHARS"}

	# Filtrage liste blanche stricte
	var cleaned := ""
	for i in range(stripped.length()):
		var ch := stripped[i]
		var code := ch.unicode_at(0)
		# Refuser caractères de contrôle, sauts de ligne, zero-width (U+200B..U+200F, U+FEFF)
		if code < 32 or code == 127 or (code >= 0x200B and code <= 0x200F) or code == 0xFEFF:
			return {"ok": false, "clean": "", "error": "INVALID_CHARS"}
		var is_ascii_alpha := (code >= 65 and code <= 90) or (code >= 97 and code <= 122)
		var is_digit := (code >= 48 and code <= 57)
		if is_ascii_alpha or is_digit or ALLOWED_EXTRA.contains(ch):
			cleaned += ch
		else:
			return {"ok": false, "clean": "", "error": "INVALID_CHARS"}

	# Réduction des espaces multiples en espace simple
	while cleaned.contains("  "):
		cleaned = cleaned.replace("  ", " ")
	cleaned = cleaned.strip_edges()

	if cleaned.length() < MIN_LEN or cleaned.length() > MAX_LEN:
		return {"ok": false, "clean": "", "error": "INVALID_LENGTH"}

	if contains_profanity(cleaned):
		return {"ok": false, "clean": "", "error": "PROFANITY"}

	return {"ok": true, "clean": cleaned, "error": ""}


## Nettoie un texte en mode silencieux (pour un nom par défaut garanti sûr).
static func sanitize_fallback(raw_text: String, fallback_name: String = "Player") -> String:
	var out := ""
	for i in range(raw_text.length()):
		var ch := raw_text[i]
		var code := ch.unicode_at(0)
		var is_ascii_alpha := (code >= 65 and code <= 90) or (code >= 97 and code <= 122)
		var is_digit := (code >= 48 and code <= 57)
		if is_ascii_alpha or is_digit or ALLOWED_EXTRA.contains(ch):
			out += ch
	while out.contains("  "):
		out = out.replace("  ", " ")
	out = out.strip_edges()
	if out.length() > MAX_LEN:
		out = out.substr(0, MAX_LEN).strip_edges()
	if out.length() < MIN_LEN or contains_profanity(out):
		return fallback_name
	return out


## Détecte les insultes / mots interdits après normalisation anti-contournement.
static func contains_profanity(text: String) -> bool:
	var norm_tokens := _normalize_with_spaces(text)
	var norm_compact := _collapse_repeats(norm_tokens.replace(" ", ""))
	var raw_compact := norm_tokens.replace(" ", "")
	var words := norm_tokens.split(" ", false)

	for bad in BANNED_WORDS:
		var b_clean := String(bad).replace(" ", "")
		var b_collapsed := _collapse_repeats(b_clean)
		if SHORT_EXACT_ONLY.has(b_clean):
			# Mot court : uniquement correspondance exacte sur un mot séparé
			for w in words:
				if w == b_clean or _collapse_repeats(w) == b_collapsed:
					return true
		else:
			if raw_compact.contains(b_clean) or norm_compact.contains(b_collapsed):
				return true
	return false


static func _clean_whitespace_and_check(s: String) -> String:
	var t := s.replace("\r", "").replace("\n", "").replace("\t", " ")
	return t.strip_edges()


static func _normalize_with_spaces(text: String) -> String:
	var low := text.to_lower()
	var out := ""
	for i in range(low.length()):
		var ch := low[i]
		if ACCENT_MAP.has(ch):
			out += String(ACCENT_MAP[ch])
		elif LEET_MAP.has(ch):
			out += String(LEET_MAP[ch])
		else:
			var code := ch.unicode_at(0)
			if (code >= 97 and code <= 122):
				out += ch
			else:
				# Les séparateurs (., -, _, espaces) deviennent des espaces pour isoler les mots
				out += " "
	while out.contains("  "):
		out = out.replace("  ", " ")
	return out.strip_edges()


static func _collapse_repeats(s: String) -> String:
	if s.length() <= 1:
		return s
	var out := s[0]
	for i in range(1, s.length()):
		if s[i] != s[i - 1]:
			out += s[i]
	return out
