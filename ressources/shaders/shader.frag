#ifdef GL_ES
precision mediump float;
#endif

// Varyings from vertex shader
varying vec3 viewPos;       // view-space position
varying vec3 viewNormal;    // view-space normal from vertex shader
varying vec2 fragTexCoord;
varying vec4 vertColor;

// Uniforms
uniform sampler2D texture;
uniform bool hasTexture;
uniform int materialType;
uniform bool isNight;
uniform bool isFog;
uniform float fogIntensity;
uniform bool freddyEnabled;

// Celestial light in view space
uniform vec3 celestialPos;

// Car headlights in view space
uniform bool car1On;
uniform vec3 car1Pos;
uniform vec3 car1Dir;

uniform bool car2On;
uniform vec3 car2Pos;
uniform vec3 car2Dir;

uniform float headlightAngle;
uniform float headlightConcentration;

// Material constants
const int MATERIAL_DESERT = 0;
const int MATERIAL_CAR = 1;
const int MATERIAL_TRIBUNE = 2;
const int MATERIAL_CACTUS = 3;

// Colors
const vec3 SAND_LIGHT = vec3(0.93, 0.79, 0.69);
const vec3 SAND_DARK = vec3(0.76, 0.60, 0.42);
const vec3 SUN_COLOR = vec3(1.0, 0.95, 0.8);
const vec3 MOON_COLOR = vec3(0.6, 0.7, 0.9);
const vec3 HEADLIGHT_COLOR = vec3(1.0, 0.95, 0.85);

// Fog settings
const vec3 FOG_DAY_COLOR = vec3(214.0/255.0, 167.0/255.0, 15.0/255.0);
uniform vec3 fogNightColor;

float calculateSpotlight(vec3 lightPos, vec3 lightDir, vec3 surfacePos, vec3 surfaceNormal) {
    vec3 toLight = lightPos - surfacePos;
    float distance = length(toLight);
    vec3 toLightDir = normalize(toLight);
    
    // Direction from light to surface (inverse of toLight)
    vec3 lightToSurface = -toLightDir;
    
    // Normalize the light direction (direction the spotlight is pointing)
    vec3 spotDirection = normalize(lightDir);
    
    // Angle between spotlight direction and direction to surface
    float spotAngle = dot(spotDirection, lightToSurface);
    float coneCos = cos(headlightAngle);
    
    float attenuation = 1.0 / (1.0 + 0.000001 * distance * distance);

    // In freddy mode, add falloff light even outside the main cone
    if (spotAngle < coneCos) {
        if (freddyEnabled) {
            // Base visibility + angle-based enhancement
            float baseLight = 0.1; // Minimum visibility everywhere
            float diffuse = abs(dot(surfaceNormal, toLightDir)) * 0.3 + 0.7;
            return baseLight * diffuse * attenuation;
        }
        return 0.0;
    }
    
    float spotEffect = pow(spotAngle, headlightConcentration);
    
    // In freddy mode, light surfaces from both sides with smooth falloff
    float diffuse;
    diffuse = abs(dot(surfaceNormal, toLightDir)) * 0.9 + 0.1;
    return diffuse * attenuation;
}

void main() {
    vec4 texColor = hasTexture ? texture2D(texture, fragTexCoord) : vertColor;
    vec3 baseColor = texColor.rgb;
    
    if (materialType == MATERIAL_DESERT) {
        vec3 desertColor = mix(SAND_DARK, SAND_LIGHT, texColor.r);
        baseColor = desertColor * texColor.rgb;
    }
    
    vec3 normal = normalize(viewNormal);
    
    // Ambient light
    float ambientStrength;
    if (materialType == MATERIAL_CAR) ambientStrength = isNight ? 0.3 : 0.9;
    else if (materialType == MATERIAL_TRIBUNE) ambientStrength = isNight ? 0.1 : 0.9;
    else ambientStrength = isNight ? 0.09 : 0.8;
    
    vec3 ambient = baseColor * ambientStrength;
    
    // Sun/moon in view space
    vec3 toLight = normalize(celestialPos - viewPos);
    float distance = length(celestialPos - viewPos);
    
    float celestialAtten = isNight ? max(0.0, 1.0 - distance / 8000.0) : 1.0;
    float celestialDiffuse = max(dot(normal, toLight), 0.0) * celestialAtten;
    vec3 celestialColor = isNight ? MOON_COLOR : SUN_COLOR;
    vec3 celestialLight = baseColor * celestialColor * celestialDiffuse * 0.8;
    
    vec3 finalColor = ambient + celestialLight;
    
    // Fog in view space
    if (isFog) {
        float dist2 = dot(viewPos, viewPos);
        float fogDensity = fogIntensity;
        float fogFactor = 1.0 - exp(-fogDensity * fogDensity * dist2);
        fogFactor = clamp(fogFactor, 0.0, 1.0);
        vec3 fogColor = isNight ? fogNightColor : FOG_DAY_COLOR;
        finalColor = mix(finalColor, fogColor, fogFactor);
    }
    
    // Headlights in view space
    if (car1On && isNight) {
        float intensity = calculateSpotlight(car1Pos, car1Dir, viewPos, normal);
        finalColor += baseColor * HEADLIGHT_COLOR * intensity * 3.0;
    }
    if (car2On && isNight) {
        float intensity = calculateSpotlight(car2Pos, car2Dir, viewPos, normal);
        finalColor += baseColor * HEADLIGHT_COLOR * intensity * 3.0;
    }
    
    gl_FragColor = vec4(finalColor, texColor.a);
}