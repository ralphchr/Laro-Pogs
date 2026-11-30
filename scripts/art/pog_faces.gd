class_name PogFaces
extends RefCounted
## Owner: feat/pog-faces. PROVISIONAL pog faces drawn in code, standing in for the curated art of
## GDD §7: real art in PogData.face_texture replaces them. Each face is 32×32 pixel art: a motif per
## design on the pog's colour, inside a rim coloured by rarity (rare and legendary glint).

## Width and height of a face in pixels.
const SIZE := 32
## Radii in pixels from the centre: the colour field, then the rim, then the ink outline to the edge.
const FIELD_RADIUS := 12.5
const RIM_RADIUS := 15.0

## Rim colour of each rarity.
const RIM_COLORS: Dictionary[PogData.Rarity, Color] = {
	PogData.Rarity.COMMON: PixelTextures.ZINC,
	PogData.Rarity.UNCOMMON: PixelTextures.GREEN,
	PogData.Rarity.RARE: PixelTextures.BLUE,
	PogData.Rarity.LEGENDARY: PixelTextures.YELLOW,
}

## A shape is [op, colour, numbers…]; later shapes paint over earlier ones.
## RECT x, y, width, height. OVAL centre x, y, radius x, y. POLY and LINE x, y pairs. TEXT x, y, text.
enum _Op { RECT, OVAL, POLY, LINE, TEXT }

const RECT := _Op.RECT
const OVAL := _Op.OVAL
const POLY := _Op.POLY
const LINE := _Op.LINE
const TEXT := _Op.TEXT

const INK := PixelTextures.INK
const CHALK := PixelTextures.CHALK
const CREAM := PixelTextures.CREAM
const GREY := PixelTextures.CONCRETE
const TAN := PixelTextures.PAVEMENT
const ZINC := PixelTextures.ZINC
const IRON := PixelTextures.IRON
const WOOD := PixelTextures.WOOD
const SOIL := PixelTextures.SOIL
const RUST := PixelTextures.RUST
const RED := PixelTextures.RED
const GOLD := PixelTextures.YELLOW
const BLUE := PixelTextures.BLUE
const PINK := PixelTextures.PINK
const LEAF := PixelTextures.LEAF
const GREEN := PixelTextures.GREEN

