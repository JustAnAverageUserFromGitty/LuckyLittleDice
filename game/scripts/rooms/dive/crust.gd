extends RefCounted
## The one block of random values every worn surface in the dive reads (crust.gdshaderinc). Working
## the same noise out per pixel cost 31 ms a frame on the great statue at 4K.
static var block: ImageTexture3D
static func noise() -> ImageTexture3D:
	if block: return block
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	var slices: Array[Image] = []
	for z in 64:
		var bytes := PackedByteArray()
		bytes.resize(4096)
		for i in 4096: bytes[i] = rng.randi() & 255
		slices.append(Image.create_from_data(64, 64, false, Image.FORMAT_R8, bytes))
	block = ImageTexture3D.new()
	block.create(Image.FORMAT_R8, 64, 64, 64, false, slices)
	return block
