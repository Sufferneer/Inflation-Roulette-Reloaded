package irr.shaders;

import openfl.display.BitmapData;
import flixel.system.FlxAssets.FlxShader;
import flixel.util.FlxColor;
import flixel.math.FlxMath;
import irr.backend.Paths;
import flixel.graphics.frames.FlxFrame;

class DiscolorationShader extends FlxShader {
	@:glFragmentSource("
	#pragma header
	uniform vec3 uTintColor;
	uniform float uIntensity;
	uniform bool uUseMask;
	uniform vec2 uMouthPoint;
	uniform vec2 uBellyPoint;
	// x = left, y = top, z = right, w = bottom
	uniform vec4 uFrameBounds;
	uniform vec2 uFrameOffset;
	uniform vec2 uSourceSize;
	uniform vec2 uFrameSize;
	uniform sampler2D uMaskTexture;
	uniform sampler2D uPerlinTexture;
	const vec3 lum = vec3(0.2126, 0.7152, 0.0722);

	vec2 normalizeUv(vec2 sheetUV) {
	    vec2 frameSizeUV = uFrameBounds.zw - uFrameBounds.xy;
	    vec2 croppedUV = (sheetUV - uFrameBounds.xy) / frameSizeUV;
	    vec2 pixelPos = croppedUV * uFrameSize + uFrameOffset;
	    return pixelPos / uSourceSize;
	}
	
	void main() {
		vec2 uv = openfl_TextureCoordv;
		vec4 color = flixel_texture2D(bitmap, uv);
	
		// Skip math if base pixel is already transparent
		if (color.a == 0.0) {
			gl_FragColor = vec4(0.0);
			return;
		}
		// Or intensity is zero.
		if (uIntensity <= 0.0) {
		    gl_FragColor = color;
		    return;
		}

		if (!uUseMask) {
		    vec3 monocolor = vec3(dot(lum, color.rgb)) * uTintColor;
			color.rgb = mix(color.rgb, monocolor, uIntensity);
			gl_FragColor = color;
			return;
		}

		vec4 maskColor = flixel_texture2D(uMaskTexture, uv);
		if (maskColor.a == 0.0) { // Don't do math if mask pixel alpha is 0
	        gl_FragColor = color;
	        return;
	    }
		if (uIntensity >= 0.99) { // Don't do perlin
			color.rgb = mix(color.rgb, uTintColor.rgb * maskColor.rgb, uIntensity * maskColor.a);
			gl_FragColor = color;
			return;
		}

		// Spreading tint effect using perlin noise.
		vec2 normalizedUv = normalizeUv(uv);
		vec4 perlin = texture2D(uPerlinTexture, normalizedUv);
		float localIntensity = uIntensity / pow(maskColor.a, 3.0);
	    perlin.rgb *= localIntensity / (distance(uMouthPoint, normalizedUv) * 3.0);
	    perlin.rgb *= localIntensity / (distance(uBellyPoint, normalizedUv) * 3.0);
		if (uIntensity >= 0.5) {
			perlin.rgb += (uIntensity - 0.5) * 1.5;
		}
		perlin.rgb = clamp(perlin.rgb, 0.0, 1.0);
		if (perlin.r >= 1.0)
	        color.rgb = mix(color.rgb, uTintColor.rgb * maskColor.rgb, maskColor.a);
	    else if (perlin.r >= 0.375)
	        color.rgb = mix(color.rgb, uTintColor.rgb * maskColor.rgb, perlin.r * maskColor.a);
		// Quantize intensity by 5ths.
		gl_FragColor = color;
	}
	")
	public var maskBitmaps:Array<BitmapData> = [];
	public var color(default, set):FlxColor = 0xFF000000;
	public var intensity(default, set):Float = 0;
	public var useMask(default, set):Bool = false;

	public function setStartingPoints(mouthX:Float = 0.5, mouthY:Float = 0.3, bellyX:Float = 0.525, bellyY:Float = 0.5) {
		this.data.uMouthPoint.value = [mouthX, mouthY];
		this.data.uBellyPoint.value = [bellyX, bellyY];
	}

	function set_color(value:FlxColor) {
		this.data.uTintColor.value = [value.redFloat, value.greenFloat, value.blueFloat];
		return color = value;
	}
	
	function set_intensity(value:Float) {
		this.data.uIntensity.value = [this.intensity];
		return this.intensity = FlxMath.bound(value, 0, 1);
	}

	var perlinBitmap:BitmapData;

	public function new(color:FlxColor) {
		super();
		perlinBitmap = Paths.getImage('game/characters/perlin640px').bitmap;
		this.data.uPerlinTexture.input = perlinBitmap;
		this.color = color;
		this.intensity = 0;
		this.useMask = false;
		this.data.uFrameBounds.value = [
			0,
			0,
			640,
			640
		];
		setStartingPoints();
	}

	public function set_useMask(value:Bool) {
		this.data.uUseMask.value = [value];
		return this.useMask = value;
	}

	public function initMask(index:Int = 0, bitmap:BitmapData):Void {
		if (index > this.maskBitmaps.length - 1) this.maskBitmaps.resize(index + 1);
		this.maskBitmaps[index] = bitmap;
	}

	public function setMask(index:Int = 0):Void {
		this.data.uMaskTexture.input = maskBitmaps[index];
	}

	public function setFrameBounds(frame:FlxFrame):Void {
		this.data.uFrameBounds.value = [
			frame.uv.left,
			frame.uv.top,
			frame.uv.right,
			frame.uv.bottom
		];
		this.data.uFrameOffset.value = [
			frame.offset.x,
			frame.offset.y
		];
		this.data.uSourceSize.value = [
			frame.sourceSize.x,
			frame.sourceSize.y
		];
		this.data.uFrameSize.value = [
			frame.frame.width,
			frame.frame.height
		];
	}
}
