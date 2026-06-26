# FlappyVision

FlappyVision is an immersive, volumetric VisionOS game built with RealityKit and SwiftUI. The application leverages a clean, modern architecture pattern combining the Coordinator pattern for navigation, MVVM for presentation logic, and an Entity-Component-System (ECS) architecture for high-performance game simulation.

## Overall Layered Architecture

The application is heavily modularized into distinct layers (Swift packages) to enforce strict boundaries and separation of concerns.

```mermaid
graph TD;
    App[FlappyVisionApp<br/>Entry Point] --> UI[FVUI<br/>SwiftUI & Coordinator];
    UI --> Sim[FVSimulation<br/>RealityKit ECS];
    UI --> Data[FVData<br/>Repositories];
    Sim --> Core[FVCore & ILSEngine];
    Data --> Domain[FVDomain<br/>Models & Protocols];
    Core --> Domain;
    UI --> Domain;
    Sim --> Domain;

    classDef default fill:#1a1a1a,stroke:#333,stroke-width:1px,color:#fff;
    classDef app fill:#e04f5f,stroke:#fff,stroke-width:2px,color:#fff;
    classDef ui fill:#007aff,stroke:#fff,stroke-width:2px,color:#fff;
    classDef sim fill:#34c759,stroke:#fff,stroke-width:2px,color:#fff;
    classDef data fill:#ff9500,stroke:#fff,stroke-width:2px,color:#fff;
    classDef domain fill:#af52de,stroke:#fff,stroke-width:2px,color:#fff;

    class App app;
    class UI ui;
    class Sim sim;
    class Data data;
    class Domain domain;
```

- **FVDomain**: The innermost core containing domain entities (e.g., `LeaderboardEntry`) and abstract protocols. It has no dependencies.
- **FVData**: Contains implementations for data access, handling SwiftData persistence and repositories (e.g., `LeaderboardRepository`).
- **FVCore**: Shared utilities, foundational extensions, and common logic.
- **FVSimulation**: Contains the RealityKit 3D environment, Entities, Components, and Systems (ECS) that drive the game logic.
- **FVUI**: The presentation layer featuring SwiftUI Views, MVVM architecture, and Coordinators. It orchestrates the UI but delegates game simulation to `FVSimulation` and data tasks to `FVData`.
- **FlappyVisionApp**: The main execution target that pieces all the modules together, injects dependencies, and sets up the primary SwiftUI `App` scene.

## Architecture Details

### 1. The Coordinator Pattern (Navigation)
FlappyVision relies on a `GameCoordinator` (`@Observable`) to orchestrate navigation and manage the app's global state (e.g., transitioning between the Main Menu and the Game).
- `RootCoordinatorView` acts as the traffic controller. It listens to changes in `coordinator.currentRoute` and handles opening or dismissing the `ImmersiveSpace` window accordingly.
- This decoupling prevents SwiftUI Views from having hard-coded presentation logic and makes the application flows highly testable and extensible.

### 2. SwiftUI & MVVM (Presentation Layer)
- **SwiftUI** is responsible for rendering the 2D interfaces, such as the `MenuWindow` (leaderboard, start button) and the HUD overlays in the `ImmersiveSpace` (score, game over prompts).
- **ViewModels (`GameViewModel`, `MenuViewModel`)** manage the transient state required by the views. They act as the single source of truth for the UI and handle user intents like fetching leaderboards or saving a score.

### 3. Entity-Component-System (Simulation Layer)
For the actual 3D gameplay, FlappyVision utilizes RealityKit's Entity-Component-System (ECS) paradigm, residing primarily in the `FVSimulation` module.
- **Components:** Pure data containers (e.g., `GameStateComponent`, `FlappyBirdComponent`, `FlickGestureComponent`).
- **Systems:** Logic processors that iterate over entities with specific components frame-by-frame (e.g., `BirdPhysicsSystem`, `CollisionSystem`, `BirdInputSystem`).
- **Entities:** The 3D objects in the RealityKit scene (e.g., the bird, pipes) that hold the components.

The ECS architecture ensures high-performance simulation and strictly decouples game logic from the rendering pipeline.

---

## Data Flows

The separation of the SwiftUI environment from the RealityKit ECS requires deliberate data synchronization flows.

```mermaid
sequenceDiagram
    participant User as Hand Tracking / Gestures
    participant ECS as FVSimulation (RealityKit ECS)
    participant VM as GameViewModel (Observable)
    participant UI as FVUI (SwiftUI)
    participant Data as FVData (Repository)

    User->>ECS: Directional Flick (Update FlickGestureComponent)
    ECS->>ECS: BirdInputSystem & BirdPhysicsSystem process physics
    ECS-->>VM: SceneEvents.Update (Publishes Score & Game Over state)
    VM-->>UI: Reactive UI Render (HUD updates)
    
    UI->>VM: User clicks "Save Score"
    VM->>Data: LeaderboardRepository.addEntry()
    Data-->>Data: SwiftData context saved
```

### 1. ECS to SwiftUI (Game State Updates)
The 3D game simulation runs independently of the SwiftUI runloop. To keep the HUD updated (e.g., updating the live score or triggering the game over screen):
- `GameSimulationBuilder` subscribes to RealityKit's `SceneEvents.Update`.
- On every frame, it reads the `GameStateComponent` attached to the `worldAnchor`.
- It propagates the `score` and `isGameOver` values directly to the `GameViewModel`.
- Because `GameViewModel` is `@Observable`, this mutation automatically triggers a reactive UI redraw in the SwiftUI `ContentView`.

### 2. SwiftUI to ECS (Game Initialization)
- When the `GameCoordinator` opens the `ImmersiveSpace`, the `ContentView` initializes the RealityKit `RealityView`.
- Inside the `RealityView` modifier, `GameSimulationBuilder.setupWorld(content:viewModel:)` is invoked. It registers all necessary ECS systems and components, loads the 3D assets, and establishes the sync mechanism described above.

### 3. User Input Flow
- **UI Interactions:** Interactions with 2D elements (like buttons) are handled normally via SwiftUI and ViewModels.
- **Gameplay Gestures (Hand Tracking):** 3D spatial inputs (like flicking your wrist to make the bird jump) bypass SwiftUI entirely for latency reasons. The `DirectionalFlickGestureSystem` (via the `ILSHandTracking` dependency) updates a `FlickGestureComponent` directly in the ECS on every frame. The `BirdInputSystem` reads this component to apply physics impulses, ensuring zero-lag responsiveness.

### 4. Data Persistence Flow (SwiftData)
When a game ends and the user submits their score:
- The SwiftUI View calls `viewModel.saveScore(repository: coordinator:)`.
- The `GameViewModel` utilizes the `LeaderboardRepository` (backed by SwiftData) to persist the `LeaderboardEntry`.
- Finally, the ViewModel calls `coordinator.returnToMenu()`, prompting the Coordinator to dismiss the `ImmersiveSpace` and show the updated leaderboard.
