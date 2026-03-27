class Track {
    private ArrayList<PVector> points;
    private ArrayList<PVector> trackPoints; 
    private PShape trackShapeDay;
    private PShape trackShapeNight;

    private PImage trackTexDay;
    private PImage trackTexNight;
    private float trackTexWide = 4.0;
    private int texHeight = 200;
    private int texWidth = 200;

    private float trackWidth;
    private int segments = 60;
    private Terrain terrain; // Reference to terrain for height adjustment
    private float heightOffset = -50; // Offset above terrain - negative Y is up

    public Track(ArrayList<PVector> points, float width, Terrain terrain) {
        this.points = points;
        trackWidth = width;
        this.terrain = terrain;
        trackPoints = new ArrayList<PVector>();
        trackTexDay = buildTex(texWidth, texHeight, false);
        trackTexNight = buildTex(texWidth, texHeight, true);
        trackShapeDay = build_trackShape(trackTexDay);
        trackShapeNight = build_trackShape(trackTexNight);
    }

    public float getTrackWidth() { return trackWidth; }

    public PImage buildTex(int w, int h, boolean isNight) {
        PImage tx = createImage(w, h, RGB);
        int sideColor;
        int asphaltColor = 50; // gris de l'asphalt
        int sections = 8;  // nombre de sections dans un segment de route
        int sideWidth = 15; // sideWidth = largeur des bords du circuit 
        tx.loadPixels();
        for (int j = 0; j < h; j++) {
            /** On définit la couleur alternée selon la ligne 'j'
                On divise h = longueur d'un segment de route, en sections  
                alternance : naturellement h/sections donne la hauteur d'une section
                et on a que j/(h/sections) donne alors la section dans laquelle on se
                trouve, puis le modulo permet de prendre la parité pour avoir la couleur du côté.
                l'expression en dessous est totalement équivalente avec un peu de maths, juste plus
                simple à lire.
            */
            int alternance = (j*sections/h) % 2; 
            if (isNight) {
                // globalement on fait une couleur plus sombre
                sideColor = (alternance == 0) ? color(100, 0, 0) : color(95);
            } else {
                sideColor = (alternance == 0) ? color(255, 0, 0) : color(255, 255, 255);
            }
            for (int i = 0; i < w; i++) {
                if (i < sideWidth || i >= w - sideWidth) { 
                    // Bord gauche et droit qui alterne
                    tx.pixels[j * w + i] = sideColor; 
                } else {
                    // Milieu (bitume gris)
                    if (isNight) {
                        asphaltColor = 45;
                    }
                    tx.pixels[j * w + i] = color(asphaltColor); 
                }
            }
        }
        tx.updatePixels();
        return tx;
    }


    /** Construit le circuit selon les points de contrôle donnés à la construction.
        On choisit TRIANGLE_STRIP pour les deux raisons suivantes: 
            - TRIANGLES n'est pas très efficace en terme de mémoire, et en terme de lecture, avec une arête commune 
              on envoie deux fois les mêmes points un peu lourdement (personnellement j'ai du mal à le lire avec triangles à postériori)
              et avec un dessin je trouve que TRIANGLE_STRIP ne nécessite que n+2 points alors que TRIANGLES en a besoin de 3n
            - QUADS c'est deux triangles en réalité, donc même si c'est que quatre points à donner, le découpage
              interne (très probablement arbitraire) fait par la machine peut être étrange en 3D.
    */
    public PShape build_trackShape(PImage tex) {
        int n = points.size();
        // pour gérer la hauteur.
        PVector vec_sky = new PVector(0, 1, 0);
        // On crée un seul objet PShape pour toute la piste
        PShape trackShape = createShape();
        trackShape.beginShape(TRIANGLE_STRIP);
        trackShape.noStroke();

        trackShape.texture(tex);
        textureWrap(REPEAT); // repète le motif
        trackShape.textureMode(NORMAL); // 0 à 1 pour les textures

        for (int i = 0; i < n; i+=3) {
            /** Points de contrôle 
                les modulos permettent de revenir au point de départ tout seul.
            */
            PVector p0 = points.get(i % n);
            PVector p1 = points.get((i + 1) % n);
            PVector p2 = points.get((i + 2) % n);
            PVector p3 = points.get((i + 3) % n);

            for (int s = 0; s < segments; s++) {
                float t = s / (float)segments;
                
                // Calcul de la position sur la courbe 
                float x = bezierPoint(p0.x, p1.x, p2.x, p3.x, t);
                float y = bezierPoint(p0.y, p1.y, p2.y, p3.y, t);
                float z = bezierPoint(p0.z, p1.z, p2.z, p3.z, t);
                
                // Adjust Y based on terrain height
                if (terrain != null) {
                    float terrainHeight = terrain.getHeightAt(x, z);
                    y = terrainHeight + heightOffset; // Place track above terrain
                }
                
                trackPoints.add(new PVector(x, y, z)); // on stocke les points de la piste pour les autres classes
                PVector pos = new PVector(x, y, z);

                // Calcul du vecteur directeur pour orienter la largeur
                float dirx = bezierTangent(p0.x, p1.x, p2.x, p3.x, t);
                float diry = bezierTangent(p0.y, p1.y, p2.y, p3.y, t);
                float dirz = bezierTangent(p0.z, p1.z, p2.z, p3.z, t);
                PVector dir = new PVector(dirx, diry, dirz).normalize();
                
                // Vecteur perpendiculaire pour les côtés de la route qu'on obtient avec un produit vectoriel 
                PVector perp = dir.cross(vec_sky).normalize().mult(trackWidth / 2.0);

                // Calcul des positions des bords par rapport au centre
                PVector vLeft = PVector.add(pos, perp);
                PVector vRight = PVector.sub(pos, perp);

                // progresse avec i et t pour que la texture défile
                float vTex = (i/3.0 + t) * trackTexWide; // trackTexWide pour étirer ou compresser la texture

                PVector normalVect = dir.cross(perp).normalize();

                // vecteur normal pour la lumière mais je n'ai pas l'impression que ça fonctionne 
                trackShape.normal(normalVect.x, normalVect.y, normalVect.z);
                trackShape.vertex(vLeft.x, vLeft.y, vLeft.z, 0, vTex);
                trackShape.normal(normalVect.x, normalVect.y, normalVect.z);
                trackShape.vertex(vRight.x, vRight.y, vRight.z, 1, vTex);
            }
        }

        // On ferme la boucle proprement pour rejoindre le premier point
        trackShape.endShape();
        return trackShape;
    }

    public void draw() {
        pushMatrix();
        translate(0, -5, 0);
        if (isNight) {
            shape(trackShapeNight);
        } else {
            shape(trackShapeDay);
        }
        popMatrix();
    }
    
    public ArrayList<PVector> getTrackPoints() {
        return trackPoints;
    }
}

