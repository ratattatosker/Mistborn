# Farolas altas — Allomantic Tip 01

## Estado
Vigente en la build experimental actual.

Las farolas del playground usan una estructura de aproximadamente 7.9 m de altura para dar un anclaje de Iron claramente alcanzable en vuelo.

Sólo la pieza superior `AllomanticTip` posee `MistbornTargetable`, `is_metallic`, `steel_pushable` e `iron_pullable`. El poste, carcasa y resto de la estructura son geometría/collisión de mundo y no son objetivos alománticos independientes.

El Targetable del tip mantiene como cuerpo físico el `StaticBody3D` completo de la farola para que la respuesta de masa/soporte reconozca la estructura pesada cuando corresponda.

Allomantic Sight destaca sólo la pieza del tip porque su parent inmediato contiene exclusivamente la geometría metálica de la punta.
