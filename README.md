<img width="256" height="256" alt="image" src="https://github.com/user-attachments/assets/afa9c913-67f3-4c67-aa97-f180510d8c40" />

# Node Override

### **Customize instanced scenes in Godot 4 without Editable Children.**

Editable Children scatters your changes across the scene tree, locks them to one instance, and bloats your `.tscn` files. Node Override puts every change in one resource you can see, save, and reuse on any instance.
Drop a `NodeOverride` on an instanced scene, and tweak it from there.

---
## <img width="28" height="28" alt="image(3)" src="https://github.com/user-attachments/assets/afa9c913-67f3-4c67-aa97-f180510d8c40" /> Features

### <img width="18" height="18" alt="image(1)" src="https://github.com/user-attachments/assets/6b33ec98-3d46-4b11-b853-6021bb2fa37c" /> Property Overrides, All in One Place
Change any property on any node inside an instanced scene, and see every change in one list instead of clicking through the tree. It's built on Godot's own Animation editor, so you get familiar tools, type checking, and undo/redo.
### <img width="18" height="18" alt="image(2)" src="https://github.com/user-attachments/assets/c0a0786b-7611-4b9e-9434-77216a5f1f8e" /> Per-Instance Animation Overrides
Tweak an animation inside an instanced scene for one instance only. Node Override copies the animation at runtime, so the shared original is never touched.
### <img width="18" height="18" alt="image(3)" src="https://github.com/user-attachments/assets/8d962b4a-9c5c-45e1-82e8-12aff0443b03" /> Fully Non-Destructive
Node Override never edits the thing you're customizing.
* **The base scene stays untouched.** Every change lives in a `NodeOverrideResource`, so the original `.tscn` is never modified.
* **Animations are copied, not edited.** An animation override is duplicated at runtime, and the shared `AnimationLibrary` is left alone.
* **Inserted nodes stay put in the editor.** Attached `Node3D` children (weapons, hats, VFX anchors) remain under `NodeOverride` with a live transform preview, and are moved into place only when the game runs.
* **Overrides are portable data.** Save them as a `.tres`, reuse them on other instances, or leave them on one. Nothing is baked into the scene you're overriding.

---

## <img width="28" height="28" alt="image(3)" src="https://github.com/user-attachments/assets/afa9c913-67f3-4c67-aa97-f180510d8c40" /> Use Cases
* **Variants without new scenes:** a red enemy, a gold chest, a night version of a prop. Save the overrides as a `.tres` and reuse them.
* **Equipment and attachments:** put a weapon on a hand bone or a hat on a head socket without editing the character scene.
* **Per-level tweaks:** change a shared scene for one level without touching the original.
* **Faster, slower, or different animations:** change one instance's attack animation while every other instance keeps the original.
* **Rewiring components:** point an instanced scene's `@export` node references at something new.
* **Refactor-safe changes:** rename nodes in the base scene, and the **Fix Broken Tracks** tool repairs the overrides with name matching.

---

## <img width="28" height="28" alt="image(3)" src="https://github.com/user-attachments/assets/afa9c913-67f3-4c67-aa97-f180510d8c40" /> Installation
1. Copy and place contents into `addons/node_override/`
2. Enable **Node Override** in **Project → Project Settings → Plugins**.

---

## <img width="28" height="28" alt="image(3)" src="https://github.com/user-attachments/assets/afa9c913-67f3-4c67-aa97-f180510d8c40" /> Quick Start

1. Add a **`NodeOverride`** as a child of an instanced scene, and assign a new **`NodeOverrideResource`** to **Data**.
2. **Properties:** check `edit children` on a node, open the Animation panel, choose `edited_properties`, and add property tracks at time `0.0`. Uncheck `edit children` when you are done.
3. **Animations:** click **Add animation override**, pick an `AnimationPlayer` and an animation, and edit the copy.
4. **Insert children:** add a `Node3D` as a direct child of `NodeOverride`. In the resource's **Inserts**, set **Child Path** to it and **Target Path** to its destination. Move it in the viewport, and the offset is saved with the scene.
5. **Node references:** in the resource's **Node References**, point an internal node's `@export` property at a new node.

---

## <img width="28" height="28" alt="image(3)" src="https://github.com/user-attachments/assets/afa9c913-67f3-4c67-aa97-f180510d8c40" /> License

MIT License. See [LICENSE](LICENSE) for details.
