class Joueur {
    private Voiture car;
    private PVector posCamera;

    float distance = 300; // distance à la voiture

    class Voiture {
        PShape model;

        private ArrayList<PVector> points;
        private int currentIndexSubSegment = 0;
        private int currentIndexSegment = 0;

        PVector position;
        PVector rotation;
        float speed;

        public Voiture(Track track) {
            this.points = track.getTrackPoints();
            model = loadShape("ressources/Car.obj");
            model.scale(30);
            position = points.get(0);
            rotation = new PVector(0, 0, 0);
            speed = 0;
        }

        public void draw() {
            update();
            car.control(forward, backward, left, right);

            pushMatrix();
            translate(position.x, position.y, position.z);
            
            // Appliquer la rotation calculée pour suivre la route
            rotateY(rotation.y + PI);  // +PI pour orienter dans la bonne direction
            rotateX(rotation.x + PI);  // +PI pour mettre la voiture à plat
            rotateZ(rotation.z);
            
            shape(model);
            popMatrix();
        }

        public void update() {
            int subDivisionPoints = 400;
            float speedUpdate = speed * (60 / frameRate); // ajuster la vitesse en fonction du frame rate
            currentIndexSubSegment += abs(speedUpdate) * 2;
            
            int nextIndexSegment = (speed > 0) ? 
                (currentIndexSegment + 1) % points.size() : 
                (currentIndexSegment - 1 + points.size()) % points.size();

            if (currentIndexSubSegment >= subDivisionPoints) {
                currentIndexSegment = nextIndexSegment;
                currentIndexSubSegment = 0;
            }

            PVector start = points.get(currentIndexSegment);
            PVector end = points.get(nextIndexSegment);
            
            PVector lookAheadPoint = points.get((currentIndexSegment + 1) % points.size());
            PVector direction = PVector.sub(lookAheadPoint, start);
            direction.normalize();
            
            PVector segmentDirection = PVector.sub(end, start);
            PVector addPos = PVector.mult(segmentDirection, abs(currentIndexSubSegment) / (float)subDivisionPoints);
            position = PVector.add(start, addPos);
            
            rotation.y = -atan2(direction.z, direction.x) + PI/2;
            
            float distanceXZ = sqrt(direction.x * direction.x + direction.z * direction.z);
            rotation.x = atan2(direction.y, distanceXZ);
            
            rotation.z = 0;
        }

        public void control(boolean f, boolean b, boolean l, boolean r) {
            if (f) speed += 2;
            else if (b) speed -= 0.5;
            else speed *= 0.95; // friction

            speed = constrain(speed, -20, 50); // limiter la vitesse
        }

        public PVector getPosition() {
            return position;
        }

        public void setPosition(float x, float z) {
            position.x = x;
            position.z = z;
        }
    }

    public Joueur(Track track) {
        car = new Voiture(track);
        posCamera = new PVector();
    }

    public void draw() {
        float angleX = map(mouseX, 0, width, -PI, PI); // rotation horizontale
        float angleY = map(mouseY, 0, height, PI/4, -PI/4); // hauteur limitée

        // Conversion sphérique à cartésien
        posCamera.x = distance * cos(angleY) * cos(angleX);
        posCamera.y = distance * sin(angleY);
        posCamera.z = distance * cos(angleY) * sin(angleX);

        PVector carPos = car.getPosition();
        camera(
            posCamera.x + carPos.x, posCamera.y + carPos.y, posCamera.z + carPos.z,
            carPos.x, carPos.y, carPos.z, // point de vue vers la voiture
            0, 1, 0
        );

        car.draw();
    }

    public void zoom(float e) {
        distance += e * 20;
        distance = constrain(distance, 100, 1000);
    }

    public PVector getCam() {
        PVector posCar = car.getPosition();
        return new PVector (posCamera.x + posCar.x, posCamera.y + posCar.y, posCamera.z + posCar.z);
    }
}