#pragma header
const float uPixelSize = 2.;

float getBayer8x8(vec2 pos) {
	vec2 c = floor(mod(pos, 8.0));
	float v = 0.0;
	float scale = 16.0;
	for (int i = 0; i < 3; i++) {
		vec2 bit = mod(floor(c), 2.0);
		v += scale * (2.0 * abs(bit.x - bit.y) + bit.y);
		c = floor(c * 0.5);
		scale *= 0.25;
	}
	return v / 64.0;
}

float getClosest(float value, vec2 uv, float bit) {
	float t = getBayer8x8(uv);
	float normalizedBit = pow(2.0, bit) - 1.0;
	float upValue = ceil(value * normalizedBit) / normalizedBit;
	float downValue = floor(value * normalizedBit) / normalizedBit;
	float scaled = value * normalizedBit;
	return (fract(scaled) > t) ? upValue : downValue;
}

void main() {
	vec2 uv = openfl_TextureCoordv;
	vec2 virtualCoord = floor(uv * openfl_TextureSize / uPixelSize);
	// Center uv
	vec2 pixelatedUv = (virtualCoord + 0.5) * uPixelSize / openfl_TextureSize;
	vec4 color = flixel_texture2D(bitmap, pixelatedUv);

	vec2 screenPos = virtualCoord * uPixelSize;
	vec2 worldPos = screenPos + uCameraPos * uCameraZoom;
	vec2 bayerCoord = floor(worldPos / uPixelSize);

	// Apply dither
	color.r = getClosest(color.r, bayerCoord, 3.0);
	color.g = getClosest(color.g, bayerCoord, 3.0);
	color.b = getClosest(color.b, bayerCoord, 2.0);
	color.a = getClosest(color.a, bayerCoord, 1.0);

	gl_FragColor = color;
}