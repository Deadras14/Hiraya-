# HIRAYA: LIFE IN THE VILLAGE — MOBILE CONTROL REPORT

**Scene**: `res://scenes/ui/MobileControls.tscn`  
**Script**: `res://scripts/ui/mobile_controls.gd`

## Implemented Controls
- **Virtual Movement Joystick (Bottom-Left)**: `160×160` pad with `64px` radius, `0.14` deadzone, clamped `Knob`, and dedicated touch index (`_joy_touch_idx`) for true multitouch.
- **Camera Touch Orbit (Right Half)**: Independent touch index (`_cam_touch_idx`) forwards `InputEventScreenDrag.relative` to `PlayerCamera.rotate_camera()`.
- **Action Buttons (Bottom-Right)**: `Run` (`88×88` toggle), `Jump` (`88×88`), and context-sensitive `Interact` (`104×88`, enabled/labeled automatically when `PlayerInteraction.target_changed` fires).
- **Safe Area & Desktop Testing**: Applies `DisplayServer.get_display_safe_area()` margins on startup; `pointing/emulate_touch_from_mouse=true` + WASD/Space/Shift/E remain active for desktop testing.
- **Limitation**: Physical Android/iOS multitouch hardware testing is deferred to Phase 10.
