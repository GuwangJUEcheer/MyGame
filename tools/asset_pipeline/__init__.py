"""Local game resource pipeline: SWF index, GameData links, de-duplicated PNG/SVG/GIF export, lookup, validation.

Independent of the game server: it only reads the SWF tree and GameData.dat, and writes under assets/.
Run with `python tools/asset_pipeline <command>` (see docs/资源使用指南.md).
"""
