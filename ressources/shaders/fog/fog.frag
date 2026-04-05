#ifdef GL_ES
precision mediump float;
precision mediump int;
#endif

uniform sampler2D texture;

uniform float fogNear;
uniform float fogFar;
uniform vec3 fogColor;
uniform int useTextureOnly; // L'interrupteur pour nos modèles .obj

varying vec4 vertColor;
varying vec4 vertTexCoord;
varying float fogDistance;

void main() {
    vec4 texColor = texture2D(texture, vertTexCoord.st);
    vec4 baseColor;
    
    if (useTextureOnly == 1) {
        // Mode .OBJ : On utilise la texture pure et on ignore le noir de Processing.
        baseColor = vec4(texColor.rgb, texColor.a * vertColor.a);
    } else {
        // Mode Normal (Circuit, Terrain, Ciel) : On garde le comportement standard
        baseColor = texColor * vertColor;
    }

    // Calcul du brouillard
    float fogFactor = (fogFar - fogDistance) / (fogFar - fogNear);
    fogFactor = clamp(fogFactor, 0.0, 1.0);

    // Mélange entre la couleur de base de l'objet et le brouillard
    vec3 finalColor = mix(fogColor, baseColor.rgb, fogFactor);

    gl_FragColor = vec4(finalColor, baseColor.a);
}