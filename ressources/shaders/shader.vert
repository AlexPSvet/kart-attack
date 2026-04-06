#ifdef GL_ES
precision mediump float;
#endif

// ============= TRANSFORMATION MATRICES =============
uniform mat4 transform;      // For final screen position
uniform mat4 modelview;      // For view space calculations (if needed)
uniform mat3 normalMatrix;   // For transforming normals

// ============= ATTRIBUTES =============
attribute vec4 position;     // Vertex position
attribute vec3 normal;       // Vertex normal
attribute vec2 texCoord;     // Texture coordinates

// ============= OUTPUTS TO FRAGMENT SHADER =============
varying vec3 worldPos;       // World space position
varying vec3 worldNormal;    // World space normal
varying vec2 fragTexCoord;   // Texture coordinates

void main() {
    // Screen position
    gl_Position = transform * position;
    
    // World space position (no camera transform)
    worldPos = position.xyz;
    
    // World space normal (no camera transform)
    worldNormal = normalize(normal);
    
    // Texture coordinates
    fragTexCoord = texCoord;
}