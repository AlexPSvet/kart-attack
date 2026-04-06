class Shader {
    PShader terrainShader;
    PShader carShader;
    PShader trackShader;

    Shader() {
        terrainShader = loadShader("ressources/shaders/terrain/terrain.frag", "ressources/shaders/terrain/terrain.vert");
        carShader = loadShader("ressources/shaders/car/car.frag", "ressources/shaders/car/car.vert");
        trackShader = loadShader("ressources/shaders/track/track.frag", "ressources/shaders/track/track.vert");
    }

    void setupTerrainShader() {
        terrainShader.set("lightPos", 1000, 1000, 1000); // Position de la lumière
        terrainShader.set("lightColor", 1.0f, 1.0f, 1.0f); // Couleur de la lumière (blanc)
    }

    void applyTerrainShader() {
        shader(terrainShader);
    }

    void setupCarShader() {
        carShader.set("lightPos", 1000, 1000, 1000); // Position de la lumière
        carShader.set("lightColor", 1.0f, 1.0f, 1.0f); // Couleur de la lumière (blanc)
    }

    void applyCarShader() {
        shader(carShader);
    }

    void setupTrackShader() {
        trackShader.set("lightPos", 1000, 1000, 1000); // Position de la lumière
        trackShader.set("lightColor", 1.0f, 1.0f, 1.0f); // Couleur de la lumière (blanc)
    }

    void applyTrackShader() {
        shader(trackShader);
    }
}