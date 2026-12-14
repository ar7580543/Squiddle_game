# Red Light, Green Light

A survival arcade game you play from above, built in Godot 4. You must dash over the field before the clock runs out. Watch out for mud patches. Stay ahead of the other players without being seen moving during Red Light.

You can play it in your browser [here](https://ar7580543.itch.io/squiddle-game).


<img width="1432" height="810" alt="image" src="https://github.com/user-attachments/assets/f4745559-1556-478f-8087-7bb8b485908b" />


I made this game in Godot 4 with GDScript. Each round gets harder. The timers get shorter. The doll turns around faster.. Sometimes she fakes you out by starting to turn and then snapping back. To keep the pressure on, you also lose if more than half of the folks in the game cross the finish line before you do.

## Gameplay & Mechanics

The game has two parts: a title screen (`scenes/control.tscn`) and the main arena (`scenes/red_light_green_light.tscn`).

You do not just run in a line. You have a sprint that drains your stamina. You also have a shove move (`Space`) that pushes bots near you backward. You can even shove them into mud so they get caught when Red Light comes. Every player gets a three-digit number (`456` for you). When someone gets caught, a laser sight from the doll appears, the camera. The screen turns red.

All the scenes and scripts live in [`/scenes`](/scenes). [`/code`](/code).


<img width="1437" height="810" alt="image" src="https://github.com/user-attachments/assets/27918e7c-59ce-4f8f-b35c-3a5489c09e01" />


## Why I Made This

I built this for Hack Club. I wanted to make a fast arcade game in Godot 4 from scratch. I also wanted to try out AI crowd behavior, knockback physics and rounds that get harder as you go.

## Controls

* **Move:** `Arrow Keys`

* **Sprint:** `Shift`

* **Shove Nearby Contestant:** `Space`

## How to Run It

1.. Clone this repository.

2. Open **Godot 4** and click **Import**, select `project.godot`.

3. Press `F5` (. Click the Play button) to start from the title menu (`scenes/control.tscn`).




## AI Ussage

i used AI to debug and to find ways to implement the mechanics i had in mind 