/** pour les tests de construction de circuit
*/
ArrayList<PVector> buildCircularTrack(float radius, int numPoints) {
    ArrayList<PVector> points = new ArrayList<PVector>();
    for (int i = 0; i < numPoints; i++) {
        float angle = TWO_PI * i / numPoints;
        float x = radius * cos(angle);
        float y = (sin(angle) + 1) * 25;
        float z = radius * sin(angle);
        points.add(new PVector(x, y, z)); // piste 3d circulaire
    }
    return points;
}

ArrayList<PVector> build3DTrack() {
    ArrayList<PVector> points = new ArrayList<PVector>();
    // PVector(x, altitude, z)
    /*
    points.add(new PVector(0, -190, 0));
    points.add(new PVector(400, -150, 50));
    points.add(new PVector(800, 0, 300));
    points.add(new PVector(600, -100, 600));
    points.add(new PVector(200, -300, 800));
    points.add(new PVector(-200, -200, 400));
    */

    points.add(new PVector(0, -190, 0));
    points.add(new PVector(200, -170, 50));
    points.add(new PVector(400, -150, 100));
    points.add(new PVector(600, -50, 200));
    points.add(new PVector(800, 0, 300));

    points.add(new PVector(900, -50, 450));
    points.add(new PVector(800, -100, 600));
    points.add(new PVector(700, -150, 700));
    points.add(new PVector(600, -100, 800));

    points.add(new PVector(400, -200, 900));
    points.add(new PVector(200, -300, 800));
    points.add(new PVector(0, -250, 700));

    points.add(new PVector(-200, -200, 600));
    points.add(new PVector(-400, -150, 500));
    points.add(new PVector(-500, -100, 400));

    points.add(new PVector(-400, -150, 250));
    points.add(new PVector(-300, -200, 150));
    points.add(new PVector(-200, -220, 50));

    for (PVector p : points) {
        p.mult(5);
    }
    return points;
}
