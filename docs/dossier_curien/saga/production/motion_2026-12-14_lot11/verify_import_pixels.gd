extends SceneTree

# Compare the actual imported texture with Godot's documented default alpha
# border processing in memory. Native PNG files are read, never rewritten.
func _initialize() -> void:
	var manifest = JSON.parse_string(FileAccess.get_file_as_string("res://data/assets/dossier_curien_motion_2026-12-14_lot11.json"))
	var failures := 0
	var assets := 0
	for item in manifest.assets:
		var path := "res://"+str(item.path)
		var native := Image.new()
		var decode_status := native.load_png_from_buffer(FileAccess.get_file_as_bytes(path))
		var texture := ResourceLoader.load(path) as Texture2D
		if decode_status != OK or texture == null:
			failures += 1
			print(JSON.stringify({"id":item.id,"decode_status":decode_status,"texture_loaded":texture!=null}))
			continue
		var cached := texture.get_image()
		native.convert(Image.FORMAT_RGBA8)
		cached.convert(Image.FORMAT_RGBA8)
		var source_pixels := native.get_data()
		var cached_pixels := cached.get_data()
		var dimensions_match := native.get_size()==cached.get_size()
		if not dimensions_match or source_pixels.size()!=cached_pixels.size():
			failures += 1
			print(JSON.stringify({"id":item.id,"dimensions_match":dimensions_match}))
			continue
		var alpha_mismatches := 0
		var visible_rgb_mismatches := 0
		var transparent_rgb_mismatches := 0
		for offset in range(0,source_pixels.size(),4):
			if source_pixels[offset+3] != cached_pixels[offset+3]: alpha_mismatches += 1
			if source_pixels[offset] != cached_pixels[offset] or source_pixels[offset+1] != cached_pixels[offset+1] or source_pixels[offset+2] != cached_pixels[offset+2]:
				if source_pixels[offset+3] > 0: visible_rgb_mismatches += 1
				else: transparent_rgb_mismatches += 1
		var expected := Image.create_from_data(native.get_width(),native.get_height(),false,Image.FORMAT_RGBA8,source_pixels)
		expected.fix_alpha_edges()
		var expected_pixels_match := expected.get_data()==cached_pixels
		var native_sha_matches: bool = FileAccess.get_sha256(path)==item.sha256
		var valid: bool = dimensions_match and alpha_mismatches==0 and expected_pixels_match and native_sha_matches
		failures += int(not valid)
		assets += 1
		print(JSON.stringify({"id":item.id,"dimensions_match":dimensions_match,"decoded_bytes":source_pixels.size(),"all_raw_rgba_bytes_identical":source_pixels==cached_pixels,"alpha_mismatches":alpha_mismatches,"raw_visible_rgb_mismatches":visible_rgb_mismatches,"raw_transparent_rgb_mismatches":transparent_rgb_mismatches,"matches_expected_godot_fix_alpha_edges":expected_pixels_match,"native_sha_matches":native_sha_matches,"passed":valid}))
	if assets != 21: failures += 1
	print("SAGA IMPORT PIXELS: %d assets, %d failures" % [assets,failures])
	quit(0 if failures==0 else 1)
