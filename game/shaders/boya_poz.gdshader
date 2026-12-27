shader_type spatial;
render_mode specular_disabled;
// Boyanmış canavar: MultiMesh içinde iskelet pozu. Gözün ve korun ışığı da aynı çizimdedir.
#define POZLU
#define ISIKLI
#include "res://game/shaders/poz.gdshaderinc"
#include "res://game/shaders/boya.gdshaderinc"
