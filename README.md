<img width="256" height="256" alt="image" src="https://github.com/user-attachments/assets/afa9c913-67f3-4c67-aa97-f180510d8c40" />

---

# Node Override

A data-driven prefab override system for **Godot 4**. Modify internal properties, swap node references, override animations, and attach child nodes to instantiated scenes—without turning on **Editable Children** or bloating your `.tscn` files.

---

## Why Use Node Override?

Godot's built-in **Editable Children** works well for quick, one-off tweaks, but it breaks down as projects grow:

| Feature | Editable Children | Node Override |
| :--- | :--- | :--- |
| **Reusable Variants** | Locked to a single instance in one scene | Save overrides as a `.tres` resource and reuse across any number of instances |
| **Refactoring Safety** | Renaming or moving internal nodes silently breaks overrides | Configuration warnings + **Fix Broken Tracks** dialog with fuzzy name matching |
| **Animation Overrides** | Editing animations mutates the shared resource across all instances | Safely duplicates target `AnimationLibrary` instances at runtime |
| **Attaching New Nodes** | Pollutes parent `.tscn` files with foreign scene ownership data | Previews transforms in the editor and reparents cleanly at runtime |
| **Scene Tree Clarity** | Expands internal hierarchies into visual clutter | Keeps instantiated scenes collapsed and encapsulated |

---

## Key Features

* **Property Overrides via Native Animation UI:** Uses Godot's built-in Animation track editor (`edited_properties`) to store and keyframe initial property values on internal nodes—giving you full type validation, undo/redo support, and familiar tooling out of the box.
* **Safe Animation Overrides:** Injects customized versions of existing animations into internal `AnimationPlayer` nodes at runtime without altering the original shared `AnimationLibrary`.
* **Internal Node Reference Swapping:** Reassign `Node`-type `@export` properties inside an instantiated scene (such as targets, follow nodes, or component links) via a dropdown property selector.
* **Non-Destructive Child Insertion:** Attach new `Node3D` children (weapons, hats, VFX anchors, attachments) to internal bones or sockets. Nodes stay under `NodeOverride` in the editor with live transform previewing and reparent automatically at runtime.
* **Automated Refactoring Repair:** Detects broken node paths in the editor and provides a **Fix Broken Tracks** tool that groups broken tracks by node and suggests replacements using fuzzy string matching.
* **Configurable Apply Timing:** Choose whether overrides apply on `TREE_ENTERED`, `READY`, or custom `SCENE_READY` signals.

---

## Installation

1. Download or clone this repository and copy the `addons/node_override/` folder into your project:
   ```text
   res://addons/node_override/
   ```
2. Open your Godot project and navigate to **Project → Project Settings → Plugins**.
3. Enable **Node Override**.

---

## Quick Start

### 1. Add a `NodeOverride` Node
1. Instantiate your target scene (e.g., `Enemy.tscn`) into your level.
2. Add a **`NodeOverride`** node as a child of the instantiated scene (by default, `NodeOverride.root_node` points to `..`, its parent).
3. In the Inspector, create and assign a new **`NodeOverrideResource`** to the **Data** property.

### 2. Override Internal Properties
1. Select the `NodeOverride` node to open the **Animation** bottom panel.
2. Ensure the `edited_properties` animation is selected.
3. Click **Add Track → Property Track** and browse into your instantiated scene to keyframe any property at time `0.0`.
4. To reuse this configuration elsewhere, save the `NodeOverrideResource` as a `.tres` file and assign it to other `NodeOverride` nodes.

### 3. Override an Internal Animation
1. Select the `NodeOverride` node and click **Add animation override** at the top of the Inspector.
2. Choose the target `AnimationPlayer` inside your instantiated scene and select the animation you want to customize.
3. Edit the copied animation (`overrides/<player_path>@<animation_name>`) directly in the Animation panel. At runtime, it will automatically replace that animation for this instance only.

### 4. Attach / Insert Child Nodes (`Node3D`)
1. Add the `Node3D` you want to attach (e.g., a `MeshInstance3D` hat or weapon) as a **direct child** of the `NodeOverride` node.
2. In `NodeOverrideResource → Inserts`, add a new **`NodeOverrideInsertResource`**.
3. Set **Child Path** to your direct child node and **Target Path** to the destination node inside the instantiated scene.
4. Position and rotate the child freely in the 3D viewport—its local offset is captured automatically when you save the scene and applied via `reparent()` at runtime.

### 5. Swap Internal Node References
1. In `NodeOverrideResource → Node References`, add a new **`NodeOverrideReferenceResource`**.
2. Set **Internal Node Path** to the node inside the scene whose reference you want to change.
3. Pick the target property from the **Property Name** dropdown and assign **Replacement Node Path**.

---

## Fixing Broken Paths After Refactoring

If you rename or reorganize nodes inside your base `.tscn` file:

1. `NodeOverride` will display a configuration warning in the Scene Tree.
2. Select the `NodeOverride` node and click **Fix broken tracks** in the Inspector.
3. Click **Fix all suggested** to automatically remap renamed nodes using similarity matching, or pick the new target nodes manually from the dropdowns.

---

## Requirements

* **Godot 4.3+** (uses typed GDScript, `EditorUndoRedoManager`, and `is not` syntax).
* *(Optional)* If using `ApplyTiming.SCENE_READY`, ensure an autoload named `SceneManager` exposing a `scene_load_end` signal exists in your project.

---

## License

MIT License. See [LICENSE](LICENSE) for details.
