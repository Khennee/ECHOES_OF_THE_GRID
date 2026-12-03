class_name Globals
extends RefCounted

# TODO: Implement a GameManager autoload in core/autoload/game_manager.gd
# to manage the current game state using this enum.
#
# Update the state when entering the following scenes or conditions:
# - MAIN_MENU: Main menu scene.
# - CUTSCENE: Opening and in-game cutscenes.
# - PLAYING: Active gameplay and world exploration.
# - PAUSED: Pause menu is opened.
# - GAME_OVER: Player dies or fails.
#
# Use the current state to control player movement, input,
# enemy behavior, interactions, and pause/resume functionality.
#
# Implement once core gameplay and the pause system are developed.

enum GameState { MAIN_MENU, CUTSCENE, PLAYING, PAUSED, GAME_OVER }

const DEFAULT_VOLUME: float = 0.5