## The motif of every catalogue design and the tournament prize, grouped by album set.
const _MOTIFS: Dictionary[StringName, Array] = {
	# Transport.
	&"jeepney": [
		[RECT, CHALK, 6, 10, 17, 2], [RECT, ZINC, 7, 12, 15, 8], [RECT, ZINC, 22, 16, 5, 4],
		[RECT, BLUE, 8, 13, 3, 3], [RECT, BLUE, 12, 13, 3, 3], [RECT, BLUE, 16, 13, 3, 3],
		[RECT, GOLD, 7, 18, 20, 1], [OVAL, INK, 11, 21, 2.6, 2.6], [OVAL, INK, 22, 21, 2.6, 2.6],
		[RECT, CHALK, 10, 20, 2, 2], [RECT, CHALK, 21, 20, 2, 2],
	],
	&"tricycle": [
		[RECT, RED, 6, 9, 13, 2], [RECT, GOLD, 7, 11, 11, 9], [RECT, BLUE, 9, 12, 7, 4],
		[LINE, IRON, 18, 17, 22, 15, 25, 20], [LINE, IRON, 22, 15, 22, 12, 25, 12],
		[RECT, RED, 18, 15, 5, 3], [OVAL, INK, 11, 21, 2.6, 2.6], [OVAL, INK, 25, 21, 2.6, 2.6],
		[OVAL, INK, 19, 21, 2.2, 2.2], [RECT, CHALK, 10, 20, 2, 2], [RECT, CHALK, 24, 20, 2, 2],
	],
	&"banca": [
		[POLY, CHALK, 16, 5, 16, 17, 8, 17], [LINE, WOOD, 16, 5, 16, 18],
		[POLY, RED, 17, 7, 22, 10, 17, 12],
		[POLY, WOOD, 6, 18, 26, 18, 22, 22, 10, 22], [RECT, RUST, 8, 19, 16, 1],
		[LINE, CHALK, 8, 25, 11, 24, 14, 25, 17, 24, 20, 25, 23, 24],
	],
	&"bisikleta": [
		[OVAL, INK, 10, 19, 4.5, 4.5], [OVAL, INK, 22, 19, 4.5, 4.5],
		[OVAL, ZINC, 10, 19, 3, 3], [OVAL, ZINC, 22, 19, 3, 3],
		[LINE, RED, 10, 19, 14, 12, 20, 12, 16, 19, 10, 19], [LINE, RED, 14, 12, 16, 19],
		[LINE, RED, 20, 12, 22, 19], [RECT, INK, 12, 10, 4, 2], [LINE, CHALK, 20, 11, 19, 8, 22, 8],
	],
	&"kariton": [
		[RECT, CREAM, 8, 10, 15, 9], [RECT, WOOD, 8, 12, 15, 1], [RECT, WOOD, 8, 15, 15, 1],
		[RECT, WOOD, 8, 10, 1, 9], [RECT, WOOD, 22, 10, 1, 9], [LINE, WOOD, 23, 16, 27, 13],
		[LINE, WOOD, 23, 17, 27, 14], [OVAL, INK, 14, 21, 4.2, 4.2], [OVAL, GOLD, 14, 21, 2.6, 2.6],
		[RECT, INK, 13, 20, 2, 2],
	],
	&"padyak": [
		[POLY, GOLD, 6, 12, 8, 8, 18, 8, 19, 12], [LINE, ZINC, 8, 12, 8, 17], [LINE, ZINC, 17, 12, 17, 17],
		[RECT, BLUE, 7, 15, 11, 5], [OVAL, INK, 10, 21, 3, 3], [OVAL, ZINC, 10, 21, 1.5, 1.5],
		[OVAL, INK, 23, 20, 3.8, 3.8], [OVAL, ZINC, 23, 20, 2.3, 2.3],
		[LINE, CHALK, 18, 18, 21, 14, 23, 20], [LINE, CHALK, 20, 13, 24, 13], [LINE, INK, 17, 14, 20, 14],
	],
	&"kalesa": [
		[POLY, CHALK, 7, 11, 11, 7, 21, 7, 23, 11], [LINE, GOLD, 9, 11, 9, 16], [LINE, GOLD, 21, 11, 21, 16],
		[RECT, RED, 8, 14, 15, 5], [LINE, GOLD, 22, 17, 27, 15], [OVAL, GOLD, 14, 19, 6, 6],
		[OVAL, INK, 14, 19, 4.5, 4.5], [LINE, GOLD, 14, 14, 14, 23], [LINE, GOLD, 10, 19, 18, 19],
		[LINE, GOLD, 11, 16, 17, 22], [LINE, GOLD, 17, 16, 11, 22], [OVAL, CHALK, 14, 19, 1.5, 1.5],
	],
	&"tren": [
		[RECT, RED, 9, 7, 14, 15], [RECT, CHALK, 11, 9, 10, 6], [RECT, BLUE, 12, 10, 3, 4],
		[RECT, BLUE, 17, 10, 3, 4], [RECT, GOLD, 9, 16, 14, 2], [OVAL, CHALK, 12, 20, 1.5, 1.5],
		[OVAL, CHALK, 20, 20, 1.5, 1.5], [RECT, INK, 11, 22, 10, 2],
		[LINE, ZINC, 12, 24, 9, 27], [LINE, ZINC, 19, 24, 22, 27],
	],
	&"lantsa": [
		[RECT, GOLD, 17, 7, 3, 4], [RECT, CHALK, 10, 10, 13, 8], [RECT, RED, 10, 10, 13, 2],
		[RECT, BLUE, 12, 13, 2, 3], [RECT, BLUE, 15, 13, 2, 3], [RECT, BLUE, 18, 13, 2, 3],
		[POLY, RUST, 5, 17, 27, 17, 23, 22, 9, 22],
		[LINE, CHALK, 7, 25, 10, 24, 13, 25, 16, 24, 19, 25, 22, 24, 25, 25],
	],
	&"habal_habal": [
		[RECT, WOOD, 6, 11, 21, 3], [RECT, CREAM, 6, 11, 21, 1], [POLY, GREEN, 11, 14, 21, 14, 19, 19, 13, 19],
		[LINE, ZINC, 21, 14, 23, 20], [LINE, CHALK, 22, 11, 24, 8, 26, 9], [LINE, IRON, 13, 17, 9, 20],
		[OVAL, INK, 10, 21, 3.4, 3.4], [OVAL, INK, 23, 21, 3.4, 3.4],
		[OVAL, ZINC, 10, 21, 1.5, 1.5], [OVAL, ZINC, 23, 21, 1.5, 1.5],
	],
	&"eroplano": [
		[POLY, ZINC, 14, 13, 5, 19, 6, 21, 15, 18], [POLY, ZINC, 18, 13, 27, 19, 26, 21, 17, 18],
		[OVAL, CHALK, 16, 16, 2.6, 10.5], [POLY, RED, 15, 22, 11, 26, 21, 26, 17, 22],
		[RECT, BLUE, 15, 8, 2, 2], [RECT, RED, 15, 12, 2, 8],
	],
	# Merienda.
	&"pandesal": [
		[OVAL, RUST, 16, 17, 10, 7], [OVAL, GOLD, 16, 16, 9, 5.5], [LINE, RUST, 10, 18, 14, 15, 18, 14, 22, 13],
		[LINE, CREAM, 11, 17, 15, 14, 19, 13], [RECT, CREAM, 18, 18, 2, 1], [RECT, CREAM, 13, 12, 2, 1],
	],
	&"fishball": [
		[LINE, CHALK, 7, 26, 25, 6], [LINE, CHALK, 8, 26, 26, 6], [OVAL, CREAM, 12, 20, 3.8, 3.8],
		[OVAL, CREAM, 17, 15, 3.8, 3.8], [OVAL, CREAM, 21, 10, 3.5, 3.5], [RECT, RUST, 11, 21, 3, 2],
		[RECT, RUST, 16, 16, 3, 1], [RECT, RUST, 20, 9, 2, 2],
	],
	&"banana_cue": [
		[LINE, CREAM, 16, 5, 16, 27], [OVAL, GOLD, 16, 12, 8, 3.8], [OVAL, GOLD, 16, 20, 8, 3.8],
		[LINE, RUST, 10, 13, 15, 14, 22, 13], [LINE, RUST, 10, 21, 15, 22, 22, 21],
		[RECT, CHALK, 12, 10, 3, 1], [RECT, CHALK, 12, 18, 3, 1],
	],
	&"taho": [
		[POLY, ZINC, 9, 11, 23, 11, 20, 25, 12, 25], [OVAL, CHALK, 16, 11, 7, 3.5],
		[LINE, RUST, 11, 10, 14, 12, 18, 10, 21, 12], [RECT, WOOD, 13, 19, 2, 2], [RECT, WOOD, 17, 21, 2, 2],
		[RECT, WOOD, 17, 16, 2, 2], [LINE, RED, 19, 11, 23, 5], [LINE, RED, 20, 11, 24, 5],
	],
	&"puto": [
		[OVAL, ZINC, 16, 22, 11, 3.5], [OVAL, PINK, 11, 18, 4.5, 4], [OVAL, GREEN, 21, 18, 4.5, 4],
		[OVAL, CREAM, 16, 13, 5, 4.5], [RECT, GOLD, 14, 10, 4, 2], [RECT, GOLD, 9, 15, 3, 2],
		[RECT, GOLD, 20, 15, 3, 2],
	],
	&"mais": [
		[OVAL, GOLD, 16, 14, 5, 9], [LINE, RUST, 14, 7, 14, 21], [LINE, RUST, 17, 6, 17, 21],
		[LINE, RUST, 12, 10, 20, 10], [LINE, RUST, 12, 14, 20, 14], [LINE, RUST, 12, 18, 20, 18],
		[POLY, LEAF, 15, 26, 7, 13, 12, 15, 17, 24], [POLY, LEAF, 17, 26, 25, 13, 20, 15, 15, 24],
		[RECT, GREEN, 15, 23, 3, 4],
	],
	&"turon": [
		[POLY, GOLD, 6, 18, 19, 7, 23, 11, 10, 22], [POLY, CREAM, 11, 23, 23, 14, 26, 19, 15, 26],
		[LINE, RUST, 10, 18, 19, 11], [LINE, RUST, 13, 19, 18, 15], [LINE, RUST, 15, 23, 22, 18],
		[RECT, RUST, 6, 18, 3, 3], [RECT, RUST, 22, 9, 2, 3],
	],
	&"bibingka": [
		[POLY, LEAF, 5, 15, 11, 7, 24, 8, 27, 19, 18, 26, 8, 23], [OVAL, RUST, 16, 17, 8.5, 7.5],
		[OVAL, GOLD, 16, 16, 7.5, 6.5], [OVAL, CHALK, 13, 15, 2.5, 3], [RECT, RED, 12, 14, 2, 2],
		[RECT, CREAM, 18, 13, 3, 2], [RECT, WOOD, 17, 19, 2, 2], [RECT, WOOD, 21, 16, 1, 2],
	],
	&"lechon": [
		[LINE, ZINC, 5, 15, 27, 15], [OVAL, GOLD, 15, 16, 8, 5], [OVAL, GOLD, 22, 14, 3.8, 3.8],
		[POLY, RUST, 20, 12, 21, 7, 24, 11], [RECT, RUST, 10, 20, 2, 4], [RECT, RUST, 18, 20, 2, 4],
		[LINE, RUST, 8, 15, 6, 12, 8, 11], [RECT, INK, 22, 13, 1, 1], [OVAL, RED, 26, 17, 1.8, 1.8],
		[LINE, CREAM, 10, 13, 16, 12],
	],
	&"sorbetes": [
		[RECT, CHALK, 7, 7, 17, 3], [RECT, RED, 9, 7, 3, 4], [RECT, RED, 15, 7, 3, 4], [RECT, RED, 21, 7, 3, 4],
		[LINE, ZINC, 8, 10, 8, 16], [LINE, ZINC, 22, 10, 22, 16], [OVAL, ZINC, 12, 15, 3, 2.5],
		[OVAL, ZINC, 19, 15, 3, 2.5], [RECT, BLUE, 7, 16, 17, 6], [RECT, GOLD, 9, 18, 13, 2],
		[LINE, ZINC, 24, 17, 27, 14], [OVAL, INK, 15, 23, 3, 3], [OVAL, CHALK, 15, 23, 1.4, 1.4],
	],
	&"halo_halo": [
		[LINE, ZINC, 20, 11, 25, 5], [LINE, ZINC, 21, 11, 26, 5], [POLY, CHALK, 9, 11, 23, 11, 20, 26, 12, 26],
		[POLY, RED, 11, 14, 21, 14, 21, 17, 11, 17], [RECT, GOLD, 11, 17, 10, 3], [RECT, LEAF, 12, 20, 9, 2],
		[RECT, RUST, 12, 22, 8, 3], [OVAL, PINK, 14, 10, 4, 3.5], [RECT, GOLD, 17, 8, 5, 3],
	],
	# Street Games.
	&"sipa": [
		[POLY, LEAF, 15, 19, 6, 8, 11, 8, 17, 19], [POLY, CHALK, 15, 19, 13, 5, 18, 5, 17, 19],
		[POLY, BLUE, 15, 19, 21, 8, 26, 9, 17, 20], [LINE, RED, 16, 19, 10, 12], [LINE, RED, 16, 19, 22, 12],
		[OVAL, ZINC, 16, 22, 5.5, 3.5], [OVAL, INK, 16, 22, 1.8, 1],
	],
	&"trumpo": [
		[RECT, GOLD, 14, 5, 4, 4], [OVAL, WOOD, 16, 12, 9, 4], [POLY, WOOD, 7, 12, 25, 12, 17, 23, 15, 23],
		[RECT, RED, 8, 13, 16, 2], [RECT, GOLD, 11, 16, 10, 2], [RECT, CHALK, 10, 10, 4, 1],
		[LINE, ZINC, 16, 23, 16, 27],
	],
	&"saranggola": [
		[POLY, RED, 16, 4, 16, 13, 8, 13], [POLY, GOLD, 16, 4, 24, 13, 16, 13],
		[POLY, GOLD, 8, 13, 16, 13, 16, 22], [POLY, RED, 16, 13, 24, 13, 16, 22],
		[LINE, INK, 16, 5, 16, 21], [LINE, INK, 9, 13, 23, 13], [LINE, CHALK, 16, 22, 19, 24, 15, 26, 18, 27],
		[RECT, BLUE, 17, 23, 4, 2], [RECT, BLUE, 13, 25, 4, 2],
	],
	&"piko": [
		[RECT, CHALK, 13, 21, 6, 5], [RECT, CHALK, 13, 15, 6, 5], [RECT, CHALK, 8, 10, 7, 4],
		[RECT, CHALK, 17, 10, 7, 4], [RECT, CHALK, 13, 5, 6, 4], [RECT, RED, 15, 16, 3, 3],
	],
	&"holen": [
		[OVAL, RED, 11, 19, 5, 5], [OVAL, GREEN, 21, 20, 4.5, 4.5], [OVAL, BLUE, 18, 11, 5.5, 5.5],
		[RECT, CHALK, 9, 16, 2, 2], [RECT, CHALK, 19, 18, 2, 2], [RECT, CHALK, 15, 8, 2, 2],
		[LINE, GOLD, 16, 13, 19, 11, 21, 12], [LINE, GOLD, 9, 20, 12, 22],
	],
	&"patintero": [
		[LINE, CHALK, 7, 8, 25, 8, 25, 24, 7, 24, 7, 8], [LINE, CHALK, 16, 8, 16, 24],
		[LINE, CHALK, 7, 16, 25, 16], [OVAL, GOLD, 11, 12, 2.5, 2.5], [OVAL, BLUE, 20, 16, 2.5, 2.5],
		[OVAL, BLUE, 16, 22, 2.2, 2.2], [OVAL, GOLD, 21, 11, 2.2, 2.2],
	],
	&"tumbang_preso": [
		[POLY, ZINC, 12, 12, 21, 9, 25, 21, 16, 24], [POLY, RED, 13, 15, 22, 12, 24, 17, 15, 20],
		[OVAL, CHALK, 16.5, 10.5, 4.5, 2], [OVAL, GOLD, 9, 19, 3, 6], [LINE, RED, 9, 15, 7, 19],
		[LINE, RED, 9, 15, 11, 19], [LINE, CHALK, 6, 9, 9, 11], [LINE, CHALK, 8, 6, 11, 9],
	],
	&"luksong_tinik": [
		[RECT, CREAM, 12, 21, 8, 2], [RECT, CREAM, 13, 18, 6, 2], [RECT, CREAM, 14, 15, 4, 2],
		[RECT, RUST, 11, 23, 10, 2], [OVAL, CREAM, 20, 7, 2.5, 2.5], [LINE, RED, 17, 9, 11, 12],
		[LINE, RED, 18, 10, 12, 13], [LINE, CHALK, 11, 12, 7, 11], [LINE, CHALK, 11, 12, 8, 17],
		[LINE, CREAM, 16, 10, 21, 14], [LINE, CREAM, 15, 10, 13, 6],
	],
	&"agawan_base": [
		[RECT, WOOD, 10, 7, 2, 18], [RECT, WOOD, 21, 7, 2, 18], [POLY, RED, 12, 7, 19, 10, 12, 14],
		[POLY, BLUE, 21, 12, 14, 15, 21, 19], [OVAL, SOIL, 11, 25, 4, 1.5], [OVAL, SOIL, 22, 25, 4, 1.5],
	],
	&"sungka": [
		[OVAL, CREAM, 16, 16, 11.5, 7], [OVAL, WOOD, 16, 16, 10.5, 6], [OVAL, INK, 8.5, 16, 1.8, 3],
		[OVAL, INK, 23.5, 16, 1.8, 3], [RECT, INK, 11, 13, 2, 2], [RECT, INK, 15, 13, 2, 2],
		[RECT, INK, 19, 13, 2, 2], [RECT, INK, 11, 18, 2, 2], [RECT, INK, 15, 18, 2, 2],
		[RECT, INK, 19, 18, 2, 2], [RECT, CHALK, 15, 13, 1, 1], [RECT, CHALK, 20, 19, 1, 1],
		[RECT, CHALK, 8, 15, 1, 1], [RECT, CHALK, 12, 18, 1, 1],
	],
	&"dama": [
		[RECT, CHALK, 8, 8, 16, 16], [RECT, RED, 12, 8, 4, 4], [RECT, RED, 20, 8, 4, 4],
		[RECT, RED, 8, 12, 4, 4], [RECT, RED, 16, 12, 4, 4], [RECT, RED, 12, 16, 4, 4],
		[RECT, RED, 20, 16, 4, 4], [RECT, RED, 8, 20, 4, 4], [RECT, RED, 16, 20, 4, 4],
		[OVAL, INK, 10, 10, 1.6, 1.6], [OVAL, INK, 18, 10, 1.6, 1.6], [OVAL, GOLD, 14, 22, 1.6, 1.6],
		[OVAL, GOLD, 22, 22, 1.6, 1.6],
	],
	# Nature.
	&"sampaguita": [
		[OVAL, LEAF, 9, 22, 5, 3], [OVAL, LEAF, 23, 22, 5, 3], [OVAL, CHALK, 16, 9, 3.5, 4.5],
		[OVAL, CHALK, 10.5, 13.5, 4.5, 3.5], [OVAL, CHALK, 21.5, 13.5, 4.5, 3.5],
		[OVAL, CHALK, 12.5, 19, 3.5, 4], [OVAL, CHALK, 19.5, 19, 3.5, 4], [LINE, GREY, 13, 10, 15, 13],
		[LINE, GREY, 19, 10, 17, 13], [LINE, GREY, 8, 16, 13, 15], [LINE, GREY, 24, 16, 19, 15],
		[LINE, GREY, 16, 18, 16, 22], [OVAL, GOLD, 16, 15, 2.5, 2.5],
	],
	&"niyog": [
		[OVAL, WOOD, 16, 17, 10, 9], [OVAL, CHALK, 16, 14, 8.5, 5], [OVAL, ZINC, 16, 14, 5, 2.5],
		[LINE, SOIL, 9, 20, 12, 23], [LINE, SOIL, 22, 20, 19, 24], [LINE, CREAM, 11, 22, 12, 21],
		[POLY, LEAF, 17, 9, 22, 4, 27, 8, 21, 9],
	],
	&"saging": [
		[POLY, GOLD, 9, 8, 13, 9, 11, 15, 12, 21, 15, 25, 10, 25, 6, 19, 6, 13],
		[POLY, CREAM, 13, 9, 17, 9, 17, 15, 20, 22, 23, 24, 17, 26, 13, 21, 12, 15],
		[POLY, GOLD, 17, 9, 22, 9, 22, 14, 24, 18, 27, 20, 23, 23, 19, 19, 17, 14],
		[RECT, WOOD, 9, 6, 13, 4], [LINE, RUST, 13, 10, 11, 15, 12, 20, 15, 25],
		[LINE, RUST, 17, 10, 17, 15, 20, 21, 23, 23], [RECT, INK, 14, 25, 2, 2], [RECT, INK, 22, 23, 2, 2],
		[RECT, INK, 26, 20, 2, 1],
	],
	&"tutubi": [
		[OVAL, CHALK, 10, 12, 5.5, 2.2], [OVAL, CHALK, 22, 12, 5.5, 2.2], [OVAL, ZINC, 10.5, 17, 5, 2],
		[OVAL, ZINC, 21.5, 17, 5, 2], [RECT, RED, 15, 11, 2, 15], [RECT, GOLD, 15, 18, 2, 1],
		[RECT, GOLD, 15, 22, 2, 1], [OVAL, RED, 16, 9, 2.5, 2.5], [RECT, INK, 14, 7, 1, 2],
		[RECT, INK, 17, 7, 1, 2],
	],
	&"palaka": [
		[OVAL, GREEN, 9, 22, 4, 3], [OVAL, GREEN, 23, 22, 4, 3], [OVAL, GREEN, 16, 18, 9, 7],
		[OVAL, CREAM, 16, 21, 5.5, 3.5], [OVAL, CHALK, 11.5, 11, 3.5, 3.5], [OVAL, CHALK, 20.5, 11, 3.5, 3.5],
		[RECT, INK, 11, 10, 2, 3], [RECT, INK, 20, 10, 2, 3], [LINE, INK, 11, 16, 13, 17, 19, 17, 21, 16],
	],
	&"alitaptap": [
		[OVAL, CHALK, 10, 11, 5, 3], [OVAL, CHALK, 22, 11, 5, 3], [OVAL, IRON, 16, 13, 3.5, 5],
		[OVAL, IRON, 16, 8, 2.5, 2], [OVAL, GOLD, 16, 20, 4.5, 4.5], [RECT, CHALK, 14, 18, 2, 2],
		[LINE, CHALK, 8, 20, 10, 20], [LINE, CHALK, 22, 20, 24, 20], [LINE, CHALK, 10, 25, 11, 24],
		[LINE, CHALK, 22, 25, 21, 24], [LINE, CHALK, 16, 26, 16, 27],
	],
	&"paruparo": [
		[OVAL, GOLD, 10, 12, 6, 5], [OVAL, GOLD, 22, 12, 6, 5], [OVAL, BLUE, 11, 20, 4.5, 4.5],
		[OVAL, BLUE, 21, 20, 4.5, 4.5], [OVAL, RED, 9, 12, 2, 2], [OVAL, RED, 23, 12, 2, 2],
		[RECT, CHALK, 10, 20, 2, 2], [RECT, CHALK, 20, 20, 2, 2], [RECT, INK, 15, 10, 2, 14],
		[LINE, INK, 15, 10, 13, 6], [LINE, INK, 16, 10, 19, 6],
	],
	&"maya": [
		[POLY, WOOD, 10, 18, 4, 24, 7, 25, 14, 22], [OVAL, WOOD, 15, 18, 7.5, 6], [OVAL, CREAM, 17, 20, 5, 3.5],
		[OVAL, CREAM, 20, 12, 4.5, 4.5], [OVAL, RUST, 20, 10, 4.5, 3], [RECT, INK, 21, 12, 2, 2],
		[POLY, GOLD, 24, 12, 28, 14, 24, 15], [LINE, RUST, 10, 16, 15, 19], [LINE, INK, 14, 23, 14, 26],
		[LINE, INK, 18, 23, 18, 26],
	],
	&"kabibe": [
		[POLY, PINK, 6, 14, 8, 10, 12, 7, 16, 6, 20, 7, 24, 10, 26, 14, 19, 23, 13, 23],
		[LINE, RUST, 16, 22, 16, 7], [LINE, RUST, 15, 22, 11, 8], [LINE, RUST, 17, 22, 21, 8],
		[LINE, RUST, 14, 22, 7, 13], [LINE, RUST, 18, 22, 25, 13], [RECT, RUST, 12, 23, 8, 3],
		[OVAL, CHALK, 22, 23, 2.5, 2.5],
	],
	&"carabao": [
		[POLY, CHALK, 12, 12, 7, 11, 6, 6, 4, 11, 6, 15, 12, 15],
		[POLY, CHALK, 20, 12, 25, 11, 26, 6, 28, 11, 26, 15, 20, 15],
		[OVAL, GREY, 9.5, 17, 3, 1.8], [OVAL, GREY, 22.5, 17, 3, 1.8],
		[POLY, GREY, 11, 11, 21, 11, 22, 17, 19, 25, 13, 25, 10, 17], [OVAL, TAN, 16, 22.5, 4.5, 3],
		[RECT, INK, 13, 15, 2, 2], [RECT, INK, 18, 15, 2, 2], [RECT, INK, 13, 22, 2, 1], [RECT, INK, 18, 22, 2, 1],
	],
	&"tarsier": [
		[OVAL, PINK, 8, 10, 3.5, 4], [OVAL, PINK, 24, 10, 3.5, 4], [OVAL, TAN, 16, 16, 9.5, 9],
		[OVAL, GOLD, 11.5, 15, 4, 4.5], [OVAL, GOLD, 20.5, 15, 4, 4.5], [OVAL, INK, 11.5, 15, 2.2, 2.8],
		[OVAL, INK, 20.5, 15, 2.2, 2.8], [RECT, CHALK, 11, 13, 1, 1], [RECT, CHALK, 20, 13, 1, 1],
		[RECT, WOOD, 15, 20, 2, 1], [LINE, WOOD, 14, 22, 16, 23, 18, 22],
	],
	# Fiesta.
	&"banderitas": [
		[LINE, CHALK, 5, 9, 11, 11, 21, 11, 27, 9], [LINE, CHALK, 6, 18, 12, 20, 20, 20, 26, 18],
		[POLY, GOLD, 6, 10, 11, 11, 8, 16], [POLY, BLUE, 13, 12, 19, 12, 16, 18],
		[POLY, LEAF, 21, 11, 26, 10, 24, 16], [POLY, CHALK, 8, 19, 13, 21, 10, 25],
		[POLY, GOLD, 15, 21, 20, 21, 17, 27], [POLY, BLUE, 21, 20, 25, 19, 24, 25],
	],
	&"lobo": [
		[LINE, CHALK, 11, 17, 15, 22, 16, 27], [LINE, CHALK, 22, 17, 17, 22, 16, 27], [LINE, CHALK, 16, 15, 16, 27],
		[OVAL, RED, 10.5, 13, 4.5, 5.5], [OVAL, GOLD, 21.5, 13, 4.5, 5.5], [OVAL, PINK, 16, 10, 4.8, 6],
		[RECT, CHALK, 8, 10, 1, 3], [RECT, CHALK, 14, 6, 1, 3], [RECT, CHALK, 22, 10, 1, 3],
	],
	&"torotot": [
		[POLY, BLUE, 6, 23, 8, 25, 23, 16, 17, 8], [LINE, CHALK, 11, 19, 15, 23], [LINE, CHALK, 12, 19, 16, 23],
		[LINE, GOLD, 15, 14, 20, 20], [LINE, GOLD, 16, 14, 21, 19], [LINE, RED, 18, 7, 25, 16],
		[LINE, RED, 19, 7, 26, 15], [RECT, GOLD, 5, 23, 3, 3], [RECT, PINK, 23, 6, 2, 2],
		[RECT, CHALK, 26, 10, 2, 2], [RECT, LEAF, 24, 20, 2, 2],
	],
	&"kampana": [
		[RECT, WOOD, 7, 6, 18, 3], [RECT, RUST, 14, 9, 4, 3],
		[POLY, RUST, 13, 11, 19, 11, 22, 14, 23, 20, 26, 22, 6, 22, 9, 20, 10, 14],
		[RECT, CREAM, 12, 13, 2, 7], [RECT, WOOD, 7, 21, 18, 2], [OVAL, INK, 16, 24.5, 2.5, 2],
	],
	&"kuwitis": [
		[LINE, WOOD, 7, 27, 15, 18], [LINE, WOOD, 8, 27, 16, 18], [POLY, RED, 12, 17, 18, 11, 22, 15, 16, 21],
		[POLY, CHALK, 18, 11, 23, 9, 22, 15], [LINE, GOLD, 11, 21, 9, 19], [LINE, GOLD, 13, 23, 13, 26],
		[LINE, GOLD, 10, 9, 10, 15], [LINE, GOLD, 7, 12, 13, 12], [LINE, CHALK, 8, 10, 12, 14],
		[LINE, CHALK, 12, 10, 8, 14], [RECT, GOLD, 22, 20, 2, 2], [RECT, CHALK, 17, 5, 2, 2],
	],
	&"tambol": [
		[LINE, CREAM, 8, 5, 14, 11], [LINE, CREAM, 24, 5, 18, 11], [RECT, BLUE, 8, 13, 17, 10],
		[OVAL, BLUE, 16.5, 22.5, 8.5, 3], [OVAL, CHALK, 16.5, 13, 8.5, 3.5],
		[LINE, GOLD, 8, 16, 11, 22, 14, 17, 17, 24, 20, 17, 22, 22, 24, 16], [RECT, ZINC, 8, 16, 17, 1],
		[OVAL, CREAM, 8, 5.5, 1.8, 1.8], [OVAL, CREAM, 24, 5.5, 1.8, 1.8],
	],
	&"pabitin": [
		[LINE, CHALK, 16, 4, 8, 9], [LINE, CHALK, 16, 4, 24, 9], [RECT, WOOD, 6, 9, 21, 2],
		[RECT, WOOD, 6, 14, 21, 2], [RECT, WOOD, 9, 9, 2, 7], [RECT, WOOD, 15, 9, 2, 7],
		[RECT, WOOD, 21, 9, 2, 7], [LINE, CHALK, 8, 16, 8, 19], [LINE, CHALK, 16, 16, 16, 22],
		[LINE, CHALK, 24, 16, 24, 18], [RECT, RED, 6, 19, 5, 4], [RECT, BLUE, 14, 22, 5, 4],
		[RECT, GREEN, 21, 18, 5, 5],
	],
	&"banda": [
		[RECT, GOLD, 6, 17, 15, 3], [POLY, GOLD, 20, 17, 26, 12, 26, 25, 20, 20], [RECT, GOLD, 11, 20, 8, 3],
		[RECT, BLUE, 13, 20, 4, 1], [RECT, CREAM, 11, 14, 1, 3], [RECT, CREAM, 14, 14, 1, 3],
		[RECT, CREAM, 17, 14, 1, 3], [OVAL, CHALK, 11, 10, 2.5, 2], [LINE, CHALK, 13, 10, 13, 4, 17, 6],
		[OVAL, CHALK, 21, 8, 2, 1.6], [LINE, CHALK, 22, 8, 22, 4],
	],
	&"perya": [
		[LINE, CREAM, 16, 15, 9, 27], [LINE, CREAM, 16, 15, 23, 27], [OVAL, CHALK, 16, 15, 9, 9],
		[OVAL, BLUE, 16, 15, 7.5, 7.5], [LINE, CHALK, 16, 7, 16, 23], [LINE, CHALK, 8, 15, 24, 15],
		[LINE, CHALK, 10, 9, 22, 21], [LINE, CHALK, 22, 9, 10, 21], [RECT, GOLD, 14, 4, 4, 4],
		[RECT, RED, 14, 22, 4, 4], [RECT, RED, 5, 13, 4, 4], [RECT, GOLD, 23, 13, 4, 4],
		[RECT, GOLD, 14, 13, 4, 4],
	],
	&"parol": [
		[POLY, GOLD, 16, 4, 18.5, 10, 26, 11, 20, 16, 22, 23, 16, 19, 10, 23, 12, 16, 6, 11, 13.5, 10],
		[POLY, CHALK, 16, 9, 19, 14, 16, 18, 13, 14], [OVAL, RED, 16, 14, 1.8, 1.8],
		[LINE, CHALK, 10, 23, 7, 27], [LINE, CHALK, 11, 23, 10, 27], [LINE, CHALK, 22, 23, 25, 27],
		[LINE, CHALK, 21, 23, 22, 27],
	],
	&"higante": [
		[RECT, RED, 11, 5, 10, 5], [RECT, GOLD, 7, 9, 18, 2], [OVAL, INK, 9, 17, 2.5, 5],
		[OVAL, INK, 23, 17, 2.5, 5], [OVAL, CREAM, 16, 18, 8, 8], [RECT, INK, 12, 15, 2, 2],
		[RECT, INK, 18, 15, 2, 2], [OVAL, PINK, 11, 19.5, 2, 1.5], [OVAL, PINK, 21, 19.5, 2, 1.5],
		[POLY, RED, 12, 21, 20, 21, 18, 24, 14, 24], [RECT, RUST, 15, 17, 2, 3],
	],
	# Home and School.
	&"bahay_kubo": [
		[POLY, GOLD, 16, 5, 27, 15, 5, 15], [LINE, RUST, 12, 10, 10, 14], [LINE, RUST, 16, 9, 16, 14],
		[LINE, RUST, 20, 10, 22, 14], [RECT, CREAM, 9, 15, 14, 7], [RECT, INK, 11, 17, 3, 3],
		[RECT, RUST, 18, 16, 3, 6], [RECT, CHALK, 8, 22, 16, 1], [RECT, INK, 10, 23, 2, 3],
		[RECT, INK, 20, 23, 2, 3], [LINE, LEAF, 7, 26, 25, 26],
	],
	&"tsinelas": [
		[OVAL, GOLD, 11, 16, 4.5, 10], [OVAL, GOLD, 21, 16, 4.5, 10], [LINE, RED, 8, 16, 11, 9, 14, 16],
		[LINE, RED, 8, 17, 11, 10, 14, 17], [LINE, RED, 18, 16, 21, 9, 24, 16],
		[LINE, RED, 18, 17, 21, 10, 24, 17], [OVAL, RUST, 11, 22, 2.5, 2.5], [OVAL, RUST, 21, 22, 2.5, 2.5],
	],
	&"sari_sari": [
		[POLY, RED, 5, 11, 9, 5, 23, 5, 27, 11], [RECT, CHALK, 7, 11, 18, 15], [RECT, INK, 9, 13, 14, 8],
		[RECT, ZINC, 11, 13, 1, 8], [RECT, ZINC, 14, 13, 1, 8], [RECT, ZINC, 17, 13, 1, 8],
		[RECT, ZINC, 20, 13, 1, 8], [RECT, PINK, 12, 18, 2, 3], [RECT, GOLD, 18, 17, 2, 4],
		[RECT, WOOD, 7, 21, 18, 2], [RECT, BLUE, 12, 24, 8, 1],
	],
	&"lapis": [
		[POLY, RED, 10, 18, 20, 8, 24, 12, 14, 22], [LINE, PINK, 12, 20, 22, 10],
		[POLY, CREAM, 10, 18, 14, 22, 6, 26], [POLY, INK, 7, 23, 9, 25, 6, 26],
		[POLY, ZINC, 20, 8, 22, 6, 26, 10, 24, 12], [POLY, PINK, 22, 6, 24, 4, 28, 8, 26, 10],
	],
	&"kuwaderno": [
		[RECT, CHALK, 9, 6, 15, 20], [RECT, RED, 12, 6, 1, 20], [RECT, ZINC, 14, 11, 8, 1],
		[RECT, ZINC, 14, 15, 8, 1], [RECT, ZINC, 14, 19, 8, 1], [RECT, ZINC, 14, 23, 8, 1],
		[RECT, INK, 7, 8, 4, 1], [RECT, INK, 7, 12, 4, 1], [RECT, INK, 7, 16, 4, 1],
		[RECT, INK, 7, 20, 4, 1], [RECT, INK, 7, 24, 4, 1],
	],
	&"pamaypay": [
		[POLY, RED, 16, 22, 5, 15, 7, 11, 9, 9], [POLY, CREAM, 16, 22, 9, 9, 13, 7],
		[POLY, RED, 16, 22, 13, 7, 19, 7], [POLY, CREAM, 16, 22, 19, 7, 23, 9],
		[POLY, RED, 16, 22, 23, 9, 25, 11, 27, 15], [LINE, WOOD, 16, 22, 5, 15], [LINE, WOOD, 16, 22, 9, 9],
		[LINE, WOOD, 16, 22, 13, 7], [LINE, WOOD, 16, 22, 19, 7], [LINE, WOOD, 16, 22, 23, 9],
		[LINE, WOOD, 16, 22, 27, 15], [OVAL, GOLD, 16, 22.5, 2, 2], [LINE, GREEN, 16, 24, 14, 27],
		[LINE, GREEN, 16, 24, 18, 27],
	],
	&"poso": [
		[RECT, GREEN, 13, 10, 6, 14], [RECT, GREEN, 12, 8, 8, 3], [RECT, GREEN, 19, 13, 6, 3],
		[RECT, GREEN, 22, 16, 3, 2], [LINE, ZINC, 14, 8, 7, 5], [LINE, ZINC, 14, 9, 7, 6],
		[LINE, ZINC, 7, 6, 6, 12], [OVAL, BLUE, 23.5, 21, 1.8, 2.5], [RECT, CHALK, 14, 12, 1, 9],
		[RECT, GREY, 9, 24, 14, 3],
	],
	&"pisara": [
		[RECT, WOOD, 5, 8, 22, 15], [RECT, IRON, 7, 10, 18, 11], [TEXT, CHALK, 11, 12, "ABC"],
		[LINE, CHALK, 10, 19, 17, 19], [RECT, CHALK, 19, 22, 4, 2], [LINE, WOOD, 9, 23, 7, 27],
		[LINE, WOOD, 22, 23, 24, 27],
	],
	&"radyo": [
		[LINE, ZINC, 20, 11, 26, 4], [RECT, ZINC, 10, 8, 12, 1], [RECT, ZINC, 10, 9, 1, 2],
		[RECT, ZINC, 21, 9, 1, 2], [RECT, RED, 6, 11, 21, 13], [OVAL, ZINC, 12, 17.5, 4.5, 4.5],
		[OVAL, IRON, 12, 17.5, 2.5, 2.5], [RECT, CHALK, 18, 13, 7, 4], [RECT, RED, 22, 13, 1, 4],
		[OVAL, GOLD, 20, 21, 1.5, 1.5], [OVAL, GOLD, 24, 21, 1.5, 1.5],
	],
	&"telebisyon": [
		[LINE, ZINC, 15, 10, 9, 4], [LINE, ZINC, 17, 10, 23, 4], [RECT, WOOD, 6, 10, 21, 15],
		[RECT, BLUE, 8, 12, 13, 11], [LINE, CHALK, 10, 17, 13, 14], [LINE, CHALK, 10, 19, 12, 17],
		[OVAL, CHALK, 23.5, 14, 1.5, 1.5], [OVAL, CHALK, 23.5, 19, 1.5, 1.5], [RECT, INK, 8, 25, 2, 2],
		[RECT, INK, 23, 25, 2, 2],
	],
	# Legends.
	&"tikbalang": [
		[POLY, INK, 15, 5, 9, 9, 6, 17, 7, 25, 13, 22, 16, 10],
		[POLY, TAN, 14, 8, 20, 8, 27, 19, 25, 23, 20, 21, 17, 18, 15, 26, 10, 26, 12, 14],
		[POLY, TAN, 15, 9, 15, 4, 19, 8], [RECT, RED, 19, 12, 3, 2], [RECT, INK, 24, 19, 2, 2],
		[LINE, INK, 21, 21, 25, 21], [LINE, RED, 12, 9, 8, 17], [LINE, RED, 13, 12, 10, 21],
	],
	&"kapre": [
		[OVAL, LEAF, 9, 9, 5, 4], [OVAL, LEAF, 23, 9, 5, 4], [OVAL, LEAF, 16, 7, 6, 3],
		[OVAL, WOOD, 16, 15, 7.5, 7], [OVAL, IRON, 16, 22, 8, 4.5], [RECT, GOLD, 11, 13, 3, 2],
		[RECT, GOLD, 18, 13, 3, 2], [RECT, SOIL, 15, 15, 3, 3], [RECT, CHALK, 17, 20, 8, 2],
		[RECT, RED, 25, 20, 2, 2], [LINE, ZINC, 26, 18, 24, 16, 26, 14],
	],
	&"diwata": [
		[OVAL, CHALK, 9, 13, 5, 6], [OVAL, CHALK, 21, 13, 5, 6], [OVAL, GOLD, 15, 11, 5, 6],
		[OVAL, CREAM, 15, 10.5, 3, 3.5], [POLY, PINK, 13, 14, 17, 14, 22, 26, 8, 26], [RECT, INK, 13, 10, 1, 1],
		[RECT, INK, 16, 10, 1, 1], [LINE, CREAM, 17, 16, 23, 19], [LINE, WOOD, 23, 20, 25, 9],
		[RECT, GOLD, 23, 7, 5, 1], [RECT, GOLD, 25, 5, 1, 5], [RECT, CHALK, 25, 7, 1, 1],
	],
	&"gintong_salakot": [
		[POLY, CREAM, 16, 7, 24, 16, 27, 19, 5, 19, 8, 16], [OVAL, RUST, 16, 19.5, 11, 2.5],
		[RECT, RUST, 9, 15, 14, 2], [LINE, GOLD, 16, 8, 11, 18], [LINE, GOLD, 16, 8, 16, 18],
		[LINE, GOLD, 16, 8, 21, 18], [OVAL, RED, 16, 6, 2.2, 2.2], [LINE, RED, 10, 21, 16, 26, 22, 21],
	],
	&"ibong_adarna": [
		[POLY, RED, 12, 17, 5, 27, 8, 27, 15, 20], [POLY, GOLD, 14, 19, 12, 28, 15, 28, 18, 20],
		[POLY, PINK, 11, 15, 4, 20, 5, 22, 14, 18], [OVAL, LEAF, 16, 16, 6.5, 5], [OVAL, GOLD, 21, 11, 4, 4],
		[POLY, RED, 24, 10, 28, 12, 24, 14], [RECT, INK, 21, 10, 2, 2], [LINE, RED, 20, 7, 17, 4],
		[LINE, PINK, 21, 7, 21, 4], [LINE, GOLD, 19, 8, 14, 7], [POLY, GREEN, 11, 13, 19, 15, 14, 20],
	],
	&"bakunawa": [
		[OVAL, CHALK, 19.5, 15.5, 6, 6], [RECT, GREY, 19, 13, 2, 2], [RECT, GREY, 22, 17, 2, 2],
		[POLY, GREEN, 5, 17, 7, 10, 13, 6, 22, 7, 26, 10, 18, 10, 12, 13],
		[POLY, GREEN, 5, 15, 12, 18, 18, 21, 26, 21, 21, 26, 11, 26, 6, 22],
		[POLY, CHALK, 16, 10, 20, 10, 17, 13], [POLY, CHALK, 17, 21, 21, 21, 18, 18],
		[RECT, GOLD, 11, 8, 3, 3], [RECT, INK, 12, 9, 1, 2], [POLY, RED, 7, 11, 6, 5, 12, 7],
		[LINE, GOLD, 8, 20, 12, 23, 19, 24],
	],
	&"gintong_pamato": [
		[OVAL, RUST, 16, 19, 10.5, 8], [OVAL, GOLD, 16, 15, 10.5, 8], [OVAL, RUST, 16, 15, 8, 6],
		[OVAL, GOLD, 16, 15, 6.5, 4.8],
		[POLY, CHALK, 16, 10, 17.5, 14, 22, 15, 17.5, 16.5, 16, 20, 14.5, 16.5, 10, 15, 14.5, 14],
		[RECT, CHALK, 8, 11, 2, 2],
	],
	&"hari_ng_fiesta": [
		[POLY, GOLD, 6, 21, 6, 9, 11, 14, 16, 6, 21, 14, 26, 9, 26, 21], [RECT, CREAM, 6, 21, 20, 4],
		[RECT, RED, 15, 15, 3, 3], [RECT, BLUE, 9, 17, 2, 2], [RECT, BLUE, 21, 17, 2, 2],
		[RECT, GREEN, 9, 22, 2, 2], [RECT, RED, 15, 22, 2, 2], [RECT, GREEN, 21, 22, 2, 2],
		[OVAL, CHALK, 6, 8, 1.6, 1.6], [OVAL, CHALK, 16, 5.5, 1.6, 1.6], [OVAL, CHALK, 26, 8, 1.6, 1.6],
	],
}

