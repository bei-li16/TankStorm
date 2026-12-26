extends RefCounted

# Five fixed meshes. Only the two ground translations change with time.
# Preserve the original 64 segments and their shared edge vertices exactly.
const TILE = Vector2(760,507)
var meshes: Array[ArrayMesh] = []
var shader := Shader.new()

func _make(points: PackedVector2Array, color: Color, depth: float):
	var uvs = PackedVector2Array()
	var colors = PackedColorArray()
	var indices = PackedInt32Array()
	for i in range(points.size()):
		uvs.append(points[i] / TILE + Vector2(depth,-depth * 0.55))
		colors.append(color.darkened(0.18))
		if i % 4 == 0:
			indices.append_array(PackedInt32Array([i,i+1,i+2,i,i+2,i+3]))
	var arrays = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = points
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_COLOR] = colors
	arrays[Mesh.ARRAY_INDEX] = indices
	var mesh = ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	meshes.append(mesh)

func _init(host):
	shader.code = """
shader_type canvas_item;
uniform vec2 travel;
void vertex() {
	UV += travel;
}
"""
	var a = Vector2(0,host._fold_y(0))
	var b = Vector2(1600,host._fold_y(1600))
	_make(PackedVector2Array([a,b,Vector2(1600,900),Vector2(0,900)]), Color("b6b4a4"),0)
	_make(PackedVector2Array([Vector2.ZERO,Vector2(1600,0),b,a]), Color("c5c3b4"),0)
	for strip in range(3):
		var pts = PackedVector2Array()
		for segment in range(64):
			var x = segment * 25.0
			pts.append(Vector2(x,host._fold_edge(x,strip)))
			pts.append(Vector2(x+25,host._fold_edge(x+25,strip)))
			pts.append(Vector2(x+25,host._fold_edge(x+25,strip+1)))
			pts.append(Vector2(x,host._fold_edge(x,strip+1)))
		_make(pts,[Color("9aaba2"),Color("5c7776"),Color("b8b99a")][strip],strip*0.13)

func layer(host, index: int):
	var item = Node2D.new()
	item.show_behind_parent = true
	item.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	var mat = ShaderMaterial.new()
	mat.shader = shader
	item.material = mat
	host.add_child(item)
	item.draw.connect(func():
		item.draw_mesh(meshes[index],host.ground_texture))
	return item
