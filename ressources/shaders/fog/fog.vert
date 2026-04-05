uniform mat4 transform;
uniform mat4 modelview;
uniform mat4 texMatrix;

attribute vec4 vertex;
attribute vec4 color;
attribute vec2 texCoord;

varying vec4 vertColor;
varying vec4 vertTexCoord;
varying float fogDistance;

void main() {
    // Calcul de la position finale du sommet à l'écran
    gl_Position = transform * vertex;

    // Transmission des couleurs et des coordonnées de texture (PImage, .obj)
    vertColor = color;
    vertTexCoord = texMatrix * vec4(texCoord, 1.0, 1.0);

    // Calcul de la position dans l'espace de la caméra (Eye Coordinates)
    vec4 ecPosition = modelview * vertex;
    
    // La distance de brouillard est la distance absolue entre la caméra et le sommet
    fogDistance = length(ecPosition.xyz); 
}