## Colours of the star drawn for a design that has no motif of its own.
const _STAR_COLORS: Array[Color] = [CHALK, GOLD, RED, BLUE, LEAF]

static var _cache: Dictionary[StringName, Texture2D] = {}


## The pog's own face_texture when it has one, else its drawn face, made once per design id.
static func texture_for(pog: PogData) -> Texture2D:
	if pog.face_texture != null:
		return pog.face_texture
	if not _cache.has(pog.id):
		_cache[pog.id] = ImageTexture.create_from_image(_draw(pog))
	return _cache[pog.id]


## Whether the design has a hand-drawn motif rather than the stand-in star.
static func has_motif(id: StringName) -> bool:
	return _MOTIFS.has(id)


static func _draw(pog: PogData) -> Image:
	var motif := Image.create(SIZE, SIZE, false, Image.FORMAT_RGBA8)
	_paint(motif, _MOTIFS[pog.id] if _MOTIFS.has(pog.id) else _star(pog.id))
	PixelTextures.outline(motif, INK)
	var image := Image.create(SIZE, SIZE, false, Image.FORMAT_RGBA8)
	var middle := Vector2.ONE * SIZE * 0.5
	for y: int in SIZE:
		for x: int in SIZE:
			var distance := (Vector2(x + 0.5, y + 0.5) - middle).length()
			if distance > SIZE * 0.5:
				continue
			var color := INK
			if distance <= FIELD_RADIUS:
				var painted := motif.get_pixel(x, y)
				color = painted if painted.a > 0.0 else pog.color
			elif distance <= RIM_RADIUS:
				color = RIM_COLORS[pog.rarity]
			image.set_pixel(x, y, color)
	_shine(image, pog.rarity)
	return image


