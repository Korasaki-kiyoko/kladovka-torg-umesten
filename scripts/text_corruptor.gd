class_name TextCorruptor
extends RefCounted

const THRESHOLD := 30
const GLYPHS := ["█", "▓", "▒", "░", "#", "@", "%", "&", "?", "!", "~"]



static func chance(sanity: int) -> float:
	if sanity > THRESHOLD:
		return 0.0
	if sanity > 20:
		return 0.15
	if sanity > 10:
		return 0.30
	return 0.50



static func corrupt_text(text: String, sanity: int, strength: float = 1.0) -> String:
	var p := chance(sanity) * strength
	if p <= 0.0 or text == "":
		return text
	var out := ""
	for i in text.length():
		var ch := text[i]
		if ch.strip_edges() == "":
			out += ch  
		elif Global.rng.randf() < p:
			out += GLYPHS[Global.rng.randi_range(0, GLYPHS.size() - 1)]
		else:
			out += ch
	return out



static func corrupt_reply(text: String, sanity: int) -> String:
	if sanity > 20:
		return text
	return corrupt_text(text, sanity, 0.5)