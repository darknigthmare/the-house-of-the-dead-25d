extends RefCounted

const NAMES := ["Selon le dossier", "Tenue du jeu 2D", "Réception du manoir"]
var preference := {6:0, 7:0}
var back := Callable()

# Special skins, one per side. A fighter's skin travels in the alpha of its
# drawing (2 = first skin), so the whole duel keeps a single canvas material.
const SKINS := ["Aucun", "Or massif", "Braise", "Givre", "Toxine", "Spectre", "Sang", "Néant", "Marbre", "Film noir", "Chrome"]
const SKIN_SHADER := """shader_type canvas_item;
varying flat float skin;
void vertex() {
	skin = floor(COLOR.a + 0.01) - 1.0;
	COLOR.a = min(COLOR.a, 1.0);
}
float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}
void fragment() {
	if (skin > 0.5) {
		vec4 art = texture(TEXTURE, UV);
		float grey = dot(art.rgb, vec3(0.3, 0.55, 0.15));
		int id = int(skin + 0.5);
		vec3 dark = vec3(0.0);
		vec3 light = vec3(1.0);
		vec3 edge = vec3(0.0);
		vec3 crack = vec3(0.0);
		float amount = 0.88;
		if (id == 1) { dark = vec3(0.20, 0.09, 0.01); light = vec3(1.0, 0.82, 0.36); edge = vec3(0.9, 0.6, 0.15); }
		else if (id == 2) { dark = vec3(0.04, 0.02, 0.02); light = vec3(0.52, 0.32, 0.25); edge = vec3(1.0, 0.35, 0.05); crack = vec3(1.0, 0.45, 0.08); }
		else if (id == 3) { dark = vec3(0.05, 0.14, 0.24); light = vec3(0.90, 0.97, 1.0); edge = vec3(0.4, 0.8, 1.0); }
		else if (id == 4) { dark = vec3(0.04, 0.10, 0.02); light = vec3(0.72, 0.88, 0.40); edge = vec3(0.3, 0.9, 0.1); crack = vec3(0.35, 1.0, 0.15); amount = 0.75; }
		else if (id == 5) { dark = vec3(0.03, 0.18, 0.20); light = vec3(0.68, 1.0, 0.94); edge = vec3(0.3, 1.0, 0.95); }
		else if (id == 6) { dark = vec3(0.08, 0.0, 0.0); light = vec3(0.92, 0.26, 0.20); edge = vec3(0.8, 0.05, 0.05); amount = 0.8; }
		else if (id == 7) { dark = vec3(0.01, 0.0, 0.02); light = vec3(0.34, 0.26, 0.50); edge = vec3(0.6, 0.2, 1.0); crack = vec3(0.7, 0.25, 1.0); }
		else if (id == 8) { dark = vec3(0.34, 0.35, 0.37); light = vec3(1.0, 0.99, 0.95); crack = vec3(-0.35); amount = 0.95; }
		else if (id == 9) { dark = vec3(0.02); light = vec3(0.98, 0.97, 0.93); amount = 1.0; }
		else { dark = vec3(0.05, 0.07, 0.10); light = vec3(0.95, 0.98, 1.0); edge = vec3(0.5, 0.6, 0.7); }
		float tone = smoothstep(0.03, 0.78, grey);
		if (id == 10) { tone = 0.5 + 0.5 * sin(grey * 15.0); }
		vec3 worn = mix(art.rgb, mix(dark, light, tone), amount);
		vec2 step_out = TEXTURE_PIXEL_SIZE * 7.0;
		float inside = min(min(texture(TEXTURE, UV + vec2(step_out.x, 0.0)).a, texture(TEXTURE, UV - vec2(step_out.x, 0.0)).a), min(texture(TEXTURE, UV + vec2(0.0, step_out.y)).a, texture(TEXTURE, UV - vec2(0.0, step_out.y)).a));
		worn += edge * (1.0 - inside) * 0.8;
		vec2 at = UV / TEXTURE_PIXEL_SIZE * 0.012;
		float seam = abs(noise(at) * 0.65 + noise(at * 2.3) * 0.35 - 0.5);
		worn += crack * smoothstep(0.035, 0.0, seam) * (0.75 + 0.25 * sin(TIME * 4.0 + UV.y * 20.0));
		float alpha = art.a;
		if (id == 5) { alpha *= 0.45 + 0.5 * noise(at * 1.4 + vec2(0.0, TIME * 1.2)); }
		// The hit and frost tints of the duel stay readable over the skin.
		vec3 tint = clamp(COLOR.rgb / max(art.rgb, vec3(0.004)), 0.0, 1.0);
		COLOR = vec4(worn * mix(vec3(1.0), tint, step(0.02, grey)), alpha);
	}
}
"""
var skins := [0, 0]

func skin_material() -> ShaderMaterial:
	var worn := ShaderMaterial.new()
	worn.shader = Shader.new()
	worn.shader.code = SKIN_SHADER
	return worn

func cycle_skin(a, side: int) -> void:
	skins[side] = (int(skins[side]) + 1) % SKINS.size()
	show(a,back)
	for node in a.box.get_children():
		if node is Button and node.text.begins_with("Skin " + ("joueur" if side == 0 else "rival")):
			node.grab_focus()
			break

func art_id(a, id: int) -> String:
	var base: String = a.Fighter.PROFILES[id].id
	var choice: int = preference.get(id,1)
	if choice == 2 or (choice == 0 and a.case_id == "scarlet"):
		return base+"_soiree" if preference.has(id) else base
	return base

func show(a, previous: Callable) -> void:
	back = previous
	a.phase = "costumes"
	a.sheet("Tenues de combat","La réception du manoir reprend les vêtements portés par Kate et Ryan au début de Scarlet Dawn. Le réglage vaut pour les deux côtés du duel jusqu’à la fermeture du jeu.")
	for id in preference:
		a.button("%s   ·   %s" % [a.Fighter.PROFILES[id].title,NAMES[preference[id]]],cycle.bind(a,id))
	for side in 2:
		a.button("Skin %s   ·   %s" % ["joueur" if side == 0 else "rival", SKINS[skins[side]]],cycle_skin.bind(a,side))
	a.paragraph("Selon le dossier sélectionne la tenue de réception dans la chronique Scarlet Dawn. Le choix manuel s’applique aussi aux duels libres.")
	a.button("Retour à la sélection", back)

func cycle(a, id: int) -> void:
	preference[id] = (int(preference[id])+1)%NAMES.size()
	show(a,back)
	# Preserve focus for a second controller press on the same outfit.
	for node in a.box.get_children():
		if node is Button and node.text.begins_with(a.Fighter.PROFILES[id].title):
			node.grab_focus()
			break