## Rare and legendary rims catch the light top left; legendary ones also bottom right, with a sparkle.
static func _shine(image: Image, rarity: PogData.Rarity) -> void:
	if rarity < PogData.Rarity.RARE:
		return
	var glints: Array[Vector2i] = [
		Vector2i(4, 9), Vector2i(5, 8), Vector2i(5, 7), Vector2i(6, 6), Vector2i(7, 5), Vector2i(8, 5),
		Vector2i(9, 4), Vector2i(3, 12),
	]
	if rarity == PogData.Rarity.LEGENDARY:
		glints.append_array([
			Vector2i(27, 22), Vector2i(26, 23), Vector2i(26, 24), Vector2i(25, 25), Vector2i(24, 26),
			Vector2i(23, 26),
			# The sparkle, a small cross on the top right of the rim.
			Vector2i(25, 4), Vector2i(25, 5), Vector2i(25, 6), Vector2i(25, 7), Vector2i(25, 8),
			Vector2i(23, 6), Vector2i(24, 6), Vector2i(26, 6), Vector2i(27, 6),
		])
	for at: Vector2i in glints:
		image.set_pixelv(at, Color.WHITE)


## A star whose points and colour come from the id, so unknown designs still differ.
static func _star(id: StringName) -> Array:
	var code := String(id).hash()
	var points := 4 + code % 5
	var shape: Array = [POLY, _STAR_COLORS[(code / 5) % _STAR_COLORS.size()]]
	for i: int in points * 2:
		var corner := Vector2.from_angle(PI * i / points - PI * 0.5) * (10.0 if i % 2 == 0 else 4.5)
		shape.append_array([16.0 + corner.x, 16.0 + corner.y])
	return [shape, [OVAL, INK, 16, 16, 2, 2]]


