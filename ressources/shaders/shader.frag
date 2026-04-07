#ifdef GL_ES
precision mediump float;
#endif

// Varyings from vertex shader
varying vec3 worldPos;
varying vec3 worldNormal;
varying vec2 fragTexCoord;
varying vec4 vertColor;

// Uniforms
uniform sampler2D texture;
uniform bool hasTexture;
uniform int materialType;
uniform bool isNight;

// Celestial light (sun/moon)
uniform vec3 celestialPos;

// Car headlights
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

// Colors
const vec3 SAND_LIGHT = vec3(0.93, 0.79, 0.69);
const vec3 SAND_DARK = vec3(0.76, 0.60, 0.42);
const vec3 SUN_COLOR = vec3(1.0, 0.95, 0.8);
const vec3 MOON_COLOR = vec3(0.6, 0.7, 0.9);
const vec3 HEADLIGHT_COLOR = vec3(1.0, 0.95, 0.85);

float calculateSpotlight(vec3 lightPos, vec3 lightDir, vec3 surfacePos, vec3 surfaceNormal) {
    vec3 toLight = lightPos - surfacePos;
    float distance = length(toLight);
    vec3 toLightDir = normalize(toLight);
    
    // Direction from light to surface (inverse of toLight)
    vec3 lightToSurface = -toLightDir;
    
    // Normalize the light direction (direction the spotlight is pointing)
    vec3 spotDirection = normalize(lightDir);
    
    // Calculate angle between spotlight direction and direction to surface
    float spotAngle = dot(spotDirection, lightToSurface);
    float coneCos = cos(headlightAngle);
    
    // Check if surface is within the cone angle AND in front of the light
    if (spotAngle < coneCos) {
        return 0.0;
    }
    
    // Smooth spotlight edge with concentration factor
    float spotEffect = pow(spotAngle, headlightConcentration);
    
    // Distance attenuation
    float attenuation = 1.0 / (1.0 + 0.000001 * distance * distance);
    
    // Diffuse lighting (surface orientation)
    float diffuse = max(dot(surfaceNormal, toLightDir), 0.0);
    
    return diffuse * spotEffect * attenuation;
}

void main() {
    // Get base color from texture or vertex color
    vec4 texColor = hasTexture ? texture2D(texture, fragTexCoord) : vertColor;
    
    // Base color obtained from texture
    vec3 baseColor = texColor.rgb;
    
    if (materialType == MATERIAL_DESERT) {
        // Mix texture color and specific color for each mode
        vec3 desertColor = mix(SAND_DARK, SAND_LIGHT, texColor.r);
        baseColor = desertColor * texColor.rgb;
    }
    
    vec3 normal = normalize(worldNormal);
    
    // Ambient light
    float ambientStrength;
    if (materialType == MATERIAL_CAR) {
        ambientStrength = isNight ? 0.3 : 0.9;  // Cars more visible
    } else if (materialType == MATERIAL_TRIBUNE) {
        ambientStrength = isNight ? 0.1 : 0.9;  // Tribunes less visible at night
    } else {
        ambientStrength = isNight ? 0.09 : 0.8; // default values
    }
    
    vec3 ambient = baseColor * ambientStrength;
    
    // Light for sun/moon
    vec3 toLight = normalize(celestialPos - worldPos);
    float distance = length(celestialPos - worldPos);
    
    float celestialAtten = 1.0;
    if (isNight) {
        celestialAtten = max(0.0, 1.0 - distance / 8000.0);
    }
    
    float celestialDiffuse = max(dot(normal, toLight), 0.0) * celestialAtten;
    vec3 celestialColor = isNight ? MOON_COLOR : SUN_COLOR;
    vec3 celestialLight = baseColor * celestialColor * celestialDiffuse * 0.8;
    
    // Combine ambient and celestial
    vec3 finalColor = ambient + celestialLight;
    
    // Headlights for car 1
    if (car1On && isNight) {
        float intensity = calculateSpotlight(car1Pos, car1Dir, worldPos, normal);
        finalColor += baseColor * HEADLIGHT_COLOR * intensity * 3.0;
    }
    
    // Headlights for car 2
    if (car2On && isNight) {
        float intensity = calculateSpotlight(car2Pos, car2Dir, worldPos, normal);
        finalColor += baseColor * HEADLIGHT_COLOR * intensity * 3.0;
    }
    
    gl_FragColor = vec4(finalColor, texColor.a);
}