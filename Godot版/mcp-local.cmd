@echo off
setlocal
pushd "%~dp0"
set "GODOT_MCP_PROJECT_PATH=%CD%"
call godot-mcp-server
popd
