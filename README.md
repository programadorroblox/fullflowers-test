## Code & Data Structure

The project follows a **feature-based architecture** under `src/`, with a `Core/` layer for shared utilities and a `Features/` layer for game systems. Each feature is self-contained with explicit `Client/`, `Server/`, and `Shared/` splits.

```
src/
├── Core/
│   ├── Client/         UIScaler (responsive UI)
│   ├── Server/         Loader (boots all services)
│   └── Shared/
│       ├── Configs/    DialogConfig, FurnitureConfig (game data)
│       ├── Toolkits/   CameraToolkit, CharacterToolkit, SignalToolkit
│       └── Types/      TProfile, TProfileAction (Luau type definitions)
└── Features/
    ├── Profile/        Player data, currency, real-time sync via Replica
    ├── Dialogue/       NPC conversation UI and flow
    ├── NPC/            ProximityPrompt components (tagged "NPCPrompt")
    ├── Furniture/      Item status check and sell logic
    ├── CleaningStation/ Item cleaning logic + proximity prompt
    └── Loading/        Boot sequence and loading screen
```

**Key patterns used:**

- **Service/Controller** — Servers run Services (logic + persistence), clients run Controllers (UI + state). The loader boots all services via `OnStart()`.
- **Component (ECS-like)** — ProximityPrompt interactions use a `Component` library keyed by CollectionService tags (e.g. `"NPCPrompt"`, `"CleaningStation"`), so placing a tagged instance in the world automatically creates the component.
- **Action Dispatcher** — `ProfileActionHandler` auto-discovers modules under `Actions/` and routes named actions (e.g. `CURRENCY_ADDED`) to their handlers. This keeps profile mutations isolated and extensible.
- **Replica (real-time sync)** — The server creates a `Replica` from the player's profile. Mutations (e.g. coin updates) propagate automatically to subscribed clients. `CoinsController` just listens to `.OnSet()` — no manual RemoteEvents needed.
- **Comm (type-safe RPC)** — `FurnitureService` and `CleaningStationService` expose functions via `Comm.BindFunction()`. Clients call them through a matching Comm object, keeping client-server contracts explicit.
- **Configuration-driven content** — All dialogue strings live in `DialogConfig.luau` and all item prices in `FurnitureConfig.luau`, keeping game data separate from logic.

---

## Assumptions

- A player can only hold one tool at a time. All furniture logic reads — multi-tool inventory is not considered.
- Items start as dirty (`IsDirty = true` attribute on the tool). The cleaning station simply flips that attribute; there is no cooldown or cleaning animation beyond what the designer adds in Studio.
- NPC models have two specific child parts: `PLAYER_SPAWN` (a position anchor) and `CAMERA_HOLDER` (a CFrame target for the dialogue camera). The dialogue flow assumes these exist.
- `DialogConfig` keys match NPC names exactly as they appear in the model hierarchy. A misspelled NPC name returns no dialogue.
- The game is single-experience (one place), so there is no cross-server data concern beyond what ProfileStore handles.

---

## What I Would Improve or Add (4–8 Hours)

**Robustness**
- The post-sell dialogue reads `profileReplica.Data.Coins` after a fixed `task.wait(0.5)`, assuming the Replica has already synced the new coin total. On slower connections this could show the old value. The correct fix is to listen for the Replica change event before displaying the result line.
- Validate NPC names against `DialogConfig` keys at startup and warn designers early.

**Gameplay completeness**
- Implement `DialogueService` server-side — currently a stub. Move any server-authoritative dialogue state (e.g. per-session NPC flags, quest progress) there.
- Add a proper inventory system so players can carry and sell multiple items per trip instead of one at a time.
- Cleaning station cooldown or animation feedback (tween/particle effect) to make the interaction feel more polished.

**UX & feel**
- Typewriter effect for dialogue text.
- Sound cues for selling, cleaning, and entering dialogue.
- Animate the coin counter on the HUD when coins change (tween the number or play a pop effect).
- Animations for NPCs.
