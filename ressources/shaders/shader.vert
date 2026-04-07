#ifdef GL_ES
precision mediump float;
#endif

uniform mat4 transform;
uniform mat4 modelview; // For view space calculations
uniform mat3 normalMatrix; // For transforming normals

attribute vec4 position; // Vertex position
attribute vec3 normal; // Vertex normal
attribute vec2 texCoord; // Texture coordinates
attribute vec4 color;  // Fill color used

// Output variables for fragment shader
varying vec3 worldPos; // World space position
varying vec3 worldNormal; // World space normal
varying vec2 fragTexCoord; // Texture coordinates
varying vec4 vertColor;

void main() {
    // Attribute passed to fragment shader.
    vertColor = color;

    // Screen position
    gl_Position = transform * position;
    
    // World space position (no camera transform)
    worldPos = position.xyz;
    
    // World space normal (no camera transform)
    worldNormal = normalize(normal);
    
    // Texture coordinates
    fragTexCoord = texCoord;
}