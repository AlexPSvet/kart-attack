class Joueur {
    private Voiture car;
    private PVector posCamera;

    float distance = 300; // distance à la voiture

    class Voiture {
        PShape model;

        private ArrayList<PVector> points;
        private int currentIndexSubSegment = 0;
        private int currentIndexSegment = 0;
        boolean isBot;

        PVector position;
        PVector displayPosition;
        PVector rotation;
        PVector targetRotation; // Target rotation for smooth interpolation
        float rotationSmoothness = 0.3; // How fast rotation catches up (0.0-1.0)
        float speed;
        float speedMax = 25;
        float speedMaxBot = 23;
        float speedReverse = -5;

        float maxOffset = track.getTrackWidth()/2 - 45;
        float laneOffset = 0;        // position latérale actuelle
        float targetLaneOffset = 0;  // cible
        float laneSpeed = 0.1;

        float driftVisualAngle = 0; // L'angle de décalage visuel pendant le drift
        float driftMaxAngle = PI/5; // L'angle max du dérapage
        float steering = 5;

        public Voiture(Track track, boolean isBot) {
            this.points = track.getTrackPoints();
            model = loadShape("ressources/car/car.obj");
            model.rotateY(-PI/2); // orienter la voiture dans la bonne direction
            model.translate(0, 0.4, 0); // ajuster la hauteur de la voiture
            model.scale(20);
            position = points.get(0);
            displayPosition = position.copy();
            rotation = new PVector(0, 0, 0);
            targetRotation = new PVector(0, 0, 0);
            speed = 0;
            this.isBot = isBot;
        }

        public void draw() {
            update();
            if (isBot) {
                car.controlBot();
            } else {
                car.control();
            }
            pushMatrix();
            translate(displayPosition.x, displayPosition.y, displayPosition.z);
            // Debug for display position
            // translate(0, -50, 0);
            // sphere(5);
            
            // Appliquer la rotation calculée pour suivre la route
            rotateY(rotation.y + PI);  // +PI pour orienter dans la bonne direction
            rotateX(rotation.x + PI);  // +PI pour mettre la voiture à plat
            rotateZ(rotation.z);

            // Phares
            /* Handled by shader now, but keeping this code if we want to add visual flare on top of the spotlights
            if (isNight) {
                // phares blanc / jaune
                //ambientLight(50, 50, 40);
                float r = 255, g = 250, b = 200;
                
                // Direction du faisceau (vers l'avant de la voiture)
                // donc (0, un peu vers le bas, 1)
                float dirX = 0, dirY = -0.2, dirZ = 1;
                float angle = PI/4; // Ouverture du cône
                float concentration = 10; // Concentration du faisceau

                // Phare Gauche
                spotLight(r, g, b, -20, 35, 65, dirX, dirY, dirZ, angle, concentration);
                // Phare Droit
                spotLight(r, g, b, 20, 35, 65, dirX, dirY, dirZ, angle, concentration);

                pushMatrix();
                noStroke();
                emissive(r, g, b); // auto illumination

                popMatrix();
            } else {
                // lumière blanche plus douce pour le jour
                ambientLight(150, 150, 140);
            }
            specular(255);
            shininess(20);
            */
            shader.setup(2, false);
            shape(model);
            resetShader();
            popMatrix();
        }

        public void update() {
            // Calcul de la vitesse réelle ajustée au framerate
            float frameAdjust = 60.0 / Math.max(1, frameRate);
            float movementThisFrame = speed * frameAdjust;

            // Récupération des points du segment actuel
            PVector start = points.get(currentIndexSegment);
            int nextIndex = (currentIndexSegment + 1) % points.size();
            PVector end = points.get(nextIndex);

            // Calcul de la distance réelle du segment
            float segmentLength = PVector.dist(start, end);

            // Progression sur le segment
            currentIndexSubSegment += movementThisFrame;

            // Gestion du passage au segment suivant
            // Si la vitesse est très élevée, on peut sauter plusieurs segments en une frame
            while (currentIndexSubSegment >= segmentLength && segmentLength > 0) {
                currentIndexSubSegment -= segmentLength;
                currentIndexSegment = (currentIndexSegment + 1) % points.size();
                
                // Mise à jour des points pour le nouveau segment
                start = points.get(currentIndexSegment);
                nextIndex = (currentIndexSegment + 1) % points.size();
                end = points.get(nextIndex);
                segmentLength = PVector.dist(start, end);
            }
            
            // Gestion de la marche arrière
            while (currentIndexSubSegment < 0) {
                currentIndexSegment = (currentIndexSegment - 1 + points.size()) % points.size();
                start = points.get(currentIndexSegment);
                nextIndex = (currentIndexSegment + 1) % points.size();
                end = points.get(nextIndex);
                segmentLength = PVector.dist(start, end);
                currentIndexSubSegment += segmentLength;
            }

            // 6. Calcul de la position interpolée (LERP)
            float t = currentIndexSubSegment / max(0.001, segmentLength);
            PVector centerPos = PVector.lerp(start, end, t);

            // 7. Calcul de la direction et du vecteur "Right" pour l'offset latéral
            // On regarde un peu plus loin pour anticiper le virage (Look-ahead)
            int lookAheadIndex = (currentIndexSegment + 1) % points.size();
            PVector nextPoint = points.get(lookAheadIndex);
            PVector dir = PVector.sub(nextPoint, start).normalize();
            
            PVector up = new PVector(0, 1, 0);
            PVector rightVec = dir.cross(up).normalize();

            // Smooth offset latéral (mouvement gauche/droite)
            laneOffset = lerp(laneOffset, targetLaneOffset, laneSpeed);
            
            // Position finale affichée
            displayPosition = PVector.add(centerPos, PVector.mult(rightVec, laneOffset));
            position = centerPos; // Position logique pour la caméra

            // Calcul des rotations (Smooth Look-at)
            // Yaw (Y) : Direction vers laquelle pointe le segment
            float baseYaw = atan2(dir.x, dir.z);
            targetRotation.y = baseYaw + driftVisualAngle; 
            
            // Pitch (X) : Inclinaison selon la pente
            float distanceXZ = sqrt(dir.x * dir.x + dir.z * dir.z);
            targetRotation.x = atan2(dir.y, distanceXZ);

            // Interpolation des angles pour éviter les secousses
            float yawDiff = targetRotation.y - rotation.y;
            while (yawDiff > PI) yawDiff -= TWO_PI;
            while (yawDiff < -PI) yawDiff += TWO_PI;
            rotation.y += yawDiff * rotationSmoothness;

            float pitchDiff = targetRotation.x - rotation.x;
            while (pitchDiff > PI) pitchDiff -= TWO_PI;
            while (pitchDiff < -PI) pitchDiff += TWO_PI;
            rotation.x += pitchDiff * rotationSmoothness;

            float targetRoll = -driftVisualAngle * 0.5;

            rotation.z = lerp(rotation.z, targetRoll, 0.1);
        }

        public void update_old() {
            int subDivisionPoints = 2000 /* 400 */;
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
            //position = PVector.add(start, addPos);

            /* le code suivant permet de déplacer la voiture sans avoir un fantôme de la piste, on modifie un display plutôt que la position direct */
            PVector centerPos = PVector.add(start, addPos);

            // direction de la piste (plus stable que end-start)
            PVector dir = PVector.sub(lookAheadPoint, start).normalize();

            // vecteur perpendiculaire
            PVector up = new PVector(0, 1, 0);
            PVector right = dir.cross(up).normalize();

            // smooth offset
            laneOffset += (targetLaneOffset - laneOffset) * laneSpeed;

            // position affichée UNIQUEMENT sinon ça décale la route
            PVector lateral = PVector.mult(right, laneOffset);
            displayPosition = PVector.add(centerPos, lateral);

            // position logique (centre de la piste)
            position = centerPos;

            // Calculate target rotation
            targetRotation.y = -atan2(direction.z, direction.x) + PI/2; // en vrai c'est atan2(direction.x, direction.z) bro
            
            float distanceXZ = sqrt(direction.x * direction.x + direction.z * direction.z);
            targetRotation.x = atan2(direction.y, distanceXZ);
            
            targetRotation.z = 0;
            
            // Smoothly interpolate rotation towards target
            // Handle angle wrapping for Y rotation (yaw)
            float yawDiff = targetRotation.y - rotation.y;
            // Normalize to [-PI, PI]
            while (yawDiff > PI) yawDiff -= TWO_PI;
            while (yawDiff < -PI) yawDiff += TWO_PI;
            rotation.y += yawDiff * rotationSmoothness;
            
            // Smooth pitch rotation
            float pitchDiff = targetRotation.x - rotation.x;
            while (pitchDiff > PI) pitchDiff -= TWO_PI;
            while (pitchDiff < -PI) pitchDiff += TWO_PI;
            rotation.x += pitchDiff * rotationSmoothness;
            
            rotation.z = 0;
        }

        public void control() {
            if (isCountingDown) return;
            if (forward) speed += 3;
            if (left) targetLaneOffset -= steering;
            if (right) targetLaneOffset += steering;

            if (drift && left) {
                // Si on tourne à gauche, le nez pointe vers la gauche
                driftVisualAngle = lerp(driftVisualAngle, -driftMaxAngle, 0.1);
            } else if (drift && right) {
                // si on tourne à droite, le nez pointe vers la droite
                driftVisualAngle = lerp(driftVisualAngle, driftMaxAngle, 0.1);
            }
            else {
                driftVisualAngle = lerp(driftVisualAngle, 0, 0.1);
            }

            // pour rester sur la piste
            targetLaneOffset = constrain(targetLaneOffset, -maxOffset, maxOffset);
            if (backward) speed -= 0.5;
            else speed *= 0.95; // friction

            speed = constrain(speed, speedReverse, speedMax); // limiter la vitesse
        }

        public PVector getPosition() {
            return position;
        }

        public PVector getDisplayPosition() {
            return displayPosition;
        }

        public void setPosition(float x, float z) {
            position.x = x;
            position.z = z;
        }

        public void controlBot() {
            if (isCountingDown) return;
            speed += 3;
            // nombre aléatoire généré avec noise entre 0 et 100
            int r = (int) (noise(displayPosition.x/20) * 100);
            if (r < 20) { // drift à gauche
                driftVisualAngle = lerp(driftVisualAngle, -driftMaxAngle, 0.1);
            } else if (r > 80) { // drift à droite
                driftVisualAngle = lerp(driftVisualAngle, driftMaxAngle, 0.1);
            } else {
                driftVisualAngle = lerp(driftVisualAngle, 0, 0.1);
            }
            if (r >= 20 && r <= 35) {
                targetLaneOffset -= steering;
            } else if (r <= 80 && r >= 65) {
                targetLaneOffset += steering;
            }
            targetLaneOffset = constrain(targetLaneOffset, -maxOffset, maxOffset);
            speed = constrain(speed, speedReverse, speedMaxBot);
        }
    }

    public Joueur(Track track, boolean isBot) {
        car = new Voiture(track, isBot);
        posCamera = new PVector();
    }

    public void draw() {

        if (!car.isBot) {

            PVector carPos = car.getPosition();

            if (cameraMode == 0) { // 3e personne libre
                float angleX = map(mouseX, 0, width, -PI, PI); // rotation horizontale
                float angleY = map(mouseY, 0, height, PI/4, -PI/4); // hauteur limitée

                // Conversion sphérique à cartésien
                posCamera.x = distance * cos(angleY) * cos(angleX);
                posCamera.y = distance * sin(angleY);
                posCamera.z = distance * cos(angleY) * sin(angleX);

                PVector camWorld = new PVector(
                    posCamera.x + carPos.x,
                    posCamera.y + carPos.y,
                    posCamera.z + carPos.z
                );
                float groundY = terrain.getHeightAt(camWorld.x, camWorld.z);
                float minHeight = 30;

                if (camWorld.y < groundY - minHeight) {
                    camWorld.y = groundY - minHeight;
                }

                camera(
                    posCamera.x + carPos.x, posCamera.y + carPos.y, posCamera.z + carPos.z,
                    carPos.x, carPos.y, carPos.z, // point de vue vers la voiture
                    0, 1, 0
                );
            }
            else if (cameraMode == 1) { // première personne 

                PVector dir = new PVector( // pour la direction de la voiture (coordonnées sphériques)
                    sin(car.rotation.y) * cos(car.rotation.x),
                    sin(car.rotation.x),
                    cos(car.rotation.y) * cos(car.rotation.x)
                );

                // perpendiculaire pour le déclage gauche droite
                PVector perp = new PVector(-dir.z, 0, dir.x); 

                PVector camPos = PVector.add(carPos, dir/*PVector.mult(dir, 1)*/);
                camPos.add(PVector.mult(perp, car.laneOffset));
                camPos.y -= 55; // hauteur capot 

                PVector lookAt = PVector.add(camPos, PVector.mult(dir, 200));

                camera(
                    camPos.x, camPos.y, camPos.z,
                    lookAt.x, lookAt.y, lookAt.z,
                    0, 1, 0
                );
            }
            else if (cameraMode == 2) { // 3eme personne fixe

                PVector dir = new PVector(
                    sin(car.rotation.y),
                    0,
                    cos(car.rotation.y)
                );


                // caméra derrière la voiture
                PVector camPos = PVector.sub(carPos, PVector.mult(dir, 300));
                camPos.y -= 120; // hauteur

                // regarde légèrement vers le bas
                PVector lookAt = PVector.add(carPos, new PVector(0, 25, 0));

                camera(
                    camPos.x, camPos.y, camPos.z,
                    lookAt.x, lookAt.y, lookAt.z,
                    0, 1, 0
                );
            }
        }

        car.draw();
    }

    public void zoom(float e) {
        distance += e * 20;
        distance = constrain(distance, 100, 1000);
    }

    public Voiture getCar() {
        return car;
    }

    public PVector getPos() {
        return car.position.copy();
    }
    
    public PVector getDisplayPos() {
        return car.displayPosition.copy();
    }
    
    public PVector getCam() {
        return posCamera.copy();
    }
    
    public PVector getRotation() {
        return car.rotation.copy();
    }
}