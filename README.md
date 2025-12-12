# Legacy of Andalas ⚔️🌿

> **A 2D Survivor-like game set in the mystical realm of Sumatera.**  
> *Thesis Project / Proyek Skripsi*

![Godot Engine](https://img.shields.io/badge/Godot-v4.x-%23478cbf?logo=godot-engine&logoColor=white)
![Status](https://img.shields.io/badge/Status-Prototype%20%2F%20MVP-orange)
![Platform](https://img.shields.io/badge/Platform-Windows-blue)

## 📖 About The Project

**Legacy of Andalas** is a top-down action survival game inspired by the mechanics of *Vampire Survivors* and *Holocure*. The game integrates rich Indonesian culture, specifically Sumatran mythology, into the "bullet heaven" genre. Players must survive waves of enemies using weapons and artifacts derived from local folklore.

This project was developed as a final year thesis (Skripsi) to explore game development using the **Godot Engine 4**, focusing on dynamic 2.5D rendering techniques (Y-Sorting) and wave-based logic.

🎮 **Play the game here:** [itch.io Link](https://juustfinn.itch.io/legacy-of-andalas)

## ✨ Key Features

* **Cultural Heritage Theme:** Enemies, weapons, and environments are inspired by the distinct culture of Andalas (Sumatra).
* **Survivor-like Gameplay:** Fast-paced auto-battler mechanics where strategic positioning is key.
* **2.5D Visuals:** Utilizes Godot's **Y-Sort** and Z-Indexing to create depth in a 2D environment (players can walk behind/in front of trees realistically).
* **Wave System:** Dynamic enemy spawning system that scales in difficulty over time.

## 📂 Project Structure

Overview of the repository file structure:

```
legacyofandalas/
├── assets/          # Sprites, Audio, Fonts, and Tilesets
├── Autoload/          # Game Environment (Background Music & Global System)
├── Entity/         # Character's Scene & Scripts (pemain.tscn, boss_mage.tscn, musuh_buto.tscn, .gd files)
├── Level/       # World Customization (dunia.tscn & dunia.gd)
├── Objects/       # Object's Scene (Projectile, Skill Scene's Items)
├── Skills/       # Logic Skills (Gajah's Stampede & Orbital Fire)
├── UI/       # User Interface's Scene and Scripts (HUD & Menu Games)
└── project.godot    # Main configuration file
```

## 🎮 Controls

Since the in-game tutorial is currently under development, please refer to the control scheme below:

| Action         | Input                          |
|----------------|--------------------------------|
| Move           | W, A, S, D                     |
| Dash / Run     | SPACE                          |
| Attack         | Auto-attack                    |
| Pause          | ESC                            |

## 🚀 How to Run (For Developers)

If you want to inspect the source code or run the project via Godot Editor:

1. **Clone the repository**
   ```bash
   git clone https://github.com/MochaaCode/legacyofandalas.git
   ```

2. **Open in Godot 4.x**
   - Open Godot Engine
   - Click Import
   - Navigate to the cloned folder
   - Select the project.godot file

3. **Run the Game**
   - Press F5 to run the main scene inside the editor

## 🤝 Credits & Acknowledgements

- **Developer:** MochaaCode & ARATERA Studio
- **Engine:** Godot 4.x
- **Assets:** Various sources (see individual asset credits in repository)
- **Made with** ❤️ **and plenty of coffee in Lampung, Indonesia**
