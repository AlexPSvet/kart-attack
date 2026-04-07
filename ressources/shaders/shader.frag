#ifdef GL_ES
precision mediump float;
#endif

// ============= MATERIAL TYPES =============
const int MATERIAL_DESERT = 0;
const int MATERIAL_TRACK = 1;
const int MATERIAL_CAR = 2;
const int MATERIAL_TRIBUNE = 3;

// ============= UNIFORMS =============
uniform sampler2D texture;
uniform bool isNight;
uniform int materialType;

// Celestial body
uniform vec3 celestialPos;

// Car 1 headlights
uniform bool car1On;
uniform vec3 car1Pos;
uniform vec3 car1LeftDir;
uniform vec3 car1RightDir;

// Car 2 headlights
uniform bool car2On;
uniform vec3 car2Pos;
uniform vec3 car2LeftDir;
uniform vec3 car2RightDir;

// Light properties
uniform float headlightAngle;
uniform float headlightConcentration;

// ============= INPUTS =============
varying vec3 worldPos;
varying vec3 worldNormal;
varying vec2 fragTexCoord;

// ============= LIGHT COLORS =============
const vec3 SUN_COLOR = vec3(1.0, 0.95, 0.8);
const vec3 MOON_COLOR = vec3(0.6, 0.6, 0.8);
const vec3 HEADLIGHT_COLOR = vec3(1.3, 1.25, 1.0);

// Desert-specific colors (for procedural blending)
const vec3 SAND_LIGHT = vec3(0.93, 0.79, 0.55);
const vec3 SAND_DARK = vec3(0.76, 0.60, 0.42);

// ============= SPOTLIGHT FUNCTION =============
float calculateSpotlight(vec3 lightPos, vec3 lightDir, vec3 surfacePos, vec3 surfaceNormal) {
    vec3 toLight = lightPos - surfacePos;
    float distance = length(toLight);
    vec3 toLightDir = normalize(toLight);
    
    float spotAngle = dot(toLightDir, normalize(-lightDir));
    float coneCos = cos(headlightAngle);
    
    if (spotAngle < coneCos) {
        return 0.0;
    }
    
    float spotEffect = pow(spotAngle, headlightConcentration);
    float attenuation = 1.0 / (1.0 + 0.0000005 * distance * distance);
    float diffuse = max(dot(surfaceNormal, toLightDir), 0.0);
    
    return diffuse * spotEffect * attenuation;
}

void main() {
    // ===== SAMPLE TEXTURE =====
    vec4 texColor = texture2D(texture, fragTexCoord);
    
    // ===== BASE COLOR (from texture) =====
    vec3 baseColor = texColor.rgb;
    
    // ===== MATERIAL-SPECIFIC ADJUSTMENTS =====
    if (materialType == MATERIAL_DESERT) {
        // Desert: blend texture with procedural sand color
        vec3 desertColor = mix(SAND_DARK, SAND_LIGHT, texColor.r);
        baseColor = desertColor * texColor.rgb;
    } else {
        // We use the texture color for other materials
        baseColor = texColor.rgb;
    }
    
    vec3 normal = normalize(worldNormal);
    
    // ===== AMBIENT LIGHT (material-dependent) =====
    float ambientStrength;
    if (materialType == MATERIAL_CAR) {
        ambientStrength = isNight ? 0.7 : 0.9;  // Cars more visible
    } else if (materialType == MATERIAL_TRIBUNE) {
        ambientStrength = isNight ? 0.5 : 0.9;  // Tribunes less visible at night
    } else {
        ambientStrength = isNight ? 0.15 : 0.8;
    }
    
    vec3 ambient = baseColor * ambientStrength;
    
    // ===== CELESTIAL LIGHT =====
    vec3 toLight = normalize(celestialPos - worldPos);
    float distance = length(celestialPos - worldPos);
    
    float celestialAtten = 1.0;
    if (isNight) {
        celestialAtten = max(0.0, 1.0 - distance / 8000.0);
    }
    
    float celestialDiffuse = max(dot(normal, toLight), 0.0) * celestialAtten;
    vec3 celestialColor = isNight ? MOON_COLOR : SUN_COLOR;
    vec3 celestialLight = baseColor * celestialColor * celestialDiffuse * 0.8;
    
    // ===== COMBINE: AMBIENT + CELESTIAL =====
    vec3 finalColor = ambient + celestialLight;
    
    // ===== CAR 1 HEADLIGHTS =====
    if (car1On && isNight) {
        float leftIntensity = calculateSpotlight(car1Pos, car1LeftDir, worldPos, normal);
        finalColor += baseColor * HEADLIGHT_COLOR * leftIntensity * 2.0;
        
        float rightIntensity = calculateSpotlight(car1Pos, car1RightDir, worldPos, normal);
        finalColor += baseColor * HEADLIGHT_COLOR * rightIntensity * 2.0;
    }
    
    // ===== CAR 2 HEADLIGHTS =====
    if (car2On && isNight) {
        float leftIntensity = calculateSpotlight(car2Pos, car2LeftDir, worldPos, normal);
        finalColor += baseColor * HEADLIGHT_COLOR * leftIntensity * 2.0;
        
        float rightIntensity = calculateSpotlight(car2Pos, car2RightDir, worldPos, normal);
        finalColor += baseColor * HEADLIGHT_COLOR * rightIntensity * 2.0;
    }
    
    gl_FragColor = vec4(finalColor, texColor.a);
}