extends TestCase
## PogFaces (docs/tasks/phase4-pog-faces.md): the code-drawn faces and where they show.


func test_every_design_and_the_prize_get_a_32x32_face() -> void:
	var designs := _designs()
	check_eq(designs.size(), 73, "72 catalogue designs and the tournament prize")
	for pog: PogData in designs:
		var face := PogFaces.texture_for(pog)
		check_eq(Vector2i(face.get_size()), Vector2i(PogFaces.SIZE, PogFaces.SIZE), "%s face size" % pog.id)
		check(PogFaces.has_motif(pog.id), "%s has its own motif" % pog.id)


func test_different_designs_give_different_images() -> void:
	var seen: Dictionary[PackedByteArray, StringName] = {}
	var designs := _designs()
	# Ids outside the catalogue fall back to a star, which must differ too.
	designs.append(PogData.make(&"unknown_a", "A"))
	designs.append(PogData.make(&"unknown_b", "B"))
	for pog: PogData in designs:
		var pixels := PogFaces.texture_for(pog).get_image().get_data()
		check(not seen.has(pixels), "%s looks like %s" % [pog.id, seen.get(pixels, &"")])
		seen[pixels] = pog.id


func test_same_design_gives_the_cached_texture() -> void:
	var first := PogFaces.texture_for(PogCatalogue.make(&"jeepney"))
	check(PogFaces.texture_for(PogCatalogue.make(&"jeepney")) == first, "two copies share one texture")


func test_real_art_wins() -> void:
	var pog := PogCatalogue.make(&"parol")
	pog.face_texture = ImageTexture.create_from_image(Image.create(8, 8, false, Image.FORMAT_RGBA8))
	check(PogFaces.texture_for(pog) == pog.face_texture, "face_texture is used as is")
	check(PogFaces.texture_for(PogCatalogue.make(&"parol")) != pog.face_texture, "and is not cached for the design")


func test_rim_shows_rarity_inside_an_ink_outline() -> void:
	for rarity: PogData.Rarity in PogData.Rarity.values():
		var image := PogFaces.texture_for(PogCatalogue.of_rarity(rarity)[0]).get_image()
		check(image.get_pixel(0, 0).a == 0.0, "corners are transparent")
		check(image.get_pixel(16, 0).is_equal_approx(_rounded(PixelTextures.INK)), "ink outline")
		check(image.get_pixel(16, 2).is_equal_approx(_rounded(PogFaces.RIM_COLORS[rarity])), "rarity %d rim" % rarity)


func test_stack_pogs_carry_their_face() -> void:
	var view := (load("res://scenes/stack/stack_view.tscn") as PackedScene).instantiate() as StackView
	var stack: Array[PogData] = [PogCatalogue.make(&"jeepney"), PogCatalogue.make(&"parol")]
	view.show_stack(stack)
	var pogs := view.get_node("Pogs").get_children()
	for i: int in stack.size():
		var material := (pogs[i] as MeshInstance3D).material_override as ShaderMaterial
		check(material.get_shader_parameter("face_texture") == PogFaces.texture_for(stack[i]), "pog %d shows its face" % i)
	view.free()


func test_pog_chip_shows_the_face() -> void:
	var pog := PogCatalogue.make(&"parol")
	var chip := MenuScreen.pog_chip(pog)
	var face := chip.get_child(0) as TextureRect
	check(face != null and face.texture == PogFaces.texture_for(pog), "the chip leads with the face")
	chip.free()


## Every catalogue design, then the tournament prize.
func _designs() -> Array[PogData]:
	var designs: Array[PogData] = []
	for rarity: PogData.Rarity in PogData.Rarity.values():
		designs.append_array(PogCatalogue.of_rarity(rarity))
	designs.append(Tournament.new().prize_pog())
	return designs


## A colour as an 8-bit image stores it.
func _rounded(color: Color) -> Color:
	return Color.hex(color.to_rgba32())
