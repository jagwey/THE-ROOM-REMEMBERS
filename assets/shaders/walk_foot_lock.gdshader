shader_type canvas_item;
// Noroi yürüyüşü: basan bot dünya uzayında sabit kalsın. Diz altından (knee_row) bileğe (sole_row) kademeli,
// bilekten tabana tek parça; kare içindeki gövde ilerlemesinin tersine tam fiziksel piksel kayar; kalça ve üst gövde hiç oynamaz.
// foot_shift sanat uzayındadır (+ = yüz yönü); flip_h UV'yi aynaladığı için işaret değişmez.
uniform float foot_shift = 0.0;
// Ekrandaki bir fiziksel pikselin sanat uzayındaki boyu (1× = 1, 2× = 0.5).
uniform float px_step = 1.0;
uniform float knee_row = 78.0;
uniform float sole_row = 87.0;

varying vec4 tint;

void vertex() {
	tint = COLOR;
}

void fragment() {
	float row = floor(UV.y / TEXTURE_PIXEL_SIZE.y);
	float k = clamp((row - knee_row) / (sole_row - knee_row), 0.0, 1.0);
	float dx = sign(foot_shift) * floor(abs(foot_shift) * k / px_step + 0.5) * px_step;
	vec2 uv = vec2(UV.x - dx * TEXTURE_PIXEL_SIZE.x, UV.y);
	vec4 c = texture(TEXTURE, uv);
	if (uv.x < 0.0 || uv.x > 1.0) {
		c.a = 0.0;
	}
	COLOR = c * tint;
}
