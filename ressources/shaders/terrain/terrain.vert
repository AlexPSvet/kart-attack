#ifdef GL_ES
precision mediump float;
#endif

uniform mat4 transform;
uniform mat4 modelview;
uniform mat3 normalMatrix;
uniform vec3 sunDirection;
uniform vec3 moonPosition;
uniform bool isNight;

attribute vec4 position;
attribute vec3 normal;
attribute vec2 texCoord;

varying vec3 vertNormal;
varying vec3 vertLightDir;
varying vec4 vertTexCoord;
varying float lightDistance;
varying vec3 worldPosTrue;  // TRUE world space position

void main() {
    gl_Position = transform * position;
    
    // TRUE world position (just the vertex position, no camera transform)
    worldPosTrue = position.xyz;
    
    // View space position for main light calculations
    vec4 viewPos = modelview * position;
    
    // Sun/Moon light direction (in view space)
    if (isNight) {
        vec3 lightVector = moonPosition - viewPos.xyz;
        lightDistance = length(lightVector);
        vertLightDir = normalize(lightVector);
    } else {
        vertLightDir = normalize(-sunDirection);
        lightDistance = 0.0;
    }
    
    // Normal
    vertNormal = normalize(normalMatrix * normal);
    
    // Texture coords
    vertTexCoord = vec4(texCoord, 1.0, 1.0);
}