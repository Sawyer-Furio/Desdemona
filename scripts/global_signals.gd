# global_signals.gd
extends Node

# Signals for enemies and player
signal OnPlayerEnterRoom(player_room)
signal OnDefeatEnemy(enemy: Enemy)

signal OnPlayerUpdateHealth(cur_hp : int, max_hp : int)
