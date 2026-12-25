# BumperTap

A WoW Forever addon for playing with a controller and the Gamepad UI.

Many players use Steam Input so that a **tap** on a bumper targets the next enemy and a **hold**
gives the normal bumper. The problem: in windows and menus (tabs, pages) you then have to hold the
bumper to use it.

BumperTap fixes that. While a window or menu uses the bumpers, a tap works as a normal bumper.
When the window closes, the tap targets again.

## Setup

1. In Steam Input, set each bumper so that a tap sends a keyboard or mouse key, and a hold sends the bumper.
2. In WoW, bind those keys to targeting:
   - The left bumper's key to a **Target Previous** action.
   - The right bumper's key to a **Target Nearest** or **Target Next** action.

BumperTap finds the keys by itself, also after you change your bindings. The scroll wheel always
counts as wheel up = left bumper, wheel down = right bumper. Controller buttons are not used.

## Notes

- BumperTap only reads and sets key bindings. It does not run or change Blizzard's code, so it does
  not cause "blocked" errors with the Gamepad UI.
- The game does not allow binding changes in combat. If you open a menu in combat, BumperTap
  switches when combat ends.
- If you use the scroll wheel and the mouse pointer is over a scrollable list, the game can scroll
  that list instead. On a Steam Deck, keyboard keys are more reliable than the scroll wheel.
- Forever Dungeon Journal reads the controller's bumpers itself. While its window is open, a tap
  turns its tabs the same way. Controller Companion's wheel too: a tap turns its pages. And its auction house window: a tap turns its tabs.
- In combat the game does not allow binding changes, so taps on those windows target as usual.

## Commands

- `/bumpertap` shows the tap keys it found.
- `/bumpertap off` and `/bumpertap on` turn it off and on.
