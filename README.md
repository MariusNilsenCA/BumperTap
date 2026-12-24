# BumperTap

A WoW Forever addon for playing with a controller and the Gamepad UI.

Many players use Steam Input so that a **tap** on a bumper targets the next enemy and a **hold**
gives the normal bumper. The problem: in windows and menus (tabs, pages) you then have to hold the
bumper to use it.

BumperTap fixes that. Set Steam Input so that a bumper tap sends the mouse wheel:

- Left bumper tap: **scroll wheel up**
- Right bumper tap: **scroll wheel down**

Bind the scroll wheel to your targeting in WoW. While a window or menu uses the bumpers, BumperTap
makes the wheel do what the bumpers do there, so a tap works as a normal bumper. When the window
closes, the wheel goes back to targeting.

## Notes

- BumperTap only reads and sets key bindings. It does not run or change Blizzard's code, so it does
  not cause "blocked" errors with the Gamepad UI.
- The game does not allow binding changes in combat. If you open a menu in combat, BumperTap
  switches when combat ends.
- If the mouse pointer is over a scrollable list, the game can scroll that list instead.

## Commands

- `/bumpertap` shows the current state.
- `/bumpertap off` and `/bumpertap on` turn it off and on.
