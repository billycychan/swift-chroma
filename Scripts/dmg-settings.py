from pathlib import Path

app = defines["app"]
format = "UDZO"
files = [app]
symlinks = {"Applications": "/Applications"}
icon = str(Path(app) / "Contents/Resources/AppIcon.icns")
icon_locations = {"Chroma.app": (148, 132), "Applications": (436, 132)}
window_rect = ((240, 180), (584, 300))
icon_size = 120
text_size = 14
default_view = "icon-view"
show_status_bar = show_toolbar = show_pathbar = show_tab_view = show_sidebar = False
