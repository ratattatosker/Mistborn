# Performance and visual quality — Pass 08

The previous Pass 06 profile used 0.45 internal 3D scale and Compatibility renderer bilinear upscaling. At a 1280x720 output this renders the 3D world at 576x324, which explains the user's blur report. Pass 08 uses 0.50 by default (640x360) and exposes 0.45/0.50/0.55/0.60 through F7.

Godot's Compatibility renderer does not support the FSR 3D scaling mode. The project intentionally stays on GL Compatibility for the user's low-end integrated GPU rather than switching to Forward+ without validation. The UI remains at full output resolution.

Sight can now draw up to eight lines. Simplified rooftop buildings expose Allomantic anchor points more frequently (72% vs 50%), increasing useful candidate density without adding extra decorative meshes. The Sight renderer continues to reuse cached candidate data.

No FPS guarantee is made. Compare all four F7 scales on the user's i3-7100U at the same camera angle and in the same location.