static func _paint(image: Image, shapes: Array) -> void:
	for shape: Array in shapes:
		var color: Color = shape[1]
		match shape[0] as _Op:
			_Op.RECT:
				image.fill_rect(Rect2i(shape[2], shape[3], shape[4], shape[5]), color)
			_Op.OVAL:
				_oval(image, Vector2(shape[2], shape[3]), Vector2(shape[4], shape[5]), color)
			_Op.POLY:
				_polygon(image, _points(shape), color)
			_Op.LINE:
				var points := _points(shape)
				for i: int in points.size() - 1:
					_line(image, points[i], points[i + 1], color)
			_Op.TEXT:
				PixelFont.draw(image, shape[4], Vector2i(shape[2], shape[3]), color)


static func _points(shape: Array) -> PackedVector2Array:
	var points := PackedVector2Array()
	for i: int in range(2, shape.size(), 2):
		points.append(Vector2(shape[i], shape[i + 1]))
	return points


## Fills the pixels whose centre lies inside the ellipse.
static func _oval(image: Image, center: Vector2, radius: Vector2, color: Color) -> void:
	for y: int in SIZE:
		for x: int in SIZE:
			if ((Vector2(x + 0.5, y + 0.5) - center) / radius).length_squared() <= 1.0:
				image.set_pixel(x, y, color)


## Fills the pixels whose centre lies inside the polygon.
static func _polygon(image: Image, points: PackedVector2Array, color: Color) -> void:
	for y: int in SIZE:
		for x: int in SIZE:
			if Geometry2D.is_point_in_polygon(Vector2(x + 0.5, y + 0.5), points):
				image.set_pixel(x, y, color)


## A one-pixel line between two pixels.
static func _line(image: Image, from: Vector2, to: Vector2, color: Color) -> void:
	var steps := int(maxf(absf(to.x - from.x), absf(to.y - from.y)))
	for step: int in steps + 1:
		var at := Vector2i(from.lerp(to, float(step) / maxi(steps, 1)).round())
		if Rect2i(0, 0, SIZE, SIZE).has_point(at):
			image.set_pixelv(at, color)
