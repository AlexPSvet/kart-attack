class Shader {
    PShader shader;

    Shader() {
        shader = loadShader("ressources/shaders/shader.frag", "ressources/shaders/shader.vert");
    }

    void setupTerrainShader() {
        shader.set("lightPos", 1000, 1000, 1000); // Position de la lumière
        shader.set("lightColor", 1.0f, 1.0f, 1.0f); // Couleur de la lumière (blanc)
    }

    void applyTerrainShader() {
        shader(shader);
    }

    void setupCarShader() {
        shader.set("lightPos", 1000, 1000, 1000); // Position de la lumière
        shader.set("lightColor", 1.0f, 1.0f, 1.0f); // Couleur de la lumière (blanc)
    }

    void applyCarShader() {
        shader(shader);
    }

    void setupTrackShader() {
        shader.set("lightPos", 1000, 1000, 1000); // Position de la lumière
        shader.set("lightColor", 1.0f, 1.0f, 1.0f); // Couleur de la lumière (blanc)
    }

    void applyTrackShader() {
        shader(shader);
    }
}