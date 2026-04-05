#ifdef GL_ES
precision mediump float;
#endif

uniform sampler2D texture;
uniform bool isNight;

// Headlight uniforms (all in world space)
uniform bool headlightsOn;
uniform vec3 headlightPos1;      // World space
uniform vec3 headlightPos2;      // World space
uniform vec3 headlightDir;       // World space
uniform float headlightAngle;
uniform float headlightConcentration;

varying vec3 vertNormal;
varying vec3 vertLightDir;
varying vec4 vertTexCoord;
varying float lightDistance;
varying vec3 worldPosTrue;  // TRUE world space position

const vec3 SAND_LIGHT = vec3(0.93, 0.79, 0.55);
const vec3 SAND_DARK = vec3(0.76, 0.60, 0.42);
const vec3 SUN_COLOR = vec3(1.0, 0.95, 0.8);
const vec3 MOON_COLOR = vec3(0.6, 0.6, 0.8);
const vec3 HEADLIGHT_COLOR = vec3(1.3, 1.25, 1.0);

// Calculate spotlight in PURE WORLD SPACE (no camera influence)
vec3 calculateSpotlight(vec3 lightPosWorld, vec3 lightDirWorld, vec3 surfacePosWorld, vec3 surfaceNormal) {
    // All calculations in world space
    vec3 toLight = lightPosWorld - surfacePosWorld;
    float distance = length(toLight);
    vec3 toLightDir = normalize(toLight);
    
    // Spotlight cone check (world space)
    // Light direction points AWAY from light, so we need to negate it for comparison
    float spotCos = dot(toLightDir, normalize(-lightDirWorld));
    float coneCos = cos(headlightAngle);
    
    if (spotCos < coneCos) {
        return vec3(0.0);
    }
    
    // Spot effect
    float spotEffect = pow(spotCos, headlightConcentration);
    
    // Distance attenuation
    float attenuation = 1.0 / (1.0 + 0.000005 * distance * distance);
    attenuation = clamp(attenuation, 0.0, 1.0);
    
    // Diffuse lighting
    float diffuse = max(dot(surfaceNormal, toLightDir), 0.0);
    
    // Specular (simplified - no view direction in world space)
    vec3 reflectDir = reflect(-toLightDir, surfaceNormal);
    float specular = pow(max(dot(reflectDir, toLightDir), 0.0), 16.0);
    
    return HEADLIGHT_COLOR * (diffuse + specular * 0.5) * spotEffect * attenuation;
}

void main() {
    vec4 texColor = texture2D(texture, vertTexCoord.st);
    vec3 desertColor = mix(SAND_DARK, SAND_LIGHT, texColor.r);
    vec3 baseColor = desertColor * texColor.rgb * 1.2;
    
    vec3 normal = normalize(vertNormal);
    vec3 lightDir = normalize(vertLightDir);
    
    // Main light (sun/moon) - using view space
    float attenuation = 1.0;
    if (isNight) {
        float maxDist = 5000.0;
        attenuation = 1.0 - pow(clamp(lightDistance / maxDist, 0.0, 1.0), 2.0);
    }
    
    vec3 ambient = baseColor * (isNight ? 0.15 : 0.4);
    float diffuse = max(dot(normal, lightDir), 0.0) * attenuation;
    vec3 lightColor = isNight ? MOON_COLOR : SUN_COLOR;
    vec3 diffuseLight = baseColor * lightColor * diffuse;
    
    vec3 finalColor = ambient + diffuseLight;
    
    if (isNight) {
        finalColor *= 0.3;
        finalColor += MOON_COLOR * 0.1;
    }
    
    // HEADLIGHTS - Pure world space calculations (camera independent)
    if (headlightsOn && isNight) {
        vec3 headlight1 = calculateSpotlight(headlightPos1, headlightDir, worldPosTrue, normal);
        vec3 headlight2 = calculateSpotlight(headlightPos2, headlightDir, worldPosTrue, normal);
        
        finalColor += baseColor * (headlight1 + headlight2) * 3.0;
    }
    
    gl_FragColor = vec4(finalColor, 1.0);
}