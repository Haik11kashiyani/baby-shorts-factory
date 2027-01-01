import bpy, addon_utils
def _go():
    try:
        addon_utils.enable("blender_mcp", default_set=True, persistent=True)
        if hasattr(bpy.ops, "blendermcp") and hasattr(bpy.ops.blendermcp, "start_server") and not getattr(bpy.context.scene, "blendermcp_server_running", False):
            bpy.ops.blendermcp.start_server()
        print("MCP_AUTOSTART_OK")
    except Exception as e:
        print("MCP_AUTOSTART_ERR:", e)
    return None
bpy.app.timers.register(_go, first_interval=2.0)
