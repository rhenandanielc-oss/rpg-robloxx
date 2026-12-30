"""Abre a cabeca pronta para esculpir com o mouse: modo escultura, vista lateral, paineis minimos, autosave ligado."""
import bpy
def prep():
    w = bpy.context.window_manager.windows[0]
    if w.workspace.name != "Layout" and "Layout" in bpy.data.workspaces: w.workspace = bpy.data.workspaces["Layout"]
    a = max((a for a in w.screen.areas if a.type == 'VIEW_3D'), key=lambda a: a.width * a.height); r = next(r for r in a.regions if r.type == 'WINDOW'); s = a.spaces.active
    s.shading.type = 'SOLID'; s.shading.light = 'MATCAP'; s.shading.studio_light = 'clay_brown.exr'; s.shading.show_cavity = True; s.overlay.show_floor = False
    s.show_region_ui = False; s.show_region_toolbar = True
    o = bpy.data.objects[__import__("os").environ.get("ALVO", "Basilisco_Cabeca")]
    with bpy.context.temp_override(window=w, area=a, region=r):
        bpy.context.view_layer.objects.active = o; o.select_set(True)
        bpy.ops.object.mode_set(mode='SCULPT'); bpy.ops.view3d.view_axis(type='FRONT'); bpy.ops.view3d.view_all(); s.region_3d.view_perspective = 'ORTHO'
    return None
bpy.app.timers.register(prep, first_interval=1.5)
