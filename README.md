<img width="256" height="256" alt="image" src="https://github.com/user-attachments/assets/afa9c913-67f3-4c67-aa97-f180510d8c40" />

---

# Node Override

**Customize instanced scenes in Godot 4 without Editable Children.**

Editable Children scatters your changes across the scene tree, locks them to one instance, and bloats your `.tscn` files. Node Override puts every change in one resource you can see, save, and reuse on any instance.

Drop a `NodeOverride` on an instanced scene, and tweak it from there.

---

## Three Big Features

### 1. Property Overrides, All in One Place
Change any property on any node inside an instanced scene, and see every change in one list instead of clicking through the tree. It's built on Godot's own Animation editor, so you get familiar tools, type checking, and undo/redo.

### 2. Per-Instance Animation Overrides
Tweak an animation inside an instanced scene for one instance only. Node Override copies the animation at runtime, so the shared original is never touched.

### 3. Fully Non-Destructive
Node Override never edits the thing you're customizing permanently.

* **The base scene stays untouched.** Every change lives in a `NodeOverrideResource`, so the original `.tscn` is never modified.
* **Animations are copied, not edited.** An animation override is duplicated at runtime, and the shared `AnimationLibrary` is left alone.
* **Inserted nodes stay put in the editor.** Attached `Node3D` children (weapons, hats, VFX anchors) remain under `NodeOverride` with a live transform preview, and are moved into place only when the game runs.
* **Overrides are portable data.** Save them as a `.tres`, reuse them on other instances, or leave them on one. Nothing is baked into the scene you're overriding.

---

---

## Use Cases

* **Variants without new scenes:** a red enemy, a gold chest, a night version of a prop. Save the overrides as a `.tres` and reuse them.
* **Equipment and attachments:** put a weapon on a hand bone or a hat on a head socket without editing the character scene.
* **Per-level tweaks:** change a shared scene for one level without touching the original.
* **Faster, slower, or different animations:** change one instance's attack animation while every other instance keeps the original.
* **Rewiring components:** point an instanced scene's `@export` node references at something new.
* **Refactor-safe changes:** rename nodes in the base scene, and the **Fix Broken Tracks** tool repairs the overrides with name matching.

---

## Installation

1. Copy `addons/node_override/` into your project.
2. Enable **Node Override** in **Project → Project Settings → Plugins**.

---

## Quick Start

1. Add a **`NodeOverride`** as a child of an instanced scene, and assign a new **`NodeOverrideResource`** to **Data**.
2. **Properties:** open the Animation panel, choose `edited_properties`, and add property tracks at time `0.0` on any node in the instance.
3. **Animations:** click **Add animation override**, pick an `AnimationPlayer` and an animation, and edit the copy.
4. **Insert children:** add a `Node3D` as a direct child of `NodeOverride`. In the resource's **Inserts**, set **Child Path** to it and **Target Path** to its destination. Move it in the viewport, and the offset is saved with the scene.
5. **Node references:** in the resource's **Node References**, point an internal node's `@export` property at a new node.

### When it applies

Set **Apply Timing** on the `NodeOverride` to `Tree Entered`, `Ready`, or `Signal`. `Signal` waits for a signal from an autoload, like an event bus, or from any node. Turn off **Active** on the node to disable it.

---

## License

MIT License. See [LICENSE](LICENSE) for details.
