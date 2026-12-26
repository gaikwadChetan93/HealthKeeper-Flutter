# Body Insights: 3D model and viewer credits

## Anatomy models (body-male.glb, body-female.glb)

Anatomy: BodyParts3D © The Database Center for Life Science (CC BY 4.0); female organs:
Human Reference Atlas 3D Reference Organs, HuBMAP (CC BY 4.0); female body: MakeHuman (CC0).
Modified by open-anatomy-3d (https://github.com/MervinR07/open-anatomy-3d), CC BY 4.0.
Simplified for mobile, and a thyroid gland added, by Health Keeper.

Licence: Creative Commons Attribution 4.0 International,
https://creativecommons.org/licenses/by/4.0/

Changes made by Health Keeper (tool/anatomy in the app's source):
- Triangles reduced (skeleton, muscles, organs, vessels and nerves; the skin is unchanged).
- A thyroid gland added. Neither BodyParts3D nor the HuBMAP reference organs include one, so it
  is Health Keeper's own simplified shape (two lobes and an isthmus, sized from textbook
  dimensions), not a scan.
- Re-compressed (EXT_meshopt_compression, KHR_mesh_quantization).

The models show typical anatomy for learning and orientation. They are not a medical device and
are not suitable for diagnosis or any clinical decision.

## Viewer (viewer.bundle.js)

- three.js, including GLTFLoader and OrbitControls: Copyright 2010-2026 Three.js Authors, MIT.
- meshoptimizer decoder: Copyright (c) 2016-2026 Arseny Kapoulkine, MIT.
