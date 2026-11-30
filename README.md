# 3D Racing Game — Processing / Java

A 3D racing game developed as a university computer graphics project by **Arnaud Nguyen and Raphaël Rabuteau**.

The project combines a Bézier-curve race track, computer-controlled cars, collisions, configurable viewpoints, a mini-map, day/night rendering and a GLSL fog effect.

## Features

- Closed 3D track generated from Bézier control points
- Player car and three computer-controlled cars
- Acceleration, braking, friction and collision responses
- Two camera modes and an on-screen mini-map
- Race timer, lap progression and position tracking
- Day/night mode, skybox and GLSL fog shader

## Tech stack

**Processing (Java mode)**, **Java**, **GLSL**, 3D geometry, `PGraphics`.

## Running the project

1. Install [Processing](https://processing.org/download) and select **Java mode**.
2. Open `Projet/Projet.pde` in Processing.
3. Run the sketch. It uses `fullScreen(P3D)`, so it opens in fullscreen mode.

The assets required by the sketch are stored in `Projet/data/`.

## Controls

| Key | Action |
| --- | --- |
| Up arrow or W | Accelerate |
| Down arrow or S | Brake |
| Left / right arrows | Steer |
| C | Switch camera |
| N | Toggle day/night |
| B | Toggle fog |

Camera and day/night controls are also available through on-screen buttons.

## Technical details

The track is sampled from Bézier segments and vehicle positions are represented by distance along the sampled track and lateral offset. The fog shader computes depth-based blending, with separate day and night colors.

See [`docs/technical-report.pdf`](docs/technical-report.pdf) for a French technical report.

## Screenshots

*Add screenshots showing the actual game here (race track, cockpit view, mini-map, night mode). The skybox texture files are not gameplay screenshots.*

## Credits and asset licensing

- **Project authors:** Arnaud Nguyen and Raphaël Rabuteau.
- `Car.obj` / `Car.mtl`: third-party Blender model; original creator and license **not yet verified**.
- `cube.jpeg`: skybox texture; original creator and license **not yet verified**.

**Before publishing this repository as public:** confirm your co-author's agreement and the redistribution rights for the car model and skybox. No open-source license is assigned to this repository until rights are clarified.

## Status

Project files packaged for review. The sketch has **not been executed or tested** in this environment.